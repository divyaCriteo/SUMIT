/**
 * @description       : 
 * @author            : Niladri Chakraborty(Salesforce)
 * @group             : 
 * @last modified on  : 11-29-2024
 * @last modified by  : Niladri Chakraborty(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   11-21-2024   Niladri Chakraborty(Salesforce)   Initial Version
 * 2.0   12-10-2024   Divyanshi Sharma(Salesforce)      Updated AfterUpdate Method
**/
public without sharing class Crt_OpportunityLineItem_Handler extends Crt_Trigger_Handler {
    public override void beforeInsert(Crt_TriggerContext context){
        List<OpportunityLineItem> newList= (List<OpportunityLineItem>)context.newList;
        System.debug(newList.size());
        for(OpportunityLineItem objOppLineItem: (List<OpportunityLineItem>)context.newList){
            objOppLineItem.Crt_Revenue_Unit_Price__c=objOppLineItem.UnitPrice;
        }
    }
    public override void afterInsert(Crt_TriggerContext context) {
        List<OpportunityLineItem> oppLineItemList = new List<OpportunityLineItem>();
        Set<Id> opportunityLineItemIds = new Set<Id>();

        for(OpportunityLineItem objOppLineItem : (List<OpportunityLineItem>) context.newList){
            if(objOppLineItem.Crt_Number_of_Installment__c!=null){
                oppLineItemList.add(objOppLineItem);
                opportunityLineItemIds.add(objOppLineItem.Id);
            } 
        }
        if(!oppLineItemList.isEmpty()){
          Crt_OpportunityLineItem_Service.createRevenueSchedule(oppLineItemList,opportunityLineItemIds); 
        }
    }

    public override void afterUpdate(Crt_TriggerContext context) {
        Map<Id, OpportunityLineItem> oldOpportunityLineItemMap = (Map<Id,OpportunityLineItem>) context.oldMap;
        List<OpportunityLineItem> oppLineItemList = new List<OpportunityLineItem>();
        Boolean serviceDateChanged = false;
        Boolean endDateChanged = false;
        Boolean unitPriceChanged=false;
        
        for(OpportunityLineItem objOppLineItem : (List<OpportunityLineItem>) context.newList){
            serviceDateChanged = oldOpportunityLineItemMap != null && objOppLineItem.ServiceDate != oldOpportunityLineItemMap.get(objOppLineItem.Id).ServiceDate ? true : false;
            endDateChanged = oldOpportunityLineItemMap != null && objOppLineItem.CRT_End_Date__c != oldOpportunityLineItemMap.get(objOppLineItem.Id).CRT_End_Date__c ? true: false;
            unitPriceChanged= objOppLineItem.Crt_Revenue_Unit_Price__c != oldOpportunityLineItemMap.get(objOppLineItem.Id).Crt_Revenue_Unit_Price__c ? true : false;
            System.debug('changed unit price '+unitPriceChanged);
            System.debug('ObjLine item  '+objOppLineItem.Crt_Revenue_Unit_Price__c);
            if(unitPriceChanged || (objOppLineItem.ServiceDate != null && serviceDateChanged) || (objOppLineItem.CRT_End_Date__c != null && endDateChanged)){
                oppLineItemList.add(objOppLineItem);
            } 
        }
        if(!oppLineItemList.isEmpty()){
          Crt_OpportunityLineItem_Service.recalculateRevenueSchedules(oppLineItemList,oldOpportunityLineItemMap); 
        }    
    }
}