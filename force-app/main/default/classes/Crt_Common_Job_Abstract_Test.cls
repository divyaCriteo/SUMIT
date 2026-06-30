/**
 * Test class for Crt_Common_Job_Abstract
 */
@isTest
private class Crt_Common_Job_Abstract_Test {

    private static final String FAKE_CRON_EXPR = '0 0 12 * * ?'; // fake cron

    // Concrete implementation used to instantiate the abstract class
    private class TestJob extends Crt_Common_Job_Abstract implements Schedulable{
        public void execute(SchedulableContext sc) {
            // No-op for testing
        }

        public override String getApexScheduledClassName() {
            return 'TestJob';
        }
    }

    @isTest
    static void startTaskRun_createsTaskAndTaskRun_whenNoExistingTask() {

        
        TestJob job = new TestJob();
        Id jobId = System.schedule(
            'Fake Job',
            FAKE_CRON_EXPR,
            job
        );

        Test.startTest();
        Id taskRunId = job.startTaskRun(jobId);
        Test.stopTest();

        System.assertNotEquals(null, taskRunId, 'Task run should be created');

        List<Crt_Background_Job_Task__c> tasks = [
            SELECT Id FROM Crt_Background_Job_Task__c
            WHERE Crt_Apex_Class_Flow__c = 'TestJob'
        ];
        System.assertEquals(1, tasks.size(), 'One task should be created');

        Crt_Background_Job_Task_Run__c run = [
            SELECT Crt_Job_status__c, Crt_Job_start_date__c
            FROM Crt_Background_Job_Task_Run__c
            WHERE Id = :taskRunId
        ];
        System.assertEquals(Crt_Common_Job_Status.Status.Running.name(), run.Crt_Job_status__c, 'Status should be Running');
        System.assertNotEquals(null, run.Crt_Job_start_date__c, 'Start date should be set');
    }

    @isTest
    static void startTaskRun_reusesExistingTask_whenTaskAlreadyExists() {
        insert new Crt_Background_Job_Task__c(Crt_Apex_Class_Flow__c = 'TestJob');


        
        TestJob job = new TestJob();
        Id jobId = System.schedule(
            'Fake Job',
            FAKE_CRON_EXPR,
            job
        );

        Test.startTest();
        job.startTaskRun(jobId);
        Test.stopTest();

        System.assertEquals(
            1,
            [SELECT COUNT() FROM Crt_Background_Job_Task__c WHERE Crt_Apex_Class_Flow__c = 'TestJob'],
            'No additional task should be created'
        );
    }

    @isTest
    static void getCurrentTaskRunID_returnsIdSetByStartTaskRun() {
        TestJob job = new TestJob();
        Id jobId = System.schedule(
            'Fake Job',
            FAKE_CRON_EXPR,
            job
        );
        Id taskRunId = job.startTaskRun(jobId);

        System.assertEquals(taskRunId, job.getCurrentTaskRunID(), 'Should return the task run ID from startTaskRun');
    }

    @isTest
    static void endTaskRun_updatesStatusAndEndDate_withFinished() {
        TestJob job = new TestJob();
        Id jobId = System.schedule(
            'Fake Job',
            FAKE_CRON_EXPR,
            job
        );
        Id taskRunId = job.startTaskRun(jobId);

        Test.startTest();
        job.endTaskRun(Crt_Common_Job_Status.Status.Finished);
        Test.stopTest();

        Crt_Background_Job_Task_Run__c run = [
            SELECT Crt_Job_status__c, Crt_Job_end_date__c
            FROM Crt_Background_Job_Task_Run__c
            WHERE Id = :taskRunId
        ];
        System.assertEquals(Crt_Common_Job_Status.Status.Finished.name(), run.Crt_Job_status__c, 'Status should be Finished');
        System.assertNotEquals(null, run.Crt_Job_end_date__c, 'End date should be set');
    }

    @isTest
    static void endTaskRun_updatesStatusAndEndDate_withErrorThenFinished() {
        
        Test.startTest();
        TestJob job = new TestJob();
        Id jobId = System.schedule(
            'Fake Job',
            FAKE_CRON_EXPR,
            job
        );
        Id taskRunId = job.startTaskRun(jobId);
        job.endTaskRun(Crt_Common_Job_Status.Status.Error);
        job.endTaskRun(Crt_Common_Job_Status.Status.Finished);
        Test.stopTest();

        Crt_Background_Job_Task_Run__c run = [
            SELECT Crt_Job_status__c, Crt_Job_end_date__c
            FROM Crt_Background_Job_Task_Run__c
            WHERE Id = :taskRunId
        ];
        System.assertEquals(Crt_Common_Job_Status.Status.Error.name(), run.Crt_Job_status__c, 'Status should be Error');
        System.assertNotEquals(null, run.Crt_Job_end_date__c, 'End date should be set');
    }

    @isTest
    static void endTaskRun_updatesStatusToError_whenStatusIsError() {
        TestJob job = new TestJob();
        Id jobId = System.schedule(
            'Fake Job',
            FAKE_CRON_EXPR,
            job
        );
        Id taskRunId = job.startTaskRun(jobId);

        Test.startTest();
        job.endTaskRun(Crt_Common_Job_Status.Status.Error);
        Test.stopTest();

        Crt_Background_Job_Task_Run__c run = [
            SELECT Crt_Job_status__c
            FROM Crt_Background_Job_Task_Run__c
            WHERE Id = :taskRunId
        ];
        System.assertEquals(Crt_Common_Job_Status.Status.Error.name(), run.Crt_Job_status__c, 'Status should be Error');
    }

    @isTest
    static void endTaskRun_doesNotThrow_whenCalledWithoutPriorStart() {
        // endTaskRun catches exceptions internally via Crt_Helper_LogManager.pushError
        TestJob job = new TestJob();

        Test.startTest();
        try {
            job.endTaskRun(Crt_Common_Job_Status.Status.Finished);
        } catch (Exception e) {
            Assert.isTrue(false , 'endTaskRun should handle exceptions internally, not propagate them: ' + e.getMessage());
        }
        Test.stopTest();
    }
}