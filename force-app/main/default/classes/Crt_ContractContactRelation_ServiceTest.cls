/**
* @File Name : Crt_ContractContactRelation_ServiceTest.cls
* @Description : This class is test class for Crt_ContractContactRelation_Service class
* @Author :   Kalyani Vairagade (LTIM)
* @Last Modified By :
* @Last Modified On : July 31, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | July 31, 2025 | Kalyani Vairagade  | Initial Version
**/

@isTest
public class Crt_ContractContactRelation_ServiceTest {
    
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
    
    /**SF1-18616 : on insert of Crt_Contract_Contact_Relationship__c update Contact version without agency fields
    SF1-23240 : check for duplicates contacts on insert positive case **/
    @IsTest
    static void testWithoutAgencyDealOnInsert(){
        Test.startTest();
        List<Contact> contactList= [Select id from contact limit 2];
        vlocity_cmt__ContractVersion__c objConVer = [select id,Crt_Send_Bill_Option__c,CRT_QuoteId__c from vlocity_cmt__ContractVersion__c limit 1];
        
        Crt_Contract_Contact_Relationship__c objCCR = Crt_Test_Data_Factory.generateContractContactRelationship('Client',contactList[0].id ,objConVer.Id);
         objCCR.Crt_Contact_Role__c ='Commercial;Receives Invoice;Receives Payment reminder';
        Crt_Contract_Contact_Relationship__c objCCR1 = Crt_Test_Data_Factory.generateContractContactRelationship('Agency',contactList[1].id ,objConVer.Id);
        insert new List<Crt_Contract_Contact_Relationship__c>{objCCR,objCCR1};
        
        Test.stopTest();
        
        List<Crt_Contract_Contact_Relationship__c> results = [Select Id,Crt_Contract_Version__r.Crt_IsDirectDealWithoutAgency__c From Crt_Contract_Contact_Relationship__c]; 
        System.Assert.areEqual(true,results[0].Crt_Contract_Version__r.Crt_IsDirectDealWithoutAgency__c);
        System.assertEquals(0, results[1].getErrors().size(), 'No error expected for unique record');
    }
    
    //SF1-18616 on update of Crt_Contract_Contact_Relationship__c contact type update Contact version with agency fields
    @IsTest
    static void testWithAgencyDealOnUpdate(){
        Test.startTest();
        Account objIndirect=[Select id from Account where Crt_Client_Name__c='Tesjk cc' limit 1];
        
        Contact objContact= [Select id from contact limit 1];
        
        Quote objQuote = [select id,Crt_Contracted_Agency__c from Quote limit 1];
        objQuote.Crt_Contracted_Agency__c=objIndirect.id;
        update objQuote;
        
        vlocity_cmt__ContractVersion__c objConVer = [select id,Crt_Send_Bill_Option__c,CRT_QuoteId__c from vlocity_cmt__ContractVersion__c limit 1];
        objConVer.Crt_Send_Bill_Option__c='Agency Only';
        objConVer.CRT_QuoteId__c=objQuote.Id;
        update objConVer;
        
        Crt_Contract_Contact_Relationship__c objCCR = Crt_Test_Data_Factory.generateContractContactRelationship('Client',objContact.id ,objConVer.Id);
        objCCR.Crt_Contact_Role__c ='Commercial;Receives Invoice;Receives Payment reminder';
        insert objCCR;
       
        
        objCCR.Crt_Contract_OA_Type__c='Agency';
        update objCCR;
        
        Test.stopTest();
        Crt_Contract_Contact_Relationship__c result1 = [Select Id, Crt_Contract_Version__r.Crt_IsDirectDealWithAgency__c From Crt_Contract_Contact_Relationship__c Where Id =:objCCR.Id]; 
        System.Assert.areEqual(true,   result1.Crt_Contract_Version__r.Crt_IsDirectDealWithAgency__c);
    }
    
