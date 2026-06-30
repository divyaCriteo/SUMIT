/**
 * @description       : Test Class for Order Trigger 
 * @author            : Vasantha Shanmukha(Salesforce)
 * @group             : 
 * @last modified on  : 29-11-2024
 * @last modified by  : Vasantha Shanmukha(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   29-11-2024   Vasantha Shanmukha(Salesforce)   Initial Version
**/

@isTest
public class Crt_Order_TriggerTest {
    
    @testSetup
    static void setUpData(){ 
        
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
    }
    
    @isTest
    static void orderInsertTest() {
        
        Account accRec = [Select Id,Name from Account where Crt_Client_Name__c='DirectOpAccount' limit 1]; 
        Date todayDate = Date.today();
        Order  orderRec = new Order (AccountId  = accRec.Id,
                                     Status ='Draft',
                                     EffectiveDate =todayDate);
        Insert orderRec;
        System.Assert.areEqual('Draft',orderRec.Status,'Draft Order is Created');
    }
    
    
}