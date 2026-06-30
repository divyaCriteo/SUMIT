/**
 * @description       : Test Class for Crt_AccountTeamMember_Service
 * @author            : Vasantha Shanmukha(Salesforce)
 * @last modified on  : 25/03/2025
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   25-03-2025   Vasantha Shanmukha (Salesforce)   SF1-973
 * 2.0   16-03-2026   Mallesh G(LTM)   SF1-23781
 * 3.0   19-03-2026   Udai KC (LTM)   SF1-28189
 * 4.0   19-03-2026   Mallesh G(LTM)   SF1-28861
 * 5.0   26-05-2026   Mallesh G(LTM)   SF1-30105
**/
@isTest
public class Crt_AccountTeamMember_ServiceTest {
    
    private static final String ACCOUNTRTDIRECTSERVICE = 'Crt_RT_Account_Direct_Service_Account';
    private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTSERVICE).getRecordTypeId();
    private static final String ACCOUNTRTDIRECTOPERATION = 'Crt_RT_Account_Direct_Operation_Account';
    private static final Id OPERATIONACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTOPERATION).getRecordTypeId();
    
    @TestSetup
    static void setup() {
        // CRT_AUTO_User_Assign_PSG_on_New_User_Creation_EAC runs on User Create when Crt_Job_Function__c
        // matches sales-related values and inserts PermissionSetAssignment. Mixed DML forbids combining
        // that with Account DML in either order. With Job Function Group = Sales User, every valid
        // dependent Job Function triggers the flow, so insert as No Access / No access, then update after
        // non-setup DML (flow is Create-only).
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        List<User> lstuser = new List<User>();
        User oldUser = new User(
            Alias = 'oldusr',
            Email='olduser@test.com',
            EmailEncodingKey='UTF-8',
            LastName='OldUser',
            LanguageLocaleKey='en_US',
            Crt_Job_Function_Group__c = 'No Access',
            Crt_Job_Function__c = 'No access',
            LocaleSidKey='en_US',
            ProfileId = p.Id,
            TimeZoneSidKey='America/Los_Angeles',
            UserName='oldsuser'+System.currentTimeMillis()+'@test.com',
            IsActive = true
        );
        lstuser.add(oldUser);

        User newUser = new User(
            Alias = 'newusr',
            Email='newuser@test.com',
            EmailEncodingKey='UTF-8',
            LastName='NewUser',
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US',
            ProfileId = p.Id,
            Crt_Job_Function_Group__c = 'No Access',
            Crt_Job_Function__c = 'No access',
            TimeZoneSidKey='America/Los_Angeles',
            UserName='newuser'+System.currentTimeMillis()+'@test.com',
            IsActive = true
        );
        lstuser.add(newUser);
        User oldAGUser = new User(
            Alias = 'oldusr',
            Email='olduser@test.com',
            EmailEncodingKey='UTF-8',
            LastName='OldUser',
            LanguageLocaleKey='en_US',
            Crt_Job_Function_Group__c = 'No Access',
            Crt_Job_Function__c = 'No access',
            LocaleSidKey='en_US',
            ProfileId = p.Id,
            TimeZoneSidKey='America/Los_Angeles',
            UserName='oldasolduser'+System.currentTimeMillis()+'@test.com',
            IsActive = true
        );
        lstuser.add(oldAGUser);
        User newAGUser = new User(
            Alias = 'newusr',
            Email='newuser@test.com',
            EmailEncodingKey='UTF-8',
            LastName='NewUser',
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US',
            ProfileId = p.Id,
            Crt_Job_Function_Group__c = 'No Access',
            Crt_Job_Function__c = 'No access',
            TimeZoneSidKey='America/Los_Angeles',
            UserName='newasnewuser'+System.currentTimeMillis()+'@test.com',
            IsActive = true
        );
        lstuser.add(newAGUser);
        insert lstuser;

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
                                            Type = 'Direct Operations Account',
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
                                             Crt_Platform_Account_Type__c='Brand',
                                            ParentId = operationalAccount.Id);
        insert serviceAccount;

        vlocity_cmt__Subscription__c  subrec = new vlocity_cmt__Subscription__c (
        	                                   Name = 'testName',
                                               vlocity_cmt__SubscriptionNumber__c = 'abc',
                                               vlocity_cmt__AccountId__c= operationalAccount.Id,
                                               Crt_Service_Account__c = serviceAccount.Id,
                                               Crt_Integration_Status__c ='Active' );

        Insert subrec;
        // Old user (ended yesterday)
        PriceBook2 pricebk = new PriceBook2(Name = 'CGrowth',
                                            Description = 'This pricebook is dedicated to all CGrowth products & related fees',
                                            IsActive = true
        );
        insert pricebk;
        // Create Contact
        Contact objContact = Crt_Test_Data_Factory.generateContact('test1fb546gh@gmail.com');
        objContact.FirstName = 'Test';
        objContact.LastName = 'User';
        objContact.AccountId = operationalAccount.Id;
        objContact.vlocity_cmt__Status__c = 'Active';
        objContact.OwnerId=oldUser.id;
        insert objContact;
       
        Id cGrowthOpp = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CGrowth_Opportunity').getRecordTypeId();
        Opportunity objOpp = new Opportunity(RecordTypeId = cGrowthOpp,
                                          Name = 'Test Opportunity',
                                          CloseDate = System.today().addDays(10),
                                          Crt_Opportunity_Name_Suffix__c  = 'Loreal',
                                          AccountId = operationalAccount.id,
                                          StageName = 'Prospect Identified',
                                          Crt_Deal_Closed_Date__c = System.today()+10,
                                          OwnerId=oldUser.id);
        
        insert objOpp;
        
        
        // Create Quote
        Id cMaxQuoteRecordTypeId = SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('Crt_RT_CMax_CP').getRecordTypeId();
        Quote objQuote = Crt_Test_Data_Factory.generateQuote(objOpp.Id, pricebk.Id, 'Test Quote Name');
        objQuote.RecordTypeId = cMaxQuoteRecordTypeId;
        objQuote.OwnerId=oldUser.id;
        insert objQuote; 
         
        // Create Contract
        Contract contractToInsert = Crt_Test_Data_Factory.generateContract(operationalAccount.Id, 'Test con');
        contractToInsert.OwnerId=oldUser.id;
        insert contractToInsert;
        
        Order ord = Crt_Test_Data_Factory.generateOrder(String.valueOf(operationalAccount.Id), String.valueOf(pricebk.Id));
        ord.OpportunityId = objOpp.Id;
        ord.ContractId = contractToInsert.Id;
        ord.Status = 'Draft';
        ord.EffectiveDate = Date.today().addMonths(-1);
        ord.EndDate = Date.today().addDays(-4);
        //ord.Crt_Subscription__c=sub.id;
        ord.OwnerId=oldUser.id;
        insert ord;

        oldUser.Crt_Job_Function_Group__c = 'Sales User';
        newUser.Crt_Job_Function_Group__c = 'Sales User';
        oldUser.Crt_Job_Function__c = 'Sales';
        newUser.Crt_Job_Function__c = 'Sales';
        oldAGUser.Crt_Job_Function_Group__c = 'Sales User';
        newAGUser.Crt_Job_Function_Group__c = 'Sales User';
        oldAGUser.Crt_Job_Function__c = 'Account Strategist';
        newAGUser.Crt_Job_Function__c = 'Account Strategist';
        
        System.runAs(new User(Id = UserInfo.getUserId())) {
            update new List<User>{ oldUser, newUser, oldAGUser, newAGUser };
        }
  }
    
    @isTest
    static void testAccountTeamMemberTriggerCreateEvent() {
        
        Account testOperationalAccount = [Select id from Account where RecordTypeId =: OPERATIONACCOUNT Limit 1];
        
        Account testServiceAccount = [Select id from Account where RecordTypeId =: DIRECTSERVICEACCOUNT Limit 1];
        
        User user = [SELECT Id, Email, Crt_Criteo_ID__c FROM User WHERE LastName = 'OldUser' LIMIT 1]; // Get a test user
        AccountTeamMember atm = new AccountTeamMember(
            AccountId = testOperationalAccount.Id,
            UserId = user.Id,
            TeamMemberRole = 'Sales',
            Crt_Record_Type__c ='Crt_RT_Account_Team_Core'
        );
        insert atm;
        System.assertEquals( 1, Crt_AccountTeamMember_Service.createEventsListToPublish.size(), 'There should be one element in the list' );
    }
    
    @isTest
    static void testAccountTeamMemberTriggerDeleteEvent() {
        Test.startTest();
        Account testOperationalAccount = [Select id from Account where RecordTypeId =: OPERATIONACCOUNT Limit 1];
        Account testServiceAccount = [Select id from Account where RecordTypeId =: DIRECTSERVICEACCOUNT Limit 1];
        
        User user = [SELECT Id, Email, Crt_Criteo_ID__c FROM User WHERE LastName = 'OldUser' LIMIT 1]; // Get a test user
        AccountTeamMember atm = new AccountTeamMember(
            AccountId = testOperationalAccount.Id,
            UserId = user.Id,
            TeamMemberRole = 'Sales',
            Crt_Record_Type__c ='Crt_RT_Account_Team_Core'
        );
        insert atm;
        Test.stopTest();
        Delete atm;
        
        System.assertEquals( 1, Crt_AccountTeamMember_Service.deleteEventsListToPublish.size(), 'There should be one element in the list' );
    }

    @isTest
    static void testErrorLogging(){
        Test.startTest();
        Account testOperationalAccount = [Select id from Account where RecordTypeId =: OPERATIONACCOUNT Limit 1];
        testOperationalAccount.Name = null;
        final Map<Id,List<AccountTeamMember>> accountATMRecords = new Map<Id,List<AccountTeamMember>> {
            testOperationalAccount.Id => new List<AccountTeamMember>{new AccountTeamMember()}
        };
        Crt_AccountTeamMember_Service.handleUpdateWithErrorLogging(new List<SObject>{testOperationalAccount}, accountATMRecords, 'testErrorLogging');
        Test.stopTest();
        // Add assertions here to verify the behavior of the error method
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(0, logs.size(), 'No log record should be created');
    }

    @isTest
    static void testDeduplicationForMultipleSubscriptions() {
        Account testOperationalAccount = [Select id from Account where RecordTypeId =: OPERATIONACCOUNT Limit 1];
        Account testServiceAccount = [Select id from Account where RecordTypeId =: DIRECTSERVICEACCOUNT Limit 1];
        
        // Add a second subscription pointing to the exact same Service Account
        vlocity_cmt__Subscription__c subrec2 = new vlocity_cmt__Subscription__c (
            Name = 'testName2',
            vlocity_cmt__SubscriptionNumber__c = 'def',
            vlocity_cmt__AccountId__c= testOperationalAccount.Id,
            Crt_Service_Account__c = testServiceAccount.Id,
            Crt_Integration_Status__c ='Active'
        );
        insert subrec2;
        
        User user = [SELECT Id, Email, Crt_Criteo_ID__c FROM User WHERE LastName = 'NewUser' LIMIT 1];
        AccountTeamMember atm = new AccountTeamMember(
            AccountId = testOperationalAccount.Id,
            UserId = user.Id,
            TeamMemberRole = 'Sales',
            Crt_Record_Type__c ='Crt_RT_Account_Team_Core'
        );
        
        Test.startTest();
        insert atm;
        Test.stopTest();
        
        // Should only be 1 event despite 2 subscriptions
        System.assertEquals(1, Crt_AccountTeamMember_Service.createEventsListToPublish.size(), 'Only 1 create event should be published even with multiple subscriptions to the same Service Account');
    }

    @isTest
    static void testBulkATMDeleteDeduplication() {
        Account testOperationalAccount = [Select id from Account where RecordTypeId =: OPERATIONACCOUNT Limit 1];
        
        User user1 = [SELECT Id FROM User WHERE LastName = 'OldUser' LIMIT 1];
        User user2 = [SELECT Id FROM User WHERE LastName = 'NewUser' LIMIT 1];
        
        // Insert two distinct ATMs for the same account to trigger the bulk scenario
        AccountTeamMember atm1 = new AccountTeamMember(
            AccountId = testOperationalAccount.Id,
            UserId = user1.Id,
            TeamMemberRole = 'Sales',
            Crt_Record_Type__c ='Crt_RT_Account_Team_Core'
        );
        AccountTeamMember atm2 = new AccountTeamMember(
            AccountId = testOperationalAccount.Id,
            UserId = user2.Id,
            TeamMemberRole = 'Account Strategist',
            Crt_Record_Type__c ='Crt_RT_Account_Team_Core'
        );
        insert new List<AccountTeamMember>{atm1, atm2};
        
        Test.startTest();
        // Deleting both should not trigger the 'System.ListException: Duplicate id in list' error on Account
        delete new List<AccountTeamMember>{atm1, atm2};
        Test.stopTest();
        
        // Should collect properly without exceptions. There are 2 distinct users, so we expect 2 events.
        System.assertEquals(2, Crt_AccountTeamMember_Service.deleteEventsListToPublish.size(), '2 events expected: 1 per User/ServiceAccount pair');
    }

}