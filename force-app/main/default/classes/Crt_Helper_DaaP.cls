public class Crt_Helper_DaaP {
    private static final String WAREHOUSE_ID_CATALOG_SEPARATOR_IN_CONFIGURATION = '#';
    private static final Integer HTTP_TIMEOUT = 2 * 60 * 1000;
    public static Crt_External_Service_Integration__mdt DAAP_SERVICE;
    private static final String DAAP_EXTERNAL_SERVICE_API_NAME = 'DAAP_DATABRICKS_EXTERNAL_SERVICE';
    private static final String DAAP_STATE_WHEN_INSTANCE_IS_STARTING = 'PENDING';
    private static final Integer MAX_RETRY_WHEN_STATUS_PENDING = 3;

    private static List<Map<String,Object>> query(String sqlQuery){
        String bodyValueAsAJSONQuery = buildRequestBody(sqlQuery);
        HttpRequest databricksHttpRequest = buildHttpRequest(bodyValueAsAJSONQuery);
        Map<String, Object> fullResponseAsAMap = handleRequestAndRetries(databricksHttpRequest);
        handleErrors(fullResponseAsAMap, sqlQuery);
        List<Map<String,Object>> resultAsAMap = serializeHttpResponseBodyToMapOfKeyValue(fullResponseAsAMap);
        return resultAsAMap;
    }

    public static Object query(String sqlQuery, Type returnTypeClass){
        List<Map<String,Object>> resultAsAMap = query(sqlQuery);
        Object typedObjectToReturn = JSON.deserialize(JSON.serialize(resultAsAMap), returnTypeClass);
        return typedObjectToReturn;
    }

    private static Map<String, Object> handleRequestAndRetries(HttpRequest databricksHttpRequest){
        // Send the request and handle the response
        Http http = new Http();
        Map<String, Object> fullResponseAsAMap;
        String state;
        Integer tryCount = 0;
        String responseBody;
        try{
            do{
                tryCount++;
                HttpResponse httpResponseFromDaaP = http.send(databricksHttpRequest);
                // Check for a successful response
                if (httpResponseFromDaaP.getStatusCode() != 200 && httpResponseFromDaaP.getStatusCode() != 201) {
                    throw new HandledException('Error while requesting the Databrick API, return a code of [' + httpResponseFromDaaP.getStatusCode() + '] and the body: ' + httpResponseFromDaaP.getBody());
                }
                responseBody = httpResponseFromDaaP.getBody();
                fullResponseAsAMap = (Map<String , Object>) JSON.deserializeUntyped(responseBody);
                Map<String, Object> statusAsAMap = (Map<String , Object>) fullResponseAsAMap.get('status');
                state = (String) statusAsAMap.get('state');

            }while(state == DAAP_STATE_WHEN_INSTANCE_IS_STARTING && tryCount <= MAX_RETRY_WHEN_STATUS_PENDING);
            return fullResponseAsAMap;
        }
        catch(HandledException e){
            throw e;
        }
        catch(Exception e){
            String error = 'An unexpected error occured, check Exception detail: ' + e.getMessage();
            error += ' and response body : ' + responseBody;
            throw new HandledException(error);
        }
    }

    public static HttpRequest buildHttpRequest(String bodyAsAJson){
        Crt_External_Service_Integration__mdt daapService = getExternalService();

        String accessToken = 'Bearer ' + daapService.Crt_API_Token__c;
        String databricksApiEndpoint = daapService.Crt_API_Endpoint_URL__c + '/api/2.0/sql/statements/';
        // Create an HTTP request object
        HttpRequest databricksHttpRequest = new HttpRequest();
        databricksHttpRequest.setTimeout(HTTP_TIMEOUT);
        databricksHttpRequest.setEndpoint(databricksApiEndpoint);
        databricksHttpRequest.setMethod('POST');
        databricksHttpRequest.setHeader('Authorization', accessToken); // Add authorization header
        databricksHttpRequest.setHeader('Content-Type', 'application/json');
        databricksHttpRequest.setBody(bodyAsAJson);
        return databricksHttpRequest;
    }

    private static void handleErrors(Map<String, Object> fullResponseAsAMap, String sqlQuery){
        Map<String, Object> status = (Map<String, Object>) fullResponseAsAMap.get('status');
        String state = (String) status.get('state');
        if(state == 'SUCCEEDED'){
            // everything is ok, no need to go further
            return;
        }
        Map<String, Object> error = (Map<String, Object>) status.get('error');
        String error_code = (String) error.get('error_code');
        String message = (String) error.get('message');

        String errorMessageForException = 'Error while requesting DaaP, please check state: [' + state + ']';
        errorMessageForException += ' and error code [' + error_code + ']';
        errorMessageForException += ' and error message [';
        errorMessageForException += message + '] ';
        errorMessageForException += 'for information, the SQL query was: [' + sqlQuery + ']';
        throw new HandledException(errorMessageForException);
    }

    @testVisible
    private static String buildRequestBody(String sqlQuery){
        Crt_External_Service_Integration__mdt daapService = getExternalService();
        try{
            // Parse the scope: it contains warehouse Id and catalog
            String[] warehouseIdAndCatalog = daapService.Crt_Scope__c.split(WAREHOUSE_ID_CATALOG_SEPARATOR_IN_CONFIGURATION);
            String warehouseId = warehouseIdAndCatalog[0];
            String catalog = warehouseIdAndCatalog[1];
            
            DaapQueryWrapper queryWrapper = new DaapQueryWrapper();
            queryWrapper.statement = sqlQuery;
            queryWrapper.catalog = catalog;
            queryWrapper.disposition = 'INLINE';
            queryWrapper.format = 'JSON_ARRAY';
            queryWrapper.warehouse_id = warehouseId;

            String jsonToReturn = JSON.serialize(queryWrapper);
            return jsonToReturn;
        }
        catch(Exception e){
            String error = 'Error while building the request body. The expected value for Crt_Scope__c is values of warehouse Id and catalog separated by ' + WAREHOUSE_ID_CATALOG_SEPARATOR_IN_CONFIGURATION;
            error += ' current value of Crt_Scope__c ' + daapService.Crt_Scope__c;
            error += ' exception raised is: ' + e.getMessage();
            throw new HandledException(error);
        }
    }
    private static Crt_External_Service_Integration__mdt getExternalService(){
        if(DAAP_SERVICE == null){
            DAAP_SERVICE = [
                SELECT
                    Crt_API_Token__c,
                    Crt_API_Endpoint_URL__c,
                    Crt_Scope__c
                FROM
                    Crt_External_Service_Integration__mdt
                WHERE
                    DeveloperName = :DAAP_EXTERNAL_SERVICE_API_NAME

            ];
        }
        return DAAP_SERVICE;
    }

    private static List<Map<String,Object>> serializeHttpResponseBodyToMapOfKeyValue(Map<String, Object> fullResponseAsAMap){
        // first, see if there are some results
        Map<String, Object> manifestAsAMap = (Map<String , Object>) fullResponseAsAMap.get('manifest');
        Integer totalRowCount = (Integer) manifestAsAMap.get('total_row_count');
        if(totalRowCount == 0){
            Crt_Helper_LogManager.pushDebug('The row count for the query is 0', 'Crt_Helper_DaaP', null);
            return new List<Map<String,Object>>();
        }
        
        
        List<String> columnNames = retrieveColumnNamesOfTheResult(fullResponseAsAMap);
        Map<String, Object> resultAsAMap = (Map<String , Object>) fullResponseAsAMap.get('result');
        List<Object> dataArrayAsAListOfStrings = (List<Object>) resultAsAMap.get('data_array');

        List<Map<String,Object>> listOfMapTobeTransformedToType = new List<Map<String,Object>>();
        for(Object loopSingleResult : dataArrayAsAListOfStrings){
            List<Object> loopSingleResultAsAListOfObjects = (List<Object>)loopSingleResult;
            Map<String,Object> singleResultAsAMap = new Map<String,Object>();
            for(Integer i = 0 ; i < columnNames.size() ; i++){
                String columnName = columnNames.get(i);
                Object columnValue = loopSingleResultAsAListOfObjects.get(i);

                // add it to the map
                singleResultAsAMap.put(columnName, columnValue);
            }
            // Add the map to the list
            listOfMapTobeTransformedToType.add(singleResultAsAMap);
        }
        // Now transform to the type given in parameter
        return listOfMapTobeTransformedToType;
    }

    private static List<String> retrieveColumnNamesOfTheResult(Map<String, Object> fullResponseAsAMap){
        Map<String, Object> manifestAsAMap = (Map<String , Object>) fullResponseAsAMap.get('manifest');
        Map<String, Object> schemaAsAMap = (Map<String , Object>) manifestAsAMap.get('schema');
        List<Object> columnsAsAListOfObjects = (List<Object>) schemaAsAMap.get('columns');
        List<String> listOfColumnsToReturn = new List<String>();
        for(Object loopColumn : columnsAsAListOfObjects){
            Map<String,Object> loopColumnAsAMap = (Map<String,Object>) loopColumn;
            String name = (String) loopColumnAsAMap.get('name');
            listOfColumnsToReturn.add(name);
        }
        return listOfColumnsToReturn;
    }

    public class DaapQueryWrapper{
        public String warehouse_id;
        public String catalog;
        public String format;
        public String disposition;
        public String statement;
    }
}