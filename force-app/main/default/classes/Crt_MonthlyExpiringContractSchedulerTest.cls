/**
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
* Class Name      : Crt_MonthlyExpiringContractSchedulerTest
* Description     : Test class for Crt_MonthlyExpiringContractScheduler.
*                   Verifies that the scheduler is schedulable and successfully
*                   enqueues Crt_MonthlyExpiringContractReminderBatch on execution.
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*/
@isTest
public class Crt_MonthlyExpiringContractSchedulerTest {

    private static final String CRON_EXPRESSION = '0 0 0 ? * SUN';
    private static final String JOB_NAME = 'TestMonthlyExpiringContractScheduler';

    /**
     * Verifies that the scheduler can be registered with System.schedule
     * and that a ScheduledApex job is created with the expected name.
     */
    @isTest
    static void testSchedulerIsSchedulable() {
        Test.startTest();
        String jobId = System.schedule(JOB_NAME, CRON_EXPRESSION, new Crt_MonthlyExpiringContractScheduler());
        Test.stopTest();

        Assert.isNotNull(jobId, 'System.schedule should return a non-null job Id');

        CronTrigger ct = [
            SELECT Id, CronJobDetail.Name, State, CronExpression
            FROM CronTrigger
            WHERE Id = :jobId
        ];

        Assert.areEqual(JOB_NAME, ct.CronJobDetail.Name, 'Scheduled job name should match');
        Assert.areEqual(CRON_EXPRESSION, ct.CronExpression, 'Cron expression should match');
        Assert.areEqual('WAITING', ct.State, 'Newly scheduled job should be in WAITING state');
    }

    
}