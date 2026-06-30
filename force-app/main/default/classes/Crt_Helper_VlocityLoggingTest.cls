@isTest
public without sharing class Crt_Helper_VlocityLoggingTest {
    @isTest
    static void testDebug() {
        Test.startTest();
        Crt_Helper_LogManager.LOGGING_SETTING = Crt_Helper_LogManagerTest.getLoggingConfig(Crt_Helper_LogManager.LEVEL.DEBUG);
        
        Map<String , Object> input = new Map<String , Object>();
        input.put(Crt_Helper_VlocityLogging.STACKTRACE_KEY , 'Test debug message');
        input.put(Crt_Helper_VlocityLogging.COMPONENT_NAME_KEY , 'TestComponent');
        input.put(Crt_Helper_VlocityLogging.RECORD_ID_KEY , 'SUPER_ID_1234');
        input.put(Crt_Helper_VlocityLogging.LOG_LEVEL_KEY , 'DEBUG');

        String method = Crt_Helper_VlocityLogging.LOGGING_METHOD;
        Map<String,Object> args = New Map<String,Object>();
        args.put('input',input);
        args.put('output',null);
        args.put('options',null);
        
        Crt_Helper_VlocityLogging logger = new Crt_Helper_VlocityLogging();
        logger.call(method, args);


        Test.stopTest();
        // Add assertions here to verify the behavior of the debug method
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be created');
        System.assertEquals('DEBUG', logs[0].Crt_Level__c, 'Log level should be DEBUG');
        System.assertEquals('Test debug message', logs[0].Crt_StackTrace__c, 'Log message should match');
        System.assertEquals('TestComponent', logs[0].Crt_Component_Name__c, 'Component name should match');
    }

    @isTest
    static void testInfo() {
        Test.startTest();
        Crt_Helper_LogManager.LOGGING_SETTING = Crt_Helper_LogManagerTest.getLoggingConfig(Crt_Helper_LogManager.LEVEL.DEBUG);
        
        Map<String , Object> input = new Map<String , Object>();
        input.put(Crt_Helper_VlocityLogging.STACKTRACE_KEY , 'Test info message');
        input.put(Crt_Helper_VlocityLogging.COMPONENT_NAME_KEY , 'TestComponent');
        input.put(Crt_Helper_VlocityLogging.RECORD_ID_KEY , 'SUPER_ID_1234');
        input.put(Crt_Helper_VlocityLogging.LOG_LEVEL_KEY , 'INFO');

        String method = Crt_Helper_VlocityLogging.LOGGING_METHOD;
        
        Crt_Helper_VlocityLogging logger = new Crt_Helper_VlocityLogging();
        logger.invokeMethod(method, input, null, null);


        Test.stopTest();
        // Add assertions here to verify the behavior of the debug method
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be created');
    }

    @isTest
    static void testError() {
        Test.startTest();
        Crt_Helper_LogManager.LOGGING_SETTING = Crt_Helper_LogManagerTest.getLoggingConfig(Crt_Helper_LogManager.LEVEL.DEBUG);
        
        Map<String , Object> input = new Map<String , Object>();
        input.put(Crt_Helper_VlocityLogging.STACKTRACE_KEY , 'Test info message');
        input.put(Crt_Helper_VlocityLogging.COMPONENT_NAME_KEY , 'TestComponent');
        input.put(Crt_Helper_VlocityLogging.RECORD_ID_KEY , 'SUPER_ID_1234');
        input.put(Crt_Helper_VlocityLogging.LOG_LEVEL_KEY , 'ERROR');

        String method = Crt_Helper_VlocityLogging.LOGGING_METHOD;
        
        Crt_Helper_VlocityLogging logger = new Crt_Helper_VlocityLogging();
        logger.invokeMethod(method, input, null, null);


        Test.stopTest();
        // Add assertions here to verify the behavior of the debug method
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be created');
    }
}