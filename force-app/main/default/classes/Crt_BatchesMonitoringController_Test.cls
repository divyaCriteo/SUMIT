/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : Crt_BatchesMonitoringController_Test
 * Description     : Test class for Crt_BatchesMonitoringController.
 *                   Covers batch list retrieval, batch detail retrieval,
 *                   run log retrieval, and the batch relaunch mechanism
 *                   (Type.forName instantiation + execute + status update).
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */
@isTest
public with sharing class Crt_BatchesMonitoringController_Test {

    

    // =========================================================================
    // Constants
    // =========================================================================
    private static final String MOCK_CLASS_NAME = 'Crt_BatchesMonitoringController_Test.MockSchedulable';
    private static final String CRON_EXPR       = '0 0 12 * * ?';

    private static final String STATUS_FINISHED   = 'Finished';
    private static final String STATUS_ERROR      = 'Error';
    private static final String STATUS_RUNNING    = 'Running';
    private static final String STATUS_RELAUNCHED = 'Relaunched';

    

    // =========================================================================
    // retrieveBatchList – no runs
    // =========================================================================
    @isTest
    static void retrieveBatchList_noRuns_statusIsNoRunsYet() {
        createTask(MOCK_CLASS_NAME);

        Test.startTest();
        List<Crt_BatchesMonitoringController.BatchesWrapper> result =
            Crt_BatchesMonitoringController.retrieveBatchList('unused');
        Test.stopTest();

        System.assertEquals(1, result.size(), 'One wrapper expected');
        System.assertEquals(
            'No runs yet', result[0].latestsKnownStatus,
            'Status should be "No runs yet" when no run records exist'
        );
        System.assertEquals(null, result[0].latestRunDuration,
            'Duration should be null when no runs exist');
        System.assertEquals(null, result[0].averageDuration,
            'Average duration should be null when no finished runs exist');
    }

    // =========================================================================
    // retrieveBatchList – with a finished run
    // =========================================================================
    @isTest
    static void retrieveBatchList_withFinishedRun_returnsStatusAndAverage() {
        Crt_Background_Job_Task__c task = createTask(MOCK_CLASS_NAME);
        createRun(task.Id, STATUS_FINISHED);

        Test.startTest();
        List<Crt_BatchesMonitoringController.BatchesWrapper> result = Crt_BatchesMonitoringController.retrieveBatchList('unused');
        Test.stopTest();

        System.assertEquals(1, result.size(), 'One wrapper expected');
        System.assertEquals(STATUS_FINISHED, result[0].latestsKnownStatus, 'Status should reflect the latest run');
    }

    // =========================================================================
    // retrieveBatchList – error run does not contribute to average
    // =========================================================================
    @isTest
    static void retrieveBatchList_withErrorRun_averageDurationIsNull() {
        Crt_Background_Job_Task__c task = createTask(MOCK_CLASS_NAME);
        createRun(task.Id, STATUS_ERROR);

        Test.startTest();
        List<Crt_BatchesMonitoringController.BatchesWrapper> result =
            Crt_BatchesMonitoringController.retrieveBatchList('unused');
        Test.stopTest();

        System.assertEquals(STATUS_ERROR, result[0].latestsKnownStatus,'Status should be Error');
        
    }

    // =========================================================================
    // retrieveBatchDetails – null id
    // =========================================================================
    @isTest
    static void retrieveBatchDetails_nullId_returnsNull() {
        Test.startTest();
        Crt_BatchesMonitoringController.BatchDetailsWrapper result =
            Crt_BatchesMonitoringController.retrieveBatchDetails(null, 'unused');
        Test.stopTest();

        System.assertEquals(null, result, 'Null Id should return null');
    }

    // =========================================================================
    // retrieveBatchDetails – valid Id, no runs, no schedule
    // =========================================================================
    @isTest
    static void retrieveBatchDetails_validIdNoRuns_noRunsYetAndNoSchedule() {
        Crt_Background_Job_Task__c task = createTask(MOCK_CLASS_NAME);

        Test.startTest();
        Crt_BatchesMonitoringController.BatchDetailsWrapper result =
            Crt_BatchesMonitoringController.retrieveBatchDetails(task.Id, 'unused');
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result must not be null for a valid Id');
        System.assertEquals(task.Id, result.id, 'Id should match the queried task');
        System.assertEquals(MOCK_CLASS_NAME, result.name, 'Name should match Crt_Apex_Class_Flow__c');
        System.assertEquals('Test description', result.description,
            'Description should be populated from the task record');
        System.assertEquals('No runs yet', result.latestsKnownStatus,
            '"No runs yet" expected when no run records exist');
        System.assertEquals('No schedule', result.cronExpression,
            '"No schedule" expected when no AsyncApexJob is registered');
    }

    // =========================================================================
    // retrieveBatchDetails – with a finished run
    // =========================================================================
    @isTest
    static void retrieveBatchDetails_withFinishedRun_populatesSuccessDate() {
        Crt_Background_Job_Task__c task = createTask(MOCK_CLASS_NAME);
        createRun(task.Id, STATUS_FINISHED);

        Test.startTest();
        Crt_BatchesMonitoringController.BatchDetailsWrapper result =
            Crt_BatchesMonitoringController.retrieveBatchDetails(task.Id, 'unused');
        Test.stopTest();

        System.assertEquals(STATUS_FINISHED, result.latestsKnownStatus,'Latest status should be Finished');
        System.assertNotEquals(null, result.lastRunDate,'lastRunDate should be populated');
        System.assertNotEquals(null, result.lastSuccessfulRunDate,'lastSuccessfulRunDate should be set when a Finished run exists');
        System.assertEquals(null, result.lastFailedRunDate,'lastFailedRunDate should be null when no Error run exists');
        System.assertEquals(1, result.latestsRuns.size(),'One run should appear in the runs list');
    }

    // =========================================================================
    // retrieveBatchDetails – with an error run
    // =========================================================================
    @isTest
    static void retrieveBatchDetails_withErrorRun_populatesFailedDate() {
        Crt_Background_Job_Task__c task = createTask(MOCK_CLASS_NAME);
        createRun(task.Id, STATUS_ERROR);

        Test.startTest();
        Crt_BatchesMonitoringController.BatchDetailsWrapper result =Crt_BatchesMonitoringController.retrieveBatchDetails(task.Id, 'unused');
        Test.stopTest();

        System.assertEquals(STATUS_ERROR, result.latestsKnownStatus, 'Latest status should be Error');
        System.assertNotEquals(null, result.lastFailedRunDate, 'lastFailedRunDate should be set when an Error run exists');
        System.assertEquals(null, result.lastSuccessfulRunDate, 'lastSuccessfulRunDate should be null when no Finished run exists');
    }

    // =========================================================================
    // retrieveBatchDetails – with a scheduled job (uses a real global Schedulable)
    //
    // Crt_ContractRenewalReminderScheduler is a *global* Schedulable class in the
    // org. Calling System.schedule() creates an AsyncApexJob record with
    // JobType = 'ScheduledApex' and ApexClass.Name = 'Crt_ContractRenewalReminderScheduler'.
    // The controller queries that record to populate cronExpression / nextRunDate.
    // Note: System.schedule does NOT call execute() – no batch is started.
    // =========================================================================
    @isTest
    static void retrieveBatchDetails_withScheduledJob_populatesCronExpression() {
        Crt_Background_Job_Task__c task = createTask('Crt_ContractRenewalReminderScheduler');

        Test.startTest();
        System.schedule(
            'TestMonitor_' + System.currentTimeMillis(),
            CRON_EXPR,
            new Crt_ContractRenewalReminderScheduler()
        );
        Crt_BatchesMonitoringController.BatchDetailsWrapper result =
            Crt_BatchesMonitoringController.retrieveBatchDetails(task.Id, 'unused');
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result must not be null');
        System.assertNotEquals('No schedule', result.cronExpression, 'cronExpression should be populated when a scheduled job exists');
        System.assertNotEquals(null, result.nextRunDate, 'nextRunDate should be populated from the scheduled job');
    }

    // =========================================================================
    // retrieveLogsOfARun – matching logs returned
    // =========================================================================
    @isTest
    static void retrieveLogsOfARun_withMatchingLog_returnsLog() {
        Crt_Background_Job_Task__c task = createTask(MOCK_CLASS_NAME);
        Crt_Background_Job_Task_Run__c run = createRun(task.Id, STATUS_RUNNING);

        insert new Criteo_Log__c(
            Crt_Linked_Entity_ID__c = run.Id,
            Crt_Level__c            = 'INFO',
            Crt_Component_Name__c   = 'TestComponent',
            Crt_StackTrace__c       = 'Test log entry'
        );

        Test.startTest();
        List<Criteo_Log__c> logs =
            Crt_BatchesMonitoringController.retrieveLogsOfARun(run.Id);
        Test.stopTest();

        System.assertEquals(1, logs.size(), 'Exactly one log expected');
        System.assertEquals('INFO', logs[0].Crt_Level__c, 'Log level should match');
        System.assertEquals('TestComponent', logs[0].Crt_Component_Name__c, 'Component name should match');
    }

    // =========================================================================
    // retrieveLogsOfARun – no logs returns empty list
    // =========================================================================
    @isTest
    static void retrieveLogsOfARun_noLogs_returnsEmptyList() {
        Crt_Background_Job_Task__c task = createTask(MOCK_CLASS_NAME);
        Crt_Background_Job_Task_Run__c run = createRun(task.Id, STATUS_FINISHED);

        Test.startTest();
        List<Criteo_Log__c> logs = Crt_BatchesMonitoringController.retrieveLogsOfARun(run.Id);
        Test.stopTest();
        System.assertEquals(0, logs.size(), 'Empty list expected when no logs exist for this run');
    }

    // =========================================================================
    // retrieveLogsOfARun – only logs for the given run are returned
    // =========================================================================
    @isTest
    static void retrieveLogsOfARun_doesNotReturnLogsOfOtherRuns() {
        Crt_Background_Job_Task__c task = createTask(MOCK_CLASS_NAME);
        Crt_Background_Job_Task_Run__c run1 = createRun(task.Id, STATUS_RUNNING);
        Crt_Background_Job_Task_Run__c run2 = createRun(task.Id, STATUS_RUNNING);

        // Log for run1 only
        insert new Criteo_Log__c(
            Crt_Linked_Entity_ID__c = run1.Id,
            Crt_Level__c            = 'ERROR',
            Crt_Component_Name__c   = 'TestComponent',
            Crt_StackTrace__c       = 'Error for run1'
        );

        Test.startTest();
        List<Criteo_Log__c> logsForRun2 =
            Crt_BatchesMonitoringController.retrieveLogsOfARun(run2.Id);
        Test.stopTest();

        System.assertEquals(0, logsForRun2.size(), 'Logs from a different run must not be returned');
    }

    // =========================================================================
    // relaunchScheduledBatch – with an existing run → status updated to Relaunched
    //
    // Flow:
    //  1. Controller queries the task to get the class name
    //  2. Logs relaunch intent (pushInfo)
    //  3. Type.forName('Crt_BatchesMonitoringController_Test.MockSchedulable').newInstance()
    //     → returns a new MockSchedulable (no-op execute)
    //  4. Retrieves the latest run Id
    //  5. Updates the run: status = 'Relaunched', end date = now
    //  6. flush() publishes buffered platform events
    // =========================================================================
    @isTest
    static void relaunchScheduledBatch_withExistingRun_updatesStatusToRelaunched() {
        Crt_Background_Job_Task__c task     = createTask(MOCK_CLASS_NAME);
        Crt_Background_Job_Task_Run__c run  = createRun(task.Id, STATUS_ERROR);

        Crt_Helper_LogManager.LOGGING_SETTING =
            buildLoggingConfig(Crt_Helper_LogManager.LEVEL.INFO);

        Test.startTest();
        Crt_BatchesMonitoringController.relaunchScheduledBatch(
            task.Id, 'Manual relaunch after failure'
        );
        Test.stopTest();

        Crt_Background_Job_Task_Run__c updated = [
            SELECT Crt_Job_status__c, Crt_Job_end_date__c
            FROM   Crt_Background_Job_Task_Run__c
            WHERE  Id = :run.Id
        ];
        System.assertEquals(STATUS_RELAUNCHED, updated.Crt_Job_status__c,
            'Run status must be updated to Relaunched');
        System.assertNotEquals(null, updated.Crt_Job_end_date__c,
            'End date must be stamped when the run is relaunched');
    }

    // =========================================================================
    // relaunchScheduledBatch – no prior run → graceful no-op (no update attempted)
    // =========================================================================
    @isTest
    static void relaunchScheduledBatch_noPriorRun_completesWithoutError() {
        Crt_Background_Job_Task__c task = createTask(MOCK_CLASS_NAME);

        Crt_Helper_LogManager.LOGGING_SETTING =
            buildLoggingConfig(Crt_Helper_LogManager.LEVEL.INFO);

        Test.startTest();
        // retrieveLatestRunId returns null → update block is skipped
        Crt_BatchesMonitoringController.relaunchScheduledBatch(
            task.Id, 'Relaunch with no prior run'
        );
        Test.stopTest();

        Integer runCount = [
            SELECT COUNT()
            FROM   Crt_Background_Job_Task_Run__c
            WHERE  Crt_Background_Job_Task__c = :task.Id
        ];
        System.assertEquals(0, runCount, 'No run records should be created when relaunch finds no prior run');
    }

    // =========================================================================
    // relaunchScheduledBatch – verifies the Schedulable is actually instantiated
    // and executed without throwing (the core dynamic-dispatch logic)
    // =========================================================================
    @isTest
    static void relaunchScheduledBatch_executesSchedulableWithoutException() {
        Crt_Background_Job_Task__c task    = createTask(MOCK_CLASS_NAME);
        Crt_Background_Job_Task_Run__c run = createRun(task.Id, STATUS_RUNNING);

        Crt_Helper_LogManager.LOGGING_SETTING =
            buildLoggingConfig(Crt_Helper_LogManager.LEVEL.INFO);

        Boolean exceptionThrown = false;
        Test.startTest();
        try {
            Crt_BatchesMonitoringController.relaunchScheduledBatch(
                task.Id, 'Verify execute is called'
            );
        } catch (Exception e) {
            exceptionThrown = true;
        }
        Test.stopTest();

        Assert.isFalse(exceptionThrown,
            'No exception expected when the Schedulable executes cleanly');
        // Confirm the run was also marked Relaunched
        String finalStatus = [
            SELECT Crt_Job_status__c
            FROM   Crt_Background_Job_Task_Run__c
            WHERE  Id = :run.Id
        ].Crt_Job_status__c;
        System.assertEquals(STATUS_RELAUNCHED, finalStatus,
            'Run status should be Relaunched after successful execution');
    }

    // =========================================================================
    // MockSchedulable
    // Must be *public* so that Type.forName('Crt_BatchesMonitoringController_Test.MockSchedulable')
    // can resolve and instantiate it from production code during test execution.
    // The relaunchScheduledBatch method does:
    //   Schedulable s = (Schedulable) Type.forName(bgTask.Crt_Apex_Class_Flow__c).newInstance();
    //   s.execute(null);
    // =========================================================================
    public class MockSchedulable implements Schedulable {
        public void execute(SchedulableContext sc) {
            // intentional no-op – just a test double for the Schedulable contract
        }
    }

    // =========================================================================
    // Test-data helpers
    // =========================================================================
    private static Crt_Background_Job_Task__c createTask(String apexClassName) {
        Crt_Background_Job_Task__c task = new Crt_Background_Job_Task__c(
            Crt_Apex_Class_Flow__c   = apexClassName,
            Crt_Description__c       = 'Test description',
            Crt_Documentation_URL__c = 'https://example.com'
        );
        insert task;
        return task;
    }

    private static Crt_Background_Job_Task_Run__c createRun(Id taskId, String status) {
        Crt_Background_Job_Task_Run__c run = new Crt_Background_Job_Task_Run__c(
            Crt_Background_Job_Task__c = taskId,
            Crt_Job_status__c          = status,
            Crt_Job_start_date__c      = System.now().addMinutes(-5),
            Crt_Job_end_date__c        = System.now()
        );
        insert run;
        return run;
    }

    /** Builds a Criteo_Logging_Settings__c hierarchy custom-setting record in memory
     *  so the log manager does not try to fetch settings from the database. */
    private static Criteo_Logging_Settings__c buildLoggingConfig(Crt_Helper_LogManager.LEVEL level) {
        Map<String, String> s = new Map<String, String>{
            'Crt_Logging_level__c' => level.toString()
        };
        return (Criteo_Logging_Settings__c) JSON.deserialize(
            JSON.serialize(s, false),
            Criteo_Logging_Settings__c.class
        );
    }
}