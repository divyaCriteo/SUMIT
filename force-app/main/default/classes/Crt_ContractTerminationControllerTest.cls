/**
* @File Name : Crt_ContractTerminationControllerTest.cls
* @Description : Test class form Controller class Crt_ContractTerminationController
* @Author : Kalyani Vairagade [LTIM]
* @Last Modified By : Kalyani Vairagade [LTIM]
* @Last Modified On : December 17, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 17, 2025 |   | Initial Version
**/
@isTest
public without sharing class Crt_ContractTerminationControllerTest {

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
        version.vlocity_cmt__Status__c = 'Active';
        insert version;
        
        Order orderRec = Crt_Test_Data_Factory.generateOrder(objDirectOA.id, objPriceBook.Id);
        orderRec.OpportunityId=objOpp.id;
        orderRec.ContractId=contractToInsert.id;
        orderRec.Crt_TECH_Reference_Number__c = 'C-1-OPP123';
        insert orderRec;
        
        OrderItem objOrderItem = Crt_Test_Data_Factory.generateOrderItem(orderRec.id,objPricebookEntryCust.id);
        insert objOrderItem;
        
    }
    
    
    @IsTest
    static void testUpdateContractTerminationDetails(){
                Test.startTest();
        Contract objContract = [Select id from contract limit 1];
        objContract.status ='Activated';
        update objContract;
        Map<String, Object> payload = new Map<String, Object>{
            	'contractId' => objContract.Id,
                'endDate' => System.today().addDays(2), 
                'terminationReason' => 'Termination',
                'whoInitiatedTermination' => 'Criteo'
                };
                    
        String contractObjString = JSON.serialize(payload);

        Crt_ContractTerminationController.updateContractTerminationDetails(contractObjString);
        Test.stopTest();
        Contract updatedContract = [SELECT Id,vlocity_cmt__TerminationReason__c FROM Contract WHERE Id = :objContract.Id];
        System.assertEquals('Termination', updatedContract.vlocity_cmt__TerminationReason__c, 'Contract Termination reason is updated');
        vlocity_cmt__ContractVersion__c cv = [SELECT Id, Crt_Effective_End_Date__c FROM vlocity_cmt__ContractVersion__c WHERE vlocity_cmt__ContractId__c = :objContract.Id][0];
        System.assertNotEquals(null, cv.Crt_Effective_End_Date__c, 'Contract Version effective end date should be updated');
    }
    
    @IsTest
    static void testPrincipalContractTermination(){
                 Test.startTest();
        Account objDirectOA = [Select id from Account where recordtype.developerName='Crt_RT_Account_Direct_Operation_Account' limit 1];
         //contract and contract version record creation
        Contract objContract = Crt_Test_Data_Factory.generateContract(objDirectOA.Id, 'Test principal con');
        objContract.RecordTypeId = SObjectType.Contract.getRecordTypeInfosByDeveloperName().get('CRT_RT_Contract_Principal').getRecordTypeId();
        insert objContract;
        
        vlocity_cmt__ContractVersion__c version = Crt_Test_Data_Factory.generateContractVersion('Test con version Principal', objContract.Id);
        insert version;
        
        objContract.status ='Activated';
        update objContract;
        
        Map<String, Object> payload = new Map<String, Object>{
            	'contractId' => objContract.Id,
                'endDate' => System.today().addDays(2), 
                'terminationReason' => 'Termination',
                'whoInitiatedTermination' => 'Criteo'
                };
                    
         String contractObjString = JSON.serialize(payload);

          Crt_ContractTerminationController.updateContractTerminationDetails(contractObjString);
         Test.stopTest();
         Contract updatedContract = [SELECT Id,vlocity_cmt__TerminationReason__c FROM Contract WHERE Id = :objContract.Id];
         System.assertEquals('Termination', updatedContract.vlocity_cmt__TerminationReason__c, 'Contract Termination reason is updated');
        
    }
    
    @IsTest
    static void testEvaluateTermination(){
                  Test.startTest();
        Contract objContract = [Select id from Contract limit 1];

          	Crt_ContractTerminationController.evaluateTermination(objContract.Id);
         Test.stopTest();
        Order updatedOrder = [SELECT Id,EffectiveDate FROM Order WHERE ContractId = :objContract.Id];
        System.assertNotEquals(null,updatedOrder.EffectiveDate,'Effective Start Date should not be null');
        
    }
    
     @IsTest
    static void testEvaluateTerminationNegative(){
              Test.startTest();
         Account objDirectOA = [Select id from Account where recordtype.developerName='Crt_RT_Account_Direct_Operation_Account' limit 1];
         //contract and contract version record creation
        Contract objContract = Crt_Test_Data_Factory.generateContract(objDirectOA.Id, 'Test principal con');
        objContract.RecordTypeId = SObjectType.Contract.getRecordTypeInfosByDeveloperName().get('CRT_RT_Contract_Principal').getRecordTypeId();
        insert objContract;
        
        vlocity_cmt__ContractVersion__c version = Crt_Test_Data_Factory.generateContractVersion('Test con version Principal', objContract.Id);
        insert version;   
  
          	Crt_ContractTerminationController.evaluateTermination(objContract.Id);
         Test.stopTest();
        List<Order> orders = [SELECT Id FROM Order WHERE ContractId =:objContract.Id];
        System.assertEquals(0,orders.size(),'No Order present related to Contract');
        
    }
}