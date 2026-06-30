public without sharing class Crt_ContractVersion_CloneForSubs {
    private static final String STATUS_ACTIVE = 'Active';
    private static final string CLASS_NAME = 'Crt_ContractVersion_CloneForSubs';
    public class CloneRequest {
        @InvocableVariable(label='Contract Version' required=true)
        public vlocity_cmt__ContractVersion__c contractVersion;
        
        @InvocableVariable(label='Relationships to Clone' required=false)
        public List<Crt_Subscription_Contact_Relationship__c> relationships;
        
        @InvocableVariable(label='Orders to Clone' required=false)
        public List<Order> orders;
        
        @InvocableVariable(label='Subscriptions to Clone' required=false)
        public List<vlocity_cmt__Subscription__c> subscriptions;
        
        @InvocableVariable(label='Previous Contract Version' required=true)
        public vlocity_cmt__ContractVersion__c previousContractVersion;
    }
    
    public class CloneResponse {
        @InvocableVariable(label='Cloned Orders' required=false)
        public List<Order> orders;
    }
    /**
* Clones and associates records for subscriptions, orders, and relationships.
* @param requests List of CloneRequest containing records to clone.
* @return List of CloneResponse with cloned orders.
*/
    @InvocableMethod(label='Clone Records for Subscriptions')
    public static List<CloneResponse> cloneAndAssociateRecords(List<CloneRequest> requests) {
        Map<Id, vlocity_cmt__Subscription__c> oldSubsToNew = new Map<Id, vlocity_cmt__Subscription__c>();
        Map<Id, vlocity_cmt__Subscription__c> parentOrderToSubMap = new Map<Id, vlocity_cmt__Subscription__c>();
        Map<Id, List<Order>> parentToChangeOrdersMap = new Map<Id, List<Order>>();
        Map<Id, Boolean> orderIsChangeOrderMap = new Map<Id, Boolean>();
        List<vlocity_cmt__Subscription__c> clonedSubs = new List<vlocity_cmt__Subscription__c>();
        List<Order> newOrders = new List<Order>();
        Map<Id, String> clonedOrderToOriginalStatusMap = new Map<Id, String>();
        Set<Id> ordersForSubUpdate = new Set<Id>();
        
        // Step 1: Identify Change Orders
        identifyChangeOrders(requests, parentToChangeOrdersMap, orderIsChangeOrderMap);
        
        // Step 2: Clone Subscriptions (ONLY for INITIAL Orders)
        cloneInitialSubscriptions(requests, orderIsChangeOrderMap, clonedSubs, parentOrderToSubMap);
        
        // Insert cloned subscriptions
        if(!clonedSubs.isEmpty()){
            try {
                insert clonedSubs;
            } catch (DmlException ex) {
                system.debug('Exception in inserting subscriptions: ' + ex.getMessage());
                Crt_Helper_LogManager.pushError(ex, CLASS_NAME, 'Subscription insert failed');
            }
        }
        
        // Step 3: Map Change Orders & Initial Orders and Link Newly Created Subscirptions
        mapChangeOrders(parentToChangeOrdersMap, parentOrderToSubMap, oldSubsToNew);
        mapInitialOrders(parentOrderToSubMap, requests, oldSubsToNew);
        // Step 4: Clone Orders by preserving Id
        cloneOrders(requests, oldSubsToNew, newOrders, clonedOrderToOriginalStatusMap);
        
        // Update new orders
        if(!newOrders.isEmpty()){
            try {
                update newOrders;
            } catch (DmlException ex) {
                system.debug('Exception in updating orders: ' + ex.getMessage());
                Crt_Helper_LogManager.pushError(ex, CLASS_NAME, 'Order update failed');
            }
        }
        
        // Step 5: Restore Status for Activated Orders
        //restoreOrderStatus(clonedOrderToOriginalStatusMap, orderIsChangeOrderMap);
        // ===============================
        // STEP 5: Identify latest orders
        // ===============================
        Set<Id> allOrderIds = new Map<Id, Order>(newOrders).keySet();
        
        Set<Id> selectedOrderIds = identifyLatestOrders(allOrderIds);
        
        // ===============================
        // STEP 6: Restore NON-selected orders
        // ===============================
        restoreOrderStatuses(
            allOrderIds,
            clonedOrderToOriginalStatusMap,
            selectedOrderIds
        );
        
        // ===============================
        // STEP 7: Trigger integration ONLY for selected orders
        // ===============================
        triggerIntegrationForSelectedOrders(
            selectedOrderIds,
            clonedOrderToOriginalStatusMap,
            orderIsChangeOrderMap
        );
        
        // Step 8: Update Subscriptions Data
        for(Order order : newOrders){
            ordersForSubUpdate.add(order.Id);
        }
        if(!ordersForSubUpdate.isEmpty()){
            updateSubscriptionsRelatedData(ordersForSubUpdate);
        }
        //SF1-26825
        try{
            getContractVersionInHierarchy(requests);
        }
        catch(Exception ex){
            System.debug('Exception in handling special amendment: ' + ex.getMessage());
            Crt_Helper_LogManager.pushError(ex, CLASS_NAME, 'Special Amendment handling failed');
            
        }
        CloneResponse response = new CloneResponse();
        response.orders = newOrders;
        List<CloneResponse> returnResponse = new List<CloneResponse>();
        returnResponse.add(response);
        return returnResponse;
    }
    
    /**
* Identifies change orders and populates parentToChangeOrdersMap and orderIsChangeOrderMap.
*/
    @TestVisible
    private static void identifyChangeOrders(List<CloneRequest> requests, Map<Id, List<Order>> parentToChangeOrdersMap, Map<Id, Boolean> orderIsChangeOrderMap) {
        for (CloneRequest req : requests) {
            if(req.orders != null){
                for (Order orderRec : req.orders){
                    if(orderRec.Status == 'Cancelled'){
                        continue;
                    }
                    if(orderRec.Type == 'Change Order' && orderRec.vlocity_cmt__ParentOrderId__c != null){
                        if(!parentToChangeOrdersMap.containsKey(orderRec.vlocity_cmt__ParentOrderId__c)){
                            parentToChangeOrdersMap.put(orderRec.vlocity_cmt__ParentOrderId__c, new List<Order>());
                        }
                        parentToChangeOrdersMap.get(orderRec.vlocity_cmt__ParentOrderId__c).add(orderRec);
                        orderIsChangeOrderMap.put(orderRec.Id, true);
                    } else {
                        orderIsChangeOrderMap.put(orderRec.Id, false);
                    }
                }
            }
        }
    }
    private static void cloneInitialSubscriptions(
        List<CloneRequest> requests,
        Map<Id, Boolean> orderIsChangeOrderMap,
        List<vlocity_cmt__Subscription__c> clonedSubs,
        Map<Id, vlocity_cmt__Subscription__c> parentOrderToSubMap
    ) {
        //NEW: Dedup map (CV + Service Account)
        Map<String, vlocity_cmt__Subscription__c> keyToClonedSubMap = new Map<String, vlocity_cmt__Subscription__c>();
        
        for (CloneRequest req : requests) {
            
            if(req.subscriptions == null || req.orders == null){
                continue;
            }
            
            for(Order orderRec : req.orders){
                
                // Skip Change Orders
                if(orderIsChangeOrderMap.get(orderRec.Id) == true){
                    continue;
                }
                
                Id serviceAccountId = orderRec.Crt_ClientPlatformAccount__c;
                
                if(serviceAccountId == null){
                    continue;
                }
                // Composite Key
                String key = req.contractVersion.Id + '-' + serviceAccountId;
                if(keyToClonedSubMap.containsKey(key)){
                    parentOrderToSubMap.put(orderRec.Id, keyToClonedSubMap.get(key));
                    continue;
                }
                
                for(vlocity_cmt__Subscription__c oldSub : req.subscriptions){
                    if(orderRec.Crt_Subscription__c == oldSub.Id){
                        vlocity_cmt__Subscription__c clonedSub = oldSub.clone(false, true, false, true);
                        clonedSub.Crt_Contract_Version__c = req.contractVersion.Id;
                        clonedSub.vlocity_cmt__StartDate__c = req.contractVersion.Crt_Effective_Start_Date__c;
                        clonedSub.vlocity_cmt__Status__c = STATUS_ACTIVE;
                        clonedSub.vlocity_cmt__SubscriptionNumber__c = replaceDatetimeNow(oldSub.vlocity_cmt__SubscriptionNumber__c);
                        clonedSub.Crt_SF1_GUID__c = UUID.randomUUID().toString();
                        clonedSubs.add(clonedSub);
                        
                        // store in dedup map
                        keyToClonedSubMap.put(key, clonedSub);
                        parentOrderToSubMap.put(orderRec.Id, clonedSub);
                        break; 
                    }
                }
            }
        }
    }
    /**
* Maps change orders to their parent subscriptions.
*/
    private static void mapChangeOrders(Map<Id, List<Order>> parentToChangeOrdersMap, Map<Id, vlocity_cmt__Subscription__c> parentOrderToSubMap, Map<Id, vlocity_cmt__Subscription__c> oldSubsToNew) {
        for(Id parentOrderId : parentToChangeOrdersMap.keySet()){
            vlocity_cmt__Subscription__c parentSub = parentOrderToSubMap.get(parentOrderId);
            if(parentSub != null){
                for(Order changeOrder : parentToChangeOrdersMap.get(parentOrderId)){
                    oldSubsToNew.put(changeOrder.Crt_Subscription__c, parentSub);
                }
            }
        }
    }
    
    /**
* Maps initial orders to their subscriptions.
*/
    private static void mapInitialOrders(Map<Id, vlocity_cmt__Subscription__c> parentOrderToSubMap, List<CloneRequest> requests, Map<Id, vlocity_cmt__Subscription__c> oldSubsToNew) {
        for(Id parentOrderId : parentOrderToSubMap.keySet()){
            for(CloneRequest req : requests){
                for(Order orderRec : req.orders){
                    if(orderRec.Id == parentOrderId){
                        oldSubsToNew.put(orderRec.Crt_Subscription__c, parentOrderToSubMap.get(parentOrderId));
                    }
                }
            }
        }
    }
    
    /**
* Clones orders and populates newOrders and clonedOrderToOriginalStatusMap.
*/
    private static void cloneOrders(List<CloneRequest> requests, Map<Id, vlocity_cmt__Subscription__c> oldSubsToNew, List<Order> newOrders, Map<Id, String> clonedOrderToOriginalStatusMap) {
        for (CloneRequest req : requests) {
            if(req.orders != null){
                for (Order orderRec : req.orders) {
                    Boolean shouldLinkSubscription = (((orderRec.Type == 'Initial') && (orderRec.Status == 'Submitted' || orderRec.Status == 'Completed' || orderRec.Status == 'Replaced')) || orderRec.Type == 'Change Order');
                    Order clonedOrder = orderRec.clone(true, true, false, true);
                    // Subscription mapping
                    if(oldSubsToNew.containsKey(orderRec.Crt_Subscription__c)){
                        clonedOrder.Crt_Subscription__c = shouldLinkSubscription? oldSubsToNew.get(orderRec.Crt_Subscription__c).Id : null;
                    }
                    clonedOrder.Crt_Contract_Version__c = req.contractVersion.Id;
                    clonedOrder.Crt_SF1_GUID__c = UUID.randomUUID().toString();
                    
                    // Date logic to Change Order Start Date to New CVs Start Date
                    if(req.previousContractVersion != null && req.previousContractVersion.Crt_Effective_Start_Date__c == orderRec.EffectiveDate){
                        clonedOrder.EffectiveDate = req.contractVersion.Crt_Effective_Start_Date__c;
                    }
                    // Status handling for Activated Orders and Change Orders
                    if(orderRec.Status == 'Submitted' || orderRec.Status == 'Completed' || orderRec.Status == 'Replaced'){
                        clonedOrder.Status = 'In Progress'; 
                        clonedOrder.Crt_TECH_Triggered_From_Automation__c = true;
                        clonedOrder.vlocity_cmt__SubmittedToOmDate__c = orderRec.ActivatedDate;
                        clonedOrderToOriginalStatusMap.put(clonedOrder.Id, orderRec.Status);
                    }
                    newOrders.add(clonedOrder);
                }
            }
        }
    }
    
    /**
* Restores order status after cloning.
*/
    @TestVisible
    private static void updateSubscriptionsRelatedData(Set<Id> orderIds){
        List<Order> newOrders = [SELECT ID, OrderNumber,Crt_Subscription__c FROM 
                                 Order WHERE Id IN :orderIds and Crt_Subscription__c != null WITH SECURITY_ENFORCED];
        
        Map<Id,String> subNumberUpdate = new Map<Id,String>();
        List<Id> subIdsForLogs = new List<Id>();
        for(Order order :newOrders){
            subNumberUpdate.put(order.Crt_Subscription__c, order.OrderNumber + '-'+ Datetime.now().formatGMT('yyyy-MM-dd HH:mm:ss\'Z\''));
        }
        List<vlocity_cmt__Subscription__c> subsToUpdate = new List<vlocity_cmt__Subscription__c>();
        for(Id subId : subNumberUpdate.keySet()){
            subIdsForLogs.add(subId);
            vlocity_cmt__Subscription__c currentSub = new vlocity_cmt__Subscription__c(Id = subId,
                                                                                       vlocity_cmt__SubscriptionNumber__c = subNumberUpdate.get(subId));
            subsToUpdate.add(currentSub);
        }
        
        if(!subsToUpdate.isEmpty()){
            try {
                update subsToUpdate;
            } catch (DmlException ex) {
                system.debug('Exception in updating subscriptions: ' + ex.getMessage());
                Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(subIdsForLogs, ','));
            }
        }
    }
    
    @TestVisible
    private static String replaceDatetimeNow(String input) {
        if (String.isBlank(input)) {return input;}
        List<String> parts = input.split('-', 2);
        if (parts.size() < 2) {return input;}
        
        String prefix = parts[0];
        String formatted = Datetime.now().formatGMT('yyyy-MM-dd HH:mm:ss\'Z\'');
        return prefix + '-' + formatted;
    }
    
    private static void getContractVersionInHierarchy(List<CloneRequest> requests){
        if(requests == null || requests.isEmpty()) return;
        
        Set<Id> contractIds = new Set<Id>();
        Map<Id, vlocity_cmt__ContractVersion__c> requestCVMap = new Map<Id, vlocity_cmt__ContractVersion__c>();
        
        for(CloneRequest req : requests){
            
            if(req.contractVersion == null) continue;
            
            vlocity_cmt__ContractVersion__c cv = req.contractVersion;
            
            if(cv.Crt_IsSpecialAmendment__c == true){
                contractIds.add(cv.vlocity_cmt__ContractId__c);
                requestCVMap.put(cv.Id, cv);
            }
        }
        
        if(contractIds.isEmpty()){
            return;
        }
        
        //  Fetch ALL CVs
        List<vlocity_cmt__ContractVersion__c> allCVs = [
            SELECT Id, vlocity_cmt__ContractId__c, vlocity_cmt__VersionNumber__c, Crt_IsSpecialAmendment__c
            FROM vlocity_cmt__ContractVersion__c
            WHERE vlocity_cmt__ContractId__c IN :contractIds
            ORDER BY vlocity_cmt__ContractId__c, vlocity_cmt__VersionNumber__c DESC
        ];
        
        Map<Id, List<vlocity_cmt__ContractVersion__c>> contractToCVs = new Map<Id, List<vlocity_cmt__ContractVersion__c>>();
        
        for(vlocity_cmt__ContractVersion__c cv : allCVs){
            if(!contractToCVs.containsKey(cv.vlocity_cmt__ContractId__c)){
                contractToCVs.put(cv.vlocity_cmt__ContractId__c, new List<vlocity_cmt__ContractVersion__c>());
            }
            contractToCVs.get(cv.vlocity_cmt__ContractId__c).add(cv);
        }
        
        //  Process each request
        for(CloneRequest req : requests){
            
            if(req.contractVersion == null) continue;
            
            vlocity_cmt__ContractVersion__c currentCV = req.contractVersion;
            
            if(currentCV.Crt_IsSpecialAmendment__c != true) continue;
            
            List<vlocity_cmt__ContractVersion__c> cvList = contractToCVs.get(currentCV.vlocity_cmt__ContractId__c);
            
            List<Id> cvIds = getAmendmentChainCVsFromList(
                cvList,
                currentCV.vlocity_cmt__VersionNumber__c
            );
            
            updateTerminatedSubscription(cvIds,currentCV.Crt_Effective_Start_Date__c);
        }
    }
    
    private static void updateTerminatedSubscription(List<Id> cvIds, Date newCVStartDate){
        try{
            List<vlocity_cmt__Subscription__c> subs = [
                SELECT Id, vlocity_cmt__EndDate__c
                FROM vlocity_cmt__Subscription__c
                WHERE Crt_Contract_Version__c IN :cvIds
                AND vlocity_cmt__Status__c = 'Terminated'
                AND vlocity_cmt__EndDate__c >= :newCVStartDate
            ];
            Date newEndDate = newCVStartDate.addDays(-1);
            for(vlocity_cmt__Subscription__c sub : subs){
                sub.vlocity_cmt__EndDate__c = newEndDate;
            }
            if(!subs.isEmpty()){
                update subs;
            }
        }catch (Exception ex){
            System.debug('Exception in handling special amendment: ' + ex.getMessage());
            Crt_Helper_LogManager.pushError(ex, 'Crt_ContractVersion_CloneForSubs Subscription', '');
        }   
        
        
    }
    
    private static List<Id> getAmendmentChainCVsFromList(
        List<vlocity_cmt__ContractVersion__c> cvs,
        Decimal currentVersion
    ){
        List<Id> result = new List<Id>();
        for(vlocity_cmt__ContractVersion__c cv : cvs){
            if(cv.vlocity_cmt__VersionNumber__c > currentVersion){
                continue;
            }
            result.add(cv.Id);
            if(cv.Crt_IsSpecialAmendment__c == false){
                break;
            }
        }
        return result;
    }
    
    
    private static Set<Id> identifyLatestOrders(Set<Id> orderIds){
        Set<Id> selectedOrderIds = new Set<Id>();
        
        if(orderIds.isEmpty()){
            return selectedOrderIds;
        }
        List<Order> orders = [
            SELECT Id,
            Type,
            vlocity_cmt__ParentOrderId__c,
            vlocity_cmt__SubmittedToOmDate__c
            FROM Order
            WHERE Id IN :orderIds
        ];
        
        Map<Id, List<Order>> parentToOrdersMap = new Map<Id, List<Order>>();
        
        for(Order orderRec : orders){
            Id parentId = (orderRec.Type == 'Change Order' && orderRec.vlocity_cmt__ParentOrderId__c != null)
                ? orderRec.vlocity_cmt__ParentOrderId__c
                : orderRec.Id;
            
            if(!parentToOrdersMap.containsKey(parentId)){
                parentToOrdersMap.put(parentId, new List<Order>());
            }
            
            parentToOrdersMap.get(parentId).add(orderRec);
        }
        
        for(Id parentId : parentToOrdersMap.keySet()){
            
            List<Order> groupedOrders = parentToOrdersMap.get(parentId);
            
            Order latestChangeOrder = null;
            Order initialOrder = null;
            
            for(Order orderRec : groupedOrders){
                
                if(orderRec.Type == 'Change Order'){
                    if(latestChangeOrder == null ||
                       (orderRec.vlocity_cmt__SubmittedToOmDate__c!=null && orderRec.vlocity_cmt__SubmittedToOmDate__c > latestChangeOrder.vlocity_cmt__SubmittedToOmDate__c)
                      ){
                          latestChangeOrder = orderRec;
                      }
                } else {
                    initialOrder = orderRec;
                }
            }
            
            Order selected = (latestChangeOrder != null)
                ? latestChangeOrder
                : initialOrder;
            if(selected != null){
                selectedOrderIds.add(selected.Id);
            }
        }
        return selectedOrderIds;
    }
    
    @TestVisible
    private static void restoreOrderStatuses(
        Set<Id> orderIds,
        Map<Id, String> orderToStatusMap,
        Set<Id> selectedOrderIds
    ){
        try{
            List<Order> ordersToUpdate = new List<Order>();
            for(Id orderId : orderIds){
                if(selectedOrderIds.contains(orderId)){
                    continue;
                }
                if(!orderToStatusMap.containsKey(orderId)){
                    continue;
                }
                String status = orderToStatusMap.get(orderId);     
                ordersToUpdate.add(new Order(
                    Id = orderId,
                    Status = status,
                    Crt_TECH_Triggered_From_Automation__c = true
                ));
            }
            if(!ordersToUpdate.isEmpty()){
                update ordersToUpdate;
            }
        }
        catch (Exception ex){
            Crt_Helper_LogManager.pushError(ex, 'Crt_ContractVersion_CloneForSubs restoreOrders', '');}
    }
    private static void triggerIntegrationForSelectedOrders(
        Set<Id> selectedOrderIds,
        Map<Id, String> orderToStatusMap,
        Map<Id, Boolean> orderIsChangeOrderMap
    ){
        try{
            
            List<Order> ordersToUpdate = new List<Order>();
            
            for(Id orderId : selectedOrderIds){
                
                Order upd = new Order(Id = orderId);
                
                if(orderToStatusMap.containsKey(orderId)){
                    String status = orderToStatusMap.get(orderId);
                    
                    if(status == 'Completed'){
                        status = 'Submitted';
                    }     
                    upd.Status = status;
                }     
                upd.Crt_TECH_Triggered_From_Automation__c = true;
                upd.Crt_TECH_Order_Already_Processed__c = false;
                upd.Crt_Sub_Integration_Status__c = 'New';
                upd.Crt_ClientPlatformAccount_ToBeCreated__c = 'No';
                upd.Crt_Integration_Status__c = 'New';
                ordersToUpdate.add(upd);
            }
            if(!ordersToUpdate.isEmpty()){
                update ordersToUpdate;
            } 
        }
        catch (Exception ex){
            system.debug('Exception in updating orders1: ' + ex.getMessage());            
            Crt_Helper_LogManager.pushError(ex, 'Crt_ContractVersion_CloneForSubs restoreOrders', '');}        
    }
}