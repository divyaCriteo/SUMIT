public with sharing class Crt_BatchesMonitoringController {

    private static final String COMPONENT_NAME = 'Crt_BatchesMonitoringController';

    private static final String BACKGROUND_JOB_RUN_STATUS_RUNNING = 'Running';
    private static final String BACKGROUND_JOB_RUN_STATUS_SUCCESS = 'Finished';
    private static final String BACKGROUND_JOB_RUN_STATUS_ERROR = 'Error';
    private static final String BACKGROUND_JOB_RUN_STATUS_RELAUNCHED = 'Relaunched';



    @AuraEnabled(cacheable=true)
    public static List<BatchesWrapper> retrieveBatchList(String notUsedInBackendVariable){
        try {
            List<BatchesWrapper> batchesListToReturn = new List<BatchesWrapper>();
            Map<String, Decimal> averageDurationMap = retrieveMapOfBatchNameAndAverageDuration();
            List<Crt_Background_Job_Task__c> batchesList =
                [
                    SELECT
                        Id,
                        Crt_Apex_Class_Flow__c,
                        (SELECT Id, Crt_Job_status__c, Crt_Duration_In_seconds__c FROM Crt_Background_Job_Task_Runs__r ORDER BY CreatedDate DESC LIMIT 1)
                    FROM
                        Crt_Background_Job_Task__c
            ];
            for(Crt_Background_Job_Task__c batch : batchesList){
                BatchesWrapper wrapper = new BatchesWrapper();
                wrapper.id = batch.Id;
                wrapper.name = batch.Crt_Apex_Class_Flow__c;
                wrapper.averageDuration = averageDurationMap.get(batch.Crt_Apex_Class_Flow__c);
                if(! Crt_Helper_CommonUtils.isEmptyList(batch.Crt_Background_Job_Task_Runs__r)){
                    wrapper.latestsKnownStatus = batch.Crt_Background_Job_Task_Runs__r[0].Crt_Job_status__c;
                    wrapper.latestRunDuration = batch.Crt_Background_Job_Task_Runs__r[0].Crt_Duration_In_seconds__c;
                } else {
                    wrapper.latestsKnownStatus = 'No runs yet';
                }
                
                batchesListToReturn.add(wrapper);
            }
            return batchesListToReturn;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }


    @AuraEnabled(cacheable=true)
    public static BatchDetailsWrapper retrieveBatchDetails(Id bakgroundJobTakId, String notUsedInBackendVariable){
        if(String.isBlank(bakgroundJobTakId)){
            return null;
        }
        Crt_Background_Job_Task__c bgTask = retrieveBackgroundTask(bakgroundJobTakId);
        List<AsyncApexJob> scheduledJobs = retrieveScheduledJobForBatch(bgTask);
        BatchDetailsWrapper wrapper = mapInformationToWrapper(bgTask, scheduledJobs);
        return wrapper;
    }

    @AuraEnabled(cacheable=true)
    public static List<Criteo_Log__c> retrieveLogsOfARun(Id backgroundTaskRunId){
        return [
            SELECT
                Id,
                CreatedDate,
                Crt_Level__c,
                Crt_Component_Name__c,
                Crt_StackTrace__c
            FROM
                Criteo_Log__c
            WHERE
                Crt_Linked_Entity_ID__c  = :backgroundTaskRunId
            ORDER BY
                CreatedDate desc
            LIMIT 50
        ];
    }

    
    @AuraEnabled
    public static void relaunchScheduledBatch(Id backgroundTaskId , String justification) {
        try{
            Crt_Background_Job_Task__c bgTask = [SELECT Crt_Apex_Class_Flow__c FROM Crt_Background_Job_Task__c WHERE Id = :backgroundTaskId];
            String messageToLog = 'Relaunch requested for batch id: ' + backgroundTaskId + ' with class name: ' + bgTask.Crt_Apex_Class_Flow__c + ' by user ' + Crt_Helper_User.getCurrentUser().Username + ' with justification: ' + justification;
            Crt_Helper_LogManager.pushInfo(messageToLog, COMPONENT_NAME, backgroundTaskId);

            // Instanciate the class and run it
            Schedulable scheduleInstance = (Schedulable) Type.forName(bgTask.Crt_Apex_Class_Flow__c).newInstance();
            scheduleInstance.execute(null);
            // Update latest run status to "Relaunched"
            Id latestId = retrieveLatestRunId(bgTask.Id);
            if(String.isNotBlank(latestId)){
                update new Crt_Background_Job_Task_Run__c(
                    Id = latestId,
                    Crt_Job_end_date__c = System.now(),
                    Crt_Job_status__c = BACKGROUND_JOB_RUN_STATUS_RELAUNCHED
                );
            }

        }
        catch(Exception e){
            Crt_Helper_LogManager.pushError(e, COMPONENT_NAME, backgroundTaskId);
            throw e;
        }
        finally{
            Crt_Helper_LogManager.flush();
        }
    }


    private static Map<String , Decimal > retrieveMapOfBatchNameAndAverageDuration(){
        Map<String , Decimal> mapToReturn = new Map<String , Decimal>();
        List<AggregateResult> aggregateResults = [
            SELECT
                Crt_Background_Job_Task__r.Crt_Apex_Class_Flow__c name,
                AVG(Crt_Duration_In_seconds__c) averageDuration
            FROM
                Crt_Background_Job_Task_Run__c
            WHERE
                Crt_Job_status__c = :BACKGROUND_JOB_RUN_STATUS_SUCCESS
            GROUP BY
                Crt_Background_Job_Task__r.Crt_Apex_Class_Flow__c
        ];
        for(AggregateResult ar : aggregateResults){
            mapToReturn.put((String) ar.get('name'), (Decimal) ar.get('averageDuration'));
        }
        return mapToReturn;
    }


    private static BatchDetailsWrapper mapInformationToWrapper(Crt_Background_Job_Task__c bgTask , List<AsyncApexJob> scheduledJobs){
        BatchDetailsWrapper wrapper = new BatchDetailsWrapper();
        wrapper.id = bgTask.Id;
        wrapper.name = bgTask.Crt_Apex_Class_Flow__c;
        wrapper.description = bgTask.Crt_Description__c;
        wrapper.documentationURL = bgTask.Crt_Documentation_URL__c;
        
        // Wrap runs information
        if(! Crt_Helper_CommonUtils.isEmptyList(bgTask.Crt_Background_Job_Task_Runs__r)){
            // Full list
            wrapper.latestsRuns = bgTask.Crt_Background_Job_Task_Runs__r;
            // Details of the latest run
            Crt_Background_Job_Task_Run__c latestRun = bgTask.Crt_Background_Job_Task_Runs__r[0];
            wrapper.latestsKnownStatus = latestRun.Crt_Job_status__c;
            wrapper.lastSuccessfulRunDate = retrieveLatestDateOfAStatus(bgTask.Id , BACKGROUND_JOB_RUN_STATUS_SUCCESS);
            wrapper.lastFailedRunDate = retrieveLatestDateOfAStatus(bgTask.Id , BACKGROUND_JOB_RUN_STATUS_ERROR);
            wrapper.lastRunDate = latestRun.CreatedDate;
            wrapper.latestDuration = latestRun.Crt_Job_duration__c;
        } else {
            wrapper.latestsKnownStatus = 'No runs yet';
        }
        // wrap schedule information (if any)
        if(! Crt_Helper_CommonUtils.isEmptyList(scheduledJobs)){
            AsyncApexJob scheduledJob = scheduledJobs[0];
            wrapper.cronExpression = scheduledJob.CronTrigger?.CronExpression;
            wrapper.nextRunDate = scheduledJob.CronTrigger?.NextFireTime;
            // description : if the description is null
            wrapper.description = String.isNotBlank(wrapper.description) ? wrapper.description : scheduledJob.CronTrigger?.Cronjobdetail?.Name;
            
        } else {
            wrapper.cronExpression = 'No schedule';
        }
        return wrapper;
    }

    private static Id retrieveLatestRunId(Id idOfBgJob){
        try{
            return [
                SELECT
                    Id
                FROM
                    Crt_Background_Job_Task_Run__c
                WHERE
                    Crt_Background_Job_Task__c = :idOfBgJob
                ORDER BY
                    CreatedDate DESC
                LIMIT 1
            ].Id;
        }
        catch(QueryException e){
            return null;
        }
    }


    private static DateTime retrieveLatestDateOfAStatus(Id idOfBgJob,String status){
        try{
            return [
                SELECT
                    CreatedDate
                FROM
                    Crt_Background_Job_Task_Run__c
                WHERE
                    Crt_Job_status__c = :status
                    AND
                    Crt_Background_Job_Task__c = :idOfBgJob
                ORDER BY
                    CreatedDate DESC
                LIMIT 1
            ].CreatedDate;
        }
        catch(QueryException e){
            return null;
        }
    }

    private static List<AsyncApexJob> retrieveScheduledJobForBatch(Crt_Background_Job_Task__c bgTask){
        return [
                SELECT
                    ApexClass.Name,
                    CronTrigger.PreviousFireTime,
                    CronTrigger.NextFireTime,
                    Crontrigger.Cronjobdetail.name,
                    CronTrigger.CronExpression
                FROM
                    AsyncApexJob
                WHERE
                    JobType = 'ScheduledApex'
                    AND
                    ApexClass.Name = :bgTask.Crt_Apex_Class_Flow__c
                ORDER BY
                    CreatedDate DESC
        ];
    }

    private static Crt_Background_Job_Task__c retrieveBackgroundTask(Id bakgroundJobTakId){
        try{
            Crt_Background_Job_Task__c bgTask = [
                SELECT
                    Id, 
                    Crt_Apex_Class_Flow__c, 
                    Crt_Description__c,
                    Crt_Documentation_URL__c,
                    
                    (SELECT Id, Crt_Job_status__c, CreatedDate, Crt_Job_duration__c FROM Crt_Background_Job_Task_Runs__r ORDER BY CreatedDate DESC LIMIT 30)
                FROM
                    Crt_Background_Job_Task__c
                WHERE
                    Id = :bakgroundJobTakId
                ];
            return bgTask;
        }
        catch(QueryException e){
            return null;
        }
    }












    

    public class BatchDetailsWrapper{
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public String description;
        @AuraEnabled public String documentationURL;
        @AuraEnabled public String cronExpression;
        @AuraEnabled public String latestsKnownStatus;
        @AuraEnabled public DateTime lastSuccessfulRunDate;
        @AuraEnabled public DateTime lastFailedRunDate;
        @AuraEnabled public DateTime lastRunDate;
        @AuraEnabled public DateTime nextRunDate;
        @AuraEnabled public String latestDuration;
        @AuraEnabled public List<Crt_Background_Job_Task_Run__c> latestsRuns;
    }



    public class BatchesWrapper{
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public String latestsKnownStatus;
        @AuraEnabled public Decimal latestRunDuration;
        @AuraEnabled public Decimal averageDuration;
    }
}