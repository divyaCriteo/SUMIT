/**
* @description       : SA selection/creation & Managed Agency, SF1-23937
* @author            : Ranjith Kumar M(LTIM)
* @group             : 
* @last modified on  : 27-03-2026
* @last modified by  : Udai KC(LTIM)  
* Modifications Log
* Ver   Date         Author                            Modification
* 1.0   09-11-2025   Ranjith Kumar M(LTIM)             Initial Version 
* 2.0   27-03-2026   Udai KC(LTIM)                     Latest Version IITINC-7000
**/
@isTest
private class Crt_ClientPlatformAccountControllerTest {
    private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Service_Account').getRecordTypeId();
    
    @testSetup
    static void testSetup() {
        // Create Accounts
        Account objDirectOA = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax', 'Brands L', 'www.gg.com');
        Account objRetailerId = Crt_Test_Data_Factory.generateDirectOperationAccount('CYield', 'Retailers L', 'www.thh.com');
        Account indirectOAObj = Crt_Test_Data_Factory.generateIndirectOperationalAccount('Tesjk cc', 'Multiplatform', 'www.gggll.com');
        indirectOAObj.Name = 'test indirect account1';
        Account objBillingAccount = Crt_Test_Data_Factory.generateLegalEntityAccount('Legal Entity Acc Name');
        Account objBillingAccount1 = Crt_Test_Data_Factory.generateLegalEntityAccount('Legal Entity Acc Name1');
        insert new List<Account>{objDirectOA, objRetailerId, indirectOAObj, objBillingAccount, objBillingAccount1};
            
            Account newAccount = new Account();
        newAccount.ParentId = objDirectOA.Id;
        newAccount.Name = 'Test Account';
        newAccount.Crt_Platform__c = 'CMax';
        newAccount.Crt_Platform_Account_Type__c = 'Seller';
        newAccount.Crt_Region__c = 'APAC';
        newAccount.Crt_Country__c = 'IN';
        newAccount.Crt_Campaign_Currency__c = 'INR';
        newAccount.Crt_Platform_ID__c = 'PlatformID123';
        newAccount.RecordTypeId = DIRECTSERVICEACCOUNT;
        insert newAccount;
        
        // Create Contact
        Contact objContact = Crt_Test_Data_Factory.generateContact('test1fb546gh@gmail.com');
        objContact.FirstName = 'Test';
        objContact.LastName = 'User';
        objContact.AccountId = objBillingAccount.Id;
        objContact.vlocity_cmt__Status__c = 'Active';
        insert objContact;
        
        // Create Products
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
            
            // Create Pricebook and Entries
            Pricebook2 objPriceBook = Crt_Test_Data_Factory.generateCustomPriceBook('CMax', 'Test Cmax pricebook');
        insert objPriceBook;
        
        PricebookEntry objPricebookEntry = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id, Test.getStandardPricebookId());
        PricebookEntry objPricebookEntryCust = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id, objPriceBook.Id);
        PricebookEntry objPricebookEntry1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id, Test.getStandardPricebookId());
        PricebookEntry objPricebookEntryCust1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id, objPriceBook.Id);
        insert new List<PricebookEntry>{objPricebookEntry, objPricebookEntry1, objPricebookEntryCust, objPricebookEntryCust1};
            
            // Create Opportunity with crt_Private_Market__c = true
            Id cMaxRecordTypeId = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();
        Opportunity objOpp = Crt_Test_Data_Factory.generateOpportunity(objDirectOA.Id, cMaxRecordTypeId);
        objOpp.crt_Private_Market__c = true;
        insert objOpp;
        
        // Create Opportunity with crt_Private_Market__c = false
        Id cMaxRecordTypeId1 = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();
        Opportunity objOpp1 = Crt_Test_Data_Factory.generateOpportunity(objDirectOA.Id, cMaxRecordTypeId1);
        objOpp1.crt_Private_Market__c = false;
        insert objOpp1;
        
        // Create OpportunityLineItem
        OpportunityLineItem objOpportunityLineItem = Crt_Test_Data_Factory.generateOpportunityLineItem(objOpp.Id, objPricebookEntryCust.Id, objRetailerId.Id);
        insert objOpportunityLineItem;
        
        // Create Quote
        Id cMaxQuoteRecordTypeId = SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('Crt_RT_CMax_CP').getRecordTypeId();
        Quote objQuote = Crt_Test_Data_Factory.generateQuote(objOpp.Id, objPriceBook.Id, 'Test Quote Name');
        objQuote.RecordTypeId = cMaxQuoteRecordTypeId;
        insert objQuote;
        
        // Create QuoteLineItem
        Crt_Test_Data_Factory.QuoteLineItemWrapper objQLIWrap = new Crt_Test_Data_Factory.QuoteLineItemWrapper();
        objQLIWrap.quoteId = objQuote.Id;
        objQLIWrap.opportunityId = objOpp.Id;
        objQLIWrap.productId = objProduct1.Id;
        objQLIWrap.pricebookEntryId = objPricebookEntryCust1.Id;
        QuoteLineItem objQuoteLineitem = Crt_Test_Data_Factory.generateQuoteLineitem(objQLIWrap);
        insert objQuoteLineitem;
        
        // Create Contract
        Contract contractToInsert = Crt_Test_Data_Factory.generateContract(objDirectOA.Id, 'Test con');
        contractToInsert.Crt_Contracted_Agency__c = objBillingAccount1.Id;
        contractToInsert.Crt_Client_Legal_Entity__c = objBillingAccount.Id;
        insert contractToInsert;
        
        // Create ContractVersion
        vlocity_cmt__ContractVersion__c version = Crt_Test_Data_Factory.generateContractVersion('Test con version', contractToInsert.Id);
        version.CRT_QuoteId__c = objQuote.Id;
        version.Crt_Contact_Signer__c = objContact.Id;
        insert version;
    }
    
    @isTest
    static void testGetServiceAccounts_PMTrue() {
                Test.startTest();
        vlocity_cmt__ContractVersion__c version = [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];
        

        Crt_ClientPlatformAccountController.ServiceAccountWrapper result =
            Crt_ClientPlatformAccountController.getServiceAccounts(version.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Wrapper should not be null');
        System.assertNotEquals(null, result.accountName, 'Account name should not be null');
        System.assertNotEquals(null, result.serviceAccounts, 'Service accounts should not be null');
    }   
    
    @isTest
    static void testGetServiceAccounts_PMFalse() {
        // Create parent account
               Test.startTest();
        Account parentAccount = [select id from account limit 1];
        
        // Create Opportunity with Private Market = false
        Id oppRTId = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();
        Opportunity opp = Crt_Test_Data_Factory.generateOpportunity(parentAccount.Id, oppRTId);
        opp.crt_Private_Market__c = false;
        insert opp;
        
        // Create Quote
        Id quoteRTId = SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('Crt_RT_CMax_CP').getRecordTypeId();
        Quote quote = Crt_Test_Data_Factory.generateQuote(opp.Id, Test.getStandardPricebookId(), 'Quote PMFalse');
        quote.RecordTypeId = quoteRTId;
        insert quote;
        
        // Create Contract and ContractVersion
        Contract contract = Crt_Test_Data_Factory.generateContract(parentAccount.Id, 'Contract PMFalse');
        insert contract;
        
        vlocity_cmt__ContractVersion__c version = Crt_Test_Data_Factory.generateContractVersion('Version PMFalse', contract.Id);
        version.CRT_QuoteId__c = quote.Id;
        insert version;
        
        // Create matching service account
        RecordType rt = [SELECT Id FROM RecordType WHERE DeveloperName = 'Crt_RT_Account_Direct_Service_Account' AND SObjectType = 'Account' LIMIT 1];
        Account serviceAccount = new Account(
            Name = 'Service Account PMFalse',
            ParentId = parentAccount.Id,
            Crt_Platform__c = 'CMax',
            Crt_Platform_Account_Type__c = 'Seller',
            RecordTypeId = rt.Id
        );
        insert serviceAccount;
        
 
        Crt_ClientPlatformAccountController.ServiceAccountWrapper result =
            Crt_ClientPlatformAccountController.getServiceAccounts(version.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, result);
        System.assertNotEquals(null, result.serviceAccounts);
        System.assert(result.serviceAccounts.size() > 0, 'Should return at least one service account');
    }
    
    @isTest
    static void testGetServiceAccounts_WithActiveSubscription() {
                Test.startTest();
        vlocity_cmt__ContractVersion__c version =
            [SELECT Id, CRT_QuoteId__r.AccountId FROM vlocity_cmt__ContractVersion__c LIMIT 1];
        
        Account sa = new Account(
            Name = 'Sub Linked SA',
            Crt_Platform__c = 'CMax',
            Crt_Platform_Account_Type__c = 'Seller PM',
            Crt_Integration_Status__c = 'Active',
            RecordTypeId = DIRECTSERVICEACCOUNT
        );
        insert sa;
        
        vlocity_cmt__Subscription__c sub = new vlocity_cmt__Subscription__c(
            Name = 'Test Sub',
            Crt_Contract_Version__c = version.Id,
            Crt_Service_Account__c = sa.Id,
            vlocity_cmt__Status__c = 'Active',
            vlocity_cmt__SubscriptionNumber__c = '111',
            Crt_Integration_Status__c = 'New'
        );
        insert sub;
        

        Crt_ClientPlatformAccountController.ServiceAccountWrapper result =
            Crt_ClientPlatformAccountController.getServiceAccounts(version.Id);
        Test.stopTest();
        
        System.assert(result.serviceAccounts.size() > 0);
    }

    @isTest
    static void testGetServiceAccounts_NullQuoteUsesContractAccount() {
        Test.startTest();
        Account parentAccount = [SELECT Id FROM Account LIMIT 1];

        Contract contract = Crt_Test_Data_Factory.generateContract(parentAccount.Id, 'Contract Null Quote');
        insert contract;

        vlocity_cmt__ContractVersion__c version = Crt_Test_Data_Factory.generateContractVersion('Version Null Quote', contract.Id);
        version.CRT_QuoteId__c = null;
        insert version;

        RecordType rt = [
            SELECT Id
            FROM RecordType
            WHERE DeveloperName = 'Crt_RT_Account_Direct_Service_Account' AND SObjectType = 'Account'
            LIMIT 1
        ];
        Account serviceAccount = new Account(
            Name = 'SA Contract Account Parent',
            ParentId = parentAccount.Id,
            Crt_Platform__c = 'CMax',
            Crt_Platform_Account_Type__c = 'Brand',
            RecordTypeId = rt.Id
        );
        insert serviceAccount;


        Crt_ClientPlatformAccountController.ServiceAccountWrapper result = Crt_ClientPlatformAccountController.getServiceAccounts(version.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertNotEquals(null, result.serviceAccounts);
        Boolean found = false;
        for (Account a : result.serviceAccounts) {
            if (a.Id == serviceAccount.Id) {
                found = true;
                break;
            }
        }
        System.assert(found, 'Expected SA parented to Contract.Account when CRT_QuoteId__c is null');
    }
    
    @isTest
    static void testsearchContacts() {
        Test.startTest();
        Contact con = [select id from contact limit 1];

        list<contact> result = Crt_ClientPlatformAccountController.searchContacts('Test');
        Test.stopTest();
        System.assertEquals(1, result.size());
    }
}