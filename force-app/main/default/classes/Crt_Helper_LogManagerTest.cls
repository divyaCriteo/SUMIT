@isTest
public class Crt_Helper_LogManagerTest {

    

    

    @isTest
    static void testDebug() {
        Test.startTest();
        
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(Crt_Helper_LogManager.LEVEL.DEBUG);
        Crt_Helper_LogManager.debug('Test debug message', 'TestComponent', 'SUPER_ID_1234');
        Test.stopTest();
        // Add assertions here to verify the behavior of the debug method
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be created');
        System.assertEquals('DEBUG', logs[0].Crt_Level__c, 'Log level should be DEBUG');
        System.assertEquals('Test debug message', logs[0].Crt_StackTrace__c, 'Log message should match');
        System.assertEquals('TestComponent', logs[0].Crt_Component_Name__c, 'Component name should match');
    }

    @isTest
    static void testError() {
        Test.startTest();
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(Crt_Helper_LogManager.LEVEL.ERROR);
        Crt_Helper_LogManager.error(new TestPurposeException('Test error message'), 'TestComponent', 'SUPER_ID_1234');
        Test.stopTest();
        // Add assertions here to verify the behavior of the error method
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be created');
        System.assertEquals('ERROR', logs[0].Crt_Level__c, 'Log level should be ERROR');
        System.assertEquals('TestComponent', logs[0].Crt_Component_Name__c, 'Component name should match');
    }

    @isTest
    static void testInfo() {
        Test.startTest();
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(Crt_Helper_LogManager.LEVEL.INFO);
        Crt_Helper_LogManager.info('Test info message', 'TestComponent', 'SUPER_ID_1234');
        Test.stopTest();
        // Add assertions here to verify the behavior of the info method
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be created');
        System.assertEquals('INFO', logs[0].Crt_Level__c, 'Log level should be INFO');
        System.assertEquals('Test info message', logs[0].Crt_StackTrace__c, 'Log message should match');
        System.assertEquals('TestComponent', logs[0].Crt_Component_Name__c, 'Component name should match');
    }

    @isTest
    static void testPushDebug() {
        Test.startTest();
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(Crt_Helper_LogManager.LEVEL.DEBUG);
        Crt_Helper_LogManager.pushDebug('Test push debug message', 'TestComponent', 'SUPER_ID_1234');
        Crt_Helper_LogManager.flush();
        Test.stopTest();
        // Add assertions here to verify the behavior of the pushDebug method
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be inserted');
        System.assertEquals('DEBUG', logs[0].Crt_Level__c, 'Log level should be DEBUG');
        System.assertEquals('Test push debug message', logs[0].Crt_StackTrace__c, 'Log message should match');
        System.assertEquals('TestComponent', logs[0].Crt_Component_Name__c, 'Component name should match');
    }

    @isTest
    static void testPushError() {
        Test.startTest();
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(Crt_Helper_LogManager.LEVEL.ERROR);
        Crt_Helper_LogManager.pushError(new TestPurposeException('Test push error message'), 'TestComponent', 'SUPER_ID_1234');
        Crt_Helper_LogManager.flush();
        Test.stopTest();
        // Add assertions here to verify the behavior of the pushError method
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be inserted');
        System.assertEquals('ERROR', logs[0].Crt_Level__c, 'Log level should be ERROR');
        System.assertEquals('TestComponent', logs[0].Crt_Component_Name__c, 'Component name should match');
    }

    @isTest
    static void testPushInfo() {
        Test.startTest();
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(Crt_Helper_LogManager.LEVEL.INFO);
        Crt_Helper_LogManager.pushInfo('Test push info message', 'TestComponent', 'SUPER_ID_1234');
        Crt_Helper_LogManager.flush();
        Test.stopTest();
        // Add assertions here to verify the behavior of the pushInfo method
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be inserted');
        System.assertEquals('INFO', logs[0].Crt_Level__c, 'Log level should be INFO');
        System.assertEquals('Test push info message', logs[0].Crt_StackTrace__c, 'Log message should match');
        System.assertEquals('TestComponent', logs[0].Crt_Component_Name__c, 'Component name should match');
    }

