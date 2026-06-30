/**
 * @description       :  This class is used to test and cover Crt_Criteo_Log_Async_Handler class
 * @author            : Madhu Mundra(Salesforce)
 * @group             : 
 * @last modified on  : 27-05-2025
 * @last modified by  :Sumit Otari(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   27-05-2025   Sumit Otari(Salesforce)   Initial Version
 */ 
@isTest
public class Crt_Criteo_Log_Async_HandlerTest {
	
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
    
    public static Criteo_Logging_Settings__c getLoggingConfig(Crt_Helper_LogManager.LEVEL level){
        Map<String, String> settings = new Map<String, String>();
        settings.put('Crt_Logging_level__c' , level.toString());
        
        String settingsAsAJSON = JSON.serialize(settings,false);

        Criteo_Logging_Settings__c settingsAsARecord  = (Criteo_Logging_Settings__c) JSON.deserialize( settingsAsAJSON, Criteo_Logging_Settings__c.class);
        return settingsAsARecord;
    }
}