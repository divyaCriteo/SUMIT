@isTest
public class Crt_Helper_SubscriptionTest {
    
    private static final String ACCOUNTRTDIRECTOPERATION = 'Crt_RT_Account_Direct_Operation_Account';
    private static final Id OPERATIONACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTOPERATION).getRecordTypeId();
    
    @TestSetup 
    static void testDataSetup(){
        Account operationalAccount = new Account(RecordTypeId = OPERATIONACCOUNT,
                                            Name = 'Operational Account',                                    
                                            Crt_Client_Name__c='TestAccount',
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Type__c = 'Advertiser',
                                            Crt_Client_Sub_type__c = 'Brand',
                                            Crt_Client_Status__c = 'Live',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN');
        insert operationalAccount;
        
        User user = [SELECT Id, Email, Crt_Criteo_ID__c FROM User LIMIT 1]; // Get a test user
        AccountTeamMember atm = new AccountTeamMember(
            AccountId = operationalAccount.Id,
            UserId = user.Id,
            TeamMemberRole = 'Sales'
        );
        insert atm;
        
        Contact conRecDOA = new Contact(
                                          AccountId = operationalAccount.Id,
                                          Salutation = 'Ms.',
                                          LastName = 'testLastName1',
                                          FirstName='testFirstName1',
                                          Email='pelika.gupta1@salesforce.com',
            							  vlocity_cmt__Status__c = 'Active');
        Insert conRecDOA;
    }
    
    @isTest
    static void testGetAccountTeamMemberList() {
        Id opAccId = [Select id from Account Limit 1].Id;
                
        Test.startTest();
        List<AccountTeamMember> teamMembers = Crt_Helper_Subscription.getAccountTeamMemberList(new List<Id>{opAccId});
        Test.stopTest();
        
        System.assertNotEquals(0, teamMembers.size(), 'The list of AccountTeamMembers should not be empty');
    }
    
    @isTest
    static void testGetACRList() {
        Id opAccId = [Select id from Account Limit 1].Id;
        Set<String> opAccIdStr= new Set<String>{opAccId};
        List<AccountContactRelation> acrList = [Select id, Roles, Contact.vlocity_cmt__Status__c, Crt_IsActive__c from AccountContactRelation where AccountId =: opAccId];
        
        System.debug(acrList);
        System.debug(acrList[0].Contact.vlocity_cmt__Status__c);
        
        AccountContactRelation actConRelation = new AccountContactRelation();
      
        actConRelation.Id = acrList[0].Id;
      	actConRelation.Roles = 'Bill Contact';
      update actConRelation;
                
        Test.startTest();
        Set<AccountContactRelation> acrListResult = Crt_Helper_Subscription.getACRList(opAccIdStr);
        Test.stopTest();
        
        System.assertNotEquals(0, acrListResult.size(), 'The list of AccountContactRelation should not be empty');
    }

    @IsTest
    static void testGetACRListByAccRT() {
        // given
        Account acc = [Select id, recordtypeId from Account Limit 1];
        List<AccountContactRelation> acrList = [Select id, Roles from AccountContactRelation where AccountId =: acc.Id];
        
        AccountContactRelation actConRelation = new AccountContactRelation();
      
        actConRelation.Id = acrList[0].Id;
      	actConRelation.Roles = 'Bill Contact';
        update actConRelation;

        // when
        Set<AccountContactRelation> result = Crt_Helper_Subscription.getACRListByAccRT(
            new Set<Id>{acc.Id},
            new Set<Id>{acc.recordtypeId}
        );

        // then
        System.assertEquals(1, result.size(), 'Should return one ACR');
        System.assertEquals(actConRelation.Id, result.iterator().next().Id);
    }
}