/*
Class Name : Crt_DownstreamRequest_Service
Description : This class is used to call service layer of DownStream Request Trigger
Author : Dinesh Kumar Voonna 
Updated date : 28-Oct-2024
*/
public inherited sharing class Crt_DownstreamRequest_Service {
    
    private static final string STATUS_INPROGRESS = 'In progress';
    private static final string STATUS_COMPLETED = 'Completed';
    private static final string TYPE_SACREATE = 'Service Account Creation';
    private static final string TYPE_SAUPDATE = 'Service Account Updated';
    private static final string CLASS_NAME = 'Crt_DownstreamRequest_Service';
    private static final string TYPE_SUBINIT = 'Subscription Init';
    private static final string TYPE_SUBUPDATE = 'Subscription Update';
    private static final string TYPE_ORDERINIT = 'Order Init';
    private static final string TYPE_SUBBILLINGCONTACT = 'Subscription Billing Contact';
    private static final string TYPE_LEAD_DISQUALIFIED = 'Lead Status Update';
    private static final string TYPE_LEAD_PRODUCTINTEREST = 'Lead Product Interest Update';
    private static final string TYPE_LEAD_RE_ENGAGEMENT = 'Lead Re-engagement Update';
    private static final string TYPE_CMAX = 'CMax';
    private static final String TYPE_LEAD_UPDATE = 'Lead Status Update'; // ********* SF1-27190 Added on 02/16/2026
    private static string operation;
    private static Map<String, String> uuidMap = new Map<String, String>();
    private static List<Crt_Service_Account_Creation_Event__e> createSAEventList; 
    private static List<Crt_Service_Account_Update_Event__e> updateSAEventList; 
    private static List<Crt_Subscription_Creation_Event__e> createSubscriptionEventList; 
    private static List<Crt_Subscription_Update_Event__e> updateSubscriptionEventList;
    private static List<Crt_Billing_Contact_Relationship_Event__e> billingContactRelationshipEventList;
    private static List<Crt_Order_Create_Event__e> createOrderEventList;
    private static List<Crt_Lead_Update_Event__e> leadUpdateEventList; // ********* SF1-27190 Added on 02/16/2026
    private static List<Crt_Lead_Update_Event__e> leadProductInterestUpdateEventList; // ********* SF1-27191 Added on 02/16/2026
    private static List<Crt_Lead_Update_Event__e> leadReEngagementUpdateEventList;
    private static Map<Id, list<OrderItem>> orderIdVsOrderItemsMap;
    private static Map<Id, list<Crt_Subscription_Contact_Relationship__c>> subscriptionIdVsSCRMap;
    private static Set<Id> commercialProposalIdsSet = new Set<Id>();
    private static Set<Id> serviceAccountIdsSet = new Set<Id>();
    
    // Flag to determine whether to use the new or old implementation, based on Custom Metadata.
    private static final Boolean ACTIVATED = ((ConfigurationWrapper) Crt_ApplicationConfigurationService.getConfiguration('Crt_Activate_new_platform_event_factory', ConfigurationWrapper.class)).activated;
    
    // Wrapper class to hold multiple parameters
    public class FlowWrapper {
        @InvocableVariable(label='dsReqId' required=true)
        public Id dsReqId;
        
        @InvocableVariable(label='Operation')
        public String operation;
    }
    
    @InvocableMethod
    public static void invokePlatformEvents(List<FlowWrapper> flowParams) {
        List<String> dsReqIdList = new List<String>();
        
        if (flowParams == null || flowParams.isEmpty()) {
            return;
        }
        
        // Collect all inputs
        for (FlowWrapper param : flowParams) {
            if (param == null) continue;
            
            if (param.dsReqId != null) {
                dsReqIdList.add(param.dsReqId);
            }
            
        }
        
        Crt_PFEvent_FailureSuccessCallback callback = 
            new Crt_PFEvent_FailureSuccessCallback(uuidMap);
        
        Boolean useThis = !ACTIVATED || Test.isRunningTest();
        
        if (useThis) {
            
            if (!dsReqIdList.isEmpty()) {
                publishDownstreamRequestEvents(dsReqIdList, uuidMap, callback);
            }
            
        } else {
            
            List<Crt_DownstreamRequest_Service_NEW.FlowWrapper> wrapperList = 
                new List<Crt_DownstreamRequest_Service_NEW.FlowWrapper>();
            
            for (FlowWrapper param : flowParams) {
                if (param == null) continue;
                
                Crt_DownstreamRequest_Service_NEW.FlowWrapper flowWrapper = 
                    new Crt_DownstreamRequest_Service_NEW.FlowWrapper();
                
                flowWrapper.dsReqId = param.dsReqId;
                flowWrapper.operation = param.operation;
                
                wrapperList.add(flowWrapper);
            }
            
            if (!wrapperList.isEmpty()) {
                Crt_DownstreamRequest_Service_NEW.invokePlatformEvents(wrapperList);
            }
        }
    }
    
    /**
* Trigger handler to publish platform events after insert or update
* depending on specific conditions and statuses.
*/
    public static void publishPlatformEvent(Map<Id,Crt_Downstream_Request__c> oldMap, List<Crt_Downstream_Request__c> newList) {
        
        Boolean useThis = ! ACTIVATED || Test.isRunningTest();
        if(! useThis){
            Crt_DownstreamRequest_Service_NEW.publishPlatformEvent(oldMap, newList);
            return;
        }
        
        
        List<Id> dsReqIdList = new List<Id>();
        Crt_PFEvent_FailureSuccessCallback callback = new Crt_PFEvent_FailureSuccessCallback(uuidMap);
        
        final Boolean isAfterInsert        = Trigger.isInsert && Trigger.isafter;
        final Boolean isAfterUpdate        = Trigger.isUpdate && Trigger.isafter;
        for(Crt_Downstream_Request__c dsReq : newList){
            Boolean dsTypeCreateUpdate = false;
            if(Test.isRunningTest() || !dsReq.Crt_Is_Source_Flow_Orchestrator__c){ // If DR is created via Orchestrator, we are not running below code. We have invokePlatformEvents for that.
                dsTypeCreateUpdate = dsReq.Crt_Type__c == TYPE_SACREATE || dsReq.Crt_Type__c == TYPE_SAUPDATE || dsReq.Crt_Type__c == TYPE_SUBINIT || dsReq.Crt_Type__c == TYPE_SUBUPDATE || dsReq.Crt_Type__c == TYPE_ORDERINIT || dsReq.Crt_Type__c == TYPE_SUBBILLINGCONTACT || dsReq.Crt_Type__c == TYPE_LEAD_DISQUALIFIED || dsReq.Crt_Type__c == TYPE_LEAD_PRODUCTINTEREST || dsReq.Crt_Type__c == TYPE_LEAD_RE_ENGAGEMENT;
            }
            final Boolean dsInprogressStatus = dsReq.Crt_Status__c == STATUS_INPROGRESS;
            final Boolean dsOldInprogressStatus = oldMap != null && oldMap.get(dsReq.Id).Crt_Status__c != STATUS_INPROGRESS;
            if(dsTypeCreateUpdate && dsInprogressStatus && (isAfterInsert || (isAfterUpdate && dsOldInprogressStatus))){
                dsReqIdList.add(dsReq.Id);   
            } 
        }
        
        publishDownstreamRequestEvents(dsReqIdList, uuidMap, callback);   
    }
    
    /**
* Main dispatcher that prepares and publishes different platform events
* based on the downstream request type.
*/
    public static void publishDownstreamRequestEvents(List<Id> dsReqIdList, Map<String, String> uuidMap, Crt_PFEvent_FailureSuccessCallback callback) {
        createSAEventList = new list<Crt_Service_Account_Creation_Event__e>();
        updateSAEventList = new list<Crt_Service_Account_Update_Event__e>();
        createSubscriptionEventList = new list<Crt_Subscription_Creation_Event__e>();
        updateSubscriptionEventList = new list<Crt_Subscription_Update_Event__e>();
        createOrderEventList = new list<Crt_Order_Create_Event__e>();
        leadUpdateEventList = new List<Crt_Lead_Update_Event__e>();  // ************* SF1-27190 Added on 02/16/2026
        leadProductInterestUpdateEventList = new List<Crt_Lead_Update_Event__e>();  // ************* SF1-27191 Added on 02/25/2026
        leadReEngagementUpdateEventList = new List<Crt_Lead_Update_Event__e>();
        billingContactRelationshipEventList = new list<Crt_Billing_Contact_Relationship_Event__e>();
        
        Set<Id> managedAgencySet = new Set<Id>();
        Set<Id> operationAccountSet = new Set<Id>();
        Set<Id> commercialProposalSet = new Set<Id>();
        Set<Id> serviceAccountIds = new Set<Id>();
        List<Crt_Downstream_Request__c>  queriedDSReqList = new List<Crt_Downstream_Request__c>();
        if(!dsReqIdList.isEmpty()) {
            queriedDSReqList = Crt_Helper_DownstreamRequest.getDSReqListBasedOnId(dsReqIdList);
        }
        Set<Id> orderIdSet = new Set<Id>();
        Set<Id> subscriptionIdSet = new Set<Id>();
        Set<Id> contractDocumentIdSet = new Set<Id>(); //SF1-1043
        
        for(Crt_Downstream_Request__c dsReq : queriedDSReqList) {
            if(dsReq.Crt_Subscription__r?.vlocity_cmt__AccountId__c != null) {
                managedAgencySet.add(dsReq.Crt_Subscription__r.vlocity_cmt__AccountId__c);
            }
            //962 start
            commercialProposalSet = createCPSet(dsReq);
            serviceAccountIds = createServiceAccountSet(dsReq);
            if(dsReq.Crt_Type__c == TYPE_ORDERINIT){
                orderIdSet.add(dsReq.Crt_Order__c); //SF1-463
            }
            if(dsReq.Crt_Type__c == TYPE_SUBBILLINGCONTACT){
                subscriptionIdSet.add(dsReq.Crt_Subscription__c); //SF1-383
            }
            if(String.isNotBlank(dsReq?.Crt_Subscription__r?.Crt_Contract_Version__c)){
                contractDocumentIdSet.add(dsReq.Crt_Subscription__r.Crt_Contract_Version__c); //SF1-1043
            }
            
        }
        
        if(!orderIdSet.isEmpty()){
            orderIdVsOrderItemsMap = new Map<Id, list<OrderItem>>();
            orderIdVsOrderItemsMap = Crt_Helper_DownstreamRequest.getOrderVsOrderItemsMap(orderIdSet); //SF1-463
        }
        if(!subscriptionIdSet.isEmpty()){
            subscriptionIdVsSCRMap = new Map<Id, list<Crt_Subscription_Contact_Relationship__c>>();
            subscriptionIdVsSCRMap = Crt_Helper_DownstreamRequest.getSubscriptionIdVsContactsMap(subscriptionIdSet); //SF1-383
        }
        if(!commercialProposalSet.isEmpty()){
            getCommercialProposalLine(commercialProposalSet); //SF1-962
        }
        
        if(!serviceAccountIds.isEmpty()){
            getSubscriptionsForSA(serviceAccountIds); //SF1-962
        }
        if(!contractDocumentIdSet.isEmpty()) {
            Crt_Helper_DownstreamRequest.getContractTermsByName(contractDocumentIdSet); //SF1-1043
        }
        Crt_Helper_DownstreamRequest.getAccountTeamMembers(managedAgencySet);
        
        for(Crt_Downstream_Request__c dsReq : queriedDSReqList){
            checkEventType(dsReq);
        }
        
        publishSAEvents(createSAEventList, updateSAEventList,callback ); 
        publishSubscriptionEvents(createSubscriptionEventList, updateSubscriptionEventList, callback); 
        publishBillingContactRelationshipEvents(billingContactRelationshipEventList, callback); 
        publishOrderEvents(createOrderEventList, callback); 
        publishLeadUpdateEvents(leadUpdateEventList, callback);  // **** SF1-27190 Added on 02/16/2026
        publishleadProductInterestUpdateEventList(leadProductInterestUpdateEventList, callback); // *** SF1-27191
        publishLeadReEngagementUpdateEvents(leadReEngagementUpdateEventList, callback);
    }
    public static Set<Id> createCPSet(Crt_Downstream_Request__c dsReq) {
        if(dsReq.Crt_Contract__r?.vlocity_cmt__ActiveContractVersionId__r?.CRT_QuoteId__c != null) {
            commercialProposalIdsSet.add(dsReq.Crt_Contract__r.vlocity_cmt__ActiveContractVersionId__r.CRT_QuoteId__c);
        }
        return commercialProposalIdsSet;
    }
    
    public static Set<Id> createServiceAccountSet(Crt_Downstream_Request__c dsReq) {
        if(dsReq.Crt_Service_Account__r?.Crt_Platform__c == TYPE_CMAX) {
            serviceAccountIdsSet.add(dsReq.Crt_Service_Account__c);
        }
        return serviceAccountIdsSet;
    }
    //SF1-962
    public static void getSubscriptionsForSA(Set<Id> serviceAccountIds) {
        Crt_Helper_DownstreamRequest.serviceAccSubscriptions = Crt_Helper_DownstreamRequest.getServiceAccountSubscriptions(serviceAccountIds);
    }
    
    //SF1-962
    public static void getCommercialProposalLine(Set<Id> commercialProposalSet) {
        Crt_Helper_DownstreamRequest.commercialProposalLineItems = Crt_Helper_DownstreamRequest.getCPLines(commercialProposalSet);
    }
    
    /**
* Based on Downstream Request type, prepares and adds the corresponding platform event object.
*/
    private static void checkEventType(Crt_Downstream_Request__c dsReq) {
        final Boolean isPreviousDSR = dsReq.Crt_Previous_Downstream_Request__c == null || (dsReq.Crt_Previous_Downstream_Request__c != null && dsReq.Crt_Previous_Downstream_Request__r.Crt_Status__c == STATUS_COMPLETED);
        
        if(isPreviousDSR && dsReq.Crt_Type__c != null){
            switch on dsReq.Crt_Type__c {
                when 'Service Account Creation' {
                    Crt_Service_Account_Creation_Event__e createSAEvent = prepareCreateSAPlatformEventData(dsReq);
                    if(String.isNotBlank(createSAEvent.Crt_Payload__c)) {
                        createSAEventList.add(createSAEvent);
                        uuidMap.put(createSAEvent.EventUUID, createSAEvent.Crt_SF1_GUID__c);
                    }
                } 
                when 'Service Account Updated' {
                    Crt_Service_Account_Update_Event__e updateSAEvent = prepareUpdateSAPlatformEventData(dsReq);
                    if(String.isNotBlank(updateSAEvent.Crt_Payload__c)) {
                        updateSAEventList.add(updateSAEvent);
                        uuidMap.put(updateSAEvent.EventUUID, updateSAEvent.Crt_SF1_GUID__c);
                    }
                }
                when 'Subscription Init' { 
                    Crt_Subscription_Creation_Event__e createSubEvent = prepareCreateSubPlatformEventData(dsReq);
                    if(String.isNotBlank(createSubEvent.Crt_Payload__c)) {
                        createSubscriptionEventList.add(createSubEvent);
                        uuidMap.put(createSubEvent.EventUUID, createSubEvent.Crt_SF1_GUID__c);
                    }
                }
                when 'Subscription Update' { 
                    Crt_Subscription_Update_Event__e updateSubEvent = prepareUpdateSubPlatformEventData(dsReq);
                    if(String.isNotBlank(updateSubEvent.Crt_Payload__c)) {
                        updateSubscriptionEventList.add(updateSubEvent);
                        uuidMap.put(updateSubEvent.EventUUID, updateSubEvent.Crt_SF1_GUID__c);
                    }
                }
                when 'Order Init' {
                    Crt_Order_Create_Event__e createOrderEvent = prepareCreateOrderPlatformEventData(dsReq);
                    if(String.isNotBlank(createOrderEvent.Crt_Payload__c)) {
                        createOrderEventList.add(createOrderEvent);
                        uuidMap.put(createOrderEvent.EventUUID, createOrderEvent.Crt_SF1_GUID__c);
                    }
                }
                when 'Subscription Billing Contact' {
                    Crt_Billing_Contact_Relationship_Event__e billingContactRelationshipEvent = prepareBillingContactRelationshipPlatformEventData(dsReq);
                    if(String.isNotBlank(billingContactRelationshipEvent.Crt_Payload__c)) {
                        billingContactRelationshipEventList.add(billingContactRelationshipEvent);
                        uuidMap.put(billingContactRelationshipEvent.EventUUID, billingContactRelationshipEvent.Crt_SF1_GUID__c);
                    }
                }
                when 'Lead Status Update' {
                    Crt_Lead_Update_Event__e leadEvent = prepareLeadUpdatePlatformEventData(dsReq);
                    if(String.isNotBlank(leadEvent.Crt_Payload__c)) {
                        leadUpdateEventList.add(leadEvent);
                        uuidMap.put(leadEvent.EventUUID, leadEvent.Crt_SF1_GUID__c);
                    }
                }
                when 'Lead Product Interest Update' {
                    Crt_Lead_Update_Event__e leadProductInterestEvent = prepareLeadProductInterestUpdatePlatformEventData(dsReq);
                    if(String.isNotBlank(leadProductInterestEvent.Crt_Payload__c)) {
                        leadProductInterestUpdateEventList.add(leadProductInterestEvent);
                        uuidMap.put(leadProductInterestEvent.EventUUID, leadProductInterestEvent.Crt_SF1_GUID__c);
                    }
                }
                
                when 'Lead Re-engagement Update' {
                    Crt_Lead_Update_Event__e leadReEngagementEvent = prepareLeadReEngagementUpdatePlatformEventData(dsReq);
                    if(String.isNotBlank(leadReEngagementEvent.Crt_Payload__c)) {
                        leadReEngagementUpdateEventList.add(leadReEngagementEvent);
                        uuidMap.put(leadReEngagementEvent.EventUUID, leadReEngagementEvent.Crt_SF1_GUID__c);
                    }
                }
            }
        }
    }
    
    public static void publishSAEvents(List<Crt_Service_Account_Creation_Event__e> createSAEventList, List<Crt_Service_Account_Update_Event__e> updateSAEventList, Crt_PFEvent_FailureSuccessCallback callback) {
        List<Database.SaveResult> results = new list<Database.SaveResult>();
        try {
            if(!createSAEventList.isEmpty()) {
                results = EventBus.publish(createSAEventList,callback);
            }
            if(!updateSAEventList.isEmpty()) {
                results = EventBus.publish(updateSAEventList,callback);
            }
            
            Crt_Helper_DownstreamRequest.processResults(results,CLASS_NAME,String.join(uuidMap.values(), ','));
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(uuidMap.values(), ','));
        }
    }
    
    public static void publishSubscriptionEvents(List<Crt_Subscription_Creation_Event__e> createSubscriptionEventList, List<Crt_Subscription_Update_Event__e> updateSubscriptionEventList, Crt_PFEvent_FailureSuccessCallback callback) {
        List<Database.SaveResult> results = new list<Database.SaveResult>();
        try {
            if(!createSubscriptionEventList.isEmpty()) {
                results = EventBus.publish(createSubscriptionEventList,callback);
            }
            if(!updateSubscriptionEventList.isEmpty()) {
                results = EventBus.publish(updateSubscriptionEventList,callback);
            }
            
            Crt_Helper_DownstreamRequest.processResults(results,CLASS_NAME,String.join(uuidMap.values(), ','));
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(uuidMap.values(), ','));
        }
    }
    
    //SF1-463
    public static void publishOrderEvents(List<Crt_Order_Create_Event__e> createOrderEventList, Crt_PFEvent_FailureSuccessCallback callback) {
        List<Database.SaveResult> results = new list<Database.SaveResult>();
        try {
            if(!createOrderEventList.isEmpty()) {
                results = EventBus.publish(createOrderEventList,callback);
            }
            
            Crt_Helper_DownstreamRequest.processResults(results,CLASS_NAME,String.join(uuidMap.values(), ','));
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(uuidMap.values(), ','));
        }
    }
    
    //SF1-383
    public static void publishBillingContactRelationshipEvents(List<Crt_Billing_Contact_Relationship_Event__e> billingContactRelationshipEventList, Crt_PFEvent_FailureSuccessCallback callback) {
        List<Database.SaveResult> results = new list<Database.SaveResult>();
        try {
            if(!billingContactRelationshipEventList.isEmpty()) {
                results = EventBus.publish(billingContactRelationshipEventList,callback);
            }
            Crt_Helper_DownstreamRequest.processResults(results,CLASS_NAME,String.join(uuidMap.values(), ','));
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(uuidMap.values(), ','));
        }
    }
    
    public static Crt_Service_Account_Creation_Event__e prepareCreateSAPlatformEventData(Crt_Downstream_Request__c dsReq) {
        Crt_Service_Account_Creation_Event__e createSAEvent = (Crt_Service_Account_Creation_Event__e)Crt_Service_Account_Creation_Event__e.sObjectType.newSObject(null, true);
        createSAEvent.Crt_SF1_GUID__c = dsReq.Crt_SF1_GUID__c;
        createSAEvent.Crt_Operation__c = operation!=null?operation:dsReq.Crt_Operation__c;//SF1-919
        createSAEvent.Crt_Payload__c = Crt_Helper_DownstreamRequest.preparePayloadForServiceAccount(dsReq);
        return createSAEvent;
    }
    
    public static Crt_Service_Account_Update_Event__e prepareUpdateSAPlatformEventData(Crt_Downstream_Request__c dsReq) {
        Crt_Service_Account_Update_Event__e updateSAEvent = (Crt_Service_Account_Update_Event__e)Crt_Service_Account_Update_Event__e.sObjectType.newSObject(null, true);
        updateSAEvent.Crt_SF1_GUID__c = dsReq.Crt_SF1_GUID__c;
        updateSAEvent.Crt_Operation__c = operation!=null?operation:dsReq.Crt_Operation__c;//SF1-919
        updateSAEvent.Crt_Payload__c = Crt_Helper_DownstreamRequest.preparePayloadForServiceAccount(dsReq);
        return updateSAEvent;
    }
    
    public static Crt_Subscription_Creation_Event__e prepareCreateSubPlatformEventData(Crt_Downstream_Request__c dsReq) {
        Crt_Subscription_Creation_Event__e createSubscriptionEvent = (Crt_Subscription_Creation_Event__e)Crt_Subscription_Creation_Event__e.sObjectType.newSObject(null, true);
        createSubscriptionEvent.Crt_SF1_GUID__c = dsReq.Crt_SF1_GUID__c;
        createSubscriptionEvent.Crt_Operation__c = operation!=null?operation:dsReq.Crt_Operation__c;//SF1-919
        createSubscriptionEvent.Crt_Payload__c = Crt_Helper_DownstreamRequest.preparePayloadForSubscription(dsReq);
        return createSubscriptionEvent;
    } 
    
    public static Crt_Subscription_Update_Event__e prepareUpdateSubPlatformEventData(Crt_Downstream_Request__c dsReq) {
        Crt_Subscription_Update_Event__e updateSubscriptionEvent = (Crt_Subscription_Update_Event__e)Crt_Subscription_Update_Event__e.sObjectType.newSObject(null, true);
        updateSubscriptionEvent.Crt_SF1_GUID__c = dsReq.Crt_SF1_GUID__c;
        updateSubscriptionEvent.Crt_Operation__c = operation!=null?operation:dsReq.Crt_Operation__c;
        updateSubscriptionEvent.Crt_Payload__c = Crt_Helper_DownstreamRequest.preparePayloadForSubscription(dsReq);
        return updateSubscriptionEvent;
    }
    
    //SF1-463
    public static Crt_Order_Create_Event__e prepareCreateOrderPlatformEventData(Crt_Downstream_Request__c dsReq) {
        list<OrderItem> orderItemList = new list<OrderItem>();
        if(orderIdVsOrderItemsMap.containsKey(dsReq.Crt_Order__c)){
            orderItemList = orderIdVsOrderItemsMap.get(dsReq.Crt_Order__c);
        }
        Crt_Order_Create_Event__e createOrderEvent = (Crt_Order_Create_Event__e)Crt_Order_Create_Event__e.sObjectType.newSObject(null, true);
        createOrderEvent.Crt_SF1_GUID__c = dsReq.Crt_SF1_GUID__c;
        createOrderEvent.Crt_Operation__c = operation!=null?operation:dsReq.Crt_Operation__c;//SF1-919
        createOrderEvent.Crt_Payload__c = Crt_Helper_DownstreamRequest.preparePayloadForOrderCreation(dsReq,orderItemList);
        return createOrderEvent;
    }
    
    //SF1-383
    public static Crt_Billing_Contact_Relationship_Event__e prepareBillingContactRelationshipPlatformEventData(Crt_Downstream_Request__c dsReq) {
        list<Crt_Subscription_Contact_Relationship__c> scrList = new list<Crt_Subscription_Contact_Relationship__c>();
        if(subscriptionIdVsSCRMap.containsKey(dsReq.Crt_Subscription__c)){
            scrList = subscriptionIdVsSCRMap.get(dsReq.Crt_Subscription__c);
        }
        Crt_Billing_Contact_Relationship_Event__e billingContactRelationshipEvent = (Crt_Billing_Contact_Relationship_Event__e)Crt_Billing_Contact_Relationship_Event__e.sObjectType.newSObject(null, true);
        billingContactRelationshipEvent.Crt_SF1_GUID__c = dsReq.Crt_SF1_GUID__c;
        billingContactRelationshipEvent.Crt_Operation__c = operation!=null?operation:dsReq.Crt_Operation__c;
        billingContactRelationshipEvent.Crt_Payload__c = Crt_Helper_DownstreamRequest.preparePayloadForBillingContactRelationshipEvent(dsReq,scrList);
        return billingContactRelationshipEvent;
        
    }
    
    // SF1-27190
    public static Crt_Lead_Update_Event__e prepareLeadUpdatePlatformEventData(Crt_Downstream_Request__c dsReq) {
        Crt_Lead_Update_Event__e event = (Crt_Lead_Update_Event__e)Crt_Lead_Update_Event__e.sObjectType.newSObject(null, true);
        event.Crt_SF1_GUID__c = dsReq.Crt_SF1_GUID__c; // Unique DSR identifier 
        event.Crt_Operation__c = dsReq.Crt_Operation__c;
        event.Crt_Lead_ID__c = dsReq.Crt_Lead__c;
        event.Crt_Payload__c = Crt_Helper_DownstreamRequest.preparePayloadForLeadStatusUpdate(dsReq);
        return event;
    }
    
    // SF1-27191
    public static Crt_Lead_Update_Event__e prepareLeadProductInterestUpdatePlatformEventData(Crt_Downstream_Request__c dsReq) {
        Crt_Lead_Update_Event__e event = (Crt_Lead_Update_Event__e)Crt_Lead_Update_Event__e.sObjectType.newSObject(null, true);
        event.Crt_SF1_GUID__c = dsReq.Crt_SF1_GUID__c; // Unique DSR identifier 
        event.Crt_Operation__c = dsReq.Crt_Operation__c;
        event.Crt_Lead_ID__c = dsReq.Crt_Lead__c;
        event.Crt_Payload__c = Crt_Helper_DownstreamRequest.preparePayloadForLeadProductInterestUpdate(dsReq);
        return event;
    }
    // END
    
    public static void publishLeadUpdateEvents(List<Crt_Lead_Update_Event__e> eventList, Crt_PFEvent_FailureSuccessCallback callback) {
        if(!eventList.isEmpty()) {
            try {
                List<Database.SaveResult> results = EventBus.publish(eventList, callback);
                Crt_Helper_DownstreamRequest.processResults(results, CLASS_NAME, String.join(uuidMap.values(), ','));
            } catch(Exception ex) {
                Crt_Helper_LogManager.pushError(ex, CLASS_NAME, String.join(uuidMap.values(), ','));
            }
        }
    }
    
    public static void publishleadProductInterestUpdateEventList (List<Crt_Lead_Update_Event__e> eventList, Crt_PFEvent_FailureSuccessCallback callback) {
        if(!eventList.isEmpty()) {
            try {
                List<Database.SaveResult> results = EventBus.publish(eventList, callback);
                Crt_Helper_DownstreamRequest.processResults(results, CLASS_NAME, String.join(uuidMap.values(), ','));
            } catch(Exception ex) {
                Crt_Helper_LogManager.pushError(ex, CLASS_NAME, String.join(uuidMap.values(), ','));
            }
        }
    }
    
    //SF1-27189
    public static Crt_Lead_Update_Event__e prepareLeadReEngagementUpdatePlatformEventData(Crt_Downstream_Request__c dsReq) {
        Crt_Lead_Update_Event__e event = (Crt_Lead_Update_Event__e)Crt_Lead_Update_Event__e.sObjectType.newSObject(null, true);
        event.Crt_SF1_GUID__c = dsReq.Crt_SF1_GUID__c; // Unique DSR identifier 
        event.Crt_Operation__c = dsReq.Crt_Operation__c;
        event.Crt_Lead_ID__c = dsReq.Crt_Lead__c;
        event.Crt_Payload__c = Crt_Helper_DownstreamRequest.preparePayloadForLeadReEngagement(dsReq);
        System.debug('Lead Re-Engagement Event Created: ' + event);
        return event;
    }
    
    public static void publishLeadReEngagementUpdateEvents(List<Crt_Lead_Update_Event__e> eventList, Crt_PFEvent_FailureSuccessCallback callback) {
        System.debug('eventList ' + eventList);
        if(!eventList.isEmpty()) {
            try {
                List<Database.SaveResult> results = EventBus.publish(eventList, callback);
                Crt_Helper_DownstreamRequest.processResults(results, CLASS_NAME, String.join(uuidMap.values(), ','));
            } catch(Exception ex) {
                Crt_Helper_LogManager.pushError(ex, CLASS_NAME, String.join(uuidMap.values(), ','));
            }
        }
    }
    
    public static void updateLeBpNumberOnSubscriptionCompleted(List<Crt_Downstream_Request__c> successDsReqList) {
        if(successDsReqList == null || successDsReqList.isEmpty()) {
            return;
        }
        
        Set<Id> drIds = new Set<Id>();
        for(Crt_Downstream_Request__c dsReq : successDsReqList) {
            if(dsReq.Id != null) {
                drIds.add(dsReq.Id);
            }
        }
        
        if(drIds.isEmpty()) {
            return;
        }
        
        List<Crt_Downstream_Request__c> queriedDsReqList = [
            SELECT Id, Crt_Type__c, Crt_Status__c,
            Crt_CLE_GUID__c, Crt_ALE_GUID__c,
            Crt_CLE_BPnum__c, Crt_ALE_BPnum__c
            FROM Crt_Downstream_Request__c
            WHERE Id IN :drIds
        ];
        
        Set<String> guidSet = new Set<String>();
        List<Crt_Downstream_Request__c> relevantDsReqList = new List<Crt_Downstream_Request__c>();
        for(Crt_Downstream_Request__c dsReq : queriedDsReqList) {
            Boolean isSubscriptionDr = dsReq.Crt_Type__c == TYPE_SUBINIT || dsReq.Crt_Type__c == TYPE_SUBUPDATE;
            if(!isSubscriptionDr || dsReq.Crt_Status__c != STATUS_COMPLETED) {
                continue;
            }
            
            Boolean hasAnyBpNum = String.isNotBlank(dsReq.Crt_CLE_BPnum__c) || String.isNotBlank(dsReq.Crt_ALE_BPnum__c);
            if(!hasAnyBpNum) {
                continue;
            }
            
            relevantDsReqList.add(dsReq);
            
            if(String.isNotBlank(dsReq.Crt_CLE_GUID__c) && String.isNotBlank(dsReq.Crt_CLE_BPnum__c)) {
                guidSet.add(dsReq.Crt_CLE_GUID__c);
            }
            if(String.isNotBlank(dsReq.Crt_ALE_GUID__c) && String.isNotBlank(dsReq.Crt_ALE_BPnum__c)) {
                guidSet.add(dsReq.Crt_ALE_GUID__c);
            }
        }
        
        if(relevantDsReqList.isEmpty() || guidSet.isEmpty()) {
            return;
        }
        
        Map<String, Account> guidToAccountMap = new Map<String, Account>();
        for(Account acc : [
            SELECT Id, Crt_SF1_GUID__c, Crt_BPnumber__c
            FROM Account
            WHERE Crt_SF1_GUID__c IN :guidSet
        ]) {
            if(String.isNotBlank(acc.Crt_SF1_GUID__c)) {
                guidToAccountMap.put(acc.Crt_SF1_GUID__c, acc);
            }
        }
        
        if(guidToAccountMap.isEmpty()) {
            return;
        }
        
        Map<Id, Account> accountsToUpdateMap = new Map<Id, Account>();
        for(Crt_Downstream_Request__c dsReq : relevantDsReqList) {
            if(String.isNotBlank(dsReq.Crt_CLE_GUID__c) && String.isNotBlank(dsReq.Crt_CLE_BPnum__c)) {
                Account clientLeAccount = guidToAccountMap.get(dsReq.Crt_CLE_GUID__c);
                if(clientLeAccount != null && String.isBlank(clientLeAccount.Crt_BPnumber__c)) {
                    clientLeAccount.Crt_BPnumber__c = dsReq.Crt_CLE_BPnum__c;
                    accountsToUpdateMap.put(clientLeAccount.Id, clientLeAccount);
                }
            }
            
            if(String.isNotBlank(dsReq.Crt_ALE_GUID__c) && String.isNotBlank(dsReq.Crt_ALE_BPnum__c)) {
                Account agencyLeAccount = guidToAccountMap.get(dsReq.Crt_ALE_GUID__c);
                if(agencyLeAccount != null && String.isBlank(agencyLeAccount.Crt_BPnumber__c)) {
                    agencyLeAccount.Crt_BPnumber__c = dsReq.Crt_ALE_BPnum__c;
                    accountsToUpdateMap.put(agencyLeAccount.Id, agencyLeAccount);
                }
            }
        }
        
        if(!accountsToUpdateMap.isEmpty()) {
            Database.update(new List<Account>(accountsToUpdateMap.values()), false, AccessLevel.SYSTEM_MODE);
        }
    }
        
    public class ConfigurationWrapper{
        public Boolean activated;
    }
    
}