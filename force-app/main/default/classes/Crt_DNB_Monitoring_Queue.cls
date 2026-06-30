public class Crt_DNB_Monitoring_Queue implements Queueable, Database.AllowsCallouts {

    public enum API_ACTION {
        ADD , REMOVE
    }

    private static final Set<String> PROD_REGISTRATIONS = new Set<String>{
                'Criteotech_prod_FSI',
                'Criteotech_prod_PIN',
                'Criteotech_prod_EVF'
    };

    private static final Set<String> TEST_REGISTRATIONS = new Set<String>{
                'Criteotech_test_FSI',
                'Criteotech_test_PIN',
                'Criteotech_test_EVF'
    };
    
    private Map<String , API_ACTION> mapOfDunsToActionToPerform;
    

    private static final String CLASS_NAME = 'Crt_DNB_Monitoring_Queue';
    
    

    public Crt_DNB_Monitoring_Queue(Map<String , API_ACTION> mapOfDunsToActionToPerform){
        this.mapOfDunsToActionToPerform = mapOfDunsToActionToPerform;
    }
    
    
    public void execute(QueueableContext context) {
        // Calculate the number of callout we need to do
        
        String token = Crt_Helper_APIUtils.getDNBAuthorizationToken();

        Integer remainingNecessaryCallout = this.mapOfDunsToActionToPerform.size() * getRegistrationSet().size();
        Integer remainingHTTPCalloutsbeforeToReachLimit = Limits.getLimitCallouts() - Limits.getCallouts();


        if(remainingNecessaryCallout <= remainingHTTPCalloutsbeforeToReachLimit){
            // we will not reach the limits so process the full map
            performAPIActions(this.mapOfDunsToActionToPerform, token);
            Crt_Helper_LogManager.flush();
            return;
        }
        
        // we will reach the limit so process a limited map and enqueue the rest in another queueable
        Map<String , API_ACTION>  processNow = new Map<String , API_ACTION>();
        Map<String , API_ACTION>  processInQueueable = new Map<String , API_ACTION>();

        Integer numberToProceedNow = Math.ceil(this.mapOfDunsToActionToPerform.size() / getRegistrationSet().size()).intValue();
        Integer count = 0;
        for(String duns : mapOfDunsToActionToPerform.KeySet()){
            if(count < numberToProceedNow){
                processNow.put(duns , mapOfDunsToActionToPerform.get(duns));
                
            }
            else{
                processInQueueable.put(duns , mapOfDunsToActionToPerform.get(duns));
            }
            count++;
        }
        performAPIActions(processNow, token);
        
        String log = 'The following DUNS will be managed in a separated Queueable to avoid to rich the limit ' + processInQueueable;
        log += ' Actual consumption: ' + Limits.getCallouts() + ' limit is ' + Limits.getLimitCallouts();
        Crt_Helper_LogManager.pushInfo(log , CLASS_NAME , null);
        Queueable queueableForOtherDUNS = new Crt_DNB_Monitoring_Queue(processInQueueable);
        if(! Test.isRunningTest()){
            System.enqueueJob(queueableForOtherDUNS);
        }
        
        Crt_Helper_LogManager.flush();
    }

    private void performAPIActions(Map<String , API_ACTION> mapOfDunsToActionToPerform , String tokenToUse){
        try{
            for(String loopDUNS : mapOfDunsToActionToPerform.keySet()){
                String operationToPerform = mapOfDunsToActionToPerform.get(loopDUNS) == API_ACTION.ADD ? 'POST' : 'DELETE';
                for(String registration : getRegistrationSet()){
                
                    String urlToCall = 'callout:Crt_Dnb_Named_Credential/v1/monitoring/registrations/'+ registration +'/subjects/' + loopDUNS;
                    Http http = new Http();
                    HttpRequest req = new HttpRequest();
                    req.setEndpoint(urlToCall); 
                    req.setHeader('Authorization', 'Bearer ' + tokenToUse);
                    req.setMethod(operationToPerform);
                    HTTPResponse res = http.send(req);
                    if(res.getStatusCode() == 200 ) {
                        String log = 'Success for this registration: ' + registration + ' for DUNS: ' + loopDUNS;
                        Crt_Helper_LogManager.pushDebug(log, CLASS_NAME , null);
                    }
                    else{
                        String error = 'An error occured, check status code : ' + res.getStatusCode() + ' for this registration: ' + registration + ' for DUNS: ' + loopDUNS + ' for this operation: ' + operationToPerform;
                        error += ' check response body from API ' + res.getBody();
                        Crt_Helper_LogManager.pushError(error, CLASS_NAME , null);
                    }
                }
            }
        }catch(Exception e){
            Crt_Helper_LogManager.pushError(e, CLASS_NAME , null);
        }
        
    }


    private Set<String> getRegistrationSet(){
        return Crt_Helper_CommonUtils.isPROD() ? PROD_REGISTRATIONS : TEST_REGISTRATIONS;
    }
}