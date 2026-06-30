/**
* @description       : Create New Contact if No Contact signer matched in Configure Contract on Contract version record and fetch the Existing Contact signer
* @author            : Ranjith Kumar M(LTIM)
* @group             : 
* @last modified on  : 09-1-2025
* @last modified by  : Ranjith Kumar M(LTIM)
* Modifications Log
* Ver   Date         Author                            Modification
* 1.0   09-1-2025   Ranjith Kumar M(LTIM)             Initial Version 
**/
@IsTest
private class Crt_ContactControllerTest {
    
    @testSetup
    static void testSetup() {
        // Create Account records
        Account objDirectOA = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax', 'Brands L', 'www.gg.com');
        Account objRetailerId = Crt_Test_Data_Factory.generateDirectOperationAccount('CYield', 'Retailers L', 'www.thh.com');
        Account indirectOAObj = Crt_Test_Data_Factory.generateIndirectOperationalAccount('Tesjk cc', 'Multiplatform', 'www.gggll.com');
        Account objBillingAccount = Crt_Test_Data_Factory.generateLegalEntityAccount('Legal Entity Acc Name');
        Account objBillingAccount1 = Crt_Test_Data_Factory.generateLegalEntityAccount('Legal Entity Acc Name1');
        insert new List<Account>{objDirectOA, objRetailerId, indirectOAObj, objBillingAccount, objBillingAccount1};
            
            // Create Contact records
            Contact objContact = Crt_Test_Data_Factory.generateContact('test1fb546gh@gmail.com');
        objContact.FirstName = 'Test';
        objContact.LastName = 'User';
        objContact.AccountId = objBillingAccount.Id; // or any eligible account
        objContact.vlocity_cmt__Status__c = 'Active';
        insert objContact;
        
        // Create Product records
        Crt_Test_Data_Factory.ProductWrapper objPWrap = new Crt_Test_Data_Factory.ProductWrapper();
        objPWrap.productName = 'CMax - Onsite';
        objPWrap.productCode = 'BRL4';
        objPWrap.description = 'Test';
        objPWrap.productFamily = 'cMax';
        objPWrap.productType = 'Product';
        objPWrap.subtype = 'Amount';
        objPWrap.sendToBrim = 'No';
        Product2 objProduct = Crt_Test_Data_Factory.generateProduct(objPWrap);
        
        Crt_Test_Data_Factory.ProductWrapper objPWrap1 = new Crt_Test_Data_Factory.ProductWrapper();
        objPWrap1.productName = 'Test pp';
        objPWrap1.productCode = 'dsp';
        objPWrap1.description = 'Test desc';
        objPWrap1.productFamily = 'cMax';
        objPWrap1.productType = 'Fee';
        objPWrap1.subtype = 'Percentage';
        objPWrap1.sendToBrim = 'No';
        Product2 objProduct1 = Crt_Test_Data_Factory.generateProduct(objPWrap1);
        insert new List<Product2>{objProduct, objProduct1};
            
            // Create Pricebook and PricebookEntries
            Pricebook2 objPriceBook = Crt_Test_Data_Factory.generateCustomPriceBook('CMax', 'Test Cmax pricebook');
        insert objPriceBook;
        
        PricebookEntry objPricebookEntry = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id, Test.getStandardPricebookId());
        PricebookEntry objPricebookEntryCust = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id, objPriceBook.Id);
        PricebookEntry objPricebookEntry1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id, Test.getStandardPricebookId());
        PricebookEntry objPricebookEntryCust1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id, objPriceBook.Id);
        insert new List<PricebookEntry>{objPricebookEntry, objPricebookEntry1, objPricebookEntryCust, objPricebookEntryCust1};
            
            // Create Opportunity and OpportunityLineItem
            Id cMaxRecordTypeId = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();
        Opportunity objOpp = Crt_Test_Data_Factory.generateOpportunity(objDirectOA.Id, cMaxRecordTypeId);
        insert objOpp;
        
        OpportunityLineItem objOpportunityLineItem = Crt_Test_Data_Factory.generateOpportunityLineItem(objOpp.Id, objPricebookEntryCust.Id, objRetailerId.Id);
        insert objOpportunityLineItem;
        
        // Create Quote and QuoteLineItem
        Id cMaxQuoteRecordTypeId = SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('Crt_RT_CMax_CP').getRecordTypeId();
        Quote objQuote = Crt_Test_Data_Factory.generateQuote(objOpp.Id, objPriceBook.Id, 'Test Quote Name');
        objQuote.RecordTypeId = cMaxQuoteRecordTypeId;
        objQuote.Crt_Contracted_Agency__c = indirectOAObj.Id;
        insert objQuote;
        
        Crt_Test_Data_Factory.QuoteLineItemWrapper objQLIWrap = new Crt_Test_Data_Factory.QuoteLineItemWrapper();
        objQLIWrap.quoteId = objQuote.Id;
        objQLIWrap.opportunityId = objOpp.Id;
        objQLIWrap.productId = objProduct1.Id;
        objQLIWrap.pricebookEntryId = objPricebookEntryCust1.Id;
        QuoteLineItem objQuoteLineitem = Crt_Test_Data_Factory.generateQuoteLineitem(objQLIWrap);
        insert objQuoteLineitem;
        
        // Create Contract and ContractVersion
        Contract contractToInsert = Crt_Test_Data_Factory.generateContract(objDirectOA.Id, 'Test con');
        contractToInsert.Crt_Contracted_Agency__c = objBillingAccount1.Id;
        contractToInsert.Crt_Client_Legal_Entity__c = objBillingAccount.Id;
        insert contractToInsert;
        
        vlocity_cmt__ContractVersion__c version = Crt_Test_Data_Factory.generateContractVersion('Test con version', contractToInsert.Id);
        version.CRT_QuoteId__c = objQuote.Id;
        version.Crt_Contact_Signer__c = objContact.Id;
        insert version;
    }
    
    
    @IsTest
    static void testSearchContacts_WithContractVersion() {
                Test.startTest();
        // Fetch an existing contract version and quote
        vlocity_cmt__ContractVersion__c contractVersion = [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];
        Quote qt = [SELECT Id FROM Quote LIMIT 1];
        

        list<contact> result = Crt_ContactController.searchContacts(contractVersion.Id, qt.Id, 'Test');
        Test.stopTest();
        
        // Basic assertions
        System.assertNotEquals(null, result, 'Expected a result object');
    }
    
    @IsTest
    static void testSearchContacts_WithOnlyQuoteId() {
               
        Test.startTest();
        Quote qt = [SELECT Id FROM Quote LIMIT 1];
 
        list<contact> result = Crt_ContactController.searchContacts(null, qt.Id, 'Test');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Expected a result object');

    }
    
    @IsTest
    static void testSearchAccounts() {    
                Test.startTest();      
        vlocity_cmt__ContractVersion__c contractVersion = [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];
        
        Quote qt = [select id from Quote LIMIT 1];
        

        //List<Account> results = Crt_ContactController.searchAccounts(contractVersion.Id,qt.id, 'CMax');
        Crt_ContactController.AccountSearchResult result = Crt_ContactController.searchAccounts(contractVersion.Id,qt.id, 'CMax');
        Test.stopTest();
        
        System.assertNotEquals(0, result.accounts.size(), 'Expected at least one Account to be returned');
        Boolean found = false;
        for (Account acc : result.accounts) {
            if (acc.Name.contains('CMax')) {
                found = true;
                break;
            }
        }
        System.assert(found, 'Expected to find an account with name containing "CMax"');
        System.assertNotEquals(null, result.accounts, 'Expected contacts list');
        System.assertNotEquals(null, result.allowedAccountIds, 'Expected allowedAccountIds list');
    }
    
    @IsTest
    static void testsearchAccountsCVNull() {
        Test.startTest();
        Quote qt = [select id from Quote LIMIT 1];
        Crt_ContactController.AccountSearchResult result = Crt_ContactController.searchAccounts(null,qt.id,'Test');
        Test.stopTest();
        
        System.assertEquals(0, result.accounts.size(), 'Expected no accounts to be returned when contractVersionId is null');
    }
    
    
    @IsTest
    static void testsearchAccountsContractedAgency() {
        Test.startTest();
        
        // Fetch the test account created with name 'Tesjk cc'
        Account objIndirect = [SELECT Id, Name FROM Account WHERE Crt_Client_Name__c = 'Tesjk cc' LIMIT 1];
        
        // Update a Quote to link the contracted agency
        Quote objQuote = [SELECT Id, Crt_Contracted_Agency__c FROM Quote LIMIT 1];
        objQuote.Crt_Contracted_Agency__c = objIndirect.Id;
        update objQuote;
        
        // Get a contract version
        vlocity_cmt__ContractVersion__c contractVersion = [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];
        
        // Call the method under test
        Crt_ContactController.AccountSearchResult result = Crt_ContactController.searchAccounts(contractVersion.Id,objQuote.id, 'Tesjk');
        
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(0, result.accounts.size(), 'Expected at least one Account to be returned');
        
        Boolean found = false;
        for (Account acc : result.accounts) {
            if (acc.Id == objIndirect.Id) {
                found = true;
                break;
            }
        }
        System.assert(found, 'Expected the contracted agency account to be included in the results');
    }
    
    
    @IsTest
    static void testGetExistingContactSigner() {
                
        Test.startTest();
        vlocity_cmt__ContractVersion__c contractVersion = [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        Contact signer = Crt_ContactController.getExistingContactSigner(contractVersion.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, signer, 'Expected a contact signer to be returned');
        System.assertEquals('Test User', signer.Name);
    }
}