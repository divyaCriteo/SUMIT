/**
 * @description       : Test Class for Contract Trigger 
 * @author            : Vasantha Shanmukha(Salesforce)
 * @group             : 
 * @last modified on  : 29-11-2024
 * @last modified by  : Vasantha Shanmukha(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   29-11-2024   Vasantha Shanmukha(Salesforce)   Initial Version
**/

@isTest
public class Crt_Contract_TriggerTest {
    
     @testSetup
    static void setUpData(){ 
    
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
    }
    
     @isTest
    static void contractInsertTest() {
        
        Id contractRecTypeId = SObjectType.Contract.getRecordTypeInfosByDeveloperName().get('Contract').getRecordTypeId();
        Account accRec = [Select Id,Name from Account where Crt_Client_Name__c='TestAccount' limit 1]; 
        Contract  contractRec = new Contract (RecordTypeId = contractRecTypeId,
                                          Name = 'testContract',
                                             AccountId =accRec.Id);
        Insert contractRec;
        System.Assert.areEqual('testContract',contractRec.Name,'Test Contract is Created');
        
    }

}