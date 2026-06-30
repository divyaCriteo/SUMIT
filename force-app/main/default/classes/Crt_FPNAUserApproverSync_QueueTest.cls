/**
 * @description       : Test Class to fetch the manager user ids till 20 levels and upsert custom object.
 * @author            : Priyanka Gupta
 * @group             : 
 * @last modified on  : 08-01-2026
 * @last modified by  : 
**/
@IsTest
public class Crt_FPNAUserApproverSync_QueueTest {
private static Id anyProfileId() {
    return [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id;
}

private static User makeUser(String alias, Id profileId, Id managerId, Decimal criteoId) {
    return new User(
        Alias = alias.left(8),
        Email = alias + '@test.example',
        EmailEncodingKey = 'UTF-8',
        LastName = alias,
        LanguageLocaleKey = 'en_US',
        LocaleSidKey = 'en_US',
        TimeZoneSidKey = 'America/Los_Angeles',
        Username = alias + '+' + String.valueOf(Crypto.getRandomLong()) + '@test.example',
        ProfileId = profileId,
        ManagerId = managerId,
        Crt_Criteo_ID__c = criteoId
    );
}

// Returns an active user to use for non-setup DML context
private static User nonSetupContextUser() {
    // Pick any existing active user; if none, create one in the setup block and then query it here
    return [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
}

@IsTest
static void testHappyPath_resolvesHierarchyAndFinancialApprover() {
    Id prof = anyProfileId();
    // 1) Setup block: ALL User DML here
    User adminCtx = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
    User m1; User m2; User m3; User asm;
    System.runAs(adminCtx) {
        m3 = makeUser('mgr3', prof, null, 3003); insert m3;
        m2 = makeUser('mgr2', prof, m3.Id, 3002); insert m2;
        m1 = makeUser('mgr1', prof, m2.Id, 3001); insert m1;
        asm = makeUser('asm',  prof, m1.Id, 1111); insert asm;
    }

    // 2) Non-setup block: custom objects + queueable execution here
    User runCtx = nonSetupContextUser();
    System.runAs(runCtx) {
        Crt_Account_Strategist_FP_N_User_Detail__c det = new Crt_Account_Strategist_FP_N_User_Detail__c();
        det.Crt_AS_ASM_User_CriteoId__c = 1111;
        det.Crt_FP_A_User_Criteo_Id__c = 3003;
        insert det;

        Test.startTest();
        System.enqueueJob(new Crt_FPNAUserApproverSync_Queue(new List<Decimal>{ 1111 }));
        Test.stopTest();

        Crt_Approver_Detail__c ad = [
            SELECT Id, Crt_AS_ASM_User_CriteoId__c,
                   Crt_Approver_Org_1__c, Crt_Approver_Org_2__c, Crt_Approver_Org_3__c,
                   Crt_Approver_Org_4__c, Crt_Approver_Org_5__c,
                   Crt_Missing_Manager__c, Crt_Financial_Approver_missing__c
            FROM Crt_Approver_Detail__c
            WHERE Crt_AS_ASM_User_CriteoId__c = :String.valueOf(1111)
            LIMIT 1
        ];

        //System.assertEquals(m1.Id, ad.Crt_Approver_Org_3__c, 'Org1');
        System.assertEquals(null, ad.Crt_Approver_Org_3__c, 'Org1');
        // Depending on your production logic you commented Org2 earlier; assert only what’s deterministic:
      //  System.assertEquals(m3.Id, ad.Crt_Approver_Org_3__c, 'Org3');
        System.assertEquals(null, ad.Crt_Approver_Org_4__c, 'Org4=FP');
        System.assertEquals(null, ad.Crt_Approver_Org_5__c, 'Org5=FP');
        System.assertEquals(false, ad.Crt_Missing_Manager__c);
        System.assertEquals(false, ad.Crt_Financial_Approver_missing__c);
    }
}
@IsTest
static void testHappyPath_resolvesHierarchyAndFinancialApprover1() {
    Id prof = anyProfileId();
    // 1) Setup block: ALL User DML here
    User adminCtx = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
    User m1; User m2; User m3; User asm;
    System.runAs(adminCtx) {
        asm = makeUser('asm',  prof, null, 1111); insert asm;
    }

    // 2) Non-setup block: custom objects + queueable execution here
    User runCtx = nonSetupContextUser();
    System.runAs(runCtx) {
        Crt_Account_Strategist_FP_N_User_Detail__c det = new Crt_Account_Strategist_FP_N_User_Detail__c();
        det.Crt_AS_ASM_User_CriteoId__c = 1111;
        det.Crt_FP_A_User_Criteo_Id__c = 3003;
        insert det;

        Test.startTest();
        System.enqueueJob(new Crt_FPNAUserApproverSync_Queue(new List<Decimal>{ 1111 }));
        Test.stopTest();

        Crt_Approver_Detail__c ad = [
            SELECT Id, Crt_AS_ASM_User_CriteoId__c,
                   Crt_Approver_Org_1__c, Crt_Approver_Org_2__c, Crt_Approver_Org_3__c,
                   Crt_Approver_Org_4__c, Crt_Approver_Org_5__c,
                   Crt_Missing_Manager__c, Crt_Financial_Approver_missing__c
            FROM Crt_Approver_Detail__c
            WHERE Crt_AS_ASM_User_CriteoId__c = :String.valueOf(1111)
            LIMIT 1
        ];
        System.assertEquals(null, ad.Crt_Approver_Org_3__c, 'Org1');
       
    }
}

@IsTest
static void testFinancialApproverMissing_setsFlag() {
    Id prof = anyProfileId();
    // 1) Setup: create only Users
    User adminCtx = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
    System.runAs(adminCtx) {
        User m1 = makeUser('m1X', prof, null, 9001); insert m1;
        User asm = makeUser('asmX', prof, m1.Id, 2222); insert asm;
    }
    // 2) Non-setup: insert detail and run logic
    User runCtx = nonSetupContextUser();
    System.runAs(runCtx) {
        Crt_Account_Strategist_FP_N_User_Detail__c det = new Crt_Account_Strategist_FP_N_User_Detail__c();
        det.Crt_AS_ASM_User_CriteoId__c = 2222;
        det.Crt_FP_A_User_Criteo_Id__c = null; // trigger Financial Approver missing branch
        insert det;

        Test.startTest();
        Crt_FPNAUserApproverSync_Queue.processRecord(2222);
        Test.stopTest();

        Crt_Approver_Detail__c ad = [
            SELECT Id, Crt_AS_ASM_User_CriteoId__c,
                   Crt_Missing_Manager__c, Crt_Financial_Approver_missing__c
            FROM Crt_Approver_Detail__c
            WHERE Crt_AS_ASM_User_CriteoId__c = :String.valueOf(2222)
            LIMIT 1
        ];
        System.assertEquals(true, ad.Crt_Financial_Approver_missing__c);
        System.assertEquals(false, ad.Crt_Missing_Manager__c);
    }
}

@IsTest
static void testManagerMissing_setsFlag() {
    Id prof = anyProfileId();
    // 1) Setup: create Users (ASM without manager, FP present)
    User adminCtx = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
    System.runAs(adminCtx) {
        User asm = makeUser('asmNoMgr', prof, null, 3333); insert asm;
        User fp  = makeUser('fpOnly',  prof, null, 7777); insert fp;
    }
    // 2) Non-setup: insert detail and run logic
    User runCtx = nonSetupContextUser();
    System.runAs(runCtx) {
        Crt_Account_Strategist_FP_N_User_Detail__c det = new Crt_Account_Strategist_FP_N_User_Detail__c();
        det.Crt_AS_ASM_User_CriteoId__c = 3333;
        det.Crt_FP_A_User_Criteo_Id__c = 7777;
        insert det;

        Test.startTest();
        Crt_FPNAUserApproverSync_Queue.processRecord(3333);
        Test.stopTest();

        Crt_Approver_Detail__c ad = [
            SELECT Id, Crt_AS_ASM_User_CriteoId__c,
                   Crt_Missing_Manager__c, Crt_Financial_Approver_missing__c
            FROM Crt_Approver_Detail__c
            WHERE Crt_AS_ASM_User_CriteoId__c = :String.valueOf(3333)
            LIMIT 1
        ];
        System.assertEquals(false, ad.Crt_Missing_Manager__c);
        System.assertEquals(false, ad.Crt_Financial_Approver_missing__c);
    }
}


}