public virtual class Crt_APIMCosmosDBCurencyUpdate_Que extends Crt_CoreCurencyUpdate_Que implements Database.AllowsCallouts  {

    // Queries

    private static String USD_TO_OTHER_CURRENCIES_COSMOSDB_SQL_QUERY;
    private static String USD_TO_EURO_SQL_QUERY;
    static{
        // USD -> OTHERS
        USD_TO_OTHER_CURRENCIES_COSMOSDB_SQL_QUERY = 'SELECT c.currencyFrom, c.currencyTo, c.rateAmount ';
        USD_TO_OTHER_CURRENCIES_COSMOSDB_SQL_QUERY += 'FROM c ';
        USD_TO_OTHER_CURRENCIES_COSMOSDB_SQL_QUERY += 'WHERE c.rateCode IN (\'BCE-USD\',\'BCK\')';
        USD_TO_OTHER_CURRENCIES_COSMOSDB_SQL_QUERY += 'AND c.dateRate = {0} ';
        USD_TO_OTHER_CURRENCIES_COSMOSDB_SQL_QUERY += 'AND c.instrumentId IN (\'USDAED\',\'USDAUD\',\'USDBGN\',\'USDBRL\',\'USDCAD\',\'USDCHF\',\'USDCNY\',\'USDCZK\', \'USDDKK\', \'USDGBP\', \'USDHKD\', \'USDHRK\', \'USDHUF\', \'USDIDR\', \'USDILS\', \'USDINR\', \'USDISK\', \'USDJPY\', \'USDKRW\', \'USDMXN\',\'USDMYR\', \'USDNOK\', \'USDNZD\', \'USDPHP\', \'USDPLN\', \'USDRON\',\'USDRUB\', \'USDSEK\',\'USDSGD\', \'USDTHB\', \'USDTRY\',\'USDZAR\',\'USDEGP\',\'USDKESFIX=CBKE\',\'USDNIO\',\'USDPEN\',\'USDQAR\',\'USDTWD\') ';

        // USD -> EURO
        USD_TO_EURO_SQL_QUERY = 'SELECT c.currencyFrom as currencyTo, c.currencyTo as currencyFrom, 1/c.rateAmount as rateAmount ';
        USD_TO_EURO_SQL_QUERY += 'FROM c ';
        USD_TO_EURO_SQL_QUERY += 'where c.rateCode = \'BCE\' ';
        USD_TO_EURO_SQL_QUERY += 'AND c.dateRate = {0} ';
        USD_TO_EURO_SQL_QUERY += 'AND c.instrumentId IN (\'EURAEDFIX=BITA\',\'EURAUDREF=\',\'EURBGNREF=\',\'EURBRLREF=\',\'EURCADREF=\',\'EURCHFREF=\',\'EURCNYREF=\',\'EURCZKREF=\', \'EURDKKREF=\', \'EURGBPREF=\', \'EURHKDREF=\', \'EURHRKREF=\', \'EURHUFREF=\', \'EURIDRREF=\', \'EURILSREF=\', \'EURINRREF=\', \'EURISKREF=\', \'EURJPYREF=\', \'EURKRWREF=\', \'EURMXNREF=\',\'EURMYRREF=\', \'EURNOKREF=\', \'EURNZDREF=\', \'EURPHPREF=\', \'EURPLNREF=\', \'EURRONREF=\',\'EURRUBREF=\', \'EURSEKREF=\',\'EURSGDREF=\', \'EURTHBREF=\', \'EURTRYREF=\', \'EURUSDREF=\',\'EURZARREF=\') ';
        USD_TO_EURO_SQL_QUERY += 'AND c.currencyFrom = \'EUR\' ';
        USD_TO_EURO_SQL_QUERY += 'AND c.currencyTo = \'USD\'';
    }

    
    
    
    private static final String COSMOS_DB_EXTERNAL_SERVICE_NAME = 'COSMOS_DB_EXTERNAL_SERVICE_NAME';
    

    @testVisible
    protected override List<CurrencyRate> retrieveRatesToSave(){

        Crt_External_Service_Integration__mdt cosmosDBExternalService = getService();
        // today date formating
        String todayDate = System.now().format('dd-MM-yyyy');
        todayDate = '\'' + todayDate + '\'';
        // Queries
        String usdToOtherQuery = String.format(USD_TO_OTHER_CURRENCIES_COSMOSDB_SQL_QUERY, new List<String>{todayDate});
        String usdToEuroQuery = String.format(USD_TO_EURO_SQL_QUERY, new List<String>{todayDate});
        

        List<Crt_CoreCurencyUpdate_Que.CurrencyRate> listToReturn = new List<Crt_CoreCurencyUpdate_Que.CurrencyRate>();

        List<Crt_CoreCurencyUpdate_Que.CurrencyRate> usdToOthers = (List<Crt_CoreCurencyUpdate_Que.CurrencyRate>) Crt_Helper_CosmosDB.query(usdToOtherQuery, cosmosDBExternalService, List<Crt_CoreCurencyUpdate_Que.CurrencyRate>.class);
        List<Crt_CoreCurencyUpdate_Que.CurrencyRate> usdToEuro = (List<Crt_CoreCurencyUpdate_Que.CurrencyRate>) Crt_Helper_CosmosDB.query(usdToEuroQuery, cosmosDBExternalService, List<Crt_CoreCurencyUpdate_Que.CurrencyRate>.class);

        listToReturn.addAll(usdToOthers);
        listToReturn.addAll(usdToEuro);
        return listToReturn;
    }

    protected virtual Crt_External_Service_Integration__mdt getService(){
        return [SELECT DeveloperName, Crt_Named_Credential_API_Name__c, Crt_Scope__c, Crt_API_Endpoint_URL__c FROM Crt_External_Service_Integration__mdt WHERE DeveloperName = :COSMOS_DB_EXTERNAL_SERVICE_NAME];
    }

    /**
     * 
     * We return the name of the scheduled class that launch this process since it is the class that needs to be relaunched in case of failure
     * 
     */
    public override String getApexScheduledClassName() {
        return Crt_CurencyUpdate_Job.COMPONENT_NAME;
    }


    protected override Id insertSObject(SObject objectToInsert) {
        Id returnedId = Crt_Helper_SalesforceRestAPI.insertWithSalesforceRESTAPI(objectToInsert);
        return returnedId;
    }
}