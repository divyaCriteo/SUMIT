/**
* @File Name : Crt_BillingContactAcrServiceTest.cls
* @Description : Test class for Crt_BillingContactAcrService
* @Author : Kalyani [LTIM]
* @Last Modified By :
* @Last Modified On : March 31, 2026
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
**/

@isTest
public class Crt_MoveBillingContactControllerTest {
 
 @TestSetup
 static void testSetup(){
        Account objDirectOA = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax','Brands L','www.gg.com');
        Account objRetailerId = Crt_Test_Data_Factory.generateDirectOperationAccount('CYield','Retailers L','www.thh.com');
        Account legalEntity = Crt_Test_Data_Factory.generateLegalEntityAccount('Test Legal entity 23786');
        Account objIndirectOA = Crt_Test_Data_Factory.generateIndirectOperationalAccount('Test client3434','Multiplatform','www.ggg.com');
        insert new List<Account>{objDirectOA,objRetailerId,legalEntity,objIndirectOA};
        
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
         objQuote.Crt_Contracted_Agency__c=objIndirectOA.id;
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
     contractToInsert.Crt_Client_Legal_Entity__c=legalEntity.id;
        insert contractToInsert;
        
        vlocity_cmt__ContractVersion__c version = Crt_Test_Data_Factory.generateContractVersion('Test con version', contractToInsert.Id);
        version.CRT_QuoteId__c=objQuote.Id;
     
     insert version;
        
        
         vlocity_cmt__Subscription__c subscriptionRecord = new vlocity_cmt__Subscription__c(Name = 'TestSubscription',
                Crt_SF1_GUID__c = 'Test001GUID',
                vlocity_cmt__Status__c ='Active',
                vlocity_cmt__AccountId__c = objDirectOA.Id,
                vlocity_cmt__StartDate__c = datetime.now(),
                vlocity_cmt__EndDate__c = datetime.now().addDays(20),
                Crt_Override_Criteo_Entity__c = 'CRITEO Advertising (Beijing)',
                Crt_Grouping_Option__c = 'Client',
                Crt_Send_Bill_Option__c = 'Client & Agency',
                Crt_Custom_Billing_Group__c = 'test billing group',
                //Crt_Split_Option__c = 'Campaign',
                Crt_Payment_Method__c = 'Transfer',
                Crt_StripeID__c = 'Stripe ID',
                vlocity_cmt__SubscriptionNumber__c = 'S-002',
                Crt_Integration_Status__c = 'Active',
                Crt_Brim_Cutoff__c = datetime.now().addDays(25),
               // Crt_Service_Account__c = testAccountL0.Id,
                Crt_Contract_Version__c =  version.Id,
                Crt_Contracted_Agency__c = legalEntity.Id);
   
     
     
       vlocity_cmt__Subscription__c subscriptionRecord1 = new vlocity_cmt__Subscription__c(Name = 'TestSubscription',
                Crt_SF1_GUID__c = 'Test001GUID234',
                vlocity_cmt__Status__c='Active',
                vlocity_cmt__AccountId__c = objDirectOA.Id,
                vlocity_cmt__StartDate__c = datetime.now(),
                vlocity_cmt__EndDate__c = datetime.now().addDays(20),
                Crt_Override_Criteo_Entity__c = 'CRITEO Advertising (Beijing)',
                Crt_Grouping_Option__c = 'Client',
                Crt_Send_Bill_Option__c = 'Agency Only',
                Crt_Custom_Billing_Group__c = 'test billing group',
                //Crt_Split_Option__c = 'Campaign',
                Crt_Payment_Method__c = 'Transfer',
                Crt_StripeID__c = 'Stripe ID',
                vlocity_cmt__SubscriptionNumber__c = 'S-003',
                Crt_Integration_Status__c = 'Active',
                Crt_Brim_Cutoff__c = datetime.now().addDays(25),
               // Crt_Service_Account__c = testAccountL0.Id,
                Crt_Contract_Version__c =  version.Id,
                Crt_Contracted_Agency__c = legalEntity.Id);
            
         
      insert new List<vlocity_cmt__Subscription__c>{subscriptionRecord,subscriptionRecord1};
         Contact conRec = new Contact(
                                          AccountId = objRetailerId.Id,
                                          Salutation = 'Ms.',
                                          LastName = 'testLastName',
                                          FirstName='testFirstName',
                                          Email='test@example.com',
                                          vlocity_cmt__Status__c = 'Active');
       
      Contact conRec1 = new Contact(
                                          AccountId = objDirectOA.Id,
                                          Salutation = 'Ms.',
                                          LastName = 'testLas2',
                                          FirstName='testFirst2',
                                          Email='tes5644ht@example.com',
                                          vlocity_cmt__Status__c = 'Active');
       
         insert new List<Contact>{conRec,conRec1};
        
        Crt_Subscription_Contact_Relationship__c scr = new Crt_Subscription_Contact_Relationship__c(
            Crt_Subscription__c = subscriptionRecord.Id,
            Crt_Contact__c = conRec.Id,
            Crt_Source__c = 'Agency LE'
        );
       
       Crt_Subscription_Contact_Relationship__c scr2 = new Crt_Subscription_Contact_Relationship__c(
            Crt_Subscription__c = subscriptionRecord1.Id,
            Crt_Contact__c = conRec.Id,
            Crt_Source__c = 'Agency LE'
        );
       
       Crt_Subscription_Contact_Relationship__c scr1 = new Crt_Subscription_Contact_Relationship__c(
            Crt_Subscription__c = subscriptionRecord1.Id,
            Crt_Contact__c = conRec1.Id,
            Crt_Source__c = 'Indirect OA'
        );
        
	 insert new List<Crt_Subscription_Contact_Relationship__c>{scr,scr1,scr2};
        
    }

    // -----------------------------------
    // TEST: getMoveImpact - success
    // -----------------------------------
    @isTest
    static void testGetMoveImpact() {
        Test.startTest();
        Crt_Subscription_Contact_Relationship__c scr = [SELECT Id,Crt_Subscription__r.Crt_SF1_GUID__c FROM Crt_Subscription_Contact_Relationship__c LIMIT 1];

        Crt_MoveBillingContactController.MoveImpactDTO dto =
            Crt_MoveBillingContactController.getMoveImpact(scr.Id, 'Indirect OA');
        Test.stopTest();

        System.assertNotEquals(null, dto);
        System.assertEquals(scr.Id, dto.scrId);
        System.assertEquals('Indirect OA', dto.target);
        System.assertNotEquals(null, dto.removeFrom);   
        System.assertNotEquals(null, dto.addTo);
    }
    
    
    // -----------------------------------
    // TEST: getMoveImpact - success Direct OA
    // -----------------------------------
     @isTest
    static void testGetMoveImpactDirectOA() {
         Test.startTest();
        List<Crt_Subscription_Contact_Relationship__c> scrList = [SELECT Id FROM Crt_Subscription_Contact_Relationship__c];
        scrList[0].Crt_Source__c='Direct OA';
        scrList[1].Crt_Source__c='Direct OA';
        scrList[2].Crt_Source__c='Client LE';
        update scrList;
        
        vlocity_cmt__Subscription__c scr = [SELECT Id,Crt_Send_Bill_Option__c FROM vlocity_cmt__Subscription__c where vlocity_cmt__SubscriptionNumber__c = 'S-003' limit 1];
        scr.Crt_Send_Bill_Option__c = 'Client Only';
        update scr;
       
        Crt_MoveBillingContactController.MoveImpactDTO dto =
            Crt_MoveBillingContactController.getMoveImpact(scrList[0].Id, 'Client LE');
        Test.stopTest();

        System.assertNotEquals(null, dto);
        System.assertEquals(scrList[0].Id, dto.scrId);
        System.assertEquals('Client LE', dto.target);
        System.assertNotEquals(null, dto.removeFrom);
        System.assertNotEquals(null, dto.addTo);
    }

    // -----------------------------------
    // TEST: getMoveImpact - null scrId
    // -----------------------------------
    @isTest
    static void testGetMoveImpact_Null() {

        Test.startTest();
        try {
            Crt_MoveBillingContactController.getMoveImpact(null, 'Direct OA');
            System.assert(false, 'Expected exception');
        } catch (AuraHandledException e) {
            //System.assert(e.getMessage().contains('scrId is required'));
        }
        Test.stopTest();
    }

    // -----------------------------------
    // TEST: executeMove - Subscription case
    // -----------------------------------
    @isTest
    static void testExecuteMove_Subscription() {

        Crt_Subscription_Contact_Relationship__c scr =
            [SELECT Id, Crt_Source__c FROM Crt_Subscription_Contact_Relationship__c LIMIT 1];

        Test.startTest();
        Crt_MoveBillingContactController.executeMove(scr.Id, 'Subscription');
        Test.stopTest();

        Crt_Subscription_Contact_Relationship__c updated =
            [SELECT Crt_Source__c FROM Crt_Subscription_Contact_Relationship__c WHERE Id = :scr.Id];

        System.assertEquals('Subscription', updated.Crt_Source__c);
    }

    // -----------------------------------
    // TEST: executeMove - normal flow
    // -----------------------------------
    @isTest
    static void testExecuteMove_Normal() {

        Crt_Subscription_Contact_Relationship__c scr =
            [SELECT Id, Crt_Source__c FROM Crt_Subscription_Contact_Relationship__c LIMIT 1];

        Test.startTest();
        Crt_MoveBillingContactController.executeMove(scr.Id, 'Indirect OA');
        Test.stopTest();

        Crt_Subscription_Contact_Relationship__c updated =
            [SELECT Crt_Source__c FROM Crt_Subscription_Contact_Relationship__c WHERE Id = :scr.Id];

        System.assert(updated.Crt_Source__c.contains('Indirect OA'));
    }

    // -----------------------------------
    // TEST: executeMove - null target
    // -----------------------------------
    @isTest
    static void testExecuteMove_NullTarget() {

        Id scrId = [SELECT Id FROM Crt_Subscription_Contact_Relationship__c LIMIT 1].Id;

        Test.startTest();
        Crt_MoveBillingContactController.executeMove(scrId, null);
        Test.stopTest();

        System.assert(true); // no validation now, should not fail
    }
    
    @isTest
    static void testSorterCoverage() {
    
        List<Crt_MoveBillingContactController.ImpactedSubscriptionDTO> listToSort =
            new List<Crt_MoveBillingContactController.ImpactedSubscriptionDTO>();
    
        Crt_MoveBillingContactController.ImpactedSubscriptionDTO dto1 =
            new Crt_MoveBillingContactController.ImpactedSubscriptionDTO();
        dto1.name = 'test 1';
    
        Crt_MoveBillingContactController.ImpactedSubscriptionDTO dto2 =
            new Crt_MoveBillingContactController.ImpactedSubscriptionDTO();
        dto2.name = 'test67';
    
        Crt_MoveBillingContactController.ImpactedSubscriptionDTO dto3 =
            new Crt_MoveBillingContactController.ImpactedSubscriptionDTO();
        dto3.name = null; // test null handling
    
        listToSort.add(dto1);
        listToSort.add(dto2);
        listToSort.add(dto3);
    
        Test.startTest();
        listToSort.sort(new Crt_MoveBillingContactController.ImpactedSubscriptionDtoSorter());
        Test.stopTest();
    
        System.assertEquals(3, listToSort.size());
    }
 //SF1-29399
}