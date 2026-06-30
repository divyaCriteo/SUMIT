/**
* @File Name : Crt_ContractTerminationCascadeQueue.cls
* @Description : Queueable class for handling contract termination cascading logic
* @Author : Ayushman Mishra
* @Modification Log :
*==============================================================================
* Ver | Date | Author| User Story | Modification
*==============================================================================
* 1.0 | March 31, 2026 |  Ayushman Mishra | SF1-27310  | Initial Version 
**/
public class Crt_ContractTerminationCascadeQueue implements Queueable {

    private Id contractId;
     private List<String> errors = new List<String>();

    public Crt_ContractTerminationCascadeQueue(Id contractId){
        this.contractId = contractId;
    }

    public void execute(QueueableContext context){


        Contract contractRec = getContract();
        if(contractRec == null || contractRec.EndDate == null){
            return;
        }


        List<Order> impactedOrderList = getImpactedOrders(contractRec);

        if(impactedOrderList.isEmpty()){
            return;
        }

        Set<Id> orderIdSet = new Set<Id>();
        Map<Id, String> originalStatusMap = new Map<Id, String>();
        List<Order> activatedOrderList = new List<Order>();

        for(Order orderRec : impactedOrderList){

            orderIdSet.add(orderRec.Id);

            if(orderRec.Status == 'Submitted' || orderRec.Status == 'Completed'){
                activatedOrderList.add(orderRec);
                originalStatusMap.put(orderRec.Id, orderRec.Status);
            }
        }

        List<OrderItem> orderItemList = getOrderItems(orderIdSet);

        // Step 1
        updateSubscriptions(contractRec);

        // Step 2
        clearOrderItems(orderItemList);

        // Step 2 (CRITICAL FIX: Status + Dates together)
        moveActivatedOrdersToInProgress(activatedOrderList, contractRec);

        // Step 4 (only non-activated orders)
        updateOrderDates(impactedOrderList, contractRec);

        // Step 5
        if(!originalStatusMap.isEmpty()){
            restoreOrderStatuses(originalStatusMap);
        }

    }

    // ===============================
    // DATA FETCH METHODS
    // ===============================

    private Contract getContract(){

        Contract contractRec = [
            SELECT Id, EndDate
            FROM Contract
            WHERE Id = :contractId
            LIMIT 1
        ];

        return contractRec;
    }

    private List<Order> getImpactedOrders(Contract contractRec){

        List<Order> impactedOrderList = [
            SELECT Id, EffectiveDate, EndDate, Status,Crt_TECH_Triggered_From_Automation__c
            FROM Order
            WHERE ContractId = :contractId
            AND EffectiveDate > :contractRec.EndDate
        ];

        return impactedOrderList;
    }

    private List<OrderItem> getOrderItems(Set<Id> orderIdSet){

        if(orderIdSet.isEmpty()) return new List<OrderItem>();

        List<OrderItem> orderItemList = [
            SELECT Id
            FROM OrderItem
            WHERE OrderId IN :orderIdSet
        ];

        return orderItemList;
    }

    // ===============================
    // PROCESSING METHODS
    // ===============================

    private void updateSubscriptions(Contract contractRec){

        List<vlocity_cmt__Subscription__c> subscriptionList = [
            SELECT Id, vlocity_cmt__EndDate__c
            FROM vlocity_cmt__Subscription__c
            WHERE vlocity_cmt__CurrentContractId__c = :contractId
            AND (vlocity_cmt__EndDate__c = null OR vlocity_cmt__EndDate__c > :contractRec.EndDate)
        ];


        for(vlocity_cmt__Subscription__c subscriptionRec : subscriptionList){
            subscriptionRec.vlocity_cmt__EndDate__c = contractRec.EndDate;
        }

        if(!subscriptionList.isEmpty()){
            try {
               Database.SaveResult[] subscriptionsSRList =  Database.update(subscriptionList,false);
               processSaveResults(subscriptionsSRList, 'Subscriptions');

            } catch (Exception ex) {Crt_Helper_LogManager.pushError(ex, 'Crt_ContractTerminationBatchAndSchedule Subscription', '');}
           
        }
    }

