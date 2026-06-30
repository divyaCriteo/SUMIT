@isTest
public class Crt_APIMCosmosDBCurencyUpdate_QueTest {
    @isTest
    static void testRetrieveRatesToSave_Success() {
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
        Crt_Helper_CosmosDBTest.CosmosDBRestRequestResponseSuccess httpMock = new Crt_Helper_CosmosDBTest.CosmosDBRestRequestResponseSuccess(ratesToReturn);
        Test.setMock(HttpCalloutMock.class, httpMock);

        Crt_APIMCosmosDBCurencyUpdate_Que currencyUpdateJob = new TestAPIMCosmosDBCurencyUpdate_Que();
        List<Crt_CoreCurencyUpdate_Que.CurrencyRate> retrievedRates = currencyUpdateJob.retrieveRatesToSave();
        Crt_CoreCurencyUpdate_Que.CurrencyRate firstRateFromHttpResponse = retrievedRates.get(0);

        Assert.areEqual(rate1.currencyFrom, firstRateFromHttpResponse.currencyFrom, 'Value should match');
        Assert.areEqual(rate1.currencyTo, firstRateFromHttpResponse.currencyTo, 'Value should match');
        Assert.areEqual(rate1.rateAmount, firstRateFromHttpResponse.rateAmount, 'Value should match');
        
    }

    public class TestAPIMCosmosDBCurencyUpdate_Que extends Crt_APIMCosmosDBCurencyUpdate_Que{
        
        protected override Crt_External_Service_Integration__mdt getService(){
            Crt_External_Service_Integration__mdt mockService = new Crt_External_Service_Integration__mdt();
            mockService.DeveloperName = 'MockCosmosDBService';
            mockService.Crt_API_Endpoint_URL__c = 'https://mock-cosmosdb-endpoint.com';
            mockService.Crt_Named_Credential_API_Name__c = 'Mock_Named_Credential';
            return mockService;
        }
    }

}