    //SF1-23240 : check for duplicates contacts on insert
    @IsTest
    static void testVerifyDuplicateContractContactRelationship(){
        Test.startTest();
        List<Contact> contactList= [Select id from contact limit 2];
        vlocity_cmt__ContractVersion__c objConVer = [select id,Crt_Send_Bill_Option__c,CRT_QuoteId__c from vlocity_cmt__ContractVersion__c limit 1];
        
        Crt_Contract_Contact_Relationship__c objCCR = Crt_Test_Data_Factory.generateContractContactRelationship('Client',contactList[0].id ,objConVer.Id);
        Crt_Contract_Contact_Relationship__c objCCR1 = Crt_Test_Data_Factory.generateContractContactRelationship('Client',contactList[0].id ,objConVer.Id);
        List<Crt_Contract_Contact_Relationship__c> newList = new List<Crt_Contract_Contact_Relationship__c>{ objCCR, objCCR1 };
        
        //verify duplicates
        Crt_ContractContactRelationship_Service.verifyDuplicateContractContactRelationship(newList,new Map<Id,Crt_Contract_Contact_Relationship__c>());
        Test.stopTest();
        System.assertEquals(true, objCCR1.getErrors().size() > 0, 'objCCR1 should have error on Crt_Contact__c');
        
    }
    
    //SF1-23241 : Populate ContactType On ContractContactRel As Client
    @IsTest
    static void testPopulateContactTypeOnContractContactRel(){
        Test.startTest();
        List<Contact> contactList= [Select id from contact limit 2];
        Quote objQuote = [Select id from Quote limit 1];
        
        vlocity_cmt__ContractVersion__c objConVer = [select id,Crt_Send_Bill_Option__c,CRT_QuoteId__c from vlocity_cmt__ContractVersion__c limit 1];
        objConVer.CRT_QuoteId__c = objQuote.Id;
        objConVer.recordTypeId = Crt_ContractContactRelationship_Service.CONTRACT_VERSION_OPERACTIONAL_CMAX_RECORD_TYPE_ID;
        update objConVer;
        
        Crt_Contract_Contact_Relationship__c objCCR = Crt_Test_Data_Factory.generateContractContactRelationship('Client',contactList[0].id ,objConVer.Id);
        Crt_Contract_Contact_Relationship__c objCCR1 = Crt_Test_Data_Factory.generateContractContactRelationship(' ',contactList[1].id ,objConVer.Id);
        List<Crt_Contract_Contact_Relationship__c> newList = new List<Crt_Contract_Contact_Relationship__c>{ objCCR, objCCR1 };
        insert newList;
       
        Test.stopTest();
        Crt_Contract_Contact_Relationship__c result1 = [Select Id,Crt_Contract_OA_Type__c From Crt_Contract_Contact_Relationship__c Where Id =:objCCR1.Id]; 
    
        System.Assert.areEqual('Client', result1.Crt_Contract_OA_Type__c);
        
    }
    
     //SF1-23241 : verify for contact type 
    @IsTest
    static void testVerifyContactTypeOnContractContactRelationship(){
        Test.startTest();
        List<Contact> contactList= [Select id from contact limit 2];
        Quote objQuote = [Select id from Quote limit 1];
        
        vlocity_cmt__ContractVersion__c objConVer = [select id,Crt_Send_Bill_Option__c,CRT_QuoteId__c from vlocity_cmt__ContractVersion__c limit 1];
        objConVer.CRT_QuoteId__c = objQuote.Id;
        objConVer.recordTypeId = Crt_ContractContactRelationship_Service.CONTRACT_VERSION_OPERACTIONAL_CMAX_RECORD_TYPE_ID;
        update objConVer;
        
        Crt_Contract_Contact_Relationship__c objCCR = Crt_Test_Data_Factory.generateContractContactRelationship('Client',contactList[0].id ,objConVer.Id);
        Crt_Contract_Contact_Relationship__c objCCR1 = Crt_Test_Data_Factory.generateContractContactRelationship('Agency',contactList[1].id ,objConVer.Id);
        List<Crt_Contract_Contact_Relationship__c> newList = new List<Crt_Contract_Contact_Relationship__c>{ objCCR, objCCR1 };
        
        //verify contract type
        Crt_ContractContactRelationship_Service.verifyContactTypeOnContractContactRelationship(newList,new Map<Id,Crt_Contract_Contact_Relationship__c>());
        Test.stopTest();
        System.assertEquals(true, objCCR1.getErrors().size() > 0, 'objCCR1 should have error on Crt_Contract_OA_Type__c');
        
    }
}