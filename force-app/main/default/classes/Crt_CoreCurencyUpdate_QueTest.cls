@isTest
public class Crt_CoreCurencyUpdate_QueTest {


    @isTest
    static void testSuccess() {
        Test.startTest();

        try{
            // Instantiate the concrete test class
            Test.setMock(HttpCalloutMock.class, new Crt_Helper_SalesforceRestAPITest.SalesforceSuccessMockHttp());
            TestCoreCurencyUpdate_Que testJob = new TestCoreCurencyUpdate_Que();
            testJob.execute(null); // Passing null for QueueableContext as this is a direct test
        }catch(Exception e){
            Assert.fail('Success should not raise an exception');
        }
        
        
        Test.stopTest();

    }

    @isTest
    static void testFail() {
        Test.startTest();

        try{
            // Instantiate the concrete test class
            Test.setMock(HttpCalloutMock.class, new Crt_Helper_SalesforceRestAPITest.SalesforceFailureMockHttp());
            TestCoreCurencyUpdate_Que testJob = new TestCoreCurencyUpdate_Que();
            testJob.execute(null); // Passing null for QueueableContext as this is a direct test
        }catch(Exception e){
            Assert.fail('Fail should not raise an exception');
        }
        Test.stopTest();

    }


    // Concrete implementation of Crt_CoreCurencyUpdate_Que for testing purposes
    private class TestCoreCurencyUpdate_Que extends Crt_CoreCurencyUpdate_Que {
        // Mock the retrieveRatesToSave method to return test data
        
        protected override List<CurrencyRate> retrieveRatesToSave() {
            List<CurrencyRate> mockRates = new List<CurrencyRate>();

            Crt_CoreCurencyUpdate_Que.CurrencyRate rate1 = new Crt_CoreCurencyUpdate_Que.CurrencyRate();
            rate1.currencyFrom = 'USD';
            rate1.currencyTo = 'EUR';
            rate1.rateAmount = '0.85';

            Crt_CoreCurencyUpdate_Que.CurrencyRate rate2 = new Crt_CoreCurencyUpdate_Que.CurrencyRate();
            rate2.currencyFrom = 'GBP';
            rate2.currencyTo = 'USD';
            rate2.rateAmount = '1.30';

            mockRates.add(rate1);
            mockRates.add(rate2);

            return mockRates;
        }

        public override String getApexScheduledClassName() {
            return 'TestCoreCurencyUpdate_Que';
        }
    }
}