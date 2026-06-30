public without sharing class Crt_DownstreamRequest_Handler extends Crt_Trigger_Handler {
    
    public override void afterInsert(Crt_TriggerContext context) {
        
        if(!Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c){
            System.debug('Crt_DownstreamRequest_Handler::afterInsert');
            Crt_DownstreamRequest_Service.publishPlatformEvent(null, (List<Crt_Downstream_Request__c>) context.newList); 
        }
    }
  
}