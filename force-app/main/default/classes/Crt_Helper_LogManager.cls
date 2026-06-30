/**
 * Crt_Helper_LogManager class provides methods for logging messages at four severity levels:
 * CRITICAL, ERROR, INFO, DEBUG (from most to least severe).
 *
 * The active logging threshold is controlled by the Criteo_Logging_Settings__c custom setting
 * field Crt_Logging_level__c. Only logs at or above the configured level are persisted.
 * Severity order: CRITICAL (0) > ERROR (1) > INFO (2) > DEBUG (3).
 *
 * Outside loops Usage:
 *
 * - Use critical() for unrecoverable failures requiring immediate attention.
 * - Use error()    for recoverable errors and exceptions.
 * - Use info()     for key operational milestones.
 * - Use debug()    for diagnostic details.
 * - Use dataBaseError() to log DML errors.
 *
 * Inside loops / batch processes, use the push* variants to buffer logs:
 * - pushCritical()
 * - pushError()
 * - pushInfo()
 * - pushDebug()
 *
 * Don't forget to call flush() to publish/insert buffered logs and clear the list.
 *
 * NO NEED to call flush() in a trigger context — it is called automatically at the end of the trigger.
 * Note: This class uses Criteo_Log__c and the Criteo_Async_Log__e platform event for logging.
 */
public without sharing class Crt_Helper_LogManager {

    private static final List<Criteo_Log__c> LOGS_RECORDS_TO_SAVE_BY_FLUSHING = new List<Criteo_Log__c>();

    private static final List<Criteo_Async_Log__e> LOGS_PLATFORM_EVENTS_TO_PROPAGATE_BY_FLUSHING = new list<Criteo_Async_Log__e>();

    private static final Integer STACKTRACE_MAX_LENGHT = 131072;

    @testVisible
    private static Criteo_Logging_Settings__c LOGGING_SETTING = null;

    private static final LEVEL DEFAULT_LOG_LEVEL = LEVEL.ERROR;
    
    // ── DIRECT LOGGING ──────────────────────────────────────────────────────────
    @AuraEnabled
    public static void critical(String message, String componentWhereErrorOccured, String linkedEntityId){
        Criteo_Async_Log__e log = getAsynPlatformEventLog(LEVEL.CRITICAL, message, componentWhereErrorOccured, linkedEntityId);
        publish(log);
    }

    public static void critical(Exception e, String componentWhereErrorOccured, String linkedEntityId){
        String fullErrorDetails = 'Error Message : ' + e.getMessage() + '\n Error Line Number : ' + e.getLineNumber() + '\n Error Type : ' + e.getTypeName() + '\n StackTrace : ' + e.getStackTraceString();
        Criteo_Async_Log__e log = getAsynPlatformEventLog(LEVEL.CRITICAL, fullErrorDetails, componentWhereErrorOccured, linkedEntityId);
        publish(log);
    }

    @AuraEnabled
    public static void debug(String message, String componentWhereErrorOccured, String linkedEntityId){
        Criteo_Async_Log__e log = getAsynPlatformEventLog(LEVEL.DEBUG, message , componentWhereErrorOccured, linkedEntityId);
        publish(log);
    }

    public static void error(Exception e , String componentWhereErrorOccured, String linkedEntityId){
        String fullErrorDetails = 'Error Message : '+e.getMessage() + '\n Error Line Number : '+e.getLineNumber() + '\n Error Type : '+e.getTypeName() + '\n StackTrace : '+e.getStackTraceString();
        Criteo_Async_Log__e log = getAsynPlatformEventLog(LEVEL.ERROR, fullErrorDetails, componentWhereErrorOccured, linkedEntityId);
        publish(log);
    }

    @AuraEnabled
    public static void error(String error , String componentWhereErrorOccured, String linkedEntityId){
        Criteo_Async_Log__e log = getAsynPlatformEventLog(LEVEL.ERROR, error , componentWhereErrorOccured, linkedEntityId);
        publish(log);
    }
    
    @AuraEnabled
    public static void info(String message , String componentWhereErrorOccured, String linkedEntityId){
        Criteo_Async_Log__e log = getAsynPlatformEventLog(LEVEL.INFO, message , componentWhereErrorOccured, linkedEntityId);
        publish(log);
    }

    public static void dataBaseError(Database.Error[] saveErrors , String componentWhereErrorOccured, String linkedEntityId){
        String errorMessage = generateErrorFromDatabaseError(saveErrors);
        Criteo_Async_Log__e log = getAsynPlatformEventLog(LEVEL.ERROR, errorMessage , componentWhereErrorOccured, linkedEntityId);
        publish(log);
    }

    // ── BUFFERED LOGGING (use inside loops / batch execute methods) ───────────

    public static void pushCritical(String message, String componentWhereErrorOccured, String linkedEntityId){
        Criteo_Async_Log__e log = getAsynPlatformEventLog(LEVEL.CRITICAL, message, componentWhereErrorOccured, linkedEntityId);
        LOGS_PLATFORM_EVENTS_TO_PROPAGATE_BY_FLUSHING.add(log);
    }

    public static void pushCritical(Exception e, String componentWhereErrorOccured, String linkedEntityId){
        String fullErrorDetails = 'Error Message : ' + e.getMessage() + '\n Error Line Number : ' + e.getLineNumber() + '\n Error Type : ' + e.getTypeName() + '\n StackTrace : ' + e.getStackTraceString();
        Criteo_Async_Log__e log = getAsynPlatformEventLog(LEVEL.CRITICAL, fullErrorDetails, componentWhereErrorOccured, linkedEntityId);
        LOGS_PLATFORM_EVENTS_TO_PROPAGATE_BY_FLUSHING.add(log);
    }

    public static void pushDebug(String message, String componentWhereErrorOccured, String linkedEntityId){
        Criteo_Async_Log__e log = getAsynPlatformEventLog(LEVEL.DEBUG, message , componentWhereErrorOccured, linkedEntityId);
        LOGS_PLATFORM_EVENTS_TO_PROPAGATE_BY_FLUSHING.add(log);
    }

    public static void pushError(Exception e , String componentWhereErrorOccured, String linkedEntityId){
        String fullErrorDetails = 'Error Message : '+e.getMessage() + '\n Error Line Number : '+e.getLineNumber() + '\n Error Type : '+e.getTypeName() + '\n StackTrace : '+e.getStackTraceString();
        Criteo_Async_Log__e log = getAsynPlatformEventLog(LEVEL.ERROR, fullErrorDetails , componentWhereErrorOccured, linkedEntityId);
        LOGS_PLATFORM_EVENTS_TO_PROPAGATE_BY_FLUSHING.add(log);
    }

    public static void pushError(String error , String componentWhereErrorOccured, String linkedEntityId){
        Criteo_Async_Log__e log = getAsynPlatformEventLog(LEVEL.ERROR, error , componentWhereErrorOccured, linkedEntityId);
        LOGS_PLATFORM_EVENTS_TO_PROPAGATE_BY_FLUSHING.add(log);
    }
    
    public static void pushInfo(String message , String componentWhereErrorOccured, String linkedEntityId){
        Criteo_Async_Log__e log = getAsynPlatformEventLog(LEVEL.INFO, message , componentWhereErrorOccured, linkedEntityId);
        LOGS_PLATFORM_EVENTS_TO_PROPAGATE_BY_FLUSHING.add(log);
    }


    public static void pushDataBaseError(Database.Error[] saveErrors , String componentWhereErrorOccured, String linkedEntityId){
        String errorMessage = generateErrorFromDatabaseError(saveErrors);
        Criteo_Async_Log__e log = getAsynPlatformEventLog(LEVEL.ERROR, errorMessage , componentWhereErrorOccured, linkedEntityId);
        LOGS_PLATFORM_EVENTS_TO_PROPAGATE_BY_FLUSHING.add(log);
    }

    public static void logSaveResultErrors(List<Database.SaveResult> saveResults, String componentWhereErrorOccured, String linkedEntityId){
        for(Database.SaveResult loopSaveResult : saveResults){
            if(! loopSaveResult.isSuccess()){
                pushDataBaseError(loopSaveResult.getErrors(), componentWhereErrorOccured, linkedEntityId);
            }
        }
    }

    /**This method is used by the Platform event trigger only */
    public static void pushAsyncLogPlatformEvents(List<Criteo_Async_Log__e> platformEventsToPersist){
        for(Criteo_Async_Log__e loopPlatformEvent : platformEventsToPersist){
            LEVEL level = Crt_Helper_LogManager.LEVEL.valueOf(loopPlatformEvent.Crt_Level__c);
            Criteo_Log__c log = getLog(level ,loopPlatformEvent);
            LOGS_RECORDS_TO_SAVE_BY_FLUSHING.add(log);
        }
    }


    private static void save(List<Criteo_Log__c> logsToSave){        
        LEVEL logLevelToApply = getLogLevelToApply();
        Integer OrdinalOflogLevelToApply = logLevelToApply.ordinal();
        // Now construct the list of records to be saved
        List<SOBject> logsToBeSaved = filterListAccordingToLogLevel(logsToSave);
        if(!logsToBeSaved.isEmpty()){
            insert logsToBeSaved;
        }
    }

    
    private static void publish(Criteo_Async_Log__e logsToPublish){
        publish(new List<Criteo_Async_Log__e>{logsToPublish});
    }
    private static void publish(List<Criteo_Async_Log__e> logsToPublish){
        if(Crt_Helper_CommonUtils.isEmptyList(logsToPublish)){
            return;
        }
        LEVEL logLevelToApply = getLogLevelToApply();
        Integer OrdinalOflogLevelToApply = logLevelToApply.ordinal();
        // Now construct the list of records to be saved
        List<SOBject> logsToBePublished = filterListAccordingToLogLevel(logsToPublish);
        if(!logsToBePublished.isEmpty()){
            EventBus.publish(logsToBePublished);
        }
    }

    private static List<SOBject> filterListAccordingToLogLevel(List<SOBject> eventOrRecords){
        List<SOBject> listToReturn = new List<SOBject>();
        LEVEL logLevelToApply = getLogLevelToApply();
        Integer OrdinalOflogLevelToApply = logLevelToApply.ordinal();
        // Now construct the list of records to be considered
        for(SOBject eventOrRecord : eventOrRecords){
            String logLevelValue = (String) eventOrRecord.get('Crt_Level__c');
            LEVEL loopLogLevel = LEVEL.valueOf(logLevelValue);
            if(loopLogLevel.ordinal() <= OrdinalOflogLevelToApply) {
                listToReturn.add(eventOrRecord);
            }
        }
        return listToReturn;
    }

    /**flush method to be used to save all the logs 
     * NO NEED to call it in a trigger context, it will be automaticaly done
    */
    public static void flush(){
        // Propagate platform events
        try{
            publish(LOGS_PLATFORM_EVENTS_TO_PROPAGATE_BY_FLUSHING);
        }catch(Exception e){
            System.debug(e.getMessage());
        }
        finally{
            LOGS_PLATFORM_EVENTS_TO_PROPAGATE_BY_FLUSHING.clear();
        }
        
        
        
        // Save log records
        try{
            save(LOGS_RECORDS_TO_SAVE_BY_FLUSHING);
        }catch(Exception e){
            System.debug(e.getMessage());
        }finally{
            LOGS_RECORDS_TO_SAVE_BY_FLUSHING.clear();
        }

        
    }
    

    private static Criteo_Log__c getLog(LEVEL logLevel ,Criteo_Async_Log__e receivedPlatformEvent){
        Criteo_Log__c logToReturn = new Criteo_Log__c();
        logToReturn.Crt_CreatedByUsername__c = receivedPlatformEvent.Crt_CreatedByUsername__c;
        logToReturn.Crt_StackTrace__c = receivedPlatformEvent.Crt_StackTrace__c != null ? receivedPlatformEvent.Crt_StackTrace__c.abbreviate(STACKTRACE_MAX_LENGHT) : null;
        logToReturn.Crt_Level__c = logLevel.toString();
        logToReturn.Crt_Component_Name__c = receivedPlatformEvent.Crt_Component_Name__c != null? receivedPlatformEvent.Crt_Component_Name__c.abbreviate(255) : null;
        logToReturn.Crt_Linked_Entity_ID__c = receivedPlatformEvent.Crt_Linked_Entity_ID__c;
        return logToReturn;
    }



    private static Criteo_Async_Log__e getAsynPlatformEventLog(LEVEL logLevel ,String message , String componentWhereErrorOccured, String linkedEntityId){
        Criteo_Async_Log__e logPlatformEventToReturn = new Criteo_Async_Log__e();
        logPlatformEventToReturn.Crt_CreatedByUsername__c = UserInfo.getUserName();
        logPlatformEventToReturn.Crt_StackTrace__c = message != null ? message.abbreviate(STACKTRACE_MAX_LENGHT) : null;
        logPlatformEventToReturn.Crt_Level__c = logLevel.toString();
        logPlatformEventToReturn.Crt_Component_Name__c = componentWhereErrorOccured != null? componentWhereErrorOccured.abbreviate(255) : null;
        logPlatformEventToReturn.Crt_Linked_Entity_ID__c = linkedEntityId;
        return logPlatformEventToReturn;
    }


    private static String generateErrorFromDatabaseError(Database.Error[] saveErrors){
        String errorMessage = '';
        for(Database.Error loopSaveResultError : saveErrors){
            errorMessage += 'STATUS CODE: ' + loopSaveResultError.getStatusCode() + ' MESSAGE: ' + loopSaveResultError.getMessage() + '\n';
        }
        return errorMessage;
    }

    private static LEVEL getLogLevelToApply(){
        try{
            Criteo_Logging_Settings__c settings =  getLogSettings();
            String currentLogLevel =  settings.Crt_Logging_level__c;
            return Crt_Helper_LogManager.LEVEL.valueOf(currentLogLevel);
        }catch(System.NoSuchElementException ex){
            // DEFAULT LOG LEVEL
            return DEFAULT_LOG_LEVEL;
        }        
    }


    private static Criteo_Logging_Settings__c getLogSettings(){
        if(LOGGING_SETTING == null){
            LOGGING_SETTING = Criteo_Logging_Settings__c.getInstance();
        }
        return LOGGING_SETTING;
    }
    
    /**
     * Severity levels ordered from most to least critical (ordinal 0 = highest severity).
     * The filtering logic keeps logs whose ordinal is <= the configured threshold ordinal,
     * so setting the threshold to ERROR (1) retains CRITICAL (0) and ERROR (1) but drops INFO/DEBUG.
     */
    public enum LEVEL {
        CRITICAL, ERROR, INFO, DEBUG
    }
}