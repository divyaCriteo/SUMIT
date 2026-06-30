public with sharing class Crt_PardotSyncQueueable {
/*   private static final String NC_NAME = 'AECredential';
    private static final Integer MAX_ATTEMPTS = 3;
    
    private final List<Id> leadIds;
    private final Integer attempt;
    
    public Crt_PardotSyncQueueable(List<Id> leadIds){
        this(leadIds, 1);
    }
    
    public Crt_PardotSyncQueueable(List<Id> leadIds, Integer attempt){
        this.leadIds = (leadIds == null) ? new List<Id>() : new List<Id>(leadIds);
        this.attempt = (attempt == null || attempt < 1) ? 1 : attempt;
    }
    //helper so callers don't need to know the constructor
    public static Id enqueue(List<Id> leadIds){
        return System.enqueueJob(new Crt_PardotSyncQueueable(leadIds, 1));
    }
    public void execute(QueueableContext qa){
        if(leadIds.isEmpty()) return;
        
        List<Lead> leads = [Select Id, Email, Crt_SF1_GUID__c From Lead Where Id IN :leadIds LIMIT 200];
        
        for(Lead ld : leads){
            try{
                processOnLead(ld);
            } catch (Exception e){
                createAudit(ld.Id, 'UNCAUGHT',null,null,-1,'Exception: ' + e.getMessage() + '\n' + e.getStackTraceString(),
                           attempt, 'Retry', DateTime.now().addMinutes(nextDelayMinutes(attempt)), null);
                if(attempt < MAX_ATTEMPTS){
                    System.enqueueJob(new Crt_PardotSyncQueueable(new List<Id> { ld.Id }, attempt + 1));
                } else {
                    finalizeAudit(ld.Id, 'Failed', 'Max attempts reached.');
                }
            }
        }
    }
    private void processOnLead(Lead ld){
        String findPath = '/api/v5/objects/prospects?salesforceId=' + EncodingUtil.urlEncode(ld.Id,'UTF-8');
        String findEndPoint = endpointFor(findPath);
        
        HttpResponse findResp = doGet(findPath);
        Integer findCode = findResp.getStatusCode();
        Map<String, Object> findJson = parseJson(findResp.getBody());
        
        if(findCode != 200){
            createAudit(ld.Id, 'GET Prospect by salesforceId', findEndPoint,null,findCode,
                        findResp.getBody(),attempt, 'Retry', DateTime.now().addMinutes(nextDelayMinutes(attempt)), null);
            if(attempt < MAX_ATTEMPTS){
                System.enqueueJob(new Crt_PardotSyncQueueable(new List<Id> { ld.Id }, attempt + 1));
            } else {
                finalizeAudit(ld.Id, 'Failed', 'GET failed repeatedly.');
            }
            return;
        }
        Integer prospectId = null;
        if(findJson != null && findJson.containsKey('prospects')){
            List<Object> arr = (List<Object>) findJson.get('prospects');
            if(!arr.isEmpty()){
                Map<String, Object> first = (Map<String, Object>) arr[0];
                Object idVal = first.get('id');
                if(idVal != null) prospectid = Integer.valueOf(String.valueOf(idVal));
            }
        }
        if(prospectId == null){
            createAudit(ld.Id, 'GET Prospect by salesforceId (not found)', findEndPoint,null,
                       200, findResp.getBody(), attempt, 'Retry', DateTime.now().addMinutes(nextDelayMinutes(attempt)), null);
            if(attempt < MAX_ATTEMPTS){
                System.enqueueJob(new Crt_PardotSyncQueueable(new List<Id> { ld.Id }, attempt + 1));
            } else {
                finalizeAudit(ld.Id, 'Failed', 'Prospect not found repeatedly.');
            }
            return;
        }
        Map<String, Object> body = new Map<String, Object>{
            'Lead_Status__c' => 'Pre-MQL',
                'MQL__c' => false,
                'score' => 0
        };
            if(((SObject)ld).get('Crt_SF1_GUID__c') != null){
                body.put('Crt_SF1_GUID__c', (String)((SObject)ld).get('Crt_SF1_GUID__c'));
            }
        String updPath = '/api/v5/objects/prospects/' + prospectId
            + '?fields=id,email,Lead_Status__c, MQL__c,score';
        String updEndPoint = endpointFor(updPath);
        
        HttpResponse updResp = doPatch(updPath, JSON.serialize(body));
        Integer updCode = updResp.getStatusCode();
        
        if(updCode == 200 || updCode == 204){
            Lead toUpd = new Lead(Id = ld.Id);
            ((SObject)toUpd).put('Pardot_Update_Status__c', 'OK');
            ((SObject)toUpd).put('Pardot_Update_TS__c', System.now());
            try{ 
                update toUpd;
            } catch(DmlException dmle){
                createAudit(ld.Id, 'UPDATE Lead flags', null, null, 0, 
                            'DML error:' + dmle.getMessage(), attempt, 'Success', null, null);
            }
            
        } else{
            createAudit(ld.Id, 'PATCH Prospect', updEndPoint, JSON.serialize(body), updCode,
                       updResp.getBody(), attempt, 'Retry', DateTime.now().addMinutes(nextDelayMinutes(attempt)), null);
            if(attempt < MAX_ATTEMPTS){
                System.enqueueJob(new Crt_PardotSyncQueueable(new List<Id> { ld.Id }, attempt + 1));
            } else {
                finalizeAudit(ld.Id, 'Failed', 'PATCH failed repeatedly.');
            }
        }
        
    }
    private static HttpResponse doGet(String path){
        HttpRequest r = new HttpRequest();
        r.setEndpoint('callout:' + NC_NAME + path);
        r.setMethod('GET');
        return new Http().send(r);
    }
    private static HttpResponse doPatch(String path, String body){
        HttpRequest r = new HttpRequest();
        r.setEndpoint('callout:' + NC_NAME + path);
        r.setMethod('PATCH');
        r.setHeader('Content-Type', 'application/json');
        r.setBody(body);
        return new Http().send(r);
    }
    private static Map<String, Object> parseJson(String s){
        if(String.isBlank(s)) return null;
        Object o = JSON.deserializeUntyped(s);
        return (o instanceof Map<String, Object>) ? (Map<String, Object>) o : null;
    }
    private static void createAudit(Id leadId, String action, String endPoint, String requestbody, Integer Statuscode, 
    String responseBody, Integer attemptCount, String statusPicklist, DateTime nextAttempt, String errorDetails){
        Crt_Pardot_Update_Audit__c audit = new Crt_Pardot_Update_Audit__c();
        audit.put('Related_Lead__c', leadId);
        audit.put('Action__c', action);
        if(endPoint != null) audit.put('Endpoint__c', endPoint);
        if(requestbody != null) audit.put('Request_Body__c', requestbody);
        if(Statuscode != null) audit.put('Response_Status_Code__c', Statuscode);
        if(responseBody != null) audit.put('Response_Body__c', responseBody);
        audit.put('Attempt_Count__c', attemptCount);
        audit.put('Status__c', statusPicklist);
        if(nextAttempt != null) audit.put('Next_Attempt_At__c', nextAttempt);
        if(errorDetails != null) audit.put('Error__c', errorDetails);
        try{ insert audit; 
        } catch(DmlException e)
    }
    private static void finalizeAudit(Id leadId, String finalStatus, String msg){
        Crt_Pardot_Update_Audit__c audit = new Crt_Pardot_Update_Audit__c();
        audit.put('Related_Lead__c', leadId);
        audit.put('Status__c', finalStatus);
        audit.put('Action__c', 'FINALIZE');
        audit.put('Error__c', msg);
        try{ insert audit; 
        } catch (DmlException e)
    }

    private static Integer nextDelayMinutes(Integer attemptNum){
        if(attemptNum == 1) return 15;
        if(attemptNum == 2) return 60;
        return 240;
    }
    private static String endpointFor(String path){
        return 'callout:' + NC_NAME + path;
    } */

}