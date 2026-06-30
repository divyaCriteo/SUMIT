/*
    Class Name : Crt_Handler_Lead
    Description : Handler class for Lead trigger
    Author : L Mounika
    Updated date : 29-Oct-2024
    
*/
public class Crt_Lead_Handler extends Crt_Trigger_Handler{
    Private static final String IP_TYPE_SUBTYPE = 'CRT_LeadEmailVerifyNew';
    
    // Flag to prevent recursive calls to leadDisqualificationAndReEngagementSync
    private static Boolean isLeadSyncCalled = false;

    public override void afterInsert(Crt_TriggerContext context){
       Map<String, object>  inputMap = ( Map<String, object>)JSON.deserializeUntyped(JSON.serialize(context));
       Map<String, Object> options = new Map<String, Object>();
       options.put('useQueueable',true);
       Map<String,Object> output = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(IP_TYPE_SUBTYPE,inputMap,options);
    }
    
    //Added 5-3-2026
    public override void beforeInsert(Crt_TriggerContext context){
        List<Lead> newLeads = (List<Lead>) context.newList;
        Crt_applyCountryFromPardot.syncLeadCountry(newLeads);
    }
    //End
    
    public override void afterUpdate(Crt_TriggerContext context) {
        Set<Id> toProcess = new Set<Id>();
        // Assuming Crt_TriggerContext provides access to Trigger.old and Trigger.new via lists
        for (Integer i = 0; i < context.newList.size(); i++) {
            Lead newRec = (Lead) context.newList[i];
            Lead oldRec = (Lead) context.oldList[i];
            if (Crt_PardotReengage_Service.isFlowCriteriaMet(oldRec, newRec)) {
                toProcess.add(newRec.Id);
            }
        }
        if (!toProcess.isEmpty()) {
            // Async After Commit to mirror Flow behavior
            Crt_PardotReengage_Service.enqueueForLeads(toProcess);
        }
            
        // New SF1 -> SF0 Sync Logic -- Added on 02-16-2026
        // Execute leadDisqualificationAndReEngagementSync only once per transaction
        if (!isLeadSyncCalled) {
            isLeadSyncCalled = true;
            Crt_Lead_Service.leadDisqualificationAndReEngagementSync((List<Lead>)context.newList, (Map<Id, Lead>)context.oldMap);
        }

    }
}