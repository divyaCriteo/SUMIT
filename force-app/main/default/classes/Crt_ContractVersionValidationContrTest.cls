/**
* @File Name : Crt_ContractVersionValidationContrTest.cls
* @Description : This class is test class for Crt_ContractVersionValidationContr class
* @Author :   Kalyani Vairagade (LTIM)
* @Last Modified By :
* @Last Modified On : Jan 9, 2026
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | Jan 9, 2026 | Kalyani Vairagade  | Initial Version
**/

@isTest
public class Crt_ContractVersionValidationContrTest {
  
    @TestSetup 
    static void testDataSetup(){
        
        //create account data
        Account objDirectOA = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax','Brands L','www.gg.com');
        Account objRetailerId = Crt_Test_Data_Factory.generateDirectOperationAccount('CYield','Retailers L','www.thh.com');
        Account indirectOAObj = Crt_Test_Data_Factory.generateIndirectOperationalAccount('Tesjk cc','Multiplatform','www.gggll.com');
        Account objBillingAccount = Crt_Test_Data_Factory.generateLegalEntityAccount('Legal Entity Acc Name');
        
        insert new List<Account>{objDirectOA,objRetailerId,indirectOAObj,objBillingAccount};
        
        Contact objContact = Crt_Test_Data_Factory.generateContact('test1fb546gh@gmail.com');
        
        Contact objContact1 = Crt_Test_Data_Factory.generateContact('con1234fbgh@gmail.com');
        insert new List<Contact>{objContact,objContact1};
        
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
    }
    
    @IsTest
    static void getRolesForRecordTest(){
        Test.startTest();
        List<Contact> contactList= [Select id from contact limit 2];
        vlocity_cmt__ContractVersion__c objConVer = [select id,Crt_Send_Bill_Option__c,CRT_QuoteId__c from vlocity_cmt__ContractVersion__c limit 1];
        
        Crt_Contract_Contact_Relationship__c objCCR = Crt_Test_Data_Factory.generateContractContactRelationship('Client',contactList[0].id ,objConVer.Id);
         objCCR.Crt_Contact_Role__c ='Commercial;Receives Invoice;Receives Payment reminder';
        Crt_Contract_Contact_Relationship__c objCCR1 = Crt_Test_Data_Factory.generateContractContactRelationship('Agency',contactList[1].id ,objConVer.Id);
        objCCR.Crt_Contact_Role__c ='Commercial;Receives Invoice;Receives Payment reminder';
        insert new List<Crt_Contract_Contact_Relationship__c>{objCCR,objCCR1};
        Crt_ContractVersionValidationContr.getRolesForRecord(objConVer.id);
        Test.stopTest();
        
        List<Crt_Contract_Contact_Relationship__c> results = [Select Id,Crt_Contract_OA_Type__c From Crt_Contract_Contact_Relationship__c]; 
        System.Assert.areEqual('Client',results[0].Crt_Contract_OA_Type__c);
       
    }
}