public without sharing class Crt_Subscription_Handler extends Crt_Trigger_Handler{
    //Check if User needs to bypass Integration or not.
    Boolean isBypassIntegration = Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c;
    Boolean isBypassAutomations = Crt_Helper_User.getCurrentUser().Crt_Bypass_Automations__c;

    public override void afterUpdate(Crt_TriggerContext context){
        if(!isBypassAutomations && !isBypassIntegration){//SF1-28583
            Crt_Subscription_Service.calculateAndApplyBillingGroupId((List<vlocity_cmt__Subscription__c>) context.newList, (Map<Id,vlocity_cmt__Subscription__c>) context.oldMap, context);
        }
        if(!isBypassIntegration){
       		Crt_Subscription_Service.publishUserPortfolioEventForActiveSubs((Map<Id,vlocity_cmt__Subscription__c>) context.oldMap,(List<vlocity_cmt__Subscription__c>) context.newList);
    	}
    	Crt_Subscription_Service.handleSendBillOptionUpdate((List<vlocity_cmt__Subscription__c>) context.newList, (Map<Id,vlocity_cmt__Subscription__c>) context.oldMap);
        
    }

    public override void afterInsert(Crt_TriggerContext context){
        if(!isBypassIntegration) {
            
            // SF1-21566: Process SCR for new subscriptions - It creates the Subscription Contact Relationship records based on the Send Bill Option
            Crt_Subscription_Service.processSCRForSubscriptions((List<vlocity_cmt__Subscription__c>) context.newList);
        }
        if(!isBypassAutomations){//SF1-28583
            Crt_Subscription_Service.calculateAndApplyBillingGroupId((List<vlocity_cmt__Subscription__c>) context.newList, (Map<Id,vlocity_cmt__Subscription__c>) context.oldMap, context);
        }
    }
}