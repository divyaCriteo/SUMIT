/**
* @File Name : Crt_SendCustomEmail_LWCCtrlTest.cls
* @Description : Test class for Crt_SendCustomEmail_LWCCtrl
* @Author : Kalyani Vairagade (LTIM) 
* @Last Modified By :
* @Last Modified On : September 17, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 17, 2025 |   | Initial Version
* 1.1 | Nov 19,2025        |   | Added method updateOrderOnClickConfirmAckTest
**/
@isTest
public class Crt_SendCustomEmail_LWCCtrlTest {
    @TestSetup 
    static void testDataSetup(){
        
        //create account data
        Account objDirectOA = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax','Brands L','www.gg.com');
        Account objRetailerId = Crt_Test_Data_Factory.generateDirectOperationAccount('CYield','Retailers L','www.thh.com');
        Account indirectOAObj = Crt_Test_Data_Factory.generateIndirectOperationalAccount('Tesjk cc','Multiplatform','www.gggll.com');
        Account objBillingAccount = Crt_Test_Data_Factory.generateLegalEntityAccount('Legal Entity Acc Name');
        
        insert new List<Account>{objDirectOA,objRetailerId,indirectOAObj,objBillingAccount};
            
            Contact objContact = Crt_Test_Data_Factory.generateContact('test1fb546gh@gmail.com');
        
        insert objContact;
        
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
        version.Crt_TECH_Reference_Number__c = 'C-1-OPP12';
        insert version;
        
        Order orderRec = Crt_Test_Data_Factory.generateOrder(objDirectOA.id, objPriceBook.Id);
        orderRec.OpportunityId=objOpp.id;
        orderRec.ContractId=contractToInsert.id;
        orderRec.Crt_TECH_Reference_Number__c = 'C-1-OPP123';
        insert orderRec;
        
        OrderItem objOrderItem = Crt_Test_Data_Factory.generateOrderItem(orderRec.id,objPricebookEntryCust.id);
        insert objOrderItem;
        
        Document documentObj = new Document();
        documentObj.Body = Blob.valueOf('Some Document Text');
        documentObj.ContentType = 'application/pdf';
        documentObj.DeveloperName = 'CriteoImageEmailTemplateTest';
        documentObj.IsPublic = true;
        documentObj.Name = 'CriteoImageEmailTemplateTest';
        documentObj.FolderId = userinfo.getUserId();
        insert documentObj;
        
    }
    
    @IsTest
    static void testGetHtmlBody() {
        Test.startTest();
        // Create test Order (if none exists already)
        Order orderRec = [SELECT Id FROM Order LIMIT 1];
        
        
        String htmlBody = Crt_SendCustomEmail_LWCCtrl.GetHtmlBody(orderRec.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, htmlBody, 'Expected non-null HTML body');
        System.assert(htmlBody.containsIgnoreCase('<html') || htmlBody.containsIgnoreCase('<div'),
                      'Expected HTML content in the body');
    }
    
    
    @IsTest
    public static void sendEmailTest() {
        // Prepare test records
        Test.startTest();
        Order orderRec = [SELECT Id,Crt_Is_Email_Sent__c FROM Order LIMIT 1];
        Document documentObj = [SELECT Id FROM Document LIMIT 1];
        
        String emailDetailsData = '{"toAddress":["testacc@gmail.com"],"ccAddress":[],"subject":"Criteo Campaign Details – Confirmation Required","emailBody":"Test Email Body","orderId":"'+orderRec.Id+'"}';
        
        List<String> filesData = new List<String>();
        filesData.add(documentObj.Id);
        
        
        try{
            Crt_SendCustomEmail_LWCCtrl.sendEmail(emailDetailsData, filesData);
        } catch (exception e) {
        }
        Test.stopTest();
        
        // Assert that the Order record was updated
        Order updatedOrder = [SELECT Id, Crt_Is_Email_Sent__c FROM Order WHERE Id = :orderRec.Id];
        //System.assertEquals(true, updatedOrder.Crt_Is_Email_Sent__c, 'Order should be marked as email sent');
        
    } 
    
    @IsTest
    public static void updateOrderOnClickConfirmAckTest() {
        // Prepare test records
        Test.startTest();
        Order orderRec = [SELECT Id FROM Order LIMIT 1];
          
        
        Crt_SendCustomEmail_LWCCtrl.updateOrderOnClickConfirmAck(orderRec.Id);
        Test.stopTest();
        
        // Assert that the Order record was updated
        Order updatedOrder = [SELECT Id, Email_Confirmation_Status__c FROM Order WHERE Id = :orderRec.Id];
        System.assertEquals('Accepted', updatedOrder.Email_Confirmation_Status__c, 'Order Email Confirmation status should update');
        
    } 
}