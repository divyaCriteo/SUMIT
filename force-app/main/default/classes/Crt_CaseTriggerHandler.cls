public class Crt_CaseTriggerHandler extends Crt_Trigger_Handler{
     public override void beforeInsert(Crt_TriggerContext context){
        Crt_CaseTriggerService.populateApproverDetails((List<Case>) context.newList, null, null);
        Crt_CaseTriggerService.populateBillCurrency((List<Case>) context.newList, null, null);
     }
    public override void beforeUpdate(Crt_TriggerContext context){
        Crt_CaseTriggerService.populateApproverDetails((List<Case>) context.newList, (Map<Id,Case>) context.newMap, (Map<Id,Case>) context.oldMap);
        Crt_CaseTriggerService.populateBillCurrency((List<Case>) context.newList, (Map<Id,Case>) context.newMap, (Map<Id,Case>) context.oldMap);
    }
}