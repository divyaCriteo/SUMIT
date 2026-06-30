/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and
 *  triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 * 2.0   16-03-2026   Mallesh G(LTM)   SF1-23781
 */

@isTest
public class Crt_AccountTeamMember_HandlerTest {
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
        
        Account testServiceAccount = new Account(RecordTypeId = DIRECTSERVICEACCOUNT,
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
                                            Crt_Platform_Account_Type__c = 'Brand',
                                            ParentId = operationalAccount.Id);
        insert testServiceAccount;
        
		 vlocity_cmt__Subscription__c  subrec = new vlocity_cmt__Subscription__c (
        	                                   Name = 'testName',
                                               vlocity_cmt__SubscriptionNumber__c = 'abc',
                                               vlocity_cmt__AccountId__c= operationalAccount.Id,
                                               Crt_Service_Account__c = testServiceAccount.Id,
                                               Crt_Integration_Status__c ='Active',
                                               vlocity_cmt__Status__c = 'Active' );
        
        Insert subrec;
        
        // Ensure test user does not have bypass integration enabled
        User testUser = [SELECT Id, Crt_Bypass_Integration__c FROM User WHERE Id = :UserInfo.getUserId()];
        if (testUser.Crt_Bypass_Integration__c) {
            testUser.Crt_Bypass_Integration__c = false;
            update testUser;
        }        

    }
   
    
    @isTest
    static void testAccountTeamMemberTriggerCreateEvent() {
        
        Account testOperationalAccount = [Select id from Account where RecordTypeId =: OPERATIONACCOUNT Limit 1];
        System.debug('testOperationalAccount' + testOperationalAccount);
        
        Account testServiceAccount = [Select id from Account where RecordTypeId =: DIRECTSERVICEACCOUNT Limit 1];
        system.debug('testServiceAccount' + testServiceAccount);
        
        User user = [SELECT Id, Email, Crt_Criteo_ID__c FROM User LIMIT 1]; // Get a test user
        system.debug('user'+user);
        AccountTeamMember atm = new AccountTeamMember(
            AccountId = testOperationalAccount.Id,
            UserId = user.Id,
            TeamMemberRole = 'Sales'
        );
        insert atm;
        system.debug('size'+ Crt_AccountTeamMember_Service.createEventsListToPublish.size());
        //System.assertEquals( 1, Crt_AccountTeamMember_Service.createEventsListToPublish.size(), 'There should be one element in the list' );
    }

    
    @isTest
    static void testAccountTeamMemberTriggerDeleteEvent() {
        
        Account testOperationalAccount = [Select id from Account where RecordTypeId =: OPERATIONACCOUNT Limit 1];
        Account testServiceAccount = [Select id from Account where RecordTypeId =: DIRECTSERVICEACCOUNT Limit 1];
        
        User user = [SELECT Id, Email, Crt_Criteo_ID__c FROM User LIMIT 1]; // Get a test user
        AccountTeamMember atm = new AccountTeamMember(
            AccountId = testOperationalAccount.Id,
            UserId = user.Id,
            TeamMemberRole = 'Sales'
        );
        insert atm;
        
        Delete atm;
        
       // System.assertEquals( 1, Crt_AccountTeamMember_Service.deleteEventsListToPublish.size(), 'There should be one element in the list' );
    }

}