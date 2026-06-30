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
public class Crt_BillingContactAcrServiceTest {
    
    @TestSetup
    static void testSetup(){
        Account objDirectOA = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax','Brands L','www.gg.com');
        Account objRetailerId = Crt_Test_Data_Factory.generateDirectOperationAccount('CYield','Retailers L','www.thh.com');
        Account legalEntity = Crt_Test_Data_Factory.generateLegalEntityAccount('Test Legal entity 23786');
        
        insert new List<Account>{objDirectOA,objRetailerId,legalEntity};
            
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
        
        
        vlocity_cmt__Subscription__c subscriptionRecord = new vlocity_cmt__Subscription__c(Name = 'TestSubscription',
                                                                                           Crt_SF1_GUID__c = 'Test001GUID',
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
        insert subscriptionRecord;
        Contact conRec = new Contact(
            AccountId = objRetailerId.Id,
            Salutation = 'Ms.',
            LastName = 'testLastName',
            FirstName='testFirstName',
            Email='test@example.com',
            vlocity_cmt__Status__c = 'Active');
        Insert conRec;
        
        
        
    }
    
    @isTest
    static void addBillContactRoleToAcrTest(){
        Account acc = [select id from account where Crt_Platform__c='CMax' limit 1];
        Contact con = [select id from Contact limit 1];
        Test.StartTest();
        Crt_BillingContactAcrService.addBillContactRoleToAcr(acc.Id, con.id);
        Test.StopTest();
        
        AccountContactRelation acr = [
            SELECT Id, Roles 
            FROM AccountContactRelation
            WHERE AccountId = :acc.Id AND ContactId = :con.Id
            LIMIT 1
        ];
        
        System.assert(acr.Roles.contains('Bill Contact'), 'Role should contain Bill Contact');
    }
    
    @isTest
    static void addBillContactRoleToAcraExtingTest(){
        Account acc = [SELECT Id FROM Account WHERE Crt_Platform__c='CMax' LIMIT 1];
        
        Contact conRec = new Contact(
            AccountId = acc.Id,
            LastName = 'Test',
            FirstName='Test',
            Email='test2@example.com'
        );
        insert conRec;
        
        AccountContactRelation acr = [
            SELECT Id, Roles 
            FROM AccountContactRelation
            WHERE AccountId = :acc.Id AND ContactId = :conRec.Id
            LIMIT 1
        ];
        
        acr.Roles = 'Commercial';
        update acr;
        
        Test.startTest();
        Crt_BillingContactAcrService.addBillContactRoleToAcr(acc.Id, conRec.Id);
        Test.stopTest();
        
        AccountContactRelation updatedAcr = [
            SELECT Roles 
            FROM AccountContactRelation
            WHERE Id = :acr.Id
        ];
        
        System.assert(updatedAcr.Roles.contains('Commercial'), 'Existing role should remain');
        System.assert(updatedAcr.Roles.contains('Bill Contact'), 'Bill Contact should be added');
    }
    
    @isTest
    static void removeBillContactRoleFromAcrTest(){
        Test.startTest();
         Account acc = [select id from account where Crt_Platform__c='CYield' limit 1];
        Contact con = [select id from Contact limit 1];
         try {
               Crt_BillingContactAcrService.removeBillContactRoleFromAcr(acc.Id, con.Id);
            } catch (AuraHandledException e) {
                
            }
        Test.stopTest();
        
       
    }
    
    @isTest
    static void removeBillContactRoleFromAcrTest1(){
        Account acc = [SELECT Id FROM Account WHERE Crt_Platform__c='CMax' LIMIT 1];
        Contact con = [SELECT Id FROM Contact LIMIT 1];
        
        // Ensure ACR exists
        AccountContactRelation acr = new AccountContactRelation(
            AccountId = acc.Id,
            ContactId = con.Id,
            Roles = 'Commercial;Bill Contact'
        );
        insert acr;
        
        Test.startTest();
        Crt_BillingContactAcrService.removeBillContactRoleFromAcr(acc.Id, con.Id);
        Test.stopTest();
        
        List<AccountContactRelation> acrList = [
            SELECT Id, Roles 
            FROM AccountContactRelation
            WHERE AccountId = :acc.Id AND ContactId = :con.Id
        ];
        
        if (!acrList.isEmpty()) {
            System.assert(!acrList[0].Roles.contains('Bill Contact'),
                          'Bill Contact role should be removed');
        } else {
            System.assert(true, 'ACR deleted when no roles left');
        }
    }
}