    @isTest
    static void testPushAsync() {
        Test.startTest();
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(Crt_Helper_LogManager.LEVEL.DEBUG);

        Crt_Helper_LogManager.pushCritical('Test push critical message', 'TestComponent', 'SUPER_ID_000');
        Crt_Helper_LogManager.pushCritical(new TestPurposeException('Test push critical exception'), 'TestComponent', 'SUPER_ID_000b');
        Crt_Helper_LogManager.pushDebug('Test push debug message', 'TestComponent', 'SUPER_ID_001');
        Crt_Helper_LogManager.pushError(new TestPurposeException('Test push error message'), 'TestComponent', 'SUPER_ID_002');
        Crt_Helper_LogManager.pushError('Test push error message', 'TestComponent', 'SUPER_ID_003');
        Crt_Helper_LogManager.pushInfo('Test info message', 'TestComponent', 'SUPER_ID_004');
        Crt_Helper_LogManager.flush();
        Test.stopTest();

        Criteo_Log__c criticalLog1 = [SELECT Id, Crt_Level__c, Crt_StackTrace__c FROM Criteo_Log__c WHERE Crt_Level__c = 'CRITICAL' AND Crt_Linked_Entity_ID__c = 'SUPER_ID_000'];
        Criteo_Log__c criticalLog2 = [SELECT Id, Crt_Level__c, Crt_StackTrace__c FROM Criteo_Log__c WHERE Crt_Level__c = 'CRITICAL' AND Crt_Linked_Entity_ID__c = 'SUPER_ID_000b'];
        Criteo_Log__c debugLog    = [SELECT Id, Crt_Level__c, Crt_StackTrace__c FROM Criteo_Log__c WHERE Crt_Level__c = 'DEBUG'];
        Criteo_Log__c errorLog1   = [SELECT Id, Crt_Level__c, Crt_StackTrace__c FROM Criteo_Log__c WHERE Crt_Level__c = 'ERROR' AND Crt_Linked_Entity_ID__c = 'SUPER_ID_002'];
        Criteo_Log__c errorLog2   = [SELECT Id, Crt_Level__c, Crt_StackTrace__c FROM Criteo_Log__c WHERE Crt_Level__c = 'ERROR' AND Crt_Linked_Entity_ID__c = 'SUPER_ID_003'];
        Criteo_Log__c infoLog     = [SELECT Id, Crt_Level__c, Crt_StackTrace__c FROM Criteo_Log__c WHERE Crt_Level__c = 'INFO'];

        Assert.isTrue(criticalLog1.Crt_StackTrace__c.contains('critical'), 'CRITICAL string-message log should contain "critical"');
        Assert.isTrue(criticalLog2.Crt_StackTrace__c.contains('critical'), 'CRITICAL exception log should contain "critical"');
        Assert.isTrue(debugLog.Crt_StackTrace__c.contains('debug'), 'DEBUG log message is incorrect');
        Assert.isTrue(errorLog1.Crt_StackTrace__c.contains('error'), 'ERROR exception log message is incorrect');
        Assert.isTrue(errorLog2.Crt_StackTrace__c.contains('error'), 'ERROR string-message log is incorrect');
        Assert.isTrue(infoLog.Crt_StackTrace__c.contains('info'), 'INFO log message is incorrect');
    }


    @isTest
    static void testNoLogging() {
        Test.startTest();
        Crt_Helper_LogManager.LEVEL levelToApply = Crt_Helper_LogManager.LEVEL.INFO;
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(levelToApply);
        Crt_Helper_LogManager.pushDebug('Test push info message', 'TestComponent', 'SUPER_ID_1234');
        Crt_Helper_LogManager.flush();
        Test.stopTest();
        // Add assertions here to verify the behavior of the pushInfo method
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(0, logs.size(), 'No log record should be inserted because of log level ' + levelToApply + ' for debug log');
    }


