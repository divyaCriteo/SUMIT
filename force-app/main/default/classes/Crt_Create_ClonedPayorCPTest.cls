/**
 * @description       : This class is used to Test and cover Crt_Create_ClonedPayorCP class 
 * @author            : Ranjith Kumar(LTIM)
 * @group             : 
 * @last modified on  : 08-19-2025
 * @last modified by  : Ranjith Kumar(LTIM)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   08-19-2025   Ranjith Kumar(LTIM)               Initial Version
**/
@IsTest 
private class Crt_Create_ClonedPayorCPTest {
    private static final String GET_CLONED_PAYOR_CP = 'getClonedPayorCP';
    private static final String CONTRACT_VERSION_ID = 'ContractVersionId';

    @IsTest
    static void testGetClonedPayorCP() {
        Test.startTest();
        // Create Account records
        Account objDirectOA = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax','Brands L','www.gg.com');
        Account objRetailerId = Crt_Test_Data_Factory.generateDirectOperationAccount('CYield','Retailers L','www.thh.com');
        Account indirectOAObj = Crt_Test_Data_Factory.generateIndirectOperationalAccount('Tesjk cc','Multiplatform','www.gggll.com');
        Account objBillingAccount = Crt_Test_Data_Factory.generateLegalEntityAccount('Legal Entity Acc Name');
        insert new List<Account>{objDirectOA, objRetailerId, indirectOAObj, objBillingAccount};

        // Create Contact records
        Contact objContact = Crt_Test_Data_Factory.generateContact('test1fb546gh@gmail.com');
        Contact objContact1 = Crt_Test_Data_Factory.generateContact('con1234fbgh@gmail.com');
        insert new List<Contact>{objContact, objContact1};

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
        insert contractToInsert;

        vlocity_cmt__ContractVersion__c version = Crt_Test_Data_Factory.generateContractVersion('Test con version', contractToInsert.Id);
        version.CRT_QuoteId__c = objQuote.Id;
        insert version;

        // Prepare input and call the method
        Map<String, Object> inputMap = new Map<String, Object>();
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        inputMap.put(CONTRACT_VERSION_ID, version.Id);

        Map<String, Object> args = new Map<String, Object>();
        args.put('input', inputMap);
        args.put('output', outputMap);
        args.put('options', options);


        Crt_Create_ClonedPayorCP testClass = new Crt_Create_ClonedPayorCP();
        testClass.call(GET_CLONED_PAYOR_CP, args);
        Test.stopTest();

        // Assertions
        System.assert(outputMap.containsKey('NewQuoteId'), 'NewQuoteId should be present in output');
        System.assertNotEquals(outputMap.get('NewQuoteId'), null, 'NewQuoteId should not be null');
    }
}