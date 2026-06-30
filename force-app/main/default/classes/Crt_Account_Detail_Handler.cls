public without sharing class Crt_Account_Detail_Handler extends Crt_Trigger_Handler{
	public override void afterUpdate(Crt_TriggerContext context){
        if(!Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c) {
            Crt_Account_Detail_Service.handleAfterUpdate((List<Crt_Account_Detail__c>) Trigger.new, (Map<Id, Crt_Account_Detail__c>) Trigger.oldMap);
        }
    }
}