/**
 * @description       :  Test class for Crt_AS_User_Details_Batch
 * @author            :  Dipayan Chowdhury(LTIM)
 * @group             : 

 * @last modified on  : 09-01-2026
 * @last modified by  : Dipayan Chowdhury(LTIM)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   09-01-2026   Dipayan Chowdhury(LTIM)           Initial Version
**/
@IsTest
private class Crt_AS_User_Details_BatchTest {

    // Utility to create a User on any available Profile (can't create/rename Profiles in tests)
    private static User createUser(Id profileId, Id roleId, String uname, Id managerId) {
        return new User(
            FirstName = 'Test',
            LastName = 'User',
            Alias = (uname.length() >= 5 ? uname.substring(0,5) : (uname + 'xxxxx').substring(0,5)),
            Email = uname + '@example.com',
            Username = uname + '+' + DateTime.now().getTime() + '@example.com',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = profileId,
            UserRoleId = roleId,
            ManagerId = managerId
        );
    }

    @TestSetup
    static void setupData() {
        // Use any two existing Profiles to create users; the batch start() filter may not return them,
        // but we will directly invoke execute(scope) to exercise logic.
        Profile anyProfile = [SELECT Id, Name FROM Profile WHERE UserType = 'Standard' LIMIT 1];

        UserRole role = new UserRole(Name = 'CR_Test_Role');
        insert role;

        // Manager user
        User manager = createUser(anyProfile.Id, role.Id, 'mgr' + String.valueOf(Crypto.getRandomInteger()), null);
        insert manager;

        // AS user reporting to manager
        User asUser = createUser(anyProfile.Id, role.Id, 'as' + String.valueOf(Crypto.getRandomInteger()), manager.Id);
        insert asUser;
    }

    @IsTest
    static void testExecuteWithScope_InsertsRecords() {
        // Get created users
        List<User> users = [SELECT Id, Username, ManagerId FROM User WHERE Username LIKE 'as%' OR Username LIKE 'mgr%' ORDER BY CreatedDate DESC LIMIT 2];

        // Clear any pre-existing target records to have clean asserts
        delete [SELECT Id FROM Crt_Account_Strategist_FP_N_User_Detail__c];

        // Invoke execute directly with controlled scope containing both users
        Test.startTest();
        Crt_AS_User_Details_Batch b = new Crt_AS_User_Details_Batch();
        b.execute(null, users);
        Test.stopTest();

        // Assert rows created
        List<Crt_Account_Strategist_FP_N_User_Detail__c> inserted = [
            SELECT Id, Name, Crt_UserId__c, Crt_ManagerId__c
            FROM Crt_Account_Strategist_FP_N_User_Detail__c
        ];
        System.assertEquals(2, inserted.size(), 'Two rows expected for two users in scope');

        // Validate field mappings
        Set<String> userIds = new Set<String>();
        Set<String> managerIds = new Set<String>();
        Set<String> labels = new Set<String>();
        for (Crt_Account_Strategist_FP_N_User_Detail__c r : inserted) {
            System.assertNotEquals(null, r.Name, 'Name (from Username) should be set');
            System.assertNotEquals(null, r.Crt_UserId__c, 'Crt_UserId__c should be set');
            userIds.add(r.Crt_UserId__c);
            if (r.Crt_ManagerId__c != null) managerIds.add(r.Crt_ManagerId__c);
            labels.add(r.Name);
        }
        System.assert(!userIds.isEmpty(), 'At least one user id captured');
        System.assert(!labels.isEmpty(), 'At least one label captured');
    }

    @IsTest
    static void testExecuteWithEmptyScope_NoDml() {
        // Ensure no exception with empty scope and no DML performed
        Integer beforeCount = [SELECT COUNT() FROM Crt_Account_Strategist_FP_N_User_Detail__c];
        Test.startTest();
        new Crt_AS_User_Details_Batch().execute(null, new List<User>());
        Test.stopTest();
        Integer afterCount = [SELECT COUNT() FROM Crt_Account_Strategist_FP_N_User_Detail__c];
        System.assertEquals(beforeCount, afterCount, 'No new rows should be inserted for empty scope');
    }

    @IsTest
static void testStartAndFinishCoverage() {

    Test.startTest();
    Database.executeBatch(new Crt_AS_User_Details_Batch(), 200);
    Test.stopTest();

    Integer queueableCount = [
        SELECT COUNT()
        FROM AsyncApexJob
        WHERE JobType = 'Queueable'
    ];

    System.assert(queueableCount > 0,
        'Crt_ApproverDetailQueueable should be enqueued in finish()');
}
}