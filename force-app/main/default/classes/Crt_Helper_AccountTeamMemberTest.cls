/**
 * @description       : Helper Class for Contact Trigger
 * @author            : Sumith(Salesforce)
 * @group             : 
 * Test Class         : Crt_Helper_AccountTeamMemberTest
 * @last modified on  : 26-05-2026
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   25-03-2025   Dinesh Kumar Voonna(Salesforce)   SF1-766
 * 2.0   26-05-2026   Mallesh G(LTM)   SF1-30105
**/
@isTest
public class Crt_Helper_AccountTeamMemberTest {
    private static final String ACCOUNTRTDIRECTSERVICE = 'Crt_RT_Account_Direct_Service_Account';
    private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTSERVICE).getRecordTypeId();
    private static final String ACCOUNTRTDIRECTOPERATION = 'Crt_RT_Account_Direct_Operation_Account';
    private static final Id OPERATIONACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTOPERATION).getRecordTypeId();
    
    @TestSetup
    static void setup() {
        Account operationalAccount = new Account(RecordTypeId = OPERATIONACCOUNT,
                                            Name = 'Operational Account',                                    
                                            Crt_Client_Name__c='TestAccount',
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Type__c = 'Advertiser',
                                            Crt_Client_Sub_type__c = 'Brand',
                                            Crt_Client_Status__c = 'New',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN');
        insert operationalAccount;
        
        Account serviceAccount = new Account(RecordTypeId = DIRECTSERVICEACCOUNT,
                                            Name = 'Service Account',                                    
                                            Crt_Client_Name__c='TestAccount',
                                            Crt_Client_Type__c = 'Advertiser',
                                            Crt_Client_Sub_type__c = 'Brand',
                                            Crt_Client_Status__c = 'New',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN',
                                            Crt_Platform__c = 'Cmax',
                                            Crt_Platform_ID__c = '378542025156714496',
                                            ParentId = operationalAccount.Id);
        insert serviceAccount;
        
        vlocity_cmt__Subscription__c  subrec = new vlocity_cmt__Subscription__c (
        	                                   Name = 'testName',
                                               vlocity_cmt__SubscriptionNumber__c = 'abc',
                                               vlocity_cmt__AccountId__c= operationalAccount.Id,
                                               Crt_Service_Account__c = serviceAccount.Id,
                                               Crt_Integration_Status__c ='Active' );
        
        Insert subrec;
        
        User user = [SELECT Id, Email, Crt_Criteo_ID__c FROM User LIMIT 1]; // Get a test user
        AccountTeamMember atm = new AccountTeamMember(
            AccountId = operationalAccount.Id,
            UserId = user.Id,
            TeamMemberRole = 'Sales'
        );
        insert atm;

    }
    
    @isTest
    static void testGetAccountTeamMemberList() {
        Id opAccId = [Select id from AccountTeamMember Limit 1].Id;
                
        Test.startTest();
        List<AccountTeamMember> teamMembers = Crt_Helper_AccountTeamMember.getAccountTeamMemberList(new List<Id>{opAccId}, 'Create');
        Test.stopTest();
        
        System.assertNotEquals(0, teamMembers.size(), 'The list of AccountTeamMembers should not be empty');
    }

}