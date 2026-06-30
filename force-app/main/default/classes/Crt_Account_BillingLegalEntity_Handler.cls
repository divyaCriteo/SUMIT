/**
 * @description       : Handler Class for Account Trigger 
 * @author            : LTIM
 * @group             : 
 * Test Class         : Crt_Account_TriggerTest
 * @Created on        
 * @last modified by  : 
 * @last modified on  : 
 * @last modified by  : 
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   31-03-2025   									Initial Version
**/

public without sharing class Crt_Account_BillingLegalEntity_Handler extends Crt_Trigger_Handler {
    public override void afterUpdate(Crt_TriggerContext context){
        if(!Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c) {
            Crt_Account_BillingLegalEntity_Service.handleUpdateMonitoring((List<Account>) context.newList, (Map<Id, Account>) context.oldMap);
            Crt_Account_BillingLegalEntity_Service.updateComplianceFields((List<Account>) context.newList, (Map<Id, Account>) context.oldMap);
        }   
    }
    
    public override void afterDelete(Crt_TriggerContext context){
        if(!Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c) {
            Crt_Account_BillingLegalEntity_Service.handleDeleteMonitoring((Map<Id, Account>) context.oldMap);
        }
    } 
}