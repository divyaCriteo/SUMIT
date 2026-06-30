/**
* @File Name : Crt_OrderSignature_LWCCtrlTest.cls
* @Description : Test class for Crt_OrderSignature_LWCCtrl
* @Author : Kalyani [LTIM]
* @Last Modified By :
* @Last Modified On : November 5, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | November 5, 2025 |   | Initial Version // SF1-25221
* 1.1 | November 19, 2025 |  Ranjith | Added 'test_retrieveEnvelopeCreationURLForReview' method // SF1-25222
**/
@isTest
public with sharing class Crt_OrderSignature_LWCCtrlTest {
    
    @TestSetup
    static void testSetup(){
        Account objDirectOA = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax','Brands L','www.gg.com');
        Account objRetailerId = Crt_Test_Data_Factory.generateDirectOperationAccount('CYield','Retailers L','www.thh.com');
       
        insert new List<Account>{objDirectOA,objRetailerId};
        
         //create product wrapper and records
        Crt_Test_Data_Factory.ProductWrapper objPWrap= new Crt_Test_Data_Factory.ProductWrapper();
        objPWrap.productName = 'CMax - Onsite';
        objPWrap.productCode = 'BRL4';
        objPWrap.description =  'Test';
        objPWrap.productFamily = 'cMax';
        objPWrap.productType = 'Product';
        objPWrap.subtype = 'Amount';
        objPWrap.sendToBrim = 'No';
        
        Product2 objProduct = Crt_Test_Data_Factory.generateProduct(objPWrap);
        
        Crt_Test_Data_Factory.ProductWrapper objPWrap1= new Crt_Test_Data_Factory.ProductWrapper();
        objPWrap1.productName = 'Test pp';
        objPWrap1.productCode = 'dsp';
        objPWrap1.description =  'Test desc';
        objPWrap1.productFamily = 'cMax';
        objPWrap1.productType = 'Fee';
        objPWrap1.subtype = 'Percentage';
        objPWrap1.sendToBrim = 'No';
        
        Product2 objProduct1 = Crt_Test_Data_Factory.generateProduct(objPWrap1);
        insert new List<Product2>{objProduct,objProduct1};
            
        Pricebook2 objPriceBook = Crt_Test_Data_Factory.generateCustomPriceBook('CMax', 'Test Cmax pricebook');
        insert objPriceBook;
        
        // create pricebookentries
        PricebookEntry objPricebookEntry = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id,Test.getStandardPricebookId());
        PricebookEntry objPricebookEntryCust = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id,objPriceBook.Id);
        PricebookEntry objPricebookEntry1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id,Test.getStandardPricebookId());
        PricebookEntry objPricebookEntryCust1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id,objPriceBook.Id);
        
        insert new List<PricebookEntry>{objPricebookEntry,objPricebookEntry1,objPricebookEntryCust,objPricebookEntryCust1};
            
         //opportunity and line item record creation
        Id cMaxRecordTypeId = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();
        Opportunity objOpp = Crt_Test_Data_Factory.generateOpportunity(objDirectOA.Id, cMaxRecordTypeId);
        insert objOpp;
        
        OpportunityLineItem objOpportunityLineItem = Crt_Test_Data_Factory.generateOpportunityLineItem(objOpp.Id, objPricebookEntryCust.Id,objRetailerId.Id);
        insert objOpportunityLineItem;
        
        //Quote and line item record creation
        Quote objQuote = Crt_Test_Data_Factory.generateQuote(objOpp.Id, objPriceBook.Id, 'Test Quote Name');
        insert objQuote;
        
        Crt_Test_Data_Factory.QuoteLineItemWrapper objQLIWrap= new Crt_Test_Data_Factory.QuoteLineItemWrapper();
        objQLIWrap.quoteId=objQuote.Id;
        objQLIWrap.opportunityId=objOpp.Id;
        objQLIWrap.productId=objProduct1.Id;
        objQLIWrap.pricebookEntryId=objPricebookEntryCust1.Id;
        
        QuoteLineitem objQuoteLineitem = Crt_Test_Data_Factory.generateQuoteLineitem(objQLIWrap);
        insert objQuoteLineitem;
        
        //contract and contract version record creation
        Contract contractToInsert = Crt_Test_Data_Factory.generateContract(objDirectOA.Id, 'Test con');
        insert contractToInsert;
        
        vlocity_cmt__ContractVersion__c version = Crt_Test_Data_Factory.generateContractVersion('Test con version', contractToInsert.Id);
        insert version;
        
        
        Order orderRec = Crt_Test_Data_Factory.generateOrder(objDirectOA.id, objPriceBook.Id);
        orderRec.OpportunityId=objOpp.id;
        orderRec.ContractId=contractToInsert.id;
        insert orderRec;
        
        OrderItem objOrderItem = Crt_Test_Data_Factory.generateOrderItem(orderRec.id,objPricebookEntryCust.id);
        insert objOrderItem;
        
    }

    @isTest
    static void generateAndNotifyUITest() {
        Test.setMock(HttpCalloutMock.class, new Crt_Docflow_ServiceTest.Success());
        
        Order objOrder = [SELECT Id,Crt_TECH_Reference_Number__c,Crt_Order_Document_Type__c FROM Order limit 1];

        Test.startTest();
        Crt_OrderSignature_LWCCtrl.generateAndNotifyUI(objOrder.Id,objOrder.Crt_TECH_Reference_Number__c);
        Test.stopTest();
        
        Order objOrderAfter = [SELECT Id,Crt_TECH_Reference_Number__c,Crt_Order_Document_Type__c FROM Order limit 1];
        System.assertEquals(objOrderAfter.Crt_Order_Document_Type__c, 'Criteo Document', 'The document type updated!! ');
    }
        @isTest
    static void test_retrieveEnvelopeCreationURLForReview() {
        
        Order objOrder = [SELECT Id,Crt_TECH_Reference_Number__c,Crt_Order_Document_Type__c FROM Order limit 1];

        Test.startTest();
        String url = Crt_OrderSignature_LWCCtrl.retrieveEnvelopeCreationURLForReview(objOrder.Id);
        Assert.isNotNull(url);
        Test.stopTest();
    }
   
}