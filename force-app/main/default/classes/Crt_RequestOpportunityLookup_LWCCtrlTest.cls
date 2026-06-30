/**
 * @description Test class for Crt_RequestOpportunityLookup_LWCCtrl
 */
@isTest
private class Crt_RequestOpportunityLookup_LWCCtrlTest {

    @TestSetup
    static void setup() {
        Id directAccountRtId = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
        Account acc = new Account(
            RecordTypeId = directAccountRtId,
            Name = 'Test Account',
            Crt_Client_Name__c = 'Test Account',
            Crt_Platform__c = 'CGrowth',
            Crt_Client_Type__c = 'Retailer',
            Crt_Client_Sub_type__c = 'Retailer',
            Crt_Client_Status__c = 'New',
            Website = 'www.test.com',
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'IN',
            Crt_Account_Level__c = 'L1'
        );
        insert acc;

        PriceBook2 pricebk = new PriceBook2(
            Name = 'CGrowth',
            Description = 'CGrowth pricebook for tests',
            IsActive = true
        );
        insert pricebk;

        Id cGrowthOppRtId = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CGrowth_Opportunity').getRecordTypeId();
        insert new Opportunity(
            Name = 'Test Opportunity Search',
            RecordTypeId = cGrowthOppRtId,
            AccountId = acc.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Crt_Deal_Closed_Date__c = Date.today().addDays(10)
        );

        // Retailer account for getRetailersFromOpportunity (Direct Operations + Retailer Type; Crt_Client_Segment__c must match platform: use CYield + Retailers L)
        Account retailerAcc = Crt_Test_Data_Factory.generateDirectOperationAccount('CYield', 'Retailers L', 'www.retailer.com');
        retailerAcc.Name = 'Retailer Account';
        retailerAcc.Crt_Client_Name__c = 'Retailer Account';
        insert retailerAcc;

        Crt_Test_Data_Factory.ProductWrapper prodWrap = new Crt_Test_Data_Factory.ProductWrapper();
        prodWrap.productName = 'CGrowth Test Product';
        prodWrap.productCode = 'CGR-TEST';
        prodWrap.description = 'Test';
        prodWrap.productFamily = 'CGrowth';
        prodWrap.productType = 'Product';
        prodWrap.subtype = 'Amount';
        prodWrap.sendToBrim = 'No';
        Product2 prod = Crt_Test_Data_Factory.generateProduct(prodWrap);
        insert prod;

        // Standard price required before custom pricebook entry
        PricebookEntry stdPbe = Crt_Test_Data_Factory.genaratePricebookEntry(prod.Id, Test.getStandardPricebookId());
        insert stdPbe;

        PricebookEntry pbe = Crt_Test_Data_Factory.genaratePricebookEntry(prod.Id, pricebk.Id);
        insert pbe;
    }

    @IsTest
    static void searchOpportunities_returnsResults() {
        Test.startTest();
        List<Map<String, String>> results = Crt_RequestOpportunityLookup_LWCCtrl.searchOpportunities('Test');
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assert(results.size() > 0, 'Should find at least one opportunity');
        System.assert(results[0].containsKey('Id'), 'Result should contain Id');
        System.assert(results[0].containsKey('Name'), 'Result should contain Name');
        System.assert(results[0].containsKey('AccountName'), 'Result should contain AccountName');
        System.assertNotEquals(null, results[0].get('AccountName'), 'AccountName should be populated when Account is present');
    }

    @IsTest
    static void searchOpportunities_shortString_returnsEmpty() {
        Test.startTest();
        List<Map<String, String>> results = Crt_RequestOpportunityLookup_LWCCtrl.searchOpportunities('T');
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Short search should return empty');
    }

    @IsTest
    static void searchOpportunities_blank_returnsEmpty() {
        Test.startTest();
        List<Map<String, String>> results = Crt_RequestOpportunityLookup_LWCCtrl.searchOpportunities('');
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Blank search should return empty');
    }

    @IsTest
    static void getRetailersFromOpportunity_nullId_returnsEmpty() {
        Test.startTest();
        List<Map<String, String>> results = Crt_RequestOpportunityLookup_LWCCtrl.getRetailersFromOpportunity(null, null);
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Null opportunity Id should return empty');
    }

    @IsTest
    static void getRetailersFromOpportunity_noOLIs_returnsEmpty() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];

        Test.startTest();
        List<Map<String, String>> results = Crt_RequestOpportunityLookup_LWCCtrl.getRetailersFromOpportunity(opp.Id, null);
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Opportunity with no OLIs should return empty');
    }

    @IsTest
    static void getRetailersFromOpportunity_withRetailers_returnsResults() {
        Opportunity opp = [SELECT Id, AccountId FROM Opportunity LIMIT 1];
        Account retailerAcc = [SELECT Id, Name FROM Account WHERE Id != :opp.AccountId LIMIT 1];
        Pricebook2 cgPb = [SELECT Id FROM Pricebook2 WHERE Name = 'CGrowth' LIMIT 1];
        PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Pricebook2Id = :cgPb.Id LIMIT 1];

        OpportunityLineItem oli = Crt_Test_Data_Factory.generateOpportunityLineItem(opp.Id, pbe.Id, retailerAcc.Id);
        insert oli;

        Test.startTest();
        List<Map<String, String>> results = Crt_RequestOpportunityLookup_LWCCtrl.getRetailersFromOpportunity(opp.Id, null);
        Test.stopTest();

        System.assertNotEquals(0, results.size(), 'Should return retailers when OLIs have CRT_Retailer_OA__c');
        System.assert(results[0].containsKey('Id'), 'Result should contain Id');
        System.assert(results[0].containsKey('Name'), 'Result should contain Name');
        System.assertEquals(retailerAcc.Name, results[0].get('Name'), 'Retailer name should match');
    }

    @IsTest
    static void getRetailersFromOpportunity_withSearchString_filtersRetailers() {
        Opportunity opp = [SELECT Id, AccountId FROM Opportunity LIMIT 1];
        Account retailerAcc = [SELECT Id, Name FROM Account WHERE Id != :opp.AccountId LIMIT 1];
        Pricebook2 cgPb = [SELECT Id FROM Pricebook2 WHERE Name = 'CGrowth' LIMIT 1];
        PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Pricebook2Id = :cgPb.Id LIMIT 1];

        OpportunityLineItem oli = Crt_Test_Data_Factory.generateOpportunityLineItem(opp.Id, pbe.Id, retailerAcc.Id);
        insert oli;

        Test.startTest();
        List<Map<String, String>> results = Crt_RequestOpportunityLookup_LWCCtrl.getRetailersFromOpportunity(opp.Id, 'Retailer');
        Test.stopTest();

        System.assertNotEquals(0, results.size(), 'Should return retailers matching search string');
        System.assertEquals(retailerAcc.Name, results[0].get('Name'), 'Should filter by retailer name');

        List<Map<String, String>> noMatchResults = Crt_RequestOpportunityLookup_LWCCtrl.getRetailersFromOpportunity(opp.Id, 'NonExistentNameXYZ');
        System.assertEquals(0, noMatchResults.size(), 'Search with no match should return empty');
    }
}