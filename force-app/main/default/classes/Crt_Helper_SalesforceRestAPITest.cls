@isTest
public class Crt_Helper_SalesforceRestAPITest {


    @isTest
    static void testInsertWithSalesforceRESTAPI_Success() {
        // Set the mock callout
        Test.setMock(HttpCalloutMock.class, new SalesforceSuccessMockHttp());

        // Test data - mock object to insert
        SObject mockObject = new Account(Name = 'Test Account'); // Example Account object
        String objectAPIName = 'Account';

        // Test start
        Test.startTest();
        try{
            Crt_Helper_SalesforceRestAPI.insertWithSalesforceRESTAPI(mockObject, objectAPIName);
        }catch(Exception e){
            // This should not happen
            Assert.fail('On success there should be no exception');
        }
        
        Test.stopTest();

        // No assertion required as the success scenario doesn't throw exceptions
    }

    @isTest
    static void testInsertWithSalesforceRESTAPI_Success_Sobject() {
        // Set the mock callout
        Test.setMock(HttpCalloutMock.class, new SalesforceSuccessMockHttp());

        // Test data - mock object to insert
        SObject mockObject = new Account(Name = 'Test Account'); // Example Account object

        // Test start
        Test.startTest();
        try{
            Crt_Helper_SalesforceRestAPI.insertWithSalesforceRESTAPI(mockObject);
        }catch(Exception e){
            // This should not happen
            Assert.fail('On success there should be no exception');
        }
        
        Test.stopTest();

        // No assertion required as the success scenario doesn't throw exceptions
    }

    @isTest
    static void testInsertWithSalesforceRESTAPI_Failure() {
        
        // Set the mock callout
        Test.setMock(HttpCalloutMock.class, new SalesforceFailureMockHttp());

        // Test data - mock object to insert
        SObject mockObject = new Account(Name = 'Test Account'); // Example Account object
        String objectAPIName = 'Account';

        // Test start
        Test.startTest();
        try {
            Crt_Helper_SalesforceRestAPI.insertWithSalesforceRESTAPI(mockObject, objectAPIName);
            System.assert(false, 'Expected an exception due to failed callout');
        } catch (HandledException ex) {
            // Assert the exception message
            System.assert(ex.getMessage().contains('An Error occured while self-calling Salesforce'), 'Incorrect error message in exception');
        }
        Test.stopTest();
    }

    // Mock class to simulate HTTP responses
    public class SalesforceSuccessMockHttp implements HttpCalloutMock {

        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(201); // Simulating a successful insertion response
            res.setBody('{"id":"a0017000000zGxbAAE","success":true,"errors":[]}');
            return res;
        }
    }

    // Mock class to simulate a failed HTTP response
    public class SalesforceFailureMockHttp implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(400); // Simulating a failure response
            res.setBody('{"error":"Bad Request"}');
            return res;
        }
    }

}