    @isTest
    static void testPushDataBaseError() {

        // Call the method under test
        Test.startTest();
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(Crt_Helper_LogManager.LEVEL.ERROR);
        Criteo_Log__c logToInsert = new Criteo_Log__c();
        logToInsert.Crt_Level__c = 'WILL_GENERATE_THE_ERROR';
        List<Criteo_Log__c> listOfLogs = new List<Criteo_Log__c>();
        listOfLogs.add(logToInsert);

        List<Database.SaveResult> drList = Database.insert(listOfLogs , false);
        for(Database.SaveResult loopResult : drList){
            if(!loopResult.isSuccess()){
                Crt_Helper_LogManager.pushDataBaseError(loopResult.getErrors(), 'TestComponent', 'SUPER_ID_1234');
            }
        }
        Crt_Helper_LogManager.flush();
        Test.stopTest();

        // Verify the behavior
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be inserted');

        // Extract error messages from Database.Errors and concatenate
        
        System.assertEquals('ERROR', logs[0].Crt_Level__c, 'Log level should be ERROR');
        System.assertEquals('TestComponent', logs[0].Crt_Component_Name__c, 'Component name should match');
    }


    @isTest
    static void testDatabaseSaveResult() {

        // Call the method under test
        Test.startTest();
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(Crt_Helper_LogManager.LEVEL.ERROR);
        Criteo_Log__c logToInsert = new Criteo_Log__c();
        logToInsert.Crt_Level__c = 'WILL_GENERATE_THE_ERROR';
        List<Criteo_Log__c> listOfLogs = new List<Criteo_Log__c>();
        listOfLogs.add(logToInsert);

        List<Database.SaveResult> drList = Database.insert(listOfLogs , false);
        Crt_Helper_LogManager.logSaveResultErrors(drList, 'TestComponent', 'SUPER_ID_1234');
        Crt_Helper_LogManager.flush();
        Test.stopTest();

        // Verify the behavior
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be inserted');
        System.assertEquals('ERROR', logs[0].Crt_Level__c, 'Log level should be ERROR');
        System.assertEquals('TestComponent', logs[0].Crt_Component_Name__c, 'Component name should match');
    }

    // ── CRITICAL level – direct logging ─────────────────────────────────────────

    @isTest
    static void testCritical_withStringMessage() {
        Test.startTest();
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(Crt_Helper_LogManager.LEVEL.CRITICAL);
        Crt_Helper_LogManager.critical('Test critical message', 'TestComponent', 'SUPER_ID_1234');
        Test.stopTest();

        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be created for CRITICAL');
        System.assertEquals('CRITICAL', logs[0].Crt_Level__c, 'Log level should be CRITICAL');
        System.assertEquals('Test critical message', logs[0].Crt_StackTrace__c, 'Log message should match');
        System.assertEquals('TestComponent', logs[0].Crt_Component_Name__c, 'Component name should match');
    }

    @isTest
    static void testCritical_withException() {
        Test.startTest();
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(Crt_Helper_LogManager.LEVEL.CRITICAL);
        Crt_Helper_LogManager.critical(new TestPurposeException('Critical exception occurred'), 'TestComponent', 'SUPER_ID_1234');
        Test.stopTest();

        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be created for CRITICAL exception');
        System.assertEquals('CRITICAL', logs[0].Crt_Level__c, 'Log level should be CRITICAL');
        Assert.isTrue(logs[0].Crt_StackTrace__c.contains('Critical exception occurred'), 'Stack trace should contain the exception message');
        System.assertEquals('TestComponent', logs[0].Crt_Component_Name__c, 'Component name should match');
    }

    // ── CRITICAL level – buffered logging ────────────────────────────────────────

    @isTest
    static void testPushCritical_withStringMessage() {
        Test.startTest();
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(Crt_Helper_LogManager.LEVEL.CRITICAL);
        Crt_Helper_LogManager.pushCritical('Test push critical message', 'TestComponent', 'SUPER_ID_1234');
        Crt_Helper_LogManager.flush();
        Test.stopTest();

        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be inserted for buffered CRITICAL');
        System.assertEquals('CRITICAL', logs[0].Crt_Level__c, 'Log level should be CRITICAL');
        System.assertEquals('Test push critical message', logs[0].Crt_StackTrace__c, 'Log message should match');
        System.assertEquals('TestComponent', logs[0].Crt_Component_Name__c, 'Component name should match');
    }