    // CRITICAL METHOD (handles both exceptions)
    private void moveActivatedOrdersToInProgress(List<Order> activatedOrderList, Contract contractRec){

        if(activatedOrderList.isEmpty()){
            return;
        }

        List<Order> orderUpdateList = new List<Order>();

        for(Order orderRec : activatedOrderList){

            orderUpdateList.add(new Order(
                Id = orderRec.Id,
                Status = 'In Progress',
                EffectiveDate = contractRec.EndDate,
                EndDate = contractRec.EndDate
            ));
        }

         if(!orderUpdateList.isEmpty()){
            try {
               Database.SaveResult[] orderList =  Database.update(orderUpdateList,false);
               processSaveResults(orderList, 'Orders');
            } catch (Exception ex) {    Crt_Helper_LogManager.pushError(ex, 'Crt_ContractTerminationBatchAndSchedule Orders', '');}
           
        }

    }

    private void clearOrderItems(List<OrderItem> orderItemList){

        if(orderItemList.isEmpty()){
            return;
        }

        for(OrderItem orderItemRec : orderItemList){
            orderItemRec.ServiceDate = null;
            orderItemRec.EndDate = null;
        }
        if(!orderItemList.isEmpty()){
            try {
               Database.SaveResult[] orderItemsList =  Database.update(orderItemList,false);
               processSaveResults(orderItemsList, 'Order Items');

            } catch (Exception ex) {Crt_Helper_LogManager.pushError(ex, 'Crt_ContractTerminationBatchAndSchedule Order Item', '');}
           
        }

    }

    private void updateOrderDates(List<Order> impactedOrderList, Contract contractRec){

        if(impactedOrderList.isEmpty()){
            return;
        }

        List<Order> orderUpdateList = new List<Order>();

        for(Order orderRec : impactedOrderList){

            // Skip activated orders
            if(orderRec.Status == 'Submitted' || orderRec.Status == 'Completed'){
                continue;
            }

            orderUpdateList.add(new Order(
                Id = orderRec.Id,
                EffectiveDate = contractRec.EndDate,
                EndDate = contractRec.EndDate
            ));
        }

        if(!orderUpdateList.isEmpty()){
            try {
               Database.SaveResult[] orderUpList =  Database.update(orderUpdateList,false);
               processSaveResults(orderUpList, 'Orders');

            } catch (Exception ex) { Crt_Helper_LogManager.pushError(ex, 'Crt_ContractTerminationBatchAndSchedule Order', ''); }
        }
    }

    private void restoreOrderStatuses(Map<Id, String> originalStatusMap){

        if(originalStatusMap.isEmpty()){
            return;
        }

        List<Order> orderUpdateList = new List<Order>();

        for(Id orderId : originalStatusMap.keySet()){

            String originalStatus = originalStatusMap.get(orderId);

            orderUpdateList.add(new Order(
                Id = orderId,
                Status = originalStatus,
                Crt_TECH_Triggered_From_Automation__c = true
            ));
        }
         if(!orderUpdateList.isEmpty()){
            try {
               Database.SaveResult[] orderUpList =  Database.update(orderUpdateList,false);
               processSaveResults(orderUpList, 'Orders');

            } catch (Exception ex) {Crt_Helper_LogManager.pushError(ex, 'Crt_ContractTerminationBatchAndSchedule Order', ''); }
        }

        
    }

    public void processSaveResults(Database.SaveResult[] srList, String objectName){
        for (Database.SaveResult sr : srList) {
            if(!sr.isSuccess()){
                Crt_Helper_LogManager.pushDataBaseError(sr.getErrors(), 'Crt_ContractTerminationCascadeQueue ' + objectName, sr.getId());
                for (Database.Error e : sr.getErrors()) {
                    errors.add('Update error ' + objectName + ' ' + sr.getId() + ': ' + e.getMessage());
                }    
            } else {
                
            }
        }
    }
}