/**
* @File Name : Crt_FastTrack_HandlerTest.cls
* @Description : Test class for Crt_FastTrack_Handler
* @Author :
* @Last Modified By :
* @Last Modified On : October 1, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | October 1, 2025 | Subhashish  | Initial Version
**/
@IsTest
private class Crt_FastTrack_HandlerTest {

	private static final String DELETE_OLD_CONTRACTVERSION     = 'deleteOldContractVersion';
    private static final String CONTRACT_VERSION_ID            = 'ContractVersionId';

    private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Service_Account').getRecordTypeId();
    
    @testSetup
    static void testSetup() {
        // Create Accounts
        Account objDirectOA = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax', 'Brands L', 'www.gg.com');
        Account objRetailerId = Crt_Test_Data_Factory.generateDirectOperationAccount('CYield', 'Retailers L', 'www.thh.com');
        Account indirectOAObj = Crt_Test_Data_Factory.generateIndirectOperationalAccount('Tesjk cc', 'Multiplatform', 'www.gggll.com');
        Account objBillingAccount = Crt_Test_Data_Factory.generateLegalEntityAccount('Legal Entity Acc Name');
        Account objBillingAccount1 = Crt_Test_Data_Factory.generateLegalEntityAccount('Legal Entity Acc Name1');
        insert new List<Account>{objDirectOA, objRetailerId, indirectOAObj, objBillingAccount, objBillingAccount1};
            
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
        objOpp.crt_Private_Market__c = true; // ✅ Set here
        insert objOpp;
        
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

	@IsTest
    static void testdeleteContractVersion() {

        vlocity_cmt__ContractVersion__c version = [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];

		// Prepare input and call the method
        Map<String, Object> inputMap = new Map<String, Object>();
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        options.put(CONTRACT_VERSION_ID, version.Id);

        Map<String, Object> args = new Map<String, Object>();
        args.put('input', inputMap);
        args.put('output', outputMap);
        args.put('options', options);

         

        Test.startTest();
			Crt_FastTrack_Handler fasttrackHandler = new Crt_FastTrack_Handler();
			fasttrackHandler.call(DELETE_OLD_CONTRACTVERSION, args);
        Test.stopTest();

        


	}
}