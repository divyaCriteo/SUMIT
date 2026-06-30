/**
* @File Name : Crt_ContractTerminationBatchAndSchedule.cls
* @Description : Fetch the Contracts which have EndDate <= Today and Inactive it along with its related Objects(Order,Contract Version,Subscriptions, Account Relationships)
* @Author : Subhashish [LTIM]
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 22, 2025 |  Subhashish [LTIM]  | SF1-23001
* 1.1 | January 06, 2026 |  Subhashish [LTIM]  | SF1-26392
* 1.2 | January 12, 2026 |  Subhashish [LTIM]  | SF1-26763
* 1.3 | January 12, 2026 |  Subhashish [LTIM]  | SF1-26766 - Update Contractual relationship to look at Contract.CP.ContractedAgency instead of Contract.ContractedAgency
* 1.4 | January 15, 2026 |  Subhashish [LTIM]  | SF1-26823 - Updated dtTerminationObsolete & dtCancelled
* 1.5 | January 16, 2026 |  Kalyani [LTIM]     | SF1-26960 - Updated  dtCancelled logic
* 1.6 | January 26, 2026 | Kalyani [LTIM]      | SF1-27041 - update the start query and created manual step to run batch twice a day
* 1.7 | January 28, 2026 | Kalyani [LTIM]      | SF1-27054 - update method FetchSubscriptionsAndUpdate and FetchOrdersAndUpdate as per this ticket
* 1.7 | January 28, 2026 | Jyotishna [LTM]     | SF1-28152 - updated class for reparenting of orders.
*/
public class Crt_ContractTerminationBatchAndSchedule implements Schedulable, Database.Batchable<SObject>, Database.Stateful {
    
    
    /***************************** SCHEDULE **********************************************************/
    public void execute(SchedulableContext sc) {
        try {
            Date dt = Date.today();
            Crt_ContractTerminationBatchAndSchedule batch = new Crt_ContractTerminationBatchAndSchedule(dt);
            Integer scopeSize = 50;
            Database.executeBatch(batch, scopeSize);
        } catch (Exception ex) {
            
        }
    }
    
    /**
* Helper to programmatically create a daily schedule at 23:00 UTC.
* Cron format: Seconds Minutes Hours Day_of_month Month Day_of_week [Year]
* 0 0 23 * * ? = 23:00:00 UTC every day.
*
* To register the job once, run in Execute Anonymous:
*   Crt_ContractTerminationBatch.scheduleDailyAt2300UTC();
*
public static void scheduleDailyAt2300UTC() {
String jobName = 'Crt_ContractTerminationBatch_Daily_2300UTC';
String cron = '0 0 23 * * ?';
System.schedule(jobName, cron, new Crt_ContractTerminationBatchAndSchedule());
}
//  SF1-27041 New time to run batch twice a day 05:00 AM UTC
String jobNameMorning = 'Crt_ContractTerminationBatch_0500UTC';
String cronMorning = '0 0 5 * * ?';
System.schedule(jobNameMorning, cronMorning, new Crt_ContractTerminationBatchAndSchedule());

// 07:00 PM UTC (19:00 UTC)
String jobNameEvening = 'Crt_ContractTerminationBatch_1900UTC';
String cronEvening = '0 0 19 * * ?';
System.schedule(jobNameEvening, cronEvening, new Crt_ContractTerminationBatchAndSchedule());

*/
    
    /***********************************BATCH ************************************************************/
    
    
    // Counters
    private static final String CONTRACT_TERMINATION_REASON_CANCELLATION = 'Cancellation';
    private static final Set<String> CONTRACT_TERMINATION_REASONS = new Set<String>{'Termination','Obsolete','Cancellation'};
        private static final Set<String> CONTRACT_TERMINATION_OBSOLETE= new Set<String>{'Termination','Obsolete'};
            private static final String CONTRACT_STATUS_ACTIVATED = 'Activated';
    private static final String CONTRACT_STATUS_INACTIVE = 'Inactive'; 
    private static final String SUBSCRIPTION_STATUS_CANCELLED = 'Cancelled';
    private static final String SUBSCRIPTION_STATUS_TERMINATED = 'Terminated';
    private static final String ORDER_STATUS_CANCELLED = 'Cancelled';
    private static final String ORDER_STATUS_SUBMITTED = 'Submitted';
    private static final String ORDER_STATUS_COMPLETED = 'Completed';
    private static final String ORDER_STATUS_REPLACED = 'Replaced';
    private static final String ORDER_STATUS_INPROGRESS = 'In Progress';
    private static final String ORDER_SUB_STATUS_CANCELLED_ERROR = 'Cancelled - Error';
    private static final String ORDER_SUB_STATUS_CANCELLED_TERMINATION = 'Cancelled - Termination';
    private static final String ACCOUNT_RELATIONSHIP_STATUS_TERMINATED = 'Terminated';
    private static final Set<String> ACCOUNT_RELATIONSHIP_TYPES = new Set<String>{'Billed to','Contractual'};
        private static final String CP_STATUS_INACTIVE = 'Inactive'; 
    private static final String CP_STATUS_VALIDATED_INTERNALLY = 'Validated Internally';
    private static final String CONTRACT_VERSION_STATUS_INACTIVE = 'Inactive';  
    private static final String OPPORTUNITY_STAGE_Negotiation = 'Negotiation'; 
    
    
    
    private List<String> errors = new List<String>();
    private final Date dtConfig;
    public Crt_ContractTerminationBatchAndSchedule() {}
    public Crt_ContractTerminationBatchAndSchedule(Date dt) {
        this.dtConfig = (dt == null) ? Date.today() : dt;
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        // Capture and set trigger bypass; do it once at batch start
        //previousBypass = Crt_Trigger_Service.bypassTrigger;
        //Crt_Trigger_Service.bypassTrigger = true;
        //Set<String> terminationReasons = new Set<String>{'Termination','Obsolete','Cancellation'};
        return Database.getQueryLocator([
            SELECT 
            Id,
            Status,
            EndDate,
            vlocity_cmt__TerminationReason__c,
            Crt_Client_Legal_Entity__c,
            Crt_whoispayor__c,
            AccountId,
            Crt_Contracted_Agency__c,
            vlocity_cmt__OpportunityId__c,
            vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__c,
            Crt_Replaced_By__c,
            Crt_Replaced_By__r.Crt_Effective_Start_Date__c,//SF1-26825
            Crt_Replaced_By__r.vlocity_cmt__ContractId__c,
            StartDate
            FROM Contract 
            WHERE 
            Status != :CONTRACT_STATUS_INACTIVE AND EndDate != null
            AND ((EndDate <= :dtConfig AND vlocity_cmt__TerminationReason__c IN :CONTRACT_TERMINATION_OBSOLETE) 
                 OR (vlocity_cmt__TerminationReason__c =:CONTRACT_TERMINATION_REASON_CANCELLATION) 
                 OR (vlocity_cmt__TerminationReason__c = NULL AND EndDate <= :dtConfig)
                )
        ]);
    }
    
