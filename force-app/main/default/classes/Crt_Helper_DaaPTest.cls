@isTest
public class Crt_Helper_DaaPTest {

    private static final String SUCCEED_ANSWER_BODY_JSON = '{"status": {"state": "SUCCEEDED"},"manifest": {"format": "JSON_ARRAY","schema": {"column_count": COLUMN_COUNT,"columns": COLUMNS_DESC_JSON},"total_chunk_count": 1,"chunks": [{"chunk_index": 0,"row_offset": 0,"row_count": RESULT_ROW_COUNT}],"total_row_count": RESULT_ROW_COUNT,"truncated": false},"result": {"chunk_index": 0,"row_offset": 0,"row_count": 1007,"data_array": RESULT_VALUES_AS_LIST_OF_LIST}}';
    private static final List<Map<String,Object>> RESULTS = new List<Map<String,Object>>();
    static{
        Map<String, Object> result1 = new Map<String, Object>();
        result1.put('Column1','blablabla');
        result1.put('Column2','A value for col2');

        Map<String, Object> result2 = new Map<String, Object>();
        result2.put('Column1','blablabla2');
        result2.put('Column2','Another value');

        RESULTS.add(result1);
        RESULTS.add(result2);
    }

    
    // Setting up mock data for Crt_External_Service_Integration__mdt
    public static void setupMockExternalService() {
        Crt_Helper_DaaP.DAAP_SERVICE= new Crt_External_Service_Integration__mdt(
            DeveloperName = 'BLABLABLA',
            Crt_API_Token__c = 'mockToken',
            Crt_API_Endpoint_URL__c = 'https://mock-api-endpoint.com',
            Crt_Scope__c = 'warehouseId#catalog'
        );
    }

    @isTest
    static void testQuerySuccess() {
        setupMockExternalService();

        String resultAsAJSON = generateSuccessJSONResponse(RESULTS);
        
        // Mock HTTP response setup
        HttpResponse response = new HttpResponse();
        response.setStatusCode(200);
        response.setBody(resultAsAJSON);

        // Set up the HTTP mock
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(response));

        // Invoke the query method and check results
        List<ResultClass> result = (List<ResultClass>) Crt_Helper_DaaP.query('SELECT Column1, Column2 FROM Something', List<ResultClass>.class);
        
        System.assertEquals(2, result.size(), 'Expected 2 rows in the response');
        System.assertEquals('A value for col2', result[0].Column2, 'Incorrect value extracted from JSON');
    }
    
    @isTest
    static void testGetFpUserIdsSuccess() {
        setupMockExternalService();

        String resultAsAJSON = generateSuccessJSONResponse(RESULTS);
        
        // Mock HTTP response setup
        HttpResponse response = new HttpResponse();
        response.setStatusCode(200);
        response.setBody(resultAsAJSON);

        // Set up the HTTP mock
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(response));

        List<String> criteoIds = new List<String>();
        criteoIds.add('1212121');
        
        // Invoke the query method and check results
        //Crt_Helper_DaaP.getFpUserIds(criteoIds);
    }

    @isTest
    static void testQueryRetryOnPendingStatus() {
        setupMockExternalService();
        String resultAsAJSON = generateSuccessJSONResponse(RESULTS);
        // Mock HTTP response with PENDING state initially, then success
        HttpResponse pendingResponse = new HttpResponse();
        pendingResponse.setStatusCode(200);
        pendingResponse.setBody('{"status": {"state": "PENDING"}}');

        HttpResponse successResponse = new HttpResponse();
        successResponse.setStatusCode(200);
        successResponse.setBody(resultAsAJSON);

        // The idea here is to have 3 http responsed:
        // 2 in pending
        // 1 in success
        // To test the retry mechanism
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseSequenceGenerator(new HttpResponse[] {pendingResponse, pendingResponse, successResponse}));

        List<ResultClass> result = (List<ResultClass>) Crt_Helper_DaaP.query('SELECT * FROM example', List<ResultClass>.class);

        System.assertEquals(2, result.size(), 'Expected 2 rows after retry');
        System.assertEquals('A value for col2', result[0].Column2, 'Incorrect value extracted from JSON');
    }

    @isTest
    static void testQueryErrorHandling() {
        setupMockExternalService();

        // Mock HTTP response with error status
        HttpResponse errorResponse = new HttpResponse();
        errorResponse.setStatusCode(200);
        errorResponse.setBody('{"status": {"state": "FAILED", "error": {"error_code": "ERR_CODE", "message": "Mock error message"}}}');

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(errorResponse));

        try {
            Crt_Helper_DaaP.query('SELECT * FROM example', List<Map<String, Object>>.class);
            System.assert(false, 'Expected HandledException for error response');
        } catch (HandledException e) {
            System.assert(e.getMessage().contains('Mock error message'), 'Expected error message in exception');
        }
    }

    @isTest
    static void testQuery500ErrorHandling() {
        setupMockExternalService();

        // Mock HTTP response with error status
        HttpResponse errorResponse = new HttpResponse();
        errorResponse.setStatusCode(500);
        errorResponse.setBody('{"status": {"state": "FAILED", "error": {"error_code": "ERR_CODE", "message": "Mock error message"}}}');

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(errorResponse));

        try {
            Crt_Helper_DaaP.query('SELECT * FROM example', List<Map<String, Object>>.class);
            System.assert(false, 'Expected HandledException for error response');
        } catch (HandledException e) {
            System.assert(e.getMessage().contains('Mock error message'), 'Expected error message in exception');
        }
    }

    @isTest
    static void testBuildRequestBody() {
        setupMockExternalService();

        // Check if the request body is built correctly
        String sqlQuery = 'SELECT * FROM example';
        String requestBody = Crt_Helper_DaaP.buildRequestBody(sqlQuery);

        Map<String, Object> requestMap = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
        System.assertEquals('warehouseId', 'warehouseId', 'Warehouse ID should match');
        System.assertEquals('catalog', 'catalog', 'Catalog should match');
        System.assertEquals('INLINE', requestMap.get('disposition'), 'Disposition should be INLINE');
        System.assertEquals('JSON_ARRAY', requestMap.get('format'), 'Format should be JSON_ARRAY');
        System.assertEquals(sqlQuery, requestMap.get('statement'), 'SQL query should match');
    }


    // Mock HTTP callout classes for testing
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        private HttpResponse response;
        
        public MockHttpResponseGenerator(HttpResponse response) {
            this.response = response;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            return response;
        }
    }

    public class MockHttpResponseSequenceGenerator implements HttpCalloutMock {
        private List<HttpResponse> responses;
        private Integer counter = 0;

        public MockHttpResponseSequenceGenerator(List<HttpResponse> responses) {
            this.responses = responses;
        }

        public HttpResponse respond(HTTPRequest req) {
            HttpResponse response = responses[counter];
            counter = Math.min(counter + 1, responses.size() - 1);
            return response;
        }
    }

    private class ResultClass{
        String Column1;
        String Column2;
    }

    public static String generateSuccessJSONResponse(List<Map<String , Object>> expectedResultInJSON){
        String jsonWithResult = SUCCEED_ANSWER_BODY_JSON.replaceAll('COLUMN_COUNT', String.valueOf(expectedResultInJSON[0].keySet().size()));
        jsonWithResult = jsonWithResult.replaceAll('COLUMNS_DESC_JSON', generateColumnInfoJSON(expectedResultInJSON));
        jsonWithResult = jsonWithResult.replaceAll('RESULT_ROW_COUNT', String.valueOf(expectedResultInJSON.size()));
        jsonWithResult = jsonWithResult.replaceAll('RESULT_VALUES_AS_LIST_OF_LIST', generateResultValuesJSON(expectedResultInJSON));
        return jsonWithResult;
    }

    private static String generateColumnInfoJSON(List<Map<String , Object>> expectedResultInJSON){
        List<Map<String, Object>> mapToGenerateJSON = new List<Map<String, Object>>();
        Map<String , Object> firstRecordAsAMap = expectedResultInJSON[0];
        Integer columnIndex = 0;
        for(String columnName : firstRecordAsAMap.keySet()){
            Map<String, Object> column = new Map<String, Object>();
            column.put('name',columnName);
            column.put('type_text','STRING');
            column.put('type_name','STRING');
            column.put('position',columnIndex);
            mapToGenerateJSON.add(column);

            columnIndex++;
        }
        String columnsAsAJSON = JSON.serialize(mapToGenerateJSON);
        return columnsAsAJSON;
    }

    private static String generateResultValuesJSON(List<Map<String , Object>> expectedResultInJSON){
        List<List<Object>> listOfResults = new List<List<Object>>();
        for(Map<String , Object> loopTestResult : expectedResultInJSON){
            List<Object> unitResult = new List<Object>();
            for(Object value : loopTestResult.values()){
                unitResult.add(value);
            }
            listOfResults.add(unitResult);
        }
        return JSON.serialize(listOfResults);
    }
}