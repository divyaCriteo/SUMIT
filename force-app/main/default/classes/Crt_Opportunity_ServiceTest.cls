/**
 * @description       : This class is used to test and cover Crt_Opportunity_Service class
 * @author            :  Pelika gupta(Salesforce)
 * @group             : 
 * @last modified on  : 15-Oct-2024
 * @last modified by  : Pelika gupta(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   15-Oct-2024    Pelika gupta(Salesforce)   Initial Version
 * 2.0   17-Jul-2025 
**/
@isTest
public class Crt_Opportunity_ServiceTest {
	@TestSetup
    static void makeData(){
        Id directAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
        List<Account> accList = new List<Account>();
       
        Account directAccountL1 = new Account(RecordTypeId = directAccount,
                                            Crt_Client_Name__c='DirectAccountL1',
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Type__c = 'Retailer',
                                            Crt_Client_Sub_type__c = 'Retailer',
                                            Crt_Client_Status__c = 'New',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN',
                                            Crt_Account_Level__c = 'L1');
        Insert directAccountL1;

        PriceBook2 pricebk = new PriceBook2(Name = 'CGrowth',
                                            Description = 'This pricebook is dedicated to all CGrowth products & related fees',
                                            IsActive = true
        );
        insert pricebk;
    
    }
    
    @isTest
    static void calclateOpportunityFieldValuesTest() {
        Id cGrowthOpp = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CGrowth_Opportunity').getRecordTypeId();
		Account acct = [Select Id,Name from Account where Crt_Client_Name__c='DirectAccountL1' limit 1];

        Opportunity opp = new Opportunity(RecordTypeId = cGrowthOpp,
                                          Crt_Opportunity_Name_Suffix__c  = 'Loreal',
                                          AccountId = acct.id,
                                          StageName = 'Prospect Identified',
                                          Crt_Deal_Closed_Date__c = System.today()+10
                                          
        
        );
        
        insert opp;
        
        opp.Crt_Opportunity_Name_Suffix__c = 'updatedName';
        update opp;
       
        List<Opportunity> oppRecord = [Select id,Crt_Opportunity_Name_Suffix__c from opportunity ];
        System.Assert.areEqual('updatedName',oppRecord[0].Crt_Opportunity_Name_Suffix__c,'Opportunity is Created and updated');

        
    }
}