    public void execute(Database.BatchableContext bc, List<Contract> scope) {
        if (scope == null || scope.isEmpty()) {return;}
        Set<Id> contractIds = new Set<Id>();
        Map<Id,Contract> contractMap = new Map<Id,Contract>();
        Map<Id,Contract> contractCancelMap = new Map<Id,Contract>();
        for (Contract contractRec : scope) {
            // When cancellation story is developed , remove this vlocity_cmt__TerminationReason__c check and use this field directly at the place of setting the status of related objects.
            if (contractRec != null && contractRec.Id != null) { 
                contractIds.add(contractRec.Id);
                contractMap.put(contractRec.Id,contractRec);
                if(contractRec.vlocity_cmt__TerminationReason__c == CONTRACT_TERMINATION_REASON_CANCELLATION) {
                    contractCancelMap.put(contractRec.Id,contractRec);
                }
            }
        }
        if (contractIds.isEmpty()) {return;}
        
        FetchSubscriptionsAndUpdate(contractIds,contractMap); // Fetch Subscriptions & Update for both
        
        FetchOrdersAndUpdate(contractIds,contractMap); // Fetch Orders & Update for both
        
        FetchAccountRelationshipsAndUpdate(contractIds,contractMap); // Fetch Account Relationships & Update for both 
        
        FetchContractVersionsAndUpdate(contractIds,contractMap);//Fetch Contract Versions & Update for both
        
        FetchContractsAndUpdate(contractIds,contractMap);//Inactivate Contracts	for both
        
        FetchCPsAndUpdate(contractIds,contractMap);  // Fetch CP & Update for both
        
        if(!contractCancelMap.isEmpty()) {
            FetchOppAndUpdate(contractCancelMap);
        }// Fetch Opp & Update for Cancellation only}
        
    }
    
    
    public void finish(Database.BatchableContext bc) {
        // Restore previous bypass state
        //Crt_Trigger_Service.bypassTrigger = previousBypass;            
        for(String err : errors){
            system.debug('Finish Error: '+err);
        }
    }
    
    public void FetchSubscriptionsAndUpdate(Set<Id> contractIds, Map<Id,Contract> contractMap){
        try{
            List<vlocity_cmt__Subscription__c> subscriptionsToUpdate = new List<vlocity_cmt__Subscription__c>();
            Map<Id, vlocity_cmt__Subscription__c> updateMap = new Map<Id, vlocity_cmt__Subscription__c>();
            
            List<vlocity_cmt__Subscription__c> allSubscriptions = getSubscriptions(contractIds); // Fetch all subscriptions.
            
            for (vlocity_cmt__Subscription__c objSubscription : getSubscriptions(contractIds)) {                
                Contract objContract = contractMap.get(objSubscription.vlocity_cmt__CurrentContractId__c);
                if (objContract == null || objContract.EndDate == null) {
                    continue;
                }
                
                Integer orderCount = 0;
                Boolean hasEarlierOrEqualOrder = false;
                
                // related Orders SF1-27054
                Boolean isCancelled;
                if (objSubscription.Orders__r != null) {
                    for (Order objOrder : objSubscription.Orders__r) {
                        if (objOrder.EffectiveDate == null) {
                            continue;
                        }
                        orderCount++;
                        // related Orders SF1-27054
                        if (objContract.Crt_Replaced_By__c == null && objOrder.EffectiveDate <= objContract.EndDate) {
                            hasEarlierOrEqualOrder = true;
                            break;
                        }
                    }
                    if(objContract.Crt_Replaced_By__c == null){
                        // if only one order present where start date in future
                        isCancelled = (orderCount == 1 && !hasEarlierOrEqualOrder);
                    }
                    else{
                        isCancelled = objContract.vlocity_cmt__TerminationReason__c == CONTRACT_TERMINATION_REASON_CANCELLATION ? true : false; // Change Payor Scenario
                    }  
                }
                
                if (isCancelled) {
                    // -------- CANCELLED --------
                    subscriptionsToUpdate.add(
                        new vlocity_cmt__Subscription__c(
                            Id = objSubscription.Id,
                            vlocity_cmt__Status__c = SUBSCRIPTION_STATUS_CANCELLED,
                            vlocity_cmt__StartDate__c = objContract.Crt_Replaced_By__c != null ? objContract.EndDate : objSubscription.vlocity_cmt__StartDate__c, 
                            vlocity_cmt__EndDate__c = objContract.EndDate
                        )
                    );
                } else {
                    // -------- TERMINATED --------
                    Datetime dtTerminated;
                    if(objContract.Crt_Replaced_By__c == null){
                        dtTerminated = objContract.EndDate;
                    }
                    else{
                        dtTerminated = objSubscription.vlocity_cmt__EndDate__c == null || objSubscription.vlocity_cmt__EndDate__c > objContract.EndDate ? objContract.EndDate : objSubscription.vlocity_cmt__EndDate__c;
                    }
                    subscriptionsToUpdate.add(
                        new vlocity_cmt__Subscription__c(
                            Id = objSubscription.Id,
                            vlocity_cmt__Status__c = SUBSCRIPTION_STATUS_TERMINATED,
                            vlocity_cmt__EndDate__c = dtTerminated
                        )
                    );
                }
            }
            
            
            if (!subscriptionsToUpdate.isEmpty()) {
                Database.SaveResult[] subscriptionsSRList = Database.update(subscriptionsToUpdate, false);
                processSaveResults(subscriptionsSRList, 'Subscriptions');
            }
        } catch (Exception ex){
            Crt_Helper_LogManager.pushError(ex, 'Crt_ContractTerminationBatchAndSchedule Subscriptions', '');}//errors.add('FetchSubscriptionsAndUpdate:' + ex.getMessage());
    }
    
