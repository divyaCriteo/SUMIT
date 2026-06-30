@isTest
public class Crt_Helper_FlowLoggingTest {
    @isTest
    public static void testLog(){

        // Setup log level to error
        Crt_Helper_LogManager.LOGGING_SETTING = Crt_Helper_LogManagerTest.getLoggingConfig(Crt_Helper_LogManager.LEVEL.ERROR);

        String erorMessage = 'Error happened in flow';
        String componentName = 'Error happened in flow';
        
        Test.startTest();
        // Build input
        Crt_Helper_FlowLogging.LoggingInformation infos = new Crt_Helper_FlowLogging.LoggingInformation();
        infos.errorMessage = erorMessage;
        infos.flowName = componentName;

        Crt_Helper_FlowLogging.logFlowError(new List<Crt_Helper_FlowLogging.LoggingInformation>{infos});
        Test.stopTest();
        // Verify it logged correctly

        Criteo_Log__c log = [SELECT Id, Crt_Component_Name__c, Crt_StackTrace__c, Crt_Level__c FROM Criteo_Log__c WHERE Crt_Component_Name__c = :componentName];
        
        Assert.areEqual(erorMessage, log.Crt_StackTrace__c, 'The stacktrace should have been recorded correctly');
        Assert.areEqual(Crt_Helper_LogManager.LEVEL.ERROR.toString(), log.Crt_Level__c, 'The level should be error');
    }
}