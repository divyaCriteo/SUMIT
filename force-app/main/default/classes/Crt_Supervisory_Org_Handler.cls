public class Crt_Supervisory_Org_Handler extends Crt_Trigger_Handler{
    
    public override void afterUpdate(Crt_TriggerContext context) {
        Map<Id,Crt_Supervisory_Org__c> oldMap = (Map<Id,Crt_Supervisory_Org__c>) context.oldMap;
        Map<Id,Crt_Supervisory_Org__c> newMap = (Map<Id,Crt_Supervisory_Org__c>) context.newMap;
        Crt_Supervisory_Org_Service.onSupervisoryOrgUpdateFrom_TriggerHandler(oldMap , newMap);
    }
}