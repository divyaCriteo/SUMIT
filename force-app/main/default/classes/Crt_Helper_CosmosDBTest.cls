@isTest
public class Crt_Helper_CosmosDBTest {

    private static final String SUCCESS_RESPONSE_BODY = '{"Documents": [{"id":"1","name":"Document1"}, {"id":"2","name":"Document2"}]}';

    @isTest
    static void testQuery_Success() {
        // Set the mock HTTP callout response
        Test.setMock(HttpCalloutMock.class, new CosmosDBRestRequestResponseSuccess(SUCCESS_RESPONSE_BODY));

        // Query the mock metadata
        Crt_External_Service_Integration__mdt service = getExternalService();

        // Define a mock query and return type
        String mockQuery = 'SELECT * FROM c';
        Type returnType = List<TestCosmosDBResponseWrapper>.class;

        // Test start
        Test.startTest();
        Object result = Crt_Helper_CosmosDB.query(mockQuery, service, returnType);
        Test.stopTest();

        // Assert that the response is deserialized correctly
        List<TestCosmosDBResponseWrapper> documents = (List<TestCosmosDBResponseWrapper>) result;
        System.assertEquals(2, documents.size(), 'The number of documents returned should be 2');
        System.assertEquals('1', documents[0].id, 'First document id should be 1');
        System.assertEquals('Document1', documents[0].name, 'First document name should be Document1');
    }

    @isTest
    static void testQuery_Error() {
        // Set the mock HTTP callout to simulate an error response
        Test.setMock(HttpCalloutMock.class, new CosmosDBRestRequestResponseError());

        // Query the mock metadata
        Crt_External_Service_Integration__mdt service = getExternalService();

        // Define a mock query and return type
        String mockQuery = 'SELECT * FROM c';
        Type returnType = List<TestCosmosDBResponseWrapper>.class;

        // Test start
        Test.startTest();
        try {
            // Attempt to query the service and expect an exception
            Crt_Helper_CosmosDB.query(mockQuery, service, returnType);
            System.assert(false, 'Expected HandledException was not thrown');
        } catch (HandledException e) {
            // Assert that the exception message is correct
            System.assert(e.getMessage().contains('500'), 'The error message should contain the HTTP status code 500');
        }
        Test.stopTest();
    }


    // Mock class to simulate a successful HTTP response from CosmosDB
    public class CosmosDBRestRequestResponseSuccess implements HttpCalloutMock {

        private String jsonToPutInResponse;

        public CosmosDBRestRequestResponseSuccess(Object objectToPutInMockResponse){
            Map<String, Object> mapToSerialize = new Map<String, Object>();
            mapToSerialize.put(Crt_Helper_CosmosDB.QUERY_KEY_IN_JSON_RESPONSE_FROM_COSMOSDB , objectToPutInMockResponse);
            this.jsonToPutInResponse = JSON.serialize(mapToSerialize);
        }

        public CosmosDBRestRequestResponseSuccess(String jsonToPutInResponse){
            this.jsonToPutInResponse = jsonToPutInResponse;
        }
        public HTTPResponse respond(HTTPRequest req) {

            // What callout is it?
            // The APIM token callout
            if(req.getHeader('Content-Type') == Crt_Helper_APIUtils.CONTENT_TYPE_HEADER_APIM_AUTH){
                Crt_Helper_APIUtilsTest.APIMTokenHttpResponseSuccess apimMock = new Crt_Helper_APIUtilsTest.APIMTokenHttpResponseSuccess();
                return apimMock.respond(req);
            }
            // The CosmosDB callout
            if(req.getHeader('Content-Type') == Crt_Helper_CosmosDB.CONTENT_TYPE_HTTP_HEADER_COSMOSDB_QUERY){
                HttpResponse res = new HttpResponse();
                res.setHeader('Content-Type', 'application/json');
                res.setStatusCode(200); // Simulating a successful response
                res.setBody(jsonToPutInResponse);
                return res;
            }
            // something else? we don't manage
            return null;
        }
    }

    // Mock class to simulate an error HTTP response from CosmosDB
    public class CosmosDBRestRequestResponseError implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // What callout is it?
            // The APIM token callout
            if(req.getHeader('Content-Type') == Crt_Helper_APIUtils.CONTENT_TYPE_HEADER_APIM_AUTH){
                Crt_Helper_APIUtilsTest.APIMTokenHttpResponseSuccess apimMock = new Crt_Helper_APIUtilsTest.APIMTokenHttpResponseSuccess();
                return apimMock.respond(req);
            }
            // The CosmosDB callout
            if(req.getHeader('Content-Type') == Crt_Helper_CosmosDB.CONTENT_TYPE_HTTP_HEADER_COSMOSDB_QUERY){
                HttpResponse res = new HttpResponse();
                res.setHeader('Content-Type', 'application/json');
                res.setStatusCode(500); // Simulating a failure response
                res.setBody('{"error":"Internal Server Error"}');
                return res;
            }
            // something else? we don't manage
            return null;
        }
    }

    private static Crt_External_Service_Integration__mdt getExternalService() {
        Crt_External_Service_Integration__mdt mockService = new Crt_External_Service_Integration__mdt();
        mockService.DeveloperName = 'MockCosmosDBService';
        mockService.Crt_API_Endpoint_URL__c = 'https://mock-cosmosdb-endpoint.com';
        mockService.Crt_Named_Credential_API_Name__c = 'Mock_Named_Credential';
        return mockService;
    }

    private class TestCosmosDBResponseWrapper{
        public String id;
        public String name;
    }
}