    @isTest
    static void testPushCritical_withException() {
        Test.startTest();
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(Crt_Helper_LogManager.LEVEL.CRITICAL);
        Crt_Helper_LogManager.pushCritical(new TestPurposeException('Push critical exception'), 'TestComponent', 'SUPER_ID_1234');
        Crt_Helper_LogManager.flush();
        Test.stopTest();

        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be inserted for buffered CRITICAL exception');
        System.assertEquals('CRITICAL', logs[0].Crt_Level__c, 'Log level should be CRITICAL');
        Assert.isTrue(logs[0].Crt_StackTrace__c.contains('Push critical exception'), 'Stack trace should contain the exception message');
        System.assertEquals('TestComponent', logs[0].Crt_Component_Name__c, 'Component name should match');
    }

    // ── CRITICAL level – threshold filtering ─────────────────────────────────────

    @isTest
    static void testCriticalLevelThreshold_suppressesLowerLevels() {
        Test.startTest();
        // Threshold = CRITICAL (ordinal 0): only CRITICAL passes; ERROR/INFO/DEBUG must be suppressed
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(Crt_Helper_LogManager.LEVEL.CRITICAL);
        Crt_Helper_LogManager.pushCritical('Should be saved', 'TestComponent', 'SUPER_ID_001');
        Crt_Helper_LogManager.pushError('Should be filtered', 'TestComponent', 'SUPER_ID_002');
        Crt_Helper_LogManager.pushInfo('Should be filtered', 'TestComponent', 'SUPER_ID_003');
        Crt_Helper_LogManager.pushDebug('Should be filtered', 'TestComponent', 'SUPER_ID_004');
        Crt_Helper_LogManager.flush();
        Test.stopTest();

        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'Only the CRITICAL log should pass the threshold');
        System.assertEquals('CRITICAL', logs[0].Crt_Level__c, 'The only saved log must be CRITICAL');
    }

    @isTest
    static void testErrorLevelThreshold_includesCritical() {
        Test.startTest();
        // Threshold = ERROR (ordinal 1): CRITICAL (ordinal 0) must also pass because 0 <= 1
        Crt_Helper_LogManager.LOGGING_SETTING = getLoggingConfig(Crt_Helper_LogManager.LEVEL.ERROR);
        Crt_Helper_LogManager.pushCritical('Critical should pass', 'TestComponent', 'SUPER_ID_001');
        Crt_Helper_LogManager.pushError('Error should pass', 'TestComponent', 'SUPER_ID_002');
        Crt_Helper_LogManager.pushInfo('Info should be filtered', 'TestComponent', 'SUPER_ID_003');
        Crt_Helper_LogManager.pushDebug('Debug should be filtered', 'TestComponent', 'SUPER_ID_004');
        Crt_Helper_LogManager.flush();
        Test.stopTest();

        List<Criteo_Log__c> criticalLogs = [SELECT Id, Crt_Level__c FROM Criteo_Log__c WHERE Crt_Level__c = 'CRITICAL'];
        List<Criteo_Log__c> errorLogs    = [SELECT Id, Crt_Level__c FROM Criteo_Log__c WHERE Crt_Level__c = 'ERROR'];
        List<Criteo_Log__c> allLogs      = [SELECT Id, Crt_Level__c FROM Criteo_Log__c];
        System.assertEquals(2, allLogs.size(), 'Only CRITICAL and ERROR logs should be saved');
        System.assertEquals(1, criticalLogs.size(), 'One CRITICAL log should be present');
        System.assertEquals(1, errorLogs.size(), 'One ERROR log should be present');
    }


    public static Criteo_Logging_Settings__c getLoggingConfig(Crt_Helper_LogManager.LEVEL level){
        Map<String, String> settings = new Map<String, String>();
        settings.put('Crt_Logging_level__c' , level.toString());
        
        String settingsAsAJSON = JSON.serialize(settings,false);

        Criteo_Logging_Settings__c settingsAsARecord  = (Criteo_Logging_Settings__c) JSON.deserialize( settingsAsAJSON, Criteo_Logging_Settings__c.class);
        return settingsAsARecord;
    }




    public class TestPurposeException extends Exception{

    }
}