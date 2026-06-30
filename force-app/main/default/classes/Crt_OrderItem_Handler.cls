/**
* @description       : Hanlder class for Order item trigger
* @author            : Madhu Mundra(Salesforce)
* @group             : 
* @last modified on  : 29-10-2025
* @last modified by  : Kalyani Vairagade (LTIM)        : 
* Modifications Log
* Ver   Date         Author                            Modification
* 1.0   02-01-2025   Madhu Mundra(Salesforce)         Initial Version
* 2.0   25-03-2025   Kalyani Vairagade (LTIM)         SF1-24635 - Added method afterUpdate to call service class method updateOrderOnOrderItemChange

**/

public without sharing class Crt_OrderItem_Handler extends Crt_Trigger_Handler{
    
    // public override void beforeInsert(Crt_TriggerContext context){
    //     Crt_OrderItem_Service.updateProductNeedsBillingSyncField((List<OrderItem>) context.newList);
      
    // }

    public override void beforeInsert(Crt_TriggerContext context){
    List<OrderItem> newItems = (List<OrderItem>) context.newList;
    Crt_OrderItem_Service.updateProductNeedsBillingSyncField(newItems);
    Crt_OrderItem_Service.populateBillingFrequencyFromOpportunity(newItems);
}

    public override void beforeUpdate(Crt_TriggerContext context){
        Crt_OrderItem_Service.updateProductNeedsBillingSyncField((List<OrderItem>) context.newList);
      //  Crt_OrderItem_Service.updatePreviousAmountField((List<OrderItem>) context.newList);
    }

    public override void afterUpdate(Crt_TriggerContext context){
        Crt_OrderItem_Service.updateOrderOnOrderItemChange((List<OrderItem>) context.newList,(Map<Id, OrderItem>) context.oldMap);
       
    }
}