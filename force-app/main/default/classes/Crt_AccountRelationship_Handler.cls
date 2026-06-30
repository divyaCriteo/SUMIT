/**
 * @description       : 
 * @author            : Sumit Otari(Salesforce)
 * @group             : 
 * @last modified on  : 01-09-2025
 * @last modified by  : Sumit Otari(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   01-09-2024   Sumit Otari(Salesforce)           Initial Version
 * 2.0   25-03-2025   Kalyani Vairagade (LTIM)          called method of service class to calculate credit segment as part of SF1-1038
 * 2.0   15-03-2025   Kalyani Vairagade (LTIM)          called method of service class to calculate revenue channel on direct oa based on indirect OA sub type SF1-22748
 * 2.1   23-01-2026   Kalyani Vairagade (LTIM)          Commented method updateRelationStatusOnInsert and updateRelationStatusOnUpdate so that status change will be handle from flow only - SF1-26926
**/


public with sharing class Crt_AccountRelationship_Handler  extends Crt_Trigger_Handler{
   
    public override void beforeInsert(Crt_TriggerContext context){
        //Crt_AccountRelationship_Service.updateRelationStatusOnInsert((List<Crt_Account_Relationship__c>) context.newList);
    }
    public override void afterInsert(Crt_TriggerContext context) {
       
        Crt_AccountRelationship_Service.copyCustATMtoFormAccount((List<Crt_Account_Relationship__c>) context.newList);
        //SF1-1038 After  Insert of Account Relationship record to update credit segment on billing legal entity account based on OA client segment
        Crt_AccountRelationship_Service.CreditSegmentationUpdater creditSegInstance= new Crt_AccountRelationship_Service.CreditSegmentationUpdater();
        creditSegInstance.updateLegalEntityCreditSegment((List<Crt_Account_Relationship__c>) context.newList,new Map<Id,Crt_Account_Relationship__c>(),new List<Crt_Account_Relationship__c>());
        // SF1-22748 - After Insert of Account Relationship record to calculate revenue channel on Direct OA
         Crt_AccountRelationship_Service.calculateRevenueChannelOnAccount((List<Crt_Account_Relationship__c>) context.newList,new Map<Id,Crt_Account_Relationship__c>(),new List<Crt_Account_Relationship__c>());
        //SF1-28998 - After Insert of Account Relationship record to call Eclerx API capture the Qualification status and Disqualification reason on Direct OA
        Crt_AccountRelationship_Service.invokeEclerx((List<Crt_Account_Relationship__c>) context.newList);
    
    }
    
    public override void beforeUpdate(Crt_TriggerContext context) {
       // Crt_AccountRelationship_Service.updateRelationStatusOnUpdate((List<Crt_Account_Relationship__c>) context.newList,(Map<Id,Crt_Account_Relationship__c>) context.oldMap);
       
    }
    public override void afterUpdate(Crt_TriggerContext context) {
        Crt_AccountRelationship_Service.updateEndDateOnCustAccTeam((List<Crt_Account_Relationship__c>) context.newList,(Map<Id,Crt_Account_Relationship__c>) context.oldMap);
        //SF1-1038 After update of Account Relationship record to update credit segment on billing legal entity account based on OA client segment
        Crt_AccountRelationship_Service.CreditSegmentationUpdater creditSegInstance= new Crt_AccountRelationship_Service.CreditSegmentationUpdater();
        creditSegInstance.updateLegalEntityCreditSegment((List<Crt_Account_Relationship__c>) context.newList,(Map<Id,Crt_Account_Relationship__c>) context.oldMap,new List<Crt_Account_Relationship__c>());
         // SF1-22748 - After Update of Account Relationship record to calculate revenue channel on Direct OA
        Crt_AccountRelationship_Service.calculateRevenueChannelOnAccount((List<Crt_Account_Relationship__c>) context.newList,(Map<Id,Crt_Account_Relationship__c>) context.oldMap,new List<Crt_Account_Relationship__c>());
    }
     
    public override void afterDelete(Crt_TriggerContext context) {
        //SF1-1038 After delete of Account Relationship record to update credit segment on billing legal entity account based on OA client segment
        Crt_AccountRelationship_Service.CreditSegmentationUpdater creditSegInstance= new Crt_AccountRelationship_Service.CreditSegmentationUpdater();
        creditSegInstance.updateLegalEntityCreditSegment(new List<Crt_Account_Relationship__c>(),(Map<Id,Crt_Account_Relationship__c>) context.oldMap,(List<Crt_Account_Relationship__c>) context.oldList);
        // SF1-22748 - After Update of Account Relationship record to calculate revenue channel on Direct OA
        Crt_AccountRelationship_Service.calculateRevenueChannelOnAccount(new List<Crt_Account_Relationship__c>(),(Map<Id,Crt_Account_Relationship__c>) context.oldMap,(List<Crt_Account_Relationship__c>) context.oldList);
    }
   
   
}