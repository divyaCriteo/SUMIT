@isTest
public with sharing class Crt_DNB_Monitoring_QueueTest {
    
    @IsTest
    static void testExecute_withSufficientLimits() {
        Test.setMock(HttpCalloutMock.class, new MonitoringMock(true));
        Crt_Helper_LogManager.LOGGING_SETTING = Crt_Helper_LogManagerTest.getLoggingConfig(Crt_Helper_LogManager.LEVEL.DEBUG);

        Test.startTest();
        Map<String, Crt_DNB_Monitoring_Queue.API_ACTION> dunsMap = new Map<String, Crt_DNB_Monitoring_Queue.API_ACTION>{
            '123456789'=> Crt_DNB_Monitoring_Queue.API_ACTION.ADD,
            '987654321'=> Crt_DNB_Monitoring_Queue.API_ACTION.REMOVE
        };
        System.enqueueJob(new Crt_DNB_Monitoring_Queue(dunsMap));
        Test.stopTest();

        List<Criteo_Log__c> logs = [SELECT Id FROM Criteo_Log__c];
        Assert.isFalse(logs.isEmpty());
    }

    @IsTest
    static void testExecute_exceedsHttpLimit() {
        Test.setMock(HttpCalloutMock.class, new MonitoringMock(true));
        Crt_Helper_LogManager.LOGGING_SETTING = Crt_Helper_LogManagerTest.getLoggingConfig(Crt_Helper_LogManager.LEVEL.DEBUG);
        Map<String, Crt_DNB_Monitoring_Queue.API_ACTION> dunsMap = new Map<String, Crt_DNB_Monitoring_Queue.API_ACTION>();
        for (Integer i = 0; i < 50; i++) {
            dunsMap.put(String.valueOf(100000000 + i), Crt_DNB_Monitoring_Queue.API_ACTION.ADD);
        }

        Test.startTest();
        System.enqueueJob(new Crt_DNB_Monitoring_Queue(dunsMap));
        Test.stopTest();
         List<Criteo_Log__c> logs = [SELECT Id FROM Criteo_Log__c];
        Assert.isFalse(logs.isEmpty());
    }

    public class MonitoringMock implements HttpCalloutMock {
        private Boolean succeed;
        public MonitoringMock(Boolean succeed){
            this.succeed = succeed;
        }

        public HTTPResponse respond(HTTPRequest req) {
            if(req.getEndpoint().contains('v2/token')){
                HttpCalloutMock mock = new Crt_Helper_APIUtilsTest.DNBTokenHttpResponseSuccess();
                return mock.respond(req);
            }
            else{
                HttpResponse res = new HttpResponse();
                res.setHeader('Content-Type', 'application/json');                
                res.setBody('BLA-BLA-BLA');
                Integer returnCode = succeed? 200 : 404;
                res.setStatusCode(returnCode);
                return res;
            }
        }
    }
}