/**
 * 
 * This Class is for purging the old Log records
 * 
 */
public without sharing class Crt_AutoLogPurgeProcess_Job extends Crt_Common_Job_Abstract implements Database.Batchable<SOBject>, Schedulable , Database.Stateful{

    private static final String COMPONENT_NAME = 'Crt_AutoLogPurgeProcess_Job';
    private Integer processesCount = 0;
    private Integer errorCount = 0;

    public void execute(SchedulableContext context) {
		Database.executeBatch(new Crt_AutoLogPurgeProcess_Job());
	}
    
    
    
    public Database.QueryLocator start(Database.BatchableContext BC) {

        startTaskRun(BC.getJobId());

        Criteo_Logging_Settings__c loggingSettings = Criteo_Logging_Settings__c.getOrgDefaults();
        
        Integer debugRetentionDays = Integer.valueOf(loggingSettings.Crt_Debug_logs_retention__c);
        Integer errorRetentionDays = Integer.valueOf(loggingSettings.Crt_Error_logs_retention__c);
        Integer infoRetentionDays = Integer.valueOf(loggingSettings.Crt_Info_logs_retention__c);
        
        Datetime debugBeforeDate = DateTime.now().addDays(-1 * debugRetentionDays);
        Datetime errorBeforeDate = DateTime.now().addDays(-1 * errorRetentionDays);
        Datetime infoBeforeDate = DateTime.now().addDays(-1 * infoRetentionDays);


        return Database.getQueryLocator([
            SELECT
                Id
            FROM
                Criteo_Log__c
            WHERE
                (Crt_Level__c = :Crt_Helper_LogManager.LEVEL.DEBUG.toString() AND CreatedDate < :debugBeforeDate)
                OR
                (Crt_Level__c = :Crt_Helper_LogManager.LEVEL.ERROR.toString() AND CreatedDate < :errorBeforeDate)
                OR
                (Crt_Level__c = :Crt_Helper_LogManager.LEVEL.INFO.toString() AND CreatedDate < :infoBeforeDate)
        ]);
    }
    
    public void execute(Database.BatchableContext BC, List<Criteo_Log__c> logsToDelete) {
		if(Crt_Helper_CommonUtils.isEmptyList(logsToDelete)){
            return;
        }
        processesCount += logsToDelete.size();
        List<Database.DeleteResult> results = Database.delete(logsToDelete , false);
        
        for(Database.DeleteResult loopResult : results){
            if(!loopResult.isSuccess()){
                errorCount++;
                Crt_Helper_LogManager.pushDataBaseError(loopResult.getErrors(), getApexScheduledClassName(), getCurrentTaskRunID());
            }
        }
	}


    public void finish(Database.BatchableContext bc) {
        Crt_Common_Job_Status.Status status = errorCount > 0 ? Crt_Common_Job_Status.Status.Error : Crt_Common_Job_Status.Status.Finished;
        endTaskRun(status);
        // Flush logs
        String message = 'The Log purge batch finished ';
        message += 'it processed [' + processesCount + '] records ';
        message += 'and error count is [' + errorCount + '] ';
        message += 'check logs for more information of records failing to be deleted';
        Crt_Helper_LogManager.pushInfo(message, getApexScheduledClassName(), getCurrentTaskRunID());
        Crt_Helper_LogManager.flush();
    }

    public override String getApexScheduledClassName() {
        return COMPONENT_NAME;
    }
}