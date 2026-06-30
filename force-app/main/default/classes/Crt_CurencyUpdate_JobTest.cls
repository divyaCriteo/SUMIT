@isTest
public class Crt_CurencyUpdate_JobTest {
    
    

    @isTest
    static void testExecuteMethod() {
        // Set up a mock for the Queueable job
        Test.startTest();

        Crt_CoreCurencyUpdate_Que.CurrencyRate rate1 = new Crt_CoreCurencyUpdate_Que.CurrencyRate();
        rate1.currencyFrom = 'USD';
        rate1.currencyTo = 'AED';
        rate1.rateAmount = '3.67';

        Crt_CoreCurencyUpdate_Que.CurrencyRate rate2 = new Crt_CoreCurencyUpdate_Que.CurrencyRate();
        rate2.currencyFrom = 'USD';
        rate2.currencyTo = 'TOTO';
        rate2.rateAmount = '1.15';

        List<Crt_CoreCurencyUpdate_Que.CurrencyRate> ratesToReturn = new List<Crt_CoreCurencyUpdate_Que.CurrencyRate>{rate1 , rate2};
        // Mock
        HttpCalloutMock httpMock = new CurencyUpdate_Job_HTTPMock(ratesToReturn);
        Test.setMock(HttpCalloutMock.class, httpMock);

        // Call the job's execute method
        Crt_CurencyUpdate_Job scheduledJob = new Crt_CurencyUpdate_Job();
        
        // Simulate scheduling
        String cronExp = '0 0 12 * * ?'; // Example cron expression for noon everyday
        System.schedule('TestJob', cronExp, scheduledJob);
        
        // Verify that a Queueable job was enqueued
        ID jobId = [SELECT Id FROM AsyncApexJob WHERE JobType = 'ScheduledApex' LIMIT 1].Id;
        System.assertNotEquals(null, jobId, 'The ScheduledApex job was not enqueued.');
        
        Test.stopTest();
    }


    private class CurencyUpdate_Job_HTTPMock implements HttpCalloutMock{
        private Object objectForMock;
        
        public CurencyUpdate_Job_HTTPMock(Object objectForMock){
            this.objectForMock = objectForMock;
        }

        public HTTPResponse respond(HTTPRequest req) {
            if(req.getEndpoint().contains(Crt_Helper_SalesforceRestAPI.SALESFORCE_REST_API_VERSION)){
                Crt_Helper_SalesforceRestAPITest.SalesforceSuccessMockHttp salesforceMock = new Crt_Helper_SalesforceRestAPITest.SalesforceSuccessMockHttp();
                return salesforceMock.respond(req);
            }
            // Else use the CosmosDB test mock
            Crt_Helper_CosmosDBTest.CosmosDBRestRequestResponseSuccess cosmosDBhttpMock = new Crt_Helper_CosmosDBTest.CosmosDBRestRequestResponseSuccess(objectForMock);
            return cosmosDBhttpMock.respond(req);

        }
    }
}