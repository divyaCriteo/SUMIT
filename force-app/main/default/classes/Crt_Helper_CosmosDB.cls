public without sharing class Crt_Helper_CosmosDB {

    public static final String QUERY_KEY_IN_JSON_RESPONSE_FROM_COSMOSDB = 'Documents';
    public static final String CONTENT_TYPE_HTTP_HEADER_COSMOSDB_QUERY = 'application/query+json';
    
    public static Object query(String sqlQuery , Crt_External_Service_Integration__mdt externalService, Type returnTypeClass){
        String apiTokenToRequestCosmosDB = Crt_Helper_APIUtils.getAPIMToken(externalService);
        HTTPResponse httpResponseFromCosmosDB = sendRequestToCosmosDB(apiTokenToRequestCosmosDB , externalService , sqlQuery);
        Object objectToReturn = transformCosmosDBHttpResponse(httpResponseFromCosmosDB , returnTypeClass);
        return objectToReturn;
    }


    private static HTTPResponse sendRequestToCosmosDB(String accessToken, Crt_External_Service_Integration__mdt cosmosDBService, String query){
        
        CosmosDBQueryWrapper queryWrapper = new CosmosDBQueryWrapper(query);
        String queryAsAJson = JSON.serialize(queryWrapper);

        Crt_Helper_LogManager.pushDebug('Json query serialized to JSON: ' + queryAsAJson, 'Crt_Helper_CosmosDB', null);
        
        Http http = new Http();
        HttpRequest httpRequestToCosmosDB = new HttpRequest();
        httpRequestToCosmosDB.setEndpoint(cosmosDBService.Crt_API_Endpoint_URL__c);
        httpRequestToCosmosDB.setMethod('POST');
        httpRequestToCosmosDB.setTimeout(2 * 60 * 1000);
        httpRequestToCosmosDB.setHeader('Content-Type', CONTENT_TYPE_HTTP_HEADER_COSMOSDB_QUERY);
        httpRequestToCosmosDB.setHeader('Authorization', 'type=aad&ver=1.0&sig=' + accessToken);
        httpRequestToCosmosDB.setHeader('x-ms-documentdb-query-enablecrosspartition', 'true');
        httpRequestToCosmosDB.setHeader('x-ms-version', '2018-12-31');
        httpRequestToCosmosDB.setHeader('x-ms-date', 'Thu, 20 May 2021 08:02:05 GMT');
        httpRequestToCosmosDB.setHeader('x-ms-documentdb-isquery', 'true');
        httpRequestToCosmosDB.setBody(queryAsAJson);
        HTTPResponse responseFromCosmosDB = http.send(httpRequestToCosmosDB);
        return responseFromCosmosDB;
    }

    private static Object transformCosmosDBHttpResponse(HTTPResponse httpResponseFromCosmosDB, Type returnTypeClass){
        // Handle errors
        if(httpResponseFromCosmosDB.getStatusCode() != 200){
            // Build error
            String error = 'An error occured while requesting the CosmosDB database, please check Http code: [' + httpResponseFromCosmosDB.getStatusCode();
            error += '] and response body: [' + httpResponseFromCosmosDB.getBody();
            error += ']';
            throw new HandledException(error);
        }

        String responseBody = httpResponseFromCosmosDB.getBody();

        Map<String , Object> resultsAsAMap = (Map<String , Object>) JSON.deserializeUntyped(responseBody);
        Object untypedListOfObjects =  resultsAsAMap.get(QUERY_KEY_IN_JSON_RESPONSE_FROM_COSMOSDB);
        String listOfStringAsAJSON = JSON.serialize(untypedListOfObjects);
        Object listToReturn = JSON.deserialize(listOfStringAsAJSON, returnTypeClass);
        return listToReturn;
    }

    private class CosmosDBQueryWrapper{
        String query;
        
        public CosmosDBQueryWrapper(String query){
            this.query = query;
        }
    }

}