@isTest
public class Crt_Helper_APIUtilsTest {


    @isTest
    static void testGetAPIMToken_Success() {
        // Set the mock HTTP callout response
        Test.setMock(HttpCalloutMock.class, new APIMTokenHttpResponseSuccess());

        // Test start
        Test.startTest();

        // Query the mock metadata
        Crt_External_Service_Integration__mdt service = getExternalService();

        // Call the method and get the token
        String token = Crt_Helper_APIUtils.getAPIMToken(service);

        // Test stop
        Test.stopTest();

        // Assert that the token is returned correctly
        System.assertEquals('mock_access_token', token, 'The access token should match the mock value');
    }

    @isTest
    static void testGetAPIMToken_Error() {
        // Set the mock HTTP callout to simulate an error response
        Test.setMock(HttpCalloutMock.class, new APIMTokenHttpResponseError());

        // Test start
        Test.startTest();

        // Query the mock metadata
        Crt_External_Service_Integration__mdt service = getExternalService();

        // Try to call the method and expect an exception
        try {
            Crt_Helper_APIUtils.getAPIMToken(service);
            System.assert(false, 'Expected HandledException was not thrown');
        } catch (HandledException e) {
            // Assert that the exception message is correct
            System.assert(e.getMessage().contains('invalid_client'), 'The error message should contain "invalid_client"');
        }

        Test.stopTest();
    }


    //SF1-680:D&B Callout Success
    @isTest
    static void testGetDNBAuthorizationToken_Success() {
        Test.setMock(HttpCalloutMock.class, new APIMTokenHttpResponseSuccess());

        Test.startTest();
        String token = Crt_Helper_APIUtils.getDNBAuthorizationToken();
        Test.stopTest();

        System.assertEquals('mock_access_token', token, 'The D&B token should match the mock response');
    }

    //SF1-680:D&B Callout Failure
    @isTest
    static void testGetDNBAuthorizationToken_Error() {
        Test.setMock(HttpCalloutMock.class, new APIMTokenHttpResponseError());

        Test.startTest();
        try {
            Crt_Helper_APIUtils.getDNBAuthorizationToken();
            System.assert(false, 'Expected HandledException was not thrown');
        } catch (HandledException e) {
            System.assert(e.getMessage().contains('Error fetching D&B authorization token'), 'Error message should contain the expected text');
        }
        Test.stopTest();
    }


    // Mock class to simulate a successful HTTP response
    public class APIMTokenHttpResponseSuccess implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200); // Simulating a successful response
            res.setBody('{"access_token":"mock_access_token"}');
            return res;
        }
    }

    // Mock class to simulate an error HTTP response
    public class APIMTokenHttpResponseError implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(400); // Simulating a failure response
            res.setBody('{"error":"invalid_client", "error_description":"Invalid credentials"}');
            return res;
        }
    }

    private static Crt_External_Service_Integration__mdt getExternalService() {
        // Insert mock metadata for Crt_External_Service_Integration__mdt
        Crt_External_Service_Integration__mdt mockService = new Crt_External_Service_Integration__mdt();
        mockService.DeveloperName = 'MockService';
        mockService.Crt_Named_Credential_API_Name__c = 'Mock_Named_Credential';
        mockService.Crt_Scope__c = 'mock_scope';
        return mockService;
    }
    
    

    public class DNBTokenHttpResponseSuccess implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200); // Simulating a successful response
            res.setBody('{"access_token":"mock_access_token"}');
            return res;
        }
    }
}