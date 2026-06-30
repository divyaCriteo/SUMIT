@isTest
public with sharing class Crt_AutoLogPurgeProcess_JobTest {

    // Log retention days
    private static final Integer INFO_RETENTION_DAYS = 5;
    private static final Integer DEBUG_RETENTION_DAYS = 2;
    private static final Integer ERROR_RETENTION_DAYS = 10;
    
    
    // Debug
    private static final String TODELETE_DEBUG_NAME = 'TODELETE_DEBUG_NAME';
    private static final String TOKEEP_DEBUG_NAME = 'TOKEEP_DEBUG_NAME';


    // 
    private static final String TODELETE_INFO_NAME = 'TODELETE_INFO_NAME';
    private static final String TOKEEP_INFO_NAME = 'TOKEEP_INFO_NAME';


    @TestSetup
    static void makeData(){
        Test.startTest();
        // Custom settings
        Criteo_Logging_Settings__c loggingSettings = Criteo_Logging_Settings__c.getOrgDefaults();
        loggingSettings.Crt_Debug_logs_retention__c = DEBUG_RETENTION_DAYS;
        loggingSettings.Crt_Info_logs_retention__c = INFO_RETENTION_DAYS;
        loggingSettings.Crt_Error_logs_retention__c = ERROR_RETENTION_DAYS;
        loggingSettings.Crt_Logging_level__c = Crt_Helper_LogManager.LEVEL.DEBUG.toString();
        upsert loggingSettings;

        // DEBUG
        Crt_Helper_LogManager.debug('my message', 'IN_TEST' , TODELETE_DEBUG_NAME);
        Crt_Helper_LogManager.debug('my message', 'IN_TEST' , TOKEEP_DEBUG_NAME);

        // INFO
        Crt_Helper_LogManager.debug('my message', 'IN_TEST' , TODELETE_INFO_NAME);
        Crt_Helper_LogManager.debug('my message', 'IN_TEST' , TOKEEP_INFO_NAME);

        Test.stopTest();
        Criteo_Log__c debugToDelete = [Select Id FROM Criteo_Log__c WHERE Crt_Linked_Entity_ID__c = :TODELETE_DEBUG_NAME];
        Criteo_Log__c infoToDelete = [Select Id FROM Criteo_Log__c WHERE Crt_Linked_Entity_ID__c = :TODELETE_INFO_NAME];

        
        Test.setCreatedDate(debugToDelete.Id, Datetime.now().addDays(-1 * (DEBUG_RETENTION_DAYS + 1)));
        Test.setCreatedDate(infoToDelete.Id, Datetime.now().addDays(-1 * (INFO_RETENTION_DAYS + 1)));

       
    }


    @IsTest
    static void testBatchable() {
        
        Test.startTest();
		Database.executeBatch(new Crt_AutoLogPurgeProcess_Job());
        Test.stopTest();

        // debug
        List<Criteo_Log__c> debugToDelete = [SELECT Id FROM Criteo_Log__c WHERE Crt_Linked_Entity_ID__c =:TODELETE_DEBUG_NAME];
        List<Criteo_Log__c> debugToKeep = [SELECT Id FROM Criteo_Log__c WHERE Crt_Linked_Entity_ID__c =:TOKEEP_DEBUG_NAME];

        // Info
        List<Criteo_Log__c> infoToDelete = [SELECT Id FROM Criteo_Log__c WHERE Crt_Linked_Entity_ID__c =:TODELETE_INFO_NAME];
        List<Criteo_Log__c> infoToKeep = [SELECT Id FROM Criteo_Log__c WHERE Crt_Linked_Entity_ID__c =:TOKEEP_INFO_NAME];

        // Also, we write an INFO log for admins to check the result of the batch. Check it:
        Criteo_Log__c infoLogForAdmins = [SELECT Id , Crt_StackTrace__c FROM Criteo_Log__c WHERE Crt_Linked_Entity_ID__c =null AND Crt_Level__c =:Crt_Helper_LogManager.LEVEL.INFO.toString()];
        

        // Verify
        Assert.areEqual(0, debugToDelete.size(), 'Should have been deleted');
        Assert.areEqual(1,debugToKeep.size(),  'Should NOT have been deleted');
        Assert.areEqual(0,infoToDelete.size(),'Should have been deleted');
        Assert.areEqual(1,infoToKeep.size(), 'Should NOT have been deleted');

        // Verify final log
        Assert.isTrue(infoLogForAdmins.Crt_StackTrace__c?.contains('it processed [2] records'), 'The log should indicate it has processed 2 records');
    }

    @IsTest
    static void testEmpty() {
        String logIdentifier = 'Should not be deleted';
        
        // We want to test empty list of logs to delete
        Test.startTest();
        // Delete everything
        delete [SELECT Id FROM Criteo_Log__c];
        Crt_Helper_LogManager.debug('my message', logIdentifier ,'ds');

        // Invoke clean process
        Schedulable sch = new Crt_AutoLogPurgeProcess_Job();
        sch.execute(null);
        Test.stopTest();

        List<Criteo_Log__c> onlyLog = [SELECT Id FROM Criteo_Log__c WHERE Crt_Component_Name__c = :logIdentifier];
        
        // the only log added as debug should remain
        Assert.areEqual(1, onlyLog.size(), 'The log should have remain since it is too recent to be deleted by the process');
    }
}