    public void FetchOrdersAndUpdate(Set<Id> contractIds, Map<Id, Contract> contractMap){
        List<Order> ordersToUpdate = new List<Order>();
        List<OrderItem> orderItemsToUpdate = new List<OrderItem>();
        Map<Id, Contract> orderToNewContractMap = new Map<Id, Contract>();
        Map<Id, Id> orderToSubscriptionMap = new Map<Id, Id>();
        Map<Id,String> orderToStatusMap = new Map<Id,String>();
        Map<Id, vlocity_cmt__ContractVersion__c> orderToNewCVMap = new Map<Id, vlocity_cmt__ContractVersion__c>();
        Map<Id, List<Id>> initialToChangeOrderMap = new Map<Id, List<Id>>();
        Map<Id, Boolean> orderIsChangeOrderMap = new Map<Id, Boolean>();
        try{
            
            // Required fields for FormulaEval included
            List<Order> orders = [
                SELECT Id, Status, EffectiveDate, EndDate, ContractId,
                AccountId, Account.Crt_Client_Name__c,
                Crt_Platform_Country__c, Crt_Platform__c,
                Crt_ClientPlatformAccount__c,
                OrderNumber,
                Contract.Crt_Replaced_By__c,
                Contract.Crt_Replaced_By__r.vlocity_cmt__ContractId__c,
                Crt_Replace_Previous_Order__c, Type,
                Crt_Subscription__c,
                vlocity_cmt__ParentOrderId__c,
                vlocity_cmt__SubmittedToOmDate__c,
                ActivatedDate,
                (SELECT Id, EndDate FROM OrderItems)
                FROM Order
                WHERE ContractId IN :contractIds
            ];
            
            // Fetch Change Payor Contracts
            Map<Id,Id> newChangePayorCVContractId = new Map<Id,Id>();
            for (Order cpOldOrder : orders) {
                if (contractMap.containsKey(cpOldOrder.ContractId) &&
                    contractMap.get(cpOldOrder.ContractId).Crt_Replaced_By__c != null) {
                        newChangePayorCVContractId.put( contractMap.get(cpOldOrder.ContractId).Crt_Replaced_By__c,
                                                       contractMap.get(cpOldOrder.ContractId).Crt_Replaced_By__r.vlocity_cmt__ContractId__c);                        
                    }
            }
            
            Map<Id, Contract> changePayorContractMap = new Map<Id, Contract>();
            Map<Id, vlocity_cmt__ContractVersion__c> changePayorContractContractVersionMap = new Map<Id, vlocity_cmt__ContractVersion__c>();
            if (!newChangePayorCVContractId.isEmpty()) {
                changePayorContractMap = new Map<Id, Contract>(
                    [SELECT Id, StartDate,vlocity_cmt__ActiveContractVersionId__c,Crt_Contracted_Agency__c,Crt_Client_Legal_Entity__c FROM Contract WHERE Id IN :newChangePayorCVContractId.values()]
                );
                for(vlocity_cmt__ContractVersion__c cvRec:[Select vlocity_cmt__ContractId__c,Id,Crt_Send_Bill_Option__c,Crt_Effective_Start_Date__c from vlocity_cmt__ContractVersion__c where Id IN :newChangePayorCVContractId.keySet()]){
                    changePayorContractContractVersionMap.put(cvRec.vlocity_cmt__ContractId__c,cvRec);
                }
            }
            
            for (Order orderRec : orders) {
                
                if (orderRec == null) continue;
                
                Contract parentContract = contractMap.get(orderRec.ContractId);
                String terminationReason = parentContract.vlocity_cmt__TerminationReason__c;
                Boolean isChangePayor = parentContract.Crt_Replaced_By__c != null;
                
                // ===============================
                // CHANGE PAYOR + CANCELLATION
                // ===============================
                if (isChangePayor && terminationReason == CONTRACT_TERMINATION_REASON_CANCELLATION && orderRec.Status != ORDER_STATUS_CANCELLED) {
                    // Create a Map of Parent Initial Order and Change Orders to link newly created Subscription
                    if(orderRec.Type=='Change Order' && orderRec.vlocity_cmt__ParentOrderId__c != null){
                        if (!InitialToChangeOrderMap.containsKey(orderRec.vlocity_cmt__ParentOrderId__c)) {
                            InitialToChangeOrderMap.put(orderRec.vlocity_cmt__ParentOrderId__c, new List<Id>());
                        }
                        InitialToChangeOrderMap.get(orderRec.vlocity_cmt__ParentOrderId__c).add(orderRec.Id);
                        orderIsChangeOrderMap.put(orderRec.Id, true);
                    }
                    else{
                        orderIsChangeOrderMap.put(orderRec.Id, false);
                    }
                    
                    Contract newContract = changePayorContractMap.get(parentContract.Crt_Replaced_By__r.vlocity_cmt__ContractId__c);
                    vlocity_cmt__ContractVersion__c newCV = changePayorContractContractVersionMap.get(newContract.Id);
                    if (newContract != null && newContract.StartDate <= parentContract.StartDate) {                                
                        Date updatedStartDate = orderRec.EffectiveDate;                            
                        if (orderRec.EffectiveDate == parentContract.StartDate) {
                            updatedStartDate = newContract.StartDate;
                        }
                        if ((orderRec.Status == ORDER_STATUS_SUBMITTED ||  orderRec.Status == ORDER_STATUS_COMPLETED || orderRec.Status == ORDER_STATUS_REPLACED) || (orderRec.Type=='Change Order' && orderRec.Crt_Subscription__c !=null)) { // only for submitted and completed
                            orderToNewContractMap.put(orderRec.Id, newContract);
                            orderToNewCVMap.put(orderRec.Id, newCV);
                            orderToStatusMap.put(orderRec.Id, orderRec.Status);
                        }
                        
                        
                        //  RE-PARENT (NO CANCEL)
                        ordersToUpdate.add(new Order(
                            Id = orderRec.Id,
                            ContractId = newContract.Id,
                            Crt_Contract_Version__c = newCV.Id,
                            EffectiveDate = updatedStartDate,
                            // EndDate = updatedStartDate,
                            Crt_TECH_Triggered_From_Automation__c = true,
                            Crt_Replace_Previous_Order__c =
                            (orderRec.Type == 'Change order' &&
                             String.isBlank(orderRec.Crt_Replace_Previous_Order__c))
                            ? 'No'
                            : orderRec.Crt_Replace_Previous_Order__c,
                            Status = (orderRec.Status == ORDER_STATUS_SUBMITTED ||  orderRec.Status == ORDER_STATUS_COMPLETED || orderRec.Status == ORDER_STATUS_REPLACED) ? ORDER_STATUS_INPROGRESS : orderRec.Status,
                            Crt_Subscription__c = NULL,
                            vlocity_cmt__SubmittedToOmDate__c = orderRec.ActivatedDate
                        ));
                        
                        // Order Items alignment
                        for (OrderItem orderItemsRec : orderRec.OrderItems) {
                            orderItemsToUpdate.add(new OrderItem(
                                Id = orderItemsRec.Id,
                                ServiceDate = updatedStartDate
                            ));
                        }
                        
                    }
                }
                
                // ===============================
                //  EXISTING TERMINATION LOGIC
                // ===============================
                else{
                    Date dtTerminationObsolete =
                        (orderRec.EffectiveDate != null && orderRec.EffectiveDate > parentContract.EndDate)
                        ? parentContract.EndDate
                        : (orderRec.EndDate != null && orderRec.EndDate < parentContract.EndDate)
                    ? orderRec.EndDate
                        : parentContract.EndDate;
                    
                    Date dtOrderStartDate =
                        (orderRec.EffectiveDate != null && orderRec.EffectiveDate > parentContract.EndDate)
                        ? parentContract.EndDate
                        : orderRec.EffectiveDate;
                    
                    Date dtCancelled = parentContract.EndDate;
                    
                    Date oEndDateFinal =
                        terminationReason == CONTRACT_TERMINATION_REASON_CANCELLATION
                        ? dtCancelled
                        : dtTerminationObsolete;
                    
                    Date orderItemEndDate =
                        (orderRec.EffectiveDate != null &&
                         orderRec.Contract.Crt_Replaced_By__c != null &&
                         orderRec.EffectiveDate > parentContract.EndDate)
                        ? null
                        : oEndDateFinal;
                    
                    String oSubStatus =
                        terminationReason == CONTRACT_TERMINATION_REASON_CANCELLATION
                        ? ORDER_SUB_STATUS_CANCELLED_ERROR
                        : ORDER_SUB_STATUS_CANCELLED_TERMINATION;
                    
                    String oSubStatusFinal =
                        (orderRec.EffectiveDate != null && orderRec.EffectiveDate > parentContract.EndDate)
                        ? ORDER_SUB_STATUS_CANCELLED_ERROR
                        : oSubStatus;
                    
                    if (orderRec.Status == null || orderRec.Status != ORDER_STATUS_CANCELLED) {
                        ordersToUpdate.add(new Order(
                            Id = orderRec.Id,
                            Status = ORDER_STATUS_CANCELLED,
                            Crt_Sub_Status__c = oSubStatusFinal,
                            EndDate = oEndDateFinal,
                            EffectiveDate = dtOrderStartDate,
                            Crt_TECH_Triggered_From_Automation__c = true,
                            Crt_Replace_Previous_Order__c =
                            (orderRec.Type == 'Change order' &&
                             String.isBlank(orderRec.Crt_Replace_Previous_Order__c))
                            ? 'No'
                            : orderRec.Crt_Replace_Previous_Order__c
                        ));
                    }
                    
                    for (OrderItem orderItemsRec : orderRec.OrderItems) {
                        orderItemsToUpdate.add(new OrderItem(
                            Id = orderItemsRec.Id,
                            ServiceDate = orderItemEndDate,
                            EndDate = orderItemEndDate
                        ));
                    } 
                }
                
            }
            
            // Update Order Items
            if (!orderItemsToUpdate.isEmpty()) {
                Database.update(orderItemsToUpdate, false);
            }
            //  Update Orders
            if (!ordersToUpdate.isEmpty()) {
                Database.update(ordersToUpdate, false);
            }
            // SUBSCRIPTION CREATION
            // ===============================
            if (!orderToNewContractMap.isEmpty()) {
                Map<Id, Order> orderMap = new Map<Id, Order>(orders);
                CreateSubscriptionsForReparentOrders(
                    orderToNewContractMap,
                    orderToNewCVMap,
                    orderMap,
                    orderToStatusMap,
                    InitialToChangeOrderMap,
                    orderIsChangeOrderMap
                );
                
            }
            
        } catch (Exception ex){
            Crt_Helper_LogManager.pushError(
                ex,
                'Crt_ContractTerminationBatchAndSchedule Orders',
                ''
            );
        }
    }
    public void CreateSubscriptionsForReparentOrders(
        Map<Id, Contract> orderToNewContractMap,
        Map<Id, vlocity_cmt__ContractVersion__c> orderToNewCVMap,
        Map<Id, Order> orderMap,
        Map<Id,String> orderToStatusMap,
        Map<Id,List<Id>> InitialToChangeOrderMap,
        Map<Id, Boolean> orderIsChangeOrderMap
    ) {
        
        List<vlocity_cmt__Subscription__c> subsToInsert = new List<vlocity_cmt__Subscription__c>();
        Map<Id, Id> orderToSubscriptionMap = new Map<Id, Id>();
        Map<Id, vlocity_cmt__Subscription__c> orderToSubRecordMap = new Map<Id, vlocity_cmt__Subscription__c>();
        
        // NEW: Dedup map (Contract + Service Account)
        Map<String, vlocity_cmt__Subscription__c> contractServiceToNewSubMap = new Map<String, vlocity_cmt__Subscription__c>();
        
        Datetime dt = System.now();
        String formattedDt = dt.formatGMT('yyyy-MM-dd HH:mm:ss\'Z\'');
        
        for (Id orderId : orderToNewContractMap.keySet()) {
            
            Order orderRec = orderMap.get(orderId);
            
            // Skip Change Orders
            if (orderRec.vlocity_cmt__ParentOrderId__c != null) {
                continue;
            }
            
            Contract newContract = orderToNewContractMap.get(orderId);
            vlocity_cmt__ContractVersion__c newCV = orderToNewCVMap.get(orderId);
            
            Id serviceAccountId = orderRec.Crt_ClientPlatformAccount__c;
            
            if(serviceAccountId == null){
                continue;
            }
            
            // Composite Key
            String key = newContract.Id + '-' + serviceAccountId;
            
            if(contractServiceToNewSubMap.containsKey(key)){
                
                vlocity_cmt__Subscription__c existingSub = contractServiceToNewSubMap.get(key);
                orderToSubRecordMap.put(orderId, existingSub);
                
                continue;
            }
            String SUBSCRIPTION_NAME_FORMULA =
                'TEXT(YEAR(EffectiveDate)) & " - " &' +
                'TEXT(MONTH(EffectiveDate)) & " - " &' +
                'LEFT(Account.Crt_Client_Name__c, ' +
                '(80 - LEN(TEXT(YEAR(EffectiveDate)) & " - " & TEXT(MONTH(EffectiveDate)) & " - ") ' +
                '- LEN(" - " & TEXT(Crt_Platform_Country__c) & " - " & TEXT(Crt_Platform__c)))) ' +
                '& " - " & TEXT(Crt_Platform_Country__c) & " - " & TEXT(Crt_Platform__c)';
            
            String subName = (String) Crt_ApexDynamicFormulaEvaluator.evaluate(
                orderRec,
                'Order',
                SUBSCRIPTION_NAME_FORMULA,
                'STRING'
            );
            
            vlocity_cmt__Subscription__c sub = new vlocity_cmt__Subscription__c();
            
            sub.Name = subName;
            sub.vlocity_cmt__AccountId__c = orderRec.AccountId;
            sub.vlocity_cmt__CurrentContractId__c = newContract.Id;
            sub.Crt_Contract_Version__c = newCV.Id;
            sub.Crt_Service_Account__c = serviceAccountId;
            sub.vlocity_cmt__StartDate__c = newCV?.Crt_Effective_Start_Date__c;
            sub.vlocity_cmt__Status__c = 'Active';
            sub.Crt_Contracted_Agency__c = newContract?.Crt_Contracted_Agency__c;
            sub.Crt_Grouping_Option__c = 'Not Grouped';
            sub.Crt_Send_Bill_Option__c = newCV?.Crt_Send_Bill_Option__c;
            sub.Crt_Split_Option__c = 'By IO';
            sub.vlocity_cmt__BillingAccountId__c = newContract?.Crt_Client_Legal_Entity__c;
            sub.vlocity_cmt__SubscriptionNumber__c =
                orderRec.OrderNumber + '-' + formattedDt;
            
            subsToInsert.add(sub);
            
            contractServiceToNewSubMap.put(key, sub);
            orderToSubRecordMap.put(orderId, sub);
        }
        
        // ===============================
        // INSERT SUBSCRIPTIONS
        // ===============================
        if (!subsToInsert.isEmpty()) {
            
            insert subsToInsert;
            
            for (Id parentOrderId : orderToSubRecordMap.keySet()) {
                
                Id subId = orderToSubRecordMap.get(parentOrderId).Id;
                
                // Assign to parent
                orderToSubscriptionMap.put(parentOrderId, subId);
                
                // Assign to Change Orders
                if (InitialToChangeOrderMap.containsKey(parentOrderId)) {
                    for (Id childOrderId : InitialToChangeOrderMap.get(parentOrderId)) {
                        System.debug('Linking Subscription ' + subId + ' to Child Order ' + childOrderId);
                        orderToSubscriptionMap.put(childOrderId, subId);
                    }
                }
            }
            
            // ===============================
            // Identify latest orders
            // ===============================
            Set<Id> selectedOrderIds = identifyLatestOrders(orderToSubscriptionMap.keySet());
            
            // ===============================
            // Final update
            // ===============================
            UpdateReParentOrdersWithSubscription(
                orderToSubscriptionMap,
                orderToStatusMap,
                orderIsChangeOrderMap,
                selectedOrderIds
            );
        }
        
    }
    
    @TestVisible
    private Set<Id> identifyLatestOrders(Set<Id> orderIds){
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
                    
                    if((latestChangeOrder == null && orderRec.vlocity_cmt__SubmittedToOmDate__c!=null)  ||
                       (orderRec.vlocity_cmt__SubmittedToOmDate__c!=null && orderRec.vlocity_cmt__SubmittedToOmDate__c > latestChangeOrder.vlocity_cmt__SubmittedToOmDate__c)
                      ){          
                          latestChangeOrder = orderRec;
                      }
                    
                } else {
                    initialOrder = orderRec;
                }
            }
            Order selectedOrder = (latestChangeOrder != null)
                ? latestChangeOrder
                : initialOrder;
            
            if(selectedOrder != null){
                selectedOrderIds.add(selectedOrder.Id);
            }
        }
        
        return selectedOrderIds;
    }
    public void UpdateReParentOrdersWithSubscription(
        Map<Id, Id> orderToSubscriptionMap,
        Map<Id, String> orderToStatusMap,
        Map<Id, Boolean> orderIsChangeOrderMap,
        Set<Id> selectedOrderIds
    ){
        try{
            
            if(orderToSubscriptionMap.isEmpty()){
                return;
            }
            
            List<Order> ordersToUpdate = new List<Order>();
            
            for(Id orderId : orderToSubscriptionMap.keySet()){
                
                ordersToUpdate.add(new Order(
                    Id = orderId,
                    Crt_Subscription__c = orderToSubscriptionMap.get(orderId)
                    //Crt_TECH_Triggered_From_Automation__c = false
                ));
            }
            
            if(!ordersToUpdate.isEmpty()){
                Database.SaveResult[] sr = Database.update(ordersToUpdate, false);
                processSaveResults(sr, 'Orders');
            }
            
            // STEP 1: Restore ALL other orders
            restoreOrderStatuses(
                orderToSubscriptionMap.keySet(),
                orderToStatusMap,
                selectedOrderIds
            );
            // STEP 2: Trigger integration for Latest orders
            triggerIntegrationForSelectedOrders(
                selectedOrderIds,
                orderToStatusMap,
                orderIsChangeOrderMap
            );
            
        } catch(Exception ex){
            Crt_Helper_LogManager.pushError(ex, 'Crt_ContractTerminationBatchAndSchedule Orders', '');
        }
    }
    @TestVisible
    private void restoreOrderStatuses(
        Set<Id> orderIds,
        Map<Id, String> orderToStatusMap,
        Set<Id> selectedOrderIds
    ){
        try{
            
            if(orderIds.isEmpty()){
                return;
            }
            
            List<Order> ordersToUpdate = new List<Order>();
            
            for(Id orderId : orderIds){
                
                // Skip selected (already updated)
                if(selectedOrderIds.contains(orderId)){
                    continue;
                }
                
                if(!orderToStatusMap.containsKey(orderId)){
                    continue;
                }
                String status = orderToStatusMap.get(orderId);
                
                /*if(status == ORDER_STATUS_COMPLETED){
status = ORDER_STATUS_SUBMITTED;
}*/
                
                ordersToUpdate.add(new Order(
                    Id = orderId,
                    Status = status,
                    Crt_TECH_Triggered_From_Automation__c = true
                ));
            }
            
            if(!ordersToUpdate.isEmpty()){
                update ordersToUpdate;
            }
            
        } catch(Exception ex){
            Crt_Helper_LogManager.pushError(ex, 'restoreOrderStatuses', '');
        }
    }
    @TestVisible
    private void triggerIntegrationForSelectedOrders(
        Set<Id> selectedOrderIds,
        Map<Id, String> orderToStatusMap,
        Map<Id, Boolean> orderIsChangeOrderMap
    ){
        
        try{
            
            if(selectedOrderIds.isEmpty()){
                return;
            }
            
            List<Order> ordersToUpdate = new List<Order>();
            
            for(Id orderId : selectedOrderIds){
                
                Order selectedOrder = new Order(Id = orderId);
                
                if(orderToStatusMap.containsKey(orderId)){
                    String status = orderToStatusMap.get(orderId);
                    
                    if(status == ORDER_STATUS_COMPLETED){
                        status = ORDER_STATUS_SUBMITTED;
                    }
                    
                    selectedOrder.Status = status;
                }
                
                selectedOrder.Crt_TECH_Triggered_From_Automation__c = true;
                selectedOrder.Crt_TECH_Order_Already_Processed__c = false;
                
                selectedOrder.Crt_Sub_Integration_Status__c = 'New';
                selectedOrder.Crt_ClientPlatformAccount_ToBeCreated__c = 'No';
                selectedOrder.Crt_Integration_Status__c = 'New';
                
                ordersToUpdate.add(selectedOrder);
                
            }
            
            if(!ordersToUpdate.isEmpty()){
                update ordersToUpdate;
            }
            
        } catch(Exception ex){
            Crt_Helper_LogManager.pushError(ex, 'triggerIntegrationForSelectedOrders', '');
        }
    }
    public void FetchAccountRelationshipsAndUpdate(Set<Id> contractIds, Map<Id,Contract> contractMap){
        
        try{
            List<Crt_Account_Relationship__c> accRelationshipsToUpdate = new List<Crt_Account_Relationship__c>(); 
            List<Crt_Account_Relationship__c> accRelationshipsToDelete = new List<Crt_Account_Relationship__c>();
            Set<Id> OAIds = new Set<Id>(); 
            Set<Id> LEIds = new Set<Id>();
            Set<Id> ALEIds = new Set<Id>();
            Map<String,Contract> LEOATerminteContractsMap = new Map<String,Contract>();
            Map<String,Contract> ALEOATerminteContractsMap = new Map<String,Contract>();
            Map<String,Contract> TerminateCancelContractsMap = new Map<String,Contract>();
            for(Id cId : contractMap.keyset()){
                OAIds.add(contractMap.get(cId).AccountId);
                if(contractMap.get(cId).Crt_whoispayor__c == 'Client'){
                    LEIds.add(contractMap.get(cId).Crt_Client_Legal_Entity__c);
                    TerminateCancelContractsMap.put(contractMap.get(cId).Crt_Client_Legal_Entity__c+'-'+contractMap.get(cId).AccountId,contractMap.get(cId));
                } else if (contractMap.get(cId).Crt_whoispayor__c == 'Contracted Agency'){
                    LEIds.add(contractMap.get(cId).Crt_Contracted_Agency__c);
                    TerminateCancelContractsMap.put(contractMap.get(cId).Crt_Contracted_Agency__c+'-'+contractMap.get(cId).AccountId,contractMap.get(cId));
                }
                ALEIds.add(contractMap.get(cId).vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__c);
                TerminateCancelContractsMap.put(contractMap.get(cId).vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__c+'-'+contractMap.get(cId).AccountId,contractMap.get(cId));
                
            } 
            
            Set<Id> billToAndContractualIds = new Set<Id>();
            billToAndContractualIds.addall(LEIds);
            billToAndContractualIds.addall(ALEIds);
            
            
            Map<String,Id> BillToOtherActiveContractMap = new Map<String,Id>();
            Map<String,Id> ContractualOtherActiveContractMap = new Map<String,Id>();
            
            List<Contract> otherActiveContracts = [Select Id,AccountId,Crt_Client_Legal_Entity__c,Crt_Contracted_Agency__c,vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__c FROM Contract WHERE AccountId IN: OAIds AND (Crt_Client_Legal_Entity__c IN :LEIds OR Crt_Contracted_Agency__c IN :LEIds OR vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__r.Id IN :ALEIds) 
                                                   AND Id NOT IN: contractIds AND Status = :CONTRACT_STATUS_ACTIVATED] ;
            
            for(Contract contractRec : otherActiveContracts){
                if(contractRec.Crt_Client_Legal_Entity__c!=null)BillToOtherActiveContractMap.put(contractRec.Crt_Client_Legal_Entity__c+'-'+contractRec.AccountId,contractRec.Id);
                if(contractRec.Crt_Contracted_Agency__c!=null)BillToOtherActiveContractMap.put(contractRec.Crt_Contracted_Agency__c+'-'+contractRec.AccountId,contractRec.Id);
                ContractualOtherActiveContractMap.put(contractRec?.vlocity_cmt__QuoteId__r?.Crt_Contracted_Agency__c+'-'+contractRec.AccountId,contractRec.Id);
            }
            
            List<Crt_Account_Relationship__c> billedToContractualRels = [SELECT Id,Crt_To_Account__c,Crt_From_Account__c,Crt_End_Date__c,Crt_Relation_Type__c,Crt_Start_Date__c FROM Crt_Account_Relationship__c 
                                                                         WHERE Crt_Relation_Type__c IN :ACCOUNT_RELATIONSHIP_TYPES 
                                                                         AND Crt_To_Account__c IN :billToAndContractualIds
                                                                         AND Crt_From_Account__c IN :OAIds AND Crt_Relation_Status__c != :ACCOUNT_RELATIONSHIP_STATUS_TERMINATED];
            for(Crt_Account_Relationship__c rel : billedToContractualRels){
                String LEOAKey = rel.Crt_To_Account__c+'-'+rel.Crt_From_Account__c;
                if(TerminateCancelContractsMap.containskey(LEOAKey)){
                    if((rel.Crt_Relation_Type__c == 'Billed to' && !BillToOtherActiveContractMap.containskey(LEOAKey)) || 
                       (rel.Crt_Relation_Type__c == 'Contractual' && !ContractualOtherActiveContractMap.containskey(LEOAKey)) ){
                           Date updatedACREndDate = TerminateCancelContractsMap.get(LEOAKey).EndDate;
                           Date updatedACRStartDate = rel.Crt_Start_Date__c;
                           if(rel.Crt_Start_Date__c != null && rel.Crt_Start_Date__c > updatedACREndDate){
                               updatedACRStartDate = updatedACREndDate;
                               updatedACREndDate = updatedACREndDate;
                           }
                           accRelationshipsToUpdate.add(new Crt_Account_Relationship__c(
                               Id = rel.Id,
                               Crt_Start_Date__c = updatedACRStartDate, 
                               Crt_End_Date__c = updatedACREndDate
                           ));
                       }
                }
            }
            if (!accRelationshipsToUpdate.isEmpty()) {    
                Database.SaveResult[] accRelationsSRList = Database.update(accRelationshipsToUpdate, false);
                processSaveResults(accRelationsSRList, 'Account Relationships');
            }
        } catch (Exception ex){
            Crt_Helper_LogManager.pushError(ex, 'Crt_ContractTerminationBatchAndSchedule AccountRelations', '');}//errors.add('FetchAccountRelationshipsAndUpdate: ' + ex.getMessage() + ex.getstacktracestring());
    }
    
    public void FetchCPsAndUpdate(Set<Id> contractIds, Map<Id,Contract> contractMap){
        
        List<Quote> cpsToUpdate = new List<Quote>();
        Map<Id, List<Id>> contractIdToCPIds = new Map<Id, List<Id>>();
        try {
            Set<Id> cpIdsAdded = new Set<Id>();
            for(vlocity_cmt__ContractVersion__c cv : [SELECT Id, Name,vlocity_cmt__ContractId__c,vlocity_cmt__ContractId__r.vlocity_cmt__TerminationReason__c,CRT_QuoteId__c,CRT_QuoteId__r.Status
                                                      FROM vlocity_cmt__ContractVersion__c
                                                      WHERE vlocity_cmt__ContractId__c IN :contractIds]){
                                                          
                                                          
                                                          if(cv.CRT_QuoteId__c != null && cv.vlocity_cmt__ContractId__c != null && !cpIdsAdded.contains(cv.CRT_QuoteId__c) && (cv.CRT_QuoteId__r.Status == null || cv.CRT_QuoteId__r.Status != CP_STATUS_INACTIVE)){
                                                              String terminationReason = contractMap.get(cv.vlocity_cmt__ContractId__c).vlocity_cmt__TerminationReason__c;
                                                              cpsToUpdate.add(new Quote(
                                                                  Id = cv.CRT_QuoteId__c,
                                                                  Status = CP_STATUS_INACTIVE
                                                              ));
                                                              cpIdsAdded.add(cv.CRT_QuoteId__c);
                                                          }
                                                      }
            
            if (!cpsToUpdate.isEmpty()) {
                Database.SaveResult[] quotesSRList = Database.update(cpsToUpdate, false);                
                processSaveResults(quotesSRList, 'CPs');
            }
        } catch (Exception ex){Crt_Helper_LogManager.pushError(ex, 'Crt_ContractTerminationBatchAndSchedule CPs', '');}//errors.add('FetchCPsAndUpdate:' + ex.getMessage() + ex.getstacktracestring());   
    }
    
    public void FetchContractsAndUpdate(Set<Id> contractIds, Map<Id,Contract> contractMap){
        List<Contract> contractsToUpdate = new List<Contract>();
        List<Contract> contractsToUpdateForCascade = new List<Contract>();
        Set<Id> changePayorContractIds = new Set<Id>();
        Map<Id, Contract> updateMap = new Map<Id, Contract>();
        try {
            for (Id cId : contractMap.keyset()) {
                /*SF1-26825 Start - Store change payor contracts in list*/
                if(contractMap.get(cId).Crt_Replaced_By__c != null){
                    changePayorContractIds.add(cId);
                }
                /*SF1-26825 End*/
                contractsToUpdate.add(new Contract(
                    Id = cId,
                    Status = CONTRACT_STATUS_INACTIVE    
                ));         
            }
            /*SF1-26825 Start - Update end date of terminated change payor contracts*/
            if(!changePayorContractIds.isEmpty()){
                List<Contract> contracts = [
                    SELECT Id, 
                    EndDate,
                    Crt_Replaced_By__c,
                    vlocity_cmt__TerminationReason__c, 
                    
                    Crt_Replacing_By__c,
                    Crt_Replacing_By__r.Id,
                    Crt_Replacing_By__r.EndDate,
                    Crt_Replaced_By__r.Crt_Effective_Start_Date__c,
                    Crt_Replacing_By__r.vlocity_cmt__TerminationReason__c,
                    Crt_Replacing_By__r.Crt_Replacing_By__c,
                    
                    Crt_Replacing_By__r.Crt_Replacing_By__r.Id,
                    Crt_Replacing_By__r.Crt_Replacing_By__r.EndDate,
                    Crt_Replacing_By__r.Crt_Replacing_By__r.vlocity_cmt__TerminationReason__c,
                    Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__c,
                    
                    Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Id,
                    Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.EndDate,
                    Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.vlocity_cmt__TerminationReason__c,
                    Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__c,
                    
                    Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Id,
                    Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.EndDate,
                    Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.vlocity_cmt__TerminationReason__c,
                    Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__c,
                    
                    Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Id,
                    Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.EndDate,
                    Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.vlocity_cmt__TerminationReason__c,
                    Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__c
                    
                    //Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Crt_Replacing_By__r.Id
                    
                    FROM Contract
                    WHERE Id IN :changePayorContractIds
                ];
                for(Contract contractRec : contracts){
                    
                    if(contractRec == null || contractRec.Crt_Replacing_By__r == null){
                        continue;
                    }
                    Date newStartDate = contractRec.Crt_Replaced_By__r.Crt_Effective_Start_Date__c;
                    Date correctedEndDate = newStartDate.addDays(-1);
                    // ===============================
                    // Traverse lineage (skip level 0)
                    // ===============================
                    Contract current = contractRec.Crt_Replacing_By__r;
                    
                    Integer depth = 0;
                    
                    while(current != null && depth < 5){
                        if(current.vlocity_cmt__TerminationReason__c == 'Termination' &&
                           (current.EndDate == null || current.EndDate >= newStartDate)){                          
                               if(!updateMap.containsKey(current.Id)){
                                   updateMap.put(current.Id, new Contract(
                                       Id = current.Id,
                                       EndDate = correctedEndDate,
                                       StartDate = correctedEndDate
                                   ));
                               }                           
                           }
                        else{
                            System.debug('Condition not met for Contract Id: ' + current.Id);
                        }
                        if(depth < 4){
                            current = current.Crt_Replacing_By__r;
                        }                        
                        depth++;
                    }
                }
            }
            /*SF1-26825 End*/
            if(!updateMap.isEmpty()){
                contractsToUpdateForCascade.addAll(updateMap.values());
            }
            if (!contractsToUpdate.isEmpty()) {        
                Database.SaveResult[] contractsSRList = Database.update(contractsToUpdate, false);
                processSaveResults(contractsSRList, 'Contracts');
            }
            if (!contractsToUpdateForCascade.isEmpty()) {        
                Database.SaveResult[] contractsSRList = Database.update(contractsToUpdateForCascade, false);
                processSaveResults(contractsSRList, 'Contracts');
            }
            if(!updateMap.isEmpty()){
                updatedCascadeSubscriptions(updateMap);
            }            
        } catch (Exception ex){
            Crt_Helper_LogManager.pushError(ex, 'Crt_ContractTerminationBatchAndSchedule Contracts', '');
        }   
    }    
    
    @TestVisible
    private void updatedCascadeSubscriptions(Map<Id, Contract> mapOfContract){
        List<vlocity_cmt__Subscription__c> subscriptionsToUpdate = new List<vlocity_cmt__Subscription__c>();
        List<Order> ordersToUpdate = new List<Order>();
        try{
            if(mapOfContract == null || mapOfContract.isEmpty()){
                return;
            }
            //Fetch terminated subscriptions
            List<vlocity_cmt__Subscription__c> terminatedSubscriptions = [SELECT Id, vlocity_cmt__Status__c, vlocity_cmt__EndDate__c, vlocity_cmt__CurrentContractId__c
                                                                          FROM vlocity_cmt__Subscription__c 
                                                                          WHERE vlocity_cmt__CurrentContractId__c IN :mapOfContract.keySet()
                                                                          AND vlocity_cmt__Status__c = 'Terminated'];
            for(vlocity_cmt__Subscription__c sub: terminatedSubscriptions){
                Contract updatedContract = mapOfContract.get(sub.vlocity_cmt__CurrentContractId__c);
                if(updatedContract == null){
                    continue;
                }
                subscriptionsToUpdate.add(new vlocity_cmt__Subscription__c
                                          (
                                              Id = sub.Id,
                                              vlocity_cmt__EndDate__c = updatedContract.EndDate)
                                         );
            }
            if(!subscriptionsToUpdate.isEmpty()){
                Database.SaveResult[] subResults = Database.update(subscriptionsToUpdate,false);
                processSaveResults(subResults,'Subscriptions');
            }       
        } catch (Exception ex){
            System.debug('Exception in handling subscription: ' + ex.getMessage());
            Crt_Helper_LogManager.pushError(ex, 'Crt_ContractTerminationBatchAndSchedule Subscription ', '');
        }  
    }
    
    public void FetchContractVersionsAndUpdate(Set<Id> contractIds, Map<Id,Contract> contractMap){
        
        List<vlocity_cmt__ContractVersion__c> versionsToUpdate = new List<vlocity_cmt__ContractVersion__c>();
        Map<Id, List<Id>> contractIdToVersionIds = new Map<Id, List<Id>>();
        try {
            List<vlocity_cmt__ContractVersion__c> versions = [
                SELECT Id, Name,vlocity_cmt__ContractId__c, vlocity_cmt__Status__c, Crt_Effective_End_Date__c
                FROM vlocity_cmt__ContractVersion__c
                WHERE vlocity_cmt__ContractId__c IN :contractIds
            ];
            
            for (vlocity_cmt__ContractVersion__c ver : versions) {
                if (ver == null) continue;
                
                if (!contractIdToVersionIds.containsKey(ver.vlocity_cmt__ContractId__c)) {
                    contractIdToVersionIds.put(ver.vlocity_cmt__ContractId__c, new List<Id>());
                }
                /*SF1-26825 End date for CV Start*/
                Date cvEndDate = contractMap.get(ver.vlocity_cmt__ContractId__c).Crt_Replaced_By__c !=null ? contractMap.get(ver.vlocity_cmt__ContractId__c).Crt_Replaced_By__r.Crt_Effective_Start_Date__c : ver.Crt_Effective_End_Date__c;
                /*End*/
                contractIdToVersionIds.get(ver.vlocity_cmt__ContractId__c).add(ver.Id);
                
                if (ver.vlocity_cmt__Status__c == null || ver.vlocity_cmt__Status__c != CONTRACT_VERSION_STATUS_INACTIVE) {
                    versionsToUpdate.add(new vlocity_cmt__ContractVersion__c(
                        Id = ver.Id,
                        vlocity_cmt__Status__c = CONTRACT_VERSION_STATUS_INACTIVE,
                        Crt_IsUserUpdated__c = true
                        //Crt_Effective_End_Date__c = cvEndDate //SF1-26825 set end date
                    ));
                }
            }
            
            if (!versionsToUpdate.isEmpty()) {
                Database.SaveResult[] cvSRList = Database.update(versionsToUpdate, false);
                processSaveResults(cvSRList, 'Contract Versions');
            }
        } catch (Exception ex) {Crt_Helper_LogManager.pushError(ex, 'Crt_ContractTerminationBatchAndSchedule CVs', '');}//errors.add('FetchContractVersionsAndUpdate:' + ex.getMessage() + ex.getstacktracestring());
    }
    
    public void FetchOppAndUpdate(Map<Id,Contract> contractCancelMap){
        
        List<Opportunity> oppsToUpdate = new List<Opportunity>();
        Set<Id> OppIds = new Set<Id>();
        Map<Id, List<Id>> contractIdToOppIds = new Map<Id, List<Id>>();
        try {
            for(Contract cont : contractCancelMap.values()){
                OppIds.add(cont.vlocity_cmt__OpportunityId__c);
                if (!contractIdToOppIds.containsKey(cont.Id)) {
                    contractIdToOppIds.put(cont.Id, new List<Id>());
                }
                contractIdToOppIds.get(cont.Id).add(cont.vlocity_cmt__OpportunityId__c);
                oppsToUpdate.add(new Opportunity(
                    Id = cont.vlocity_cmt__OpportunityId__c,
                    StageName = OPPORTUNITY_STAGE_Negotiation
                ));
            }
            if (!oppsToUpdate.isEmpty()) {
                Database.SaveResult[] quotesSRList = Database.update(oppsToUpdate, false);
                processSaveResults(quotesSRList, 'Opportunities');
            }
        } catch (Exception ex){Crt_Helper_LogManager.pushError(ex, 'Crt_ContractTerminationBatchAndSchedule Opps', '');}//errors.add('FetchCPsAndUpdate:' + ex.getMessage() + ex.getstacktracestring());   
    }
    
    private List<vlocity_cmt__Subscription__c> getSubscriptions(Set<Id> contractIds){
        return [
            SELECT 
            Id,
            vlocity_cmt__Status__c,
            vlocity_cmt__EndDate__c,
            vlocity_cmt__CurrentContractId__c,
            vlocity_cmt__StartDate__c,
            (Select Id,EffectiveDate from Orders__r) 
            FROM vlocity_cmt__Subscription__c 
            WHERE vlocity_cmt__CurrentContractId__c IN :contractIds];
    }
    
    private void processSaveResults(Database.SaveResult[] srList, String objectName){
        for (Database.SaveResult sr : srList) {
            if(!sr.isSuccess()){
                Crt_Helper_LogManager.pushDataBaseError(sr.getErrors(), 'Crt_ContractTerminationBatchAndSchedule ' + objectName, sr.getId());
                for (Database.Error e : sr.getErrors()) {
                    errors.add('Update error ' + objectName + ' ' + sr.getId() + ': ' + e.getMessage());
                }    
            } else {
                system.debug('**' + objectName + ' Update Success**');
            }
        }
    }
    
}