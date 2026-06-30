/**
 * @description       :  Test class for Crt_ApproverDetailQueueable
 * @author            :  Dipayan Chowdhury(LTIM)
 * @group             : 

 * @last modified on  : 09-01-2026
 * @last modified by  : Dipayan Chowdhury(LTIM)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   09-01-2026   Dipayan Chowdhury(LTIM)   		Initial Version
**/
@isTest
public class Crt_ApproverDetailQueueableTest {

    @testSetup
    static void setup() {
        User mgr;
        User sub;
        
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        User l5User =[Select Id, Name from User Where Name like '%Param%'];
        System.runAs(thisUser) {
            // 1. Create a Manager
            mgr = createTestUser('Manager', null);
            insert mgr;
			mgr.ManagerId=l5User.Id;
            update mgr;
            // 2. Create the Subordinate
            sub = createTestUser('Subordinate', mgr.Id);
            insert sub;
        }

        Crt_Account_Strategist_FP_N_User_Detail__c strat = new Crt_Account_Strategist_FP_N_User_Detail__c(
            Crt_Flag__c = true,
            Crt_UserId__c = sub.Id
        );
        insert strat;
    }

    static User createTestUser(String alias, Id managerId) {
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1];
        return new User(
            Alias = alias.left(8),
            Email = alias + '@testtarget.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Testing',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = alias + System.currentTimeMillis() + '@test.com',
            ManagerId = managerId
        );
    }

    @isTest
    static void testProcessStandardStart() {
        Test.startTest();
        System.enqueueJob(new Crt_ApproverDetailQueueable());
        Test.stopTest();
        
        Crt_Account_Strategist_FP_N_User_Detail__c result = [SELECT Id FROM Crt_Account_Strategist_FP_N_User_Detail__c LIMIT 1];
        Assert.isNotNull(result.Id);
    }

    @isTest
    static void testMidSearchRecursion() {
        Crt_Account_Strategist_FP_N_User_Detail__c strat = [SELECT Id, Crt_UserId__c FROM Crt_Account_Strategist_FP_N_User_Detail__c LIMIT 1];
        List<Id> mockChain = new List<Id>{UserInfo.getUserId()};
        
        Test.startTest();
        Crt_ApproverDetailQueueable rehopJob = new Crt_ApproverDetailQueueable(strat.Id, strat.Crt_UserId__c, mockChain);
        System.enqueueJob(rehopJob);
        Test.stopTest();
    }

    @isTest
    static void testNoHierarchyFound() {
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        System.runAs(thisUser) {
            User loneUser = createTestUser('Lone', null);
            insert loneUser;
            
            Crt_Account_Strategist_FP_N_User_Detail__c strat = [SELECT Id FROM Crt_Account_Strategist_FP_N_User_Detail__c LIMIT 1];
            strat.Crt_UserId__c = loneUser.Id;
            update strat;

            Test.startTest();
            System.enqueueJob(new Crt_ApproverDetailQueueable());
            Test.stopTest();
        }
    }

    @isTest
    static void testEmptyQueryCoverage() {
        Crt_Account_Strategist_FP_N_User_Detail__c strat = [SELECT Id FROM Crt_Account_Strategist_FP_N_User_Detail__c LIMIT 1];
        strat.Crt_Flag__c = false;
        update strat;

        Test.startTest();
        System.enqueueJob(new Crt_ApproverDetailQueueable());
        Test.stopTest();
    }

    @isTest
    static void testMissingManagerBranch_UpdatesExistingApproverDetailAndNullsOrgs() {
        // Arrange: make strategist user be one with no manager to force the branch
        // Get an existing strategist detail record from setup
        Crt_Account_Strategist_FP_N_User_Detail__c strat = [SELECT Id, Crt_UserId__c, Crt_Flag__c FROM Crt_Account_Strategist_FP_N_User_Detail__c LIMIT 1];

        // Create a user with no manager
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        User loneUser;
        System.runAs(thisUser) {
            loneUser = createTestUser('NoMgrUser', null);
            insert loneUser;
        }

        // Update strategist record to point to user with no manager and set flag true to be picked up
        strat.Crt_UserId__c = loneUser.Id;
        strat.Crt_Flag__c = true;
        update strat;

        // Seed an existing Crt_Approver_Detail__c so the code path updates (not inserts)
        Crt_Approver_Detail__c existing = new Crt_Approver_Detail__c(
            Crt_User_Name__c = loneUser.Id,
            Crt_Missing_Manager__c = false,
            Crt_Approver_Org_1__c = loneUser.Id,
            Crt_Approver_Org_2__c = loneUser.Id,
            Crt_Approver_Org_3__c = loneUser.Id,
            Crt_Approver_Org_4__c = loneUser.Id,
            Crt_Approver_Org_5__c = loneUser.Id,
            Crt_User_Type__c='Commercial'
        );
        insert existing;

        // Act: enqueue the job with default constructor so it reads the latest strat record
        Test.startTest();
        System.enqueueJob(new Crt_ApproverDetailQueueable());
        Test.stopTest();

        // Assert: the existing approver detail should be updated, missing manager true and all orgs nulled
        Crt_Approver_Detail__c updated = [
            SELECT Id, Crt_User_Name__c, Crt_Missing_Manager__c,
                   Crt_Approver_Org_1__c, Crt_Approver_Org_2__c, Crt_Approver_Org_3__c,
                   Crt_Approver_Org_4__c, Crt_Approver_Org_5__c
            FROM Crt_Approver_Detail__c
            WHERE Id = :existing.Id
            LIMIT 1
        ];

        System.assertEquals(loneUser.Id, updated.Crt_User_Name__c, 'User reference should remain the strategist user');
        System.assertEquals(true, updated.Crt_Missing_Manager__c, 'Missing manager must be true when ManagerId is null');
        System.assertEquals(null, updated.Crt_Approver_Org_1__c, 'Org 1 should be nulled');
        System.assertEquals(null, updated.Crt_Approver_Org_2__c, 'Org 2 should be nulled');
        System.assertEquals(null, updated.Crt_Approver_Org_3__c, 'Org 3 should be nulled');
        System.assertEquals(null, updated.Crt_Approver_Org_4__c, 'Org 4 should be nulled');
        System.assertEquals(null, updated.Crt_Approver_Org_5__c, 'Org 5 should be nulled');
    }
}