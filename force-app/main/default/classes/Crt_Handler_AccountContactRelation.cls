/**
 * @description       : Handler Class for AccountContactRelation Trigger
 * @author            : Divyanshi Sharma(Salesforce)
 * @group             : 
 * @created on        : 03-13-2025
**/
public without sharing class Crt_Handler_AccountContactRelation extends Crt_Trigger_Handler {
    
    public override void afterInsert(Crt_TriggerContext context){
        Crt_Service_AccountContactRelation.processACRForInvoices((Map<Id, AccountContactRelation>) context.newMap, null);
        Crt_Service_AccountContactRelation.processACRForBillContactRole((Map<Id, AccountContactRelation>) context.newMap, null);
    }
    
    public override void afterUpdate(Crt_TriggerContext context){
        Crt_Service_AccountContactRelation.processACRForInvoices((Map<Id, AccountContactRelation>) context.newMap, (Map<Id, AccountContactRelation>) context.oldMap);
        Crt_Service_AccountContactRelation.processACRForBillContactRole((Map<Id, AccountContactRelation>) context.newMap, (Map<Id, AccountContactRelation>) context.oldMap);
    }

    /*public override void beforeDelete(Crt_TriggerContext context){
        Crt_Service_AccountContactRelation.deleteUpdateACRForInvoices((Map<Id, AccountContactRelation>) context.oldMap);
    }*/

     public override void afterDelete(Crt_TriggerContext context){
        Crt_Service_AccountContactRelation.processACRForBillContactRole(null,(Map<Id, AccountContactRelation>) context.oldMap);
    }
}