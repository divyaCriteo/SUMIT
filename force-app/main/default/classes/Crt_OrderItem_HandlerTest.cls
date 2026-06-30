/**
 * @description       : Test Class for Order Item Trigger 
 * @author            : Vasantha Shanmukha(Salesforce)
 * @group             : 
 * @last modified on  : 29-11-2024
 * @last modified by  : Vasantha Shanmukha(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   29-11-2024   Vasantha Shanmukha(Salesforce)   Initial Version
**/

@isTest
public class Crt_OrderItem_HandlerTest {
    
    @testSetup
    static void setUpData(){ 
        
        PriceBook2 customPricebook = new PriceBook2(Name = 'CGrowth',Description = 'This pricebook is dedicated to all CGrowth products & related fees',IsActive = true);
        Insert customPricebook;
        
        Product2 product = new Product2(Name = 'cGrid-X',ProductCode='100',Family='cGrid', Description='Organic data',vlocity_cmt__Type__c ='Service' , vlocity_cmt__SubType__c='Amount',Crt_SendtoBRIM__c='No',Crt_Is_Billing_Sync__c = false );
        Insert product;
        
        /* Create Standard Pricebook Entry*/
        PricebookEntry pbe = new PricebookEntry(Pricebook2Id =Test.getStandardPricebookId(),Product2Id = product.Id,UnitPrice = 1000,IsActive = true);
        Insert pbe;
        
        /* Create Custom Pricebook Entry*/
        PricebookEntry pbe1 = new PricebookEntry(Pricebook2Id = customPricebook.Id,Product2Id = product.Id,UnitPrice = 1020,IsActive = true);
        Insert pbe1;
        
        Id directOpsAccRecTypeId = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
        Account directOpsAcc   = new Account(RecordTypeId = directOpsAccRecTypeId,
                                                Name = 'Busiess Test',                                    
                                                Crt_Client_Name__c='DirectOpAccount',
                                                Crt_Platform__c = 'CGrowth',
                                                Crt_Client_Type__c = 'Retailer',
                                                Crt_Client_Sub_type__c = 'Retailer',
                                                Crt_Campaign_Currency__c='INR',
                                                Crt_Client_Status__c = 'New',
                                                Website = 'www.test.com',
                                                Crt_Sector__c = '1',
                                                Crt_Vertical__c = '200009',
                                                Crt_Sub_Vertical__c = '159',
                                                Crt_Region__c = 'APAC',
                                                Crt_Country__c = 'IN',
                                                Crt_Account_Level__c = 'L1');
        Insert directOpsAcc;
        Date todayDate = Date.today();
        Order  orderRec = new Order (AccountId  = directOpsAcc.Id,
                                     Status ='Draft',
                                     EffectiveDate = todayDate,
                                     Pricebook2Id=customPricebook.Id);
        Insert orderRec;
        OrderItem  oiRec = new OrderItem (OrderId=orderRec.Id,PricebookEntryId=pbe1.Id, UnitPrice = 1040, Quantity = 1);
        Insert oiRec;
    }
    
    @isTest
    static void orderItemInsertTest() {
        
        Date todayDate = Date.today();
        Order orderRec = [Select Id,Name from Order where EffectiveDate= :todayDate limit 1]; 
        PricebookEntry pbeRec = [Select Id,Name from PricebookEntry where UnitPrice = 1020 limit 1]; 
        OrderItem  oiRec = new OrderItem (OrderId=orderRec.Id,PricebookEntryId=pbeRec.Id, UnitPrice = 1040, Quantity = 1);
        Insert oiRec;
        System.Assert.areEqual(1040,oiRec.UnitPrice,'Order Item is Created');
        
    }
    
    @isTest
    static void orderItemUpdateTest() {
        
        Date todayDate = Date.today();
        Order orderRec = [Select Id,Name from Order where EffectiveDate= :todayDate limit 1]; 
        Product2 prodRec = [Select Id,Name,Crt_Is_Billing_Sync__c from Product2 limit 1];
        prodRec.Crt_Is_Billing_Sync__c = true;
        update prodRec;
        PricebookEntry pbeRec = [Select Id,Name from PricebookEntry where UnitPrice = 1020 limit 1];
        
        OrderItem  oiRec1 = [Select Id,UnitPrice,Crt_Tech_ProductNeedsBillingSync__c from OrderItem limit 1];
        oiRec1.UnitPrice = 1000;
        update oiRec1;
        System.Assert.areEqual(0,oiRec1.Crt_Tech_ProductNeedsBillingSync__c,'Order Item is Updated');
        
    }
    
}