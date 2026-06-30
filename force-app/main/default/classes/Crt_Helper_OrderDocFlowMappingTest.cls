/**
* @description       : Test class for Crt_Helper_OrderDocFlowMapping
* @author            : Kalyani Vairagade (LTIM)
* @group             : 
* @last modified on  : 07-04-2025
* @last modified by  : 
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | November 5, 2025 |   | Initial Version // SF1-25221
**/
@isTest
public class Crt_Helper_OrderDocFlowMappingTest {

    private static final String CONTRACT_OBJECT_NAME = 'CONTRACT_OBJECT_NAME';
    private static final String CONTRACT_VERSION_OBJECT_NAME = 'CONTRACT_VERSION_OBJECT_NAME';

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
        Id cGrowthRecordTypeId = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CGrowth_Opportunity').getRecordTypeId();
        Opportunity objOpp = Crt_Test_Data_Factory.generateOpportunity(objDirectOA.Id, cMaxRecordTypeId);
        Opportunity objOpp1 = Crt_Test_Data_Factory.generateOpportunity(objDirectOA.Id, cGrowthRecordTypeId);
        insert new List<Opportunity> {objOpp,objOpp1};
        
        OpportunityLineItem objOpportunityLineItem = Crt_Test_Data_Factory.generateOpportunityLineItem(objOpp.Id, objPricebookEntryCust.Id,objRetailerId.Id);
        OpportunityLineItem objOpportunityLineItem1 = Crt_Test_Data_Factory.generateOpportunityLineItem(objOpp1.Id, objPricebookEntryCust.Id,objRetailerId.Id);
        insert new List<OpportunityLineItem> {objOpportunityLineItem,objOpportunityLineItem1};
        
        //Quote and line item record creation
        Quote objQuote = Crt_Test_Data_Factory.generateQuote(objOpp.Id, objPriceBook.Id, 'Test Quote Name');
        Quote objQuote1 = Crt_Test_Data_Factory.generateQuote(objOpp1.Id, objPriceBook.Id, 'Test Quote Name');
        insert new List<Quote> {objQuote,objQuote1};
        
        Crt_Test_Data_Factory.QuoteLineItemWrapper objQLIWrap= new Crt_Test_Data_Factory.QuoteLineItemWrapper();
        objQLIWrap.quoteId=objQuote.Id;
        objQLIWrap.opportunityId=objOpp.Id;
        objQLIWrap.productId=objProduct1.Id;
        objQLIWrap.pricebookEntryId=objPricebookEntryCust1.Id;
        
        QuoteLineitem objQuoteLineitem = Crt_Test_Data_Factory.generateQuoteLineitem(objQLIWrap);
        insert objQuoteLineitem;
        
        //contract and contract version record creation
        Id cGrowthRTIdContract = SObjectType.Contract.getRecordTypeInfosByDeveloperName().get('CRT_RT_Contract_Operational_CGrowth').getRecordTypeId();
        Id cGrowthRTIdCV = SObjectType.vlocity_cmt__ContractVersion__c.getRecordTypeInfosByDeveloperName().get('CRT_RT_ContractVersion_Operational_CGrowth').getRecordTypeId();
        Contract contractToInsert = Crt_Test_Data_Factory.generateContract(objDirectOA.Id, 'Test con');
        Contract contractToInsert1 = Crt_Test_Data_Factory.generateContract(objDirectOA.Id, 'Test con');
        contractToInsert1.vlocity_cmt__QuoteId__c = objQuote1.Id;
        contractToInsert1.RecordTypeId = cGrowthRTIdContract;
        insert new List<Contract> {contractToInsert,contractToInsert1};
        
        vlocity_cmt__ContractVersion__c version = Crt_Test_Data_Factory.generateContractVersion('Test con version', contractToInsert.Id);
        version.CRT_QuoteId__c = objQuote.Id;
        version.Crt_OpportunityId__c = objOpp.Id;
        version.Crt_Pay_Per_Cons_PPC__c = true;

        vlocity_cmt__ContractVersion__c version1 = Crt_Test_Data_Factory.generateContractVersion('Test con version', contractToInsert1.Id);
        version1.CRT_QuoteId__c = objQuote1.Id;
        version1.Crt_OpportunityId__c = objOpp1.Id;
        version1.RecordTypeId = cGrowthRTIdCV;
        insert new List<vlocity_cmt__ContractVersion__c> {version,version1};
        
        
        Order orderRec = Crt_Test_Data_Factory.generateOrder(objDirectOA.id, objPriceBook.Id);
        orderRec.OpportunityId = objOpp.id;
        orderRec.Crt_Contract_Version__c = version.id;
        orderRec.ContractId = contractToInsert.id;
        Order orderRec1 = Crt_Test_Data_Factory.generateOrder(objDirectOA.id, objPriceBook.Id);
        orderRec1.OpportunityId = objOpp1.id;
        orderRec1.Crt_Contract_Version__c = version1.id;
        orderRec1.ContractId = contractToInsert1.id;
        orderRec1.Crt_Platform__c = 'CGrowth';
        insert new List<Order> {orderRec,orderRec1};
        
        OrderItem objOrderItem = Crt_Test_Data_Factory.generateOrderItem(orderRec.id,objPricebookEntryCust.id);
        OrderItem objOrderItem1 = Crt_Test_Data_Factory.generateOrderItem(orderRec1.id,objPricebookEntryCust.id);
        insert new List<OrderItem> {objOrderItem,objOrderItem1};

        Contact objContact = Crt_Test_Data_Factory.generateContact('test1fb546gh@gmail.com');
        Contact objContact1 = Crt_Test_Data_Factory.generateContact('con1234fbgh@gmail.com');
        insert new List<Contact>{objContact,objContact1};
         
        Crt_Contract_Contact_Relationship__c objCCR = Crt_Test_Data_Factory.generateContractContactRelationship('Client',objContact.id ,version.Id);
        Crt_Contract_Contact_Relationship__c objCCR1 = Crt_Test_Data_Factory.generateContractContactRelationship('Agency',objContact1.id ,version.Id);
        
        insert new List<Crt_Contract_Contact_Relationship__c>{objCCR,objCCR1};
        vlocity_cmt__ContractType__c objContractType =Crt_Test_Data_Factory.generateContractType();
        insert objContractType;
        
        vlocity_cmt__ContractTypeTerm__c objContractTermCatalog =Crt_Test_Data_Factory.generateContractTermCatalog(objContractType.Id,'Other Finance Conditions','CMax','Any Other Non-Standard Finance Or Billing Terms?','Radio');
        vlocity_cmt__ContractTypeTerm__c objContractTermCatalog1 =Crt_Test_Data_Factory.generateContractTermCatalog(objContractType.Id,'Payment and Billing Conditions','CMax','Payment Method','Picklist');
        insert new List<vlocity_cmt__ContractTypeTerm__c>{objContractTermCatalog,objContractTermCatalog1};
        
        vlocity_cmt__ContractTerm__c contractTerm = Crt_Test_Data_Factory.generateContractTerm(version.id,objContractTermCatalog.id,'No');
        vlocity_cmt__ContractTerm__c contractTerm1 = Crt_Test_Data_Factory.generateContractTerm(version.id,objContractTermCatalog1.id,'Transfer');
        insert new List<vlocity_cmt__ContractTerm__c>{contractTerm,contractTerm1};
    }

    @isTest
    private static void orderDocFlowMappingTest(){
       Order objOrder =[SELECT Id,Crt_TECH_Reference_Number__c FROM Order limit 1];

        // Perform mapping
        Map<String, Object> result = Crt_Helper_OrderDocFlowMapping.mapOrderToDocflowTemplate(objOrder.Id);

        Map<String, Object> mapIO = (Map<String, Object>) result.get('Order');
        String mappedName = (String)mapIO.get('Name');
        System.assertEquals(objOrder.Crt_TECH_Reference_Number__c, mappedName, 'The name attribute should have been mapped with the name of Order ');
    }

     @isTest
    private static void orderDocFlowMappingTestCGrowth(){
       Order objOrder =[SELECT Id,Crt_TECH_Reference_Number__c,Crt_Contract_Version__c,Crt_Contract_Version__r.RecordType.DeveloperName FROM Order WHERE Crt_Platform__c = 'CGrowth' limit 1];

        // Perform mapping
        Map<String, Object> result = Crt_Helper_OrderDocFlowMapping.mapOrderToDocflowTemplate(objOrder.Id);

        Map<String, Object> mapIO = (Map<String, Object>) result.get('Order');
        String mappedName = (String)mapIO.get('Name');
        System.assertEquals(objOrder.Crt_TECH_Reference_Number__c, mappedName, 'The name attribute should have been mapped with the name of Order ');
    }

    
}