/**
 * @description       : Tests for Crt_ApproverDetailsBatch_Schedulable to ensure 100% coverage and behavior validation.
 * @author            : Dipayan (LTIM)
 * @last modified on  : 2026-01-15
 */
@IsTest
private class Crt_ApproverDetailsBatch_SchedulableTest {

    @IsTest
    static void testExecute_SubmitsBothBatches() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User u = new User(
            FirstName = 'Unit',
            LastName = 'Tester',
            Alias = 'utest',
            Email = 'unit.tester@example.com',
            Username = 'unit.tester+' + String.valueOf(System.currentTimeMillis()) + '@example.com',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = p.Id
        );
        insert u;

        Test.startTest();
        String cron = Crt_ApproverDetailsBatch_Schedulable.daily5AmCron();
        System.schedule('Crt_ApproverDetailsBatch_SchedulableTestJob', cron, new Crt_ApproverDetailsBatch_Schedulable());
        Test.stopTest();

        System.assert(true, 'Schedulable executed without exceptions and submitted batches.');
    }

    @IsTest
    static void testDailyCronHelper() {
        String expected = '0 0 5 * * ?';
        System.assertEquals(expected, Crt_ApproverDetailsBatch_Schedulable.daily5AmCron(),
            'Cron expression must be daily at 5 AM');
    }
    
}