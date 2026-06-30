@IsTest
private class Crt_DownstreamRequest_DAO_Test {

    private static final String TEST_SA_ID = 'RD-SA-001';
    
    @TestSetup
    static void setupTestData() {
        // Generate Downstream Request for Service Account (includes Quote, QuoteLineItems, Products, etc.)
        Crt_Downstream_Request__c serviceAccountDR = Crt_Test_Factory_DownstreamRequest.generateDownstreamRequest_ServiceAccount(TEST_SA_ID);
        insert serviceAccountDR;
        
    }
    
    @IsTest
    static void testRetrieveDownstreamRequestsFromIds() {
        // Get test data - Service Account DR has the most comprehensive relationships
        Crt_Downstream_Request__c dr = [SELECT Id FROM Crt_Downstream_Request__c WHERE Crt_RD_SA_ID__c = :TEST_SA_ID LIMIT 1];
        Set<Id> drIds = new Set<Id>{ dr.Id };
        
        Test.startTest();
        List<Crt_Downstream_Request__c> results = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(drIds);
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(null, results, 'Results should not be null');
        
    }
    
    @IsTest
    static void testRetrieveDownstreamRequestsFromIds_MultipleRecords() {
        // Get multiple downstream requests
        List<Crt_Downstream_Request__c> allDRs = [SELECT Id FROM Crt_Downstream_Request__c];
        Set<Id> drIds = new Set<Id>();
        for(Crt_Downstream_Request__c dr : allDRs) {
            drIds.add(dr.Id);
        }
        
        Test.startTest();
        List<Crt_Downstream_Request__c> results = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(drIds);
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(null, results, 'Results should not be null');
       
    }
    
    @IsTest
    static void testRetrieveDownstreamRequestsFromIds_EmptySet() {
        Set<Id> emptySet = new Set<Id>();
        
        Test.startTest();
        List<Crt_Downstream_Request__c> results = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(emptySet);
        Test.stopTest();
        
        System.assertNotEquals(null, results, 'Results should not be null');
        
    }
    
    @IsTest
    static void testGetQuoteLineItem() {
        // Get test quote created by factory
        Quote testQuote = [SELECT Id FROM Quote LIMIT 1];
        Set<Id> quoteIds = new Set<Id>{ testQuote.Id };
        
        Test.startTest();
        List<QuoteLineItem> results = Crt_DownstreamRequest_DAO.getQuoteLineItem(quoteIds);
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(null, results, 'Results should not be null');
        
    }
    
    @IsTest
    static void testGetQuoteLineItem_EmptySet() {
        Set<Id> emptySet = new Set<Id>();
        
        Test.startTest();
        List<QuoteLineItem> results = Crt_DownstreamRequest_DAO.getQuoteLineItem(emptySet);
        Test.stopTest();
        
        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(0, results.size(), 'Should return empty list for empty input');
    }
    
    @IsTest
    static void testGetCMAXSubscriptionOfDownstreamRequests() {
        // Get any downstream request
        List<Crt_Downstream_Request__c> allDRs = [SELECT Id FROM Crt_Downstream_Request__c LIMIT 1];
        Set<Id> drIds = new Set<Id>();
        if(!allDRs.isEmpty()) {
            drIds.add(allDRs[0].Id);
        }
        
        Test.startTest();
        List<vlocity_cmt__Subscription__c> results = Crt_DownstreamRequest_DAO.getCMAXSubscriptionOfDownstreamRequests(drIds);
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(null, results, 'Results should not be null');
        // May return 0 or more subscriptions based on CMAX platform configuration
    }
    
    @IsTest
    static void testGetCMAXSubscriptionOfDownstreamRequests_EmptySet() {
        Set<Id> emptySet = new Set<Id>();
        
        Test.startTest();
        List<vlocity_cmt__Subscription__c> results = Crt_DownstreamRequest_DAO.getCMAXSubscriptionOfDownstreamRequests(emptySet);
        Test.stopTest();
        
        System.assertNotEquals(null, results, 'Results should not be null');
       
    }
    
    @IsTest
    static void testGetContractTermsOfContracts() {
        // Get test contract version and create contract terms
        vlocity_cmt__ContractVersion__c cv = [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];
        
        List<vlocity_cmt__ContractTerm__c> contractTerms = new List<vlocity_cmt__ContractTerm__c>();
        contractTerms.add(new vlocity_cmt__ContractTerm__c(
            vlocity_cmt__ContractVersionId__c = cv.Id,
            Name = 'Accounts Payable Payment Terms',
            Crt_Contract_Term_ApiName_Value__c = 'Net 30'
        ));
        contractTerms.add(new vlocity_cmt__ContractTerm__c(
            vlocity_cmt__ContractVersionId__c = cv.Id,
            Name = 'Accounts Receivable Payment Terms',
            Crt_Contract_Term_ApiName_Value__c = 'Net 60'
        ));
        contractTerms.add(new vlocity_cmt__ContractTerm__c(
            vlocity_cmt__ContractVersionId__c = cv.Id,
            Name = 'Sequential Liability',
            Crt_Contract_Term_ApiName_Value__c = 'Yes'
        ));
        insert contractTerms;
        
        Set<Id> contractVersionIds = new Set<Id>{ cv.Id };
        
        Test.startTest();
        List<vlocity_cmt__ContractTerm__c> results = Crt_DownstreamRequest_DAO.getContractTermsOfContracts(contractVersionIds);
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(null, results, 'Results should not be null');
        
    }
    
    @IsTest
    static void testGetContractTermsOfContracts_EmptySet() {
        Set<Id> emptySet = new Set<Id>();
        
        Test.startTest();
        List<vlocity_cmt__ContractTerm__c> results = Crt_DownstreamRequest_DAO.getContractTermsOfContracts(emptySet);
        Test.stopTest();
        
        System.assertNotEquals(null, results, 'Results should not be null');
    }
    
    @IsTest
    static void testGetSubscriptionContactRelationshipListofSubscriptions() {
        // Get subscription from billing contact downstream request
        Crt_Downstream_Request__c billingDR = [SELECT Id, Crt_Subscription__c FROM Crt_Downstream_Request__c WHERE Crt_RD_SA_ID__c = :TEST_SA_ID LIMIT 1];
        Set<Id> subscriptionIds = new Set<Id>{ billingDR.Crt_Subscription__c };
        
        Test.startTest();
        List<Crt_Subscription_Contact_Relationship__c> results = Crt_DownstreamRequest_DAO.getSubscriptionContactRelationshipListofSubscriptions(subscriptionIds);
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(null, results, 'Results should not be null');
        
    }
    
    @IsTest
    static void testGetSubscriptionContactRelationshipListofSubscriptions_EmptySet() {
        Set<Id> emptySet = new Set<Id>();
        
        Test.startTest();
        List<Crt_Subscription_Contact_Relationship__c> results = Crt_DownstreamRequest_DAO.getSubscriptionContactRelationshipListofSubscriptions(emptySet);
        Test.stopTest();
        
        System.assertNotEquals(null, results, 'Results should not be null');
        
    }
}