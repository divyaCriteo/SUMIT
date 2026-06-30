/**
 * @description       : Service Class for Pardot re-engage logic
 * @author            : Dipayan Chowdhury
 * @group             : 
 * @last modified on  : 01-12-2025
 * @last modified by  : 
**/
public without sharing class Crt_PardotReengage_Service implements Queueable, Database.AllowsCallouts {

    public class ProspectLite {
        public String id;
        public String email;
        public Integer score;
        public String leadStatus;
        public Boolean mql;
    }

    public class GetResponseWrapper {
        public List<ProspectLite> values;
        public Integer statusCode;
        public String raw;
        public String error;
        public Boolean isSuccess() { return statusCode != null && statusCode >= 200 && statusCode < 300; }
    }

    public class PatchResponseWrapper {
        public Integer statusCode;
        public String raw;
        public String error;
        public Boolean isSuccessNoBody204() { return statusCode == 204; }
        public Boolean isSuccess2xx() { return statusCode != null && statusCode >= 200 && statusCode < 300; }
    }

    private Set<Id> leadIds;

    public Crt_PardotReengage_Service(Set<Id> leadIds) {
        this.leadIds = new Set<Id>(leadIds);
    }

    public void execute(QueueableContext qc) {
        if (leadIds.isEmpty()) return;

        List<Lead> leads = [
            SELECT Id, Status, Crt_ReEngagement__c, Crt_MQL__c, Crt_Account_Engagement_Score__c,
                   Crt_Pardot_Update_Status__c
            FROM Lead
            WHERE Id IN :leadIds
        ];

        List<Lead> toUpdate = new List<Lead>();

        for (Lead l : leads) {
            try {
                // 1) GET prospects for this Lead Id
                GetResponseWrapper getResp = getProspectsForLead(l.Id);

                if (!(getResp != null && getResp.isSuccess() && getResp.values != null && !getResp.values.isEmpty())) {
                    // If the GET call failed at HTTP level, capture an error similar to $Flow.FaultMessage
                    if (getResp == null || getResp.error != null || (getResp.statusCode != null && getResp.statusCode >= 400)) {
                        Lead errUpd = new Lead(Id = l.Id);
                        errUpd.Crt_Pardot_Update_Status__c = (getResp != null && getResp.error != null) ? getResp.error :
                                                             'GET prospect failed with status ' + String.valueOf(getResp != null ? getResp.statusCode : null);
                        toUpdate.add(errUpd);
                    }
                    continue;
                }

                // 2) Capture first prospect id
                String firstProspectId = getResp.values[0].id;

                // 3) Build patch body
                Integer fScoreNumeric = (l.Crt_Account_Engagement_Score__c == null) ? 0 : Integer.valueOf(l.Crt_Account_Engagement_Score__c);
                Map<String, Object> prospect = new Map<String, Object>{
                    'Lead_Status__c' => l.Status,
                    'MQL__c' => String.valueOf(l.Crt_MQL__c),
                    'score' => fScoreNumeric
                };
                Map<String, Object> body = new Map<String, Object>{ 'prospect' => prospect };
                String bodyJson = JSON.serialize(prospect);

                // 4) PATCH update prospect
                PatchResponseWrapper patchResp = patchProspect(firstProspectId, bodyJson);

                // 5) Decision Patch Outcome
                if (patchResp != null && (patchResp.isSuccessNoBody204() || patchResp.isSuccess2xx())) {
                    Lead okUpd = new Lead(Id = l.Id);
                    okUpd.Crt_Pardot_Update_Status__c = 'OK';
                    toUpdate.add(okUpd);
                } else {
                    if (patchResp == null || patchResp.error != null || (patchResp.statusCode != null && patchResp.statusCode >= 400)) {
                        Lead errUpd = new Lead(Id = l.Id);
                        errUpd.Crt_Pardot_Update_Status__c = (patchResp != null && patchResp.error != null) ? patchResp.error :
                                                             'PATCH prospect failed with status ' + String.valueOf(patchResp != null ? patchResp.statusCode : null);
                        toUpdate.add(errUpd);
                    }
                }

            } catch (Exception ex) {
                // Flow fault path: Mark_Lead_Error sets Crt_Pardot_Update_Status__c = $Flow.FaultMessage
                Lead errUpd = new Lead(Id = l.Id);
                errUpd.Crt_Pardot_Update_Status__c = ex.getMessage();
                toUpdate.add(errUpd);
            }
        }

        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
    }

    // External Service GET replacement
    private static GetResponseWrapper getProspectsForLead(Id leadId) {
        GetResponseWrapper res = new GetResponseWrapper();
        try {
            HttpRequest req = new HttpRequest();
            req.setMethod('GET');
            // Named Credential: AECredential (Label: AE_Pardot_ENC)
            // Adjust path as required by your endpoint provider
            //req.setEndpoint('callout:AECredential/prospects?salesforceId=' + EncodingUtil.urlEncode((String)leadId, 'UTF-8') + '&fields=id,email,score,Lead_Status__c,MQL__c');
			req.setEndpoint('callout:AECredential/api/v5/objects/prospects?salesforceId=' + EncodingUtil.urlEncode((String)leadId, 'UTF-8') + '&fields=id,email,score,Lead_Status__c,MQL__c');
            Http http = new Http();
            HTTPResponse httpRes = http.send(req);
            res.statusCode = httpRes.getStatusCode();
            res.raw = httpRes.getBody();

            if (res.isSuccess()) {
                Map<String, Object> parsed = (Map<String, Object>) JSON.deserializeUntyped(res.raw);
                List<Object> vals = (List<Object>) parsed.get('values');
                List<ProspectLite> out = new List<ProspectLite>();
                if (vals != null) {
                    for (Object o : vals) {
                        Map<String, Object> m = (Map<String, Object>) o;
                        ProspectLite p = new ProspectLite();
                        //p.id = (String) m.get('id');
                        Object prospectId = m.get('id');
						p.id = (prospectId == null) ? null : String.valueOf(prospectId);
                        p.email = (String) m.get('email');
                        Object s = m.get('score');
                        p.score = (s == null) ? null : (Integer) (s instanceof Integer ? s : Integer.valueOf(String.valueOf(s)));
                        p.leadStatus = (String) m.get('Lead_Status__c');
                        Object mql = m.get('MQL__c');
                        p.mql = (mql == null) ? null : (Boolean) (mql instanceof Boolean ? mql : Boolean.valueOf(String.valueOf(mql)));
                        out.add(p);
                    }
                }
                res.values = out;
            }
        } catch (Exception e) {
            res.error = e.getMessage();
        }
        return res;
    }

    // External Service PATCH replacement
    private static PatchResponseWrapper patchProspect(String prospectId, String bodyJson) {
        PatchResponseWrapper res = new PatchResponseWrapper();
        try {
            HttpRequest req = new HttpRequest();
            req.setMethod('PATCH');
            req.setHeader('Content-Type', 'application/json');
            req.setBody(bodyJson);
            // Named Credential: AECredential (Label: AE_Pardot_ENC)
            // Adjust path as required by your endpoint provider
            req.setEndpoint('callout:AECredential/api/v5/objects/prospects/' + EncodingUtil.urlEncode(prospectId, 'UTF-8'));

            Http http = new Http();
            HTTPResponse httpRes = http.send(req);
            res.statusCode = httpRes.getStatusCode();
            res.raw = httpRes.getBody();
        } catch (Exception e) {
            res.error = e.getMessage();
        }
        return res;
    }

    // Enqueue async after commit
    public static void enqueueForLeads(Set<Id> leadIds) {
        if (leadIds == null || leadIds.isEmpty()) return;
        System.enqueueJob(new Crt_PardotReengage_Service(leadIds));
    }

    // Criteria identical to Flow start filters
    public static Boolean isFlowCriteriaMet(Lead oldRec, Lead newRec) {
        System.debug('Rec-->'+oldRec+newRec);
        if (oldRec == null || newRec == null) return false;
        Boolean statusChanged = (oldRec.Status != newRec.Status);
        Boolean statusIsPreMQL = (newRec.Status == 'Pre-MQL');
        Boolean reengagementMatch = (newRec.Crt_ReEngagement__c == 'Marketing re-engagement');
        return statusChanged && statusIsPreMQL && reengagementMatch;
    }
}