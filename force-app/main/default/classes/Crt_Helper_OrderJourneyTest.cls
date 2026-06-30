/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : Crt_Helper_OrderJourneyTest
 * Description     : This class is test class for Crt_Helper_OrderJourney
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  March 11, 2026  │ Subhashish Sahu(LTM)   │ SF1-28216
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */
@IsTest
public class Crt_Helper_OrderJourneyTest {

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
        version.Crt_OpportunityId__c = objOpp.Id;
        insert version;

        // Create Order
        Order orderRec = Crt_Test_Data_Factory.generateOrder(objDirectOA.id, objPriceBook.Id);
        orderRec.OpportunityId=objOpp.id;
        orderRec.ContractId=contractToInsert.id;
        insert orderRec;
    }

	@isTest
    private static void deleteOrderOnProductFailure_Order() {
		Test.StartTest();
        Order o = [SELECT Id FROM Order LIMIT 1];

        Map<String, Object> inputMap = new Map<String, Object>{
            'OrderIdToDelete'        => o.Id
        };
        Map<String, Object> outputMap = new Map<String, Object>();

        Crt_Helper_OrderJourney helper = new Crt_Helper_OrderJourney();
        helper.invokeMethod('deleteOrderOnProductFailure', inputMap, outputMap, inputMap);

        System.assertEquals(0, [SELECT Count() FROM Order WHERE Id = :o.Id], 'Record should be deleted.');
		Test.StopTest();
    }

	@isTest
    private static void deleteOrderOnProductFailure_OrderDeleteFail() {
		Test.StartTest();
        Order o = [SELECT Id FROM Order LIMIT 1];

        Map<String, Object> inputMap = new Map<String, Object>{
            'OrderIdToDelete'        => o.Id
        };
        Map<String, Object> outputMap = new Map<String, Object>();

        Crt_Helper_OrderJourney helper = new Crt_Helper_OrderJourney();
        helper.invokeMethod('deleteOrderOnProductFailure1', inputMap, outputMap, inputMap);

        
        Test.StopTest();
    }
	@isTest
    private static void deleteOrderOnProductFailure_OrderDeleteFail2() {
		Test.StartTest();
        
		Order o = [SELECT Id FROM Order LIMIT 1];
		Map<String,Object> arg = new Map<String,Object>();
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> inputMap = new Map<String, Object>{
            'OrderIdToDelete'        => o.Id
        };
        arg.put('input',inputMap); 
        arg.put('output',outputMap);
        

        Crt_Helper_OrderJourney helper = new Crt_Helper_OrderJourney();
        helper.call('deleteOrderOnProductFailure',arg);
		System.assertEquals(0, [SELECT Count() FROM Order WHERE Id = :o.Id], 'Record should be deleted.');
        
        Test.StopTest();
    }
}