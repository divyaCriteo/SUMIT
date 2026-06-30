/**
 * @description       : 
 * @author            : Madhu Mundra(Salesforce)
 * @group             : 
 * @last modified on  : 28-02-2025
 * Test Class         : Crt_SubContactRelation_HandlerTest
 * @last modified by  :Madhu Mundra(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   10-10-2024   Madhu Mundra(Salesforce)   Initial Version
 */ 
public class Crt_SubContactRelation_Handler extends Crt_Trigger_Handler { 
	 //Check if User needs to bypass Integration or not.
    Boolean isBypassIntegration = Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c; 

    public override void afterInsert(Crt_TriggerContext context){
        if(!isBypassIntegration){
       		Crt_SubContactRelation_Service.publishBillingContactRelationshipPlatformEvent((List<Crt_Subscription_Contact_Relationship__c >) context.newList);
    	}
        Crt_SubContactRelation_Service.mergeSCRByAccContactIntoSource((List<Crt_Subscription_Contact_Relationship__c >) context.newList);
    }


    public override void afterDelete(Crt_TriggerContext context){
        if(!isBypassIntegration){
       		Crt_SubContactRelation_Service.publishBillingContactRelationshipPlatformEvent((List<Crt_Subscription_Contact_Relationship__c >) context.oldList);
    	}
    }
}