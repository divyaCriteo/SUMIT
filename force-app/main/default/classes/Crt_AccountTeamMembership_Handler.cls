/**
 * @description       : Handler Class for Crt_AccountTeamMembership_c trigger
 * @author            : Jani Souryavongsa (Salesforce)
 * @group             : 
 * Test Class         : Crt_AccountTeamMember_HandlerTest
 * @last modified on  : 22-09-2025
 * @last modified by  : Kalyani Vairagade (LTIM)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   7-04-2025    Jani Souryavongsa (Salesforce)    Initial Version
 * 2.0   22-09-2025   Kalyani Vairagade (LTIM)          Added method name updateLegalEntityLastDateforBrim in after,inert update and delete to the call service method to cover SF1-24363 changes
 **/
public with sharing class Crt_AccountTeamMembership_Handler extends Crt_Trigger_Handler{
    
    public override void beforeInsert(Crt_TriggerContext context){
        
        Crt_AccountTeammembership_Service.calclateIsValidForStatusOnBeforeInsert((List<Crt_Account_Team_Membership__c  >) context.newList);
    }

    public override void afterInsert(Crt_TriggerContext context) {
        
        Crt_AccountTeammembership_Service.insertUpdateStdAccTeamOnAfterInsert(context);
        Crt_AccountTeammembership_Service.updateLegalEntityLastDateforBrim((List<Crt_Account_Team_Membership__c>) context.newList,new Map<Id,Crt_Account_Team_Membership__c>(),new List<Crt_Account_Team_Membership__c>());
    }

    public override void beforeUpdate(Crt_TriggerContext context){
       
        Crt_AccountTeammembership_Service.calclateIsValidForStatusOnBeforeUpdate((Map<Id,Crt_Account_Team_Membership__c  >) context.oldMap,(List<Crt_Account_Team_Membership__c  >) context.newList);
    }

    public override void afterUpdate(Crt_TriggerContext context) {
        
        Crt_AccountTeammembership_Service.updateStandardAccountTeamOnAfterUpdate(context);
        Crt_AccountTeammembership_Service.updateLegalEntityLastDateforBrim((List<Crt_Account_Team_Membership__c>) context.newList,(Map<Id,Crt_Account_Team_Membership__c>) context.oldMap,new List<Crt_Account_Team_Membership__c>());
    
    }
    
    public override void afterDelete(Crt_TriggerContext context) {
        Crt_AccountTeammembership_Service.insertDeleteStdAccTeamOnAfterDelete((List<Crt_Account_Team_Membership__c  >) context.oldList);
        Crt_AccountTeammembership_Service.updateLegalEntityLastDateforBrim(new List<Crt_Account_Team_Membership__c>(),(Map<Id,Crt_Account_Team_Membership__c>) context.oldMap,(List<Crt_Account_Team_Membership__c>) context.oldList);
    }

}