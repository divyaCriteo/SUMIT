@isTest
public class Crt_PeopleOrganizationUpd_JobTest {
    @isTest
    public static void test(){
        Test.startTest();
        Crt_PeopleOrganizationUpd_Job job = new Crt_PeopleOrganizationUpd_Job();
        String cronExp = '0 0 12 * * ?'; // Example cron expression for noon everyday
        System.schedule('TestJob', cronExp, job);
        
        // Verify that a Queueable job was enqueued
        ID jobId = [SELECT Id FROM AsyncApexJob WHERE JobType = 'ScheduledApex' LIMIT 1].Id;
        System.assertNotEquals(null, jobId, 'The ScheduledApex job was not enqueued.');

    }    
}