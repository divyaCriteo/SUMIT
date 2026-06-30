/**
* @description       : Update order items for non-completed orders when the order status changes to Completed, refreshing the previous amount field value.
* @author            : Rajni Kant Roy(LTIM)
* @group             : 
* Test Class         : CRT_OrderInvocableHandler_Test
* @last modified on  : 19-12-2025
* @last modified by  : Rajni Kant Roy(LTIM)
* Modifications Log
* Ver   Date         Author                            Modification
* 1.0   19-12-2025   Rajni Kant Roy(LTIM)              Initial Version SF1-26358
**/
public without sharing class CRT_OrderInvocableHandler {
    @InvocableMethod(
        label='Process Non Completed Orders'
        description='Processes non completed orders and updates related order items'
    )
    public static void processOrders(List<OrderRequest> orderRequests) {
        List<Order> ordList = !orderRequests.isEmpty() ? orderRequests[0].orders : NULL;
        Order contextOrder = !orderRequests.isEmpty() ? orderRequests[0].contextOrder : NULL;
        try{
            Set<Id> orderIds = new Set<Id>();
            for (Order orObj : ordList) {
                if (orObj!= null && orObj.Id != null) {
                    orderIds.add(orObj.Id);
                }
            }
            List<OrderItem> orderItems = [SELECT Id FROM OrderItem WHERE OrderId IN :orderIds AND OrderId != :contextOrder.Id AND Order.Status NOT IN ('Completed', 'Cancelled')];
            if(!orderItems.isEmpty()){
                update orderItems;
            }
         }
        catch(Exception ex){
            Crt_Helper_LogManager.pushDebug(ex.getMessage(), 'CRT_OrderInvocableHandler', contextOrder.Id);
        }
    }
    
     public class OrderRequest {
        @InvocableVariable(required=true)
        public List<Order> orders;
        @InvocableVariable(required=true)
        public Order contextOrder;
    }
}