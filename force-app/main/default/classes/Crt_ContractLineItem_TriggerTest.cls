/**
 * @description       : Test Class for Contract Line Item Trigger 
 * @author            : Vasantha Shanmukha(Salesforce)
 * @group             : 
 * @last modified on  : 29-11-2024
 * @last modified by  : Vasantha Shanmukha(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   29-11-2024   Vasantha Shanmukha(Salesforce)   Initial Version
**/

@isTest
public class Crt_ContractLineItem_TriggerTest {
    
    @testSetup
    static void setUpData() {
        
        Id businessAccRecTypeId = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Business_Account').getRecordTypeId();
        Account testBusinessAcc   = new Account(RecordTypeId = businessAccRecTypeId,
                                                Name = 'Busiess Test',                                    
                                                Crt_Client_Name__c='TestAccount',
                                                Crt_Platform__c = 'CGrowth',
                                                Crt_Client_Type__c = 'Advertiser',
                                                Crt_Client_Sub_type__c = 'Brand',
                                                Crt_Client_Status__c = 'Prospect',
                                                Website = 'www.test.com',
                                                Crt_Sector__c = '1',
                                                Crt_Vertical__c = '200009',
                                                Crt_Sub_Vertical__c = '159',
                                                Crt_Region__c = 'APAC',
                                                Crt_Country__c = 'IN',
                                                Crt_Account_Level__c = 'L3');
        Insert testBusinessAcc;
        
        PriceBook2 customPricebook = new PriceBook2(Name = 'CGrowth',Description = 'This pricebook is dedicated to all CGrowth products & related fees',IsActive = true);
        Insert customPricebook;
        
        Product2 product = new Product2(Name = 'cGrid-X',ProductCode='100',Family='cGrid', Description='Organic data',vlocity_cmt__Type__c ='Service' , vlocity_cmt__SubType__c='Amount',Crt_SendtoBRIM__c='No' );
        Insert product;
        
        /* Create Standard Pricebook Entry*/
        PricebookEntry pbe = new PricebookEntry(Pricebook2Id =Test.getStandardPricebookId(),Product2Id = product.Id,UnitPrice = 1000,IsActive = true);
        Insert pbe;
        
        /* Create Custom Pricebook Entry*/
        PricebookEntry pbe1 = new PricebookEntry(Pricebook2Id = customPricebook.Id,Product2Id = product.Id,UnitPrice = 1020,IsActive = true);
        Insert pbe1;
        
        ServiceContract serviceContractRec = new ServiceContract  (Name  = 'testContract', AccountId =testBusinessAcc.Id,Pricebook2Id=customPricebook.Id);
        Insert serviceContractRec;
        
        
    }
    
    @isTest
    static void contractLineItemInsertTest() {
        
        ServiceContract serviceContractRec = [Select Id,Name from ServiceContract where Name='testContract' limit 1];
        PricebookEntry pbeRec = [Select Id,Name from PricebookEntry where UnitPrice = 1020 limit 1]; 
        ContractLineItem cliRec = new ContractLineItem(Description  = 'testCLI',ServiceContractId=serviceContractRec.Id, PricebookEntryId=pbeRec.Id, Quantity=1, UnitPrice=1000);
        Insert cliRec;
        System.Assert.areEqual('testCLI',cliRec.Description,'Test Contract Line Item is Created');
        
    }
    
}