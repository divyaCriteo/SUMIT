/*
Class Name : Crt_OrderItem_Service
Description : This class is used to call service layer of Order Item Trigger
Author : Madhu Mundra
Updated date : 02-Jan-2025
* Modifications Log
* Ver   Date         Author                            Modification
* 1.0   02-01-2025   Madhu Mundra(Salesforce)         Initial Version
* 2.0   25-03-2025   Kalyani Vairagade (LTIM)         Added method updateOrderOnOrderItemChange as part of SF1-24635 
* 3.0   20-12-2025   Rajni Kant Roy (LTIM)            SF1-26358 - Update previous amount for non completed order's order items
*/
public inherited sharing class Crt_OrderItem_Service {

     public static final String CLIENT_SIGNATURE_STATUS_NOT_SIGNED = 'Not Sent for Signature';
     public static final String CLIENT_SIGNATURE_STATUS_SIGNED = 'Signed';
     public static final String COMPLETED = 'Completed';
     public static final String PRODUCT_ID = 'productId';
     public static final String TOTAL_UNIT_PRICE = 'totalUnitPrice';
    
    
    
    /**
* @description : Method is called on before Insert/Update of OrderItem to update the field(Crt_Tech_ProductNeedsBillingSync__c) of OrderItem
* @param : List of new OrderItems and  List of Old OrderItems
* @return : void
*/
    
    public static void updateProductNeedsBillingSyncField (List<OrderItem> newOIList)
    {   
        // Create a set to collect Product2 Ids that need to be checked
        Set<Id> productIds = new Set<Id>();
        
        for (OrderItem oi : newOIList) {
            if (oi.Product2Id != null) {
                productIds.add(oi.Product2Id);
            }
        } 
        
        // Query the related Product2 records to get their Crt_Is_Billing_Sync__c field values
        Map<Id, Product2> productMap = new Map<Id, Product2>(
            [SELECT Id, Crt_Is_Billing_Sync__c FROM Product2 WHERE Id IN :productIds]);
        
        for (OrderItem oi : newOIList) {
            Boolean isproductMapIncludeOI = productMap.containsKey(oi.Product2Id);
            if (oi.Product2Id != null && isproductMapIncludeOI) {
                Product2 product = productMap.get(oi.Product2Id);
                
                if (product.Crt_Is_Billing_Sync__c == false) {
                    oi.Crt_Tech_ProductNeedsBillingSync__c  = 0;
                } else {
                    oi.Crt_Tech_ProductNeedsBillingSync__c  = 1;
                }
            }
        }        
    }
    
    /**
    * @description : SF1-24635 - Method is called on After update of order item when service date and end date change update isOrderMdified if client signature status of order is Signed 
    * @param : List of Order Items Records, Map of old OrderItems 
    * @return : void
    */
    public static void updateOrderOnOrderItemChange(List<OrderItem> newList, Map<Id, OrderItem> oldMap) {
        Set<Id> orderIdsToUpdate = new Set<Id>();

        // get orderItems where ServiceDate or EndDate changed
        if(!newList.isEmpty()){
            for (OrderItem orderItemNew : newList) {
                OrderItem orderItemOld = oldMap.get(orderItemNew.Id);
                Boolean isChangeServiceDate =orderItemNew.ServiceDate != orderItemOld.ServiceDate;
                Boolean isChangeEndDate =orderItemNew.EndDate != orderItemOld.EndDate;
                Boolean isChangeAmount =orderItemNew.TotalPrice != orderItemOld.TotalPrice;
                
                if (orderItemOld.OrderId!=null && (isChangeServiceDate || isChangeEndDate || isChangeAmount)) {
                        orderIdsToUpdate.add(orderItemOld.OrderId);
                }
            }
        }

        if (orderIdsToUpdate.isEmpty()) {
            return;
        }

        // get only signed Orders not already marked as modified
        List<Order> ordersToUpdate = [  SELECT Id, Crt_IsOrderModified__c, Crt_Client_Signature_Status__c,Crt_Client_Signature_Date__c
                                        FROM Order
                                        WHERE Id IN :orderIdsToUpdate
                                        AND Crt_Client_Signature_Status__c = :CLIENT_SIGNATURE_STATUS_SIGNED
                                        WITH SYSTEM_MODE
                                        ];

        for (Order objOrder : ordersToUpdate) {
            objOrder.Crt_IsOrderModified__c = true;
            objOrder.Crt_Client_Signature_Status__c = CLIENT_SIGNATURE_STATUS_NOT_SIGNED;
            objOrder.Crt_Client_Signature_Date__c =null;
        }

        if (!ordersToUpdate.isEmpty()) {
            update as System ordersToUpdate;
        }
    }


    //here 
    public static void populateBillingFrequencyFromOpportunity(List<OrderItem> newOIList) {
    Set<Id> orderIds = new Set<Id>();
    Set<Id> pbeIds = new Set<Id>();

    for (OrderItem oi : newOIList) {
        if (oi.OrderId != null) {
            orderIds.add(oi.OrderId);
        }
        if (oi.PricebookEntryId != null) {
            pbeIds.add(oi.PricebookEntryId);
        }
    }

    if (orderIds.isEmpty() || pbeIds.isEmpty()) {
        return;
    }

    Map<Id, Order> orderMap = new Map<Id, Order>([
        SELECT Id, OpportunityId
        FROM Order
        WHERE Id IN :orderIds
        WITH SYSTEM_MODE
    ]);

    Set<Id> opportunityIds = new Set<Id>();
    for (Order ord : orderMap.values()) {
        if (ord.OpportunityId != null) {
            opportunityIds.add(ord.OpportunityId);
        }
    }

    if (opportunityIds.isEmpty()) {
        return;
    }

    Map<String, OpportunityLineItem> oliByOppAndPbe = new Map<String, OpportunityLineItem>();

    for (OpportunityLineItem oli : [
        SELECT Id, OpportunityId, PricebookEntryId, Crt_Billing_Frequency__c
        FROM OpportunityLineItem
        WHERE OpportunityId IN :opportunityIds
        AND PricebookEntryId IN :pbeIds
        WITH SYSTEM_MODE
    ]) {
        String key = oli.OpportunityId + '_' + oli.PricebookEntryId;
        if (!oliByOppAndPbe.containsKey(key)) {
            oliByOppAndPbe.put(key, oli);
        }
    }

    for (OrderItem oi : newOIList) {
        Order ord = orderMap.get(oi.OrderId);
        if (ord == null || ord.OpportunityId == null || oi.PricebookEntryId == null) {
            continue;
        }

        String key = ord.OpportunityId + '_' + oi.PricebookEntryId;
        OpportunityLineItem oli = oliByOppAndPbe.get(key);

        if (oli != null) {
            oi.Crt_Billing_Frequency__c = oli.Crt_Billing_Frequency__c;
        }
    }
}
    
    
}