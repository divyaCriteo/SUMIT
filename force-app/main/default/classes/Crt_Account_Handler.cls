/**
 * @description       : Handler Class for Account Trigger 
 * @author            : Dinesh Kumar Voonna(Salesforce)
 * @group             : 
 * Test Class         : Crt_Account_TriggerTest
 * @last modified on  : 30-01-2025
 * @last modified by  : Dinesh Kumar Voonna(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   30-01-2025   Dinesh Kumar Voonna(Salesforce)   Initial Version
 * 2.0   27-03-2025   Kalyani Vairagade (LTIM)          Added method in after update to the call service method to cover SF1-1038 changes
 * 3.0	 20-05-2025   Dipayan Chowdhury(LTIM)			Added method in before insert, after update to call the service method to cover SF1-989 changes.
 * 4.0  28-08-2025    Subhashish Sahu(LTIM)             SF1-24266 passed context variable to updateAccountFieldValues and added updateAccountFieldValues in afterUpdate 
**/
public without sharing class Crt_Account_Handler extends Crt_Trigger_Handler {

   public override void beforeInsert(Crt_TriggerContext context) {
        if(!Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c) {
            Crt_Account_Service.checkCountryRiskAssessment((List<Account>) context.newList, null);
            Crt_Account_Service.handleCustomCreditSegmentationBeforeInsert((List<Account>) context.newList,null);
            Crt_Account_Service.handleSegmentonDirectOperationsAccounts((List<Account>) context.newList);
        } 
    }

    public override void beforeUpdate(Crt_TriggerContext context){
        if(!Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c) {
            Crt_Account_Service.updateAccountFieldValues((Map<Id,Account>) context.newMap, (Map<Id,Account>) context.oldMap, context);//SF1-24266 passed context variable here    
            Crt_Account_Service.checkCountryRiskAssessment((List<Account>) context.newList,(Map<Id,Account>) context.oldMap); 
            if(context.newList != null && !context.newList.isEmpty() && context.oldMap != null && !context.oldMap.isEmpty()){
                Crt_Account_Service.handleCustomCreditSegmentation((List<Account>) context.newList,(Map<Id,Account>) context.oldMap);
            }
        }   
    }

    // SF1-1038 method updateCreditSegmentOnClientSegChange added to calculate credit segment based on client segment of OA
    public override void afterUpdate(Crt_TriggerContext context){
        if(!Crt_Helper_User.getCurrentUser().Crt_Bypass_Integration__c) {
            Crt_Account_Service.updateAccountFieldValues((Map<Id,Account>) context.newMap, (Map<Id,Account>) context.oldMap, context);//SF1-24266 calling Crt_Account_Service.updateAccountFieldValues here as well
            Crt_Account_Service.invokePlatformEvents((Map<Id,Account>) context.newMap, (Map<Id,Account>) context.oldMap);    
            Crt_Account_Service.updateCreditSegmentOnClientSegChange((List<Account>) context.newList, (Map<Id,Account>) context.oldMap);
            if(context.newList != null && !context.newList.isEmpty() && context.oldMap != null && !context.oldMap.isEmpty()){
                Crt_Account_Service.handleCustomCreditSegmentationAfter((List<Account>) context.newList,(Map<Id,Account>) context.oldMap);
            }   
            Crt_Account_Service.linkOperationsAccount((List<Account>) context.newList, (Map<Id,Account>) context.oldMap);
            // SF1-30003 sync account segmentation
            Crt_Account_Service.syncAccountSegmentation((List<Account>) context.newList, (Map<Id,Account>) context.oldMap);
        }
    }
}