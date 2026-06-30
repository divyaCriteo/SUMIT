public without sharing class Crt_Contract_Handler extends Crt_Trigger_Handler{

    public override void afterInsert(Crt_TriggerContext context){
        if(!Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c) {
            Crt_Contract_Service.checkActiveContracts((List<Contract>) Trigger.new, null);
        }
    }
    
    public override void afterUpdate(Crt_TriggerContext context){
        if(!Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c) {
            Crt_Contract_Service.checkActiveContracts((List<Contract>) Trigger.new, (Map<Id, Contract>) Trigger.oldMap);
        }
    }
    
    public override void afterDelete(Crt_TriggerContext context){
        if(!Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c) {
            Crt_Contract_Service.checkActiveContracts((List<Contract>) Trigger.old, null);
        }
    }
    
    public override void afterUndelete(Crt_TriggerContext context){
        if(!Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c) {
            Crt_Contract_Service.checkActiveContracts((List<Contract>) Trigger.new, null);
        }
    }
}