/**
 * @description       : Handler Class for Contact Trigger 
 * @author            : Dinesh Kumar Voonna(Salesforce)
 * @group             : 
 * Test Class         : Crt_Contact_HandlerTest
 * @last modified on  : 06-03-2025
 * @last modified by  : Dinesh Kumar Voonna(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   06-03-2025   Dinesh Kumar Voonna(Salesforce)   Initial Version
**/
public without sharing class Crt_Contact_Handler extends Crt_Trigger_Handler{
    public override void beforeUpdate(Crt_TriggerContext context){
        if(!Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c) {
            Crt_Contact_Service.updateContactFieldValues((Map<Id,Contact>) context.newMap, (Map<Id,Contact>) context.oldMap);    
        }   
    }

    public override void afterUpdate(Crt_TriggerContext context){
        if(!Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c) {
            Crt_Contact_Service.handleInactiveContacts((Map<Id,Contact>) context.newMap, (Map<Id,Contact>) context.oldMap);
            Crt_Contact_Service.invokePlatformEvents((Map<Id,Contact>) context.newMap, (Map<Id,Contact>) context.oldMap);    
        }   
    }
}