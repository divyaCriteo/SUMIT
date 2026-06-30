public inherited sharing class Crt_DownstreamRequest_Service_NEW {

    private static final string TYPE_SACREATE = 'Service Account Creation';
    private static final string TYPE_SAUPDATE = 'Service Account Updated';
    private static final string TYPE_ISACREATE = 'Indirect Service Account Creation';
    private static final string TYPE_ISAUUPDATE = 'Indirect Service Account Updated';
    private static final string TYPE_SUBINIT = 'Subscription Init';
    private static final string TYPE_SUBUPDATE = 'Subscription Update';
    private static final string TYPE_ORDERINIT = 'Order Init';
    private static final string STATUS_INPROGRESS = 'In progress';
    private static final string TYPE_SUBBILLINGCONTACT = 'Subscription Billing Contact';

    private static final string TYPE_LEAD_DISQUALIFIED = 'Lead Status Update';
    private static final string TYPE_LEAD_PRODUCTINTEREST = 'Lead Product Interest Update';
    private static final string TYPE_LEAD_RE_ENGAGEMENT = 'Lead Re-engagement Update';

    private static final String ALL_PLATFORM_EVENTS_DOWNSTREAM_REQUEST_GUID_FIELD_API_NAME = 'Crt_SF1_GUID__c';
    private static final String PLATFORM_EVENT_UUID_FIELD = 'EventUUID';

    //SF1-28627 - Start
    private static final String TYPE_PO_CREATE = 'Purchase Order Creation';
    private static final String TYPE_PO_UPDATE = 'Purchase Order Update';
    private static final String TYPE_PO_REMOVE = 'Purchase Order Removal'; 
    //SF1-28627 - End

    //SF1-28998 - Start
    private static final string TYPE_KYC_VERIFICATION = 'KYC Verification';
    //SF1-28998 - End

    private static final String CLASS_NAME = 'Crt_DownstreamRequest_Service_NEW';
    public class FlowWrapper {
        @InvocableVariable(label='dsReqId' required=true)
        public Id dsReqId;
        
        @InvocableVariable(label='Operation')
        public String operation;
    }


    /**
     * 
     * 
     * This method is invoked from FLOW and especialy from Flow Orchestrator
     * 
     */
    @InvocableMethod
    public static void invokePlatformEvents(List<FlowWrapper> flowParams){
        try{
            Map<Id , String> mapOfDownstreamRequestIdAndOperation = new Map<Id , String>();
            for(FlowWrapper flowParam : flowParams){
                String operation = String.isNotBlank(flowParam.operation) ? flowParam.operation : '';
                mapOfDownstreamRequestIdAndOperation.put(flowParam.dsReqId , operation);
            }
            handlePlatformEventGeneration(mapOfDownstreamRequestIdAndOperation);
        }
        catch(Exception e){
            Crt_Helper_LogManager.pushError(e, CLASS_NAME, null);
            throw e;
        }
        finally{
            Crt_Helper_LogManager.flush();
        }
        
    }

    /**
     * 
     * This method is invoked from Trigger handler
     * 
     */
    public static void publishPlatformEvent(Map<Id,Crt_Downstream_Request__c> oldMap, List<Crt_Downstream_Request__c> newList) {
        System.debug('###Crt_DownstreamRequest_Service_NEW::publishPlatformEvent###');
        Map<Id , String> mapOfDownstreamRequestIdAndOperation = new Map<Id , String>();
        
        for(Crt_Downstream_Request__c dsReq : newList){
            Boolean dsTypeCreateUpdate = dsReq.Crt_Type__c == TYPE_SACREATE || dsReq.Crt_Type__c == TYPE_SAUPDATE || dsReq.Crt_Type__c == TYPE_SUBINIT 
            || dsReq.Crt_Type__c == TYPE_SUBUPDATE || dsReq.Crt_Type__c == TYPE_ORDERINIT || dsReq.Crt_Type__c == TYPE_SUBBILLINGCONTACT || dsReq.Crt_Type__c == TYPE_LEAD_DISQUALIFIED 
            || dsReq.Crt_Type__c == TYPE_LEAD_PRODUCTINTEREST || dsReq.Crt_Type__c == TYPE_LEAD_RE_ENGAGEMENT || dsReq.Crt_Type__c == TYPE_ISACREATE || dsReq.Crt_Type__c == TYPE_ISAUUPDATE
            || dsReq.Crt_Type__c == TYPE_PO_CREATE || dsReq.Crt_Type__c == TYPE_PO_UPDATE || dsReq.Crt_Type__c == TYPE_PO_REMOVE || dsReq.Crt_Type__c == TYPE_KYC_VERIFICATION;
            Boolean dsInprogressStatus = dsReq.Crt_Status__c == STATUS_INPROGRESS;
            Boolean dsOldInprogressStatus = oldMap != null && oldMap.get(dsReq.Id).Crt_Status__c != STATUS_INPROGRESS;

            Boolean manageThoughTriggerHandler = dsTypeCreateUpdate && (dsInprogressStatus || dsOldInprogressStatus);
            System.debug('### dstypeCreateUpdate: ' + dsTypeCreateUpdate + ' ###');
            System.debug('### dsInprogressStatus: ' + dsInprogressStatus + ' ###');
            System.debug('### dsOldInprogressStatus: ' + dsOldInprogressStatus + ' ###'); 
            System.debug('### manageThoughTriggerHandler: ' + manageThoughTriggerHandler + ' ###');  
            manageThoughTriggerHandler = manageThoughTriggerHandler && !dsReq.Crt_Is_Source_Flow_Orchestrator__c;

            if(manageThoughTriggerHandler){
                mapOfDownstreamRequestIdAndOperation.put(dsReq.Id, dsReq.Crt_Operation__c);
            } 
        }
        System.debug('###mapOfDownstreamRequestIdAndOperation: ' + mapOfDownstreamRequestIdAndOperation + ' ###');
        handlePlatformEventGeneration(mapOfDownstreamRequestIdAndOperation);   
    }


    private static void handlePlatformEventGeneration(Map<Id , String> mapOfDownstreamRequestIdAndOperation){
        System.debug('###Crt_DownstreamRequest_Service_NEW::handlePlatformEventGeneration###');

        // Retrieve downstream request thanks to ID. The objects in this list will be used for the mapping
        List<Crt_Downstream_Request__c>  downstreamRequests = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(mapOfDownstreamRequestIdAndOperation.keySet());
        System.debug('###Crt_DownstreamRequest_Service_NEW::AFTER Retrieval###');
        // Build a Map of Type => Downstream request
        Map<String, List<Crt_Downstream_Request__c>> mapOfTypeToDownstreamRequest = mapDownstreamRequestsByType(downstreamRequests);
        System.debug('###Crt_DownstreamRequest_Service_NEW::AFTER TYPE Map###');
        System.debug('###mapOfTypeToDownstreamRequest:: ' + mapOfTypeToDownstreamRequest + ' ###');
        // This is a Map of Type => Downstream request to be able to publish PF Events type by type
        Map<String, List<SOBject>> mapOfPlatformEventsToPublish = new Map<String , List<SOBject>>();
        for(String downstreamRequestType : mapOfTypeToDownstreamRequest.keySet()){
            System.debug('###INSIDE For Loop###');
            List<Crt_Downstream_Request__c> listOfDownstreamRequests = mapOfTypeToDownstreamRequest.get(downstreamRequestType);
            // Get the appropriate mapper that extends Crt_PFEventMapper_Abstract for the downstream request.
            Crt_PFEventMapper_Abstract eventMapper = getMapper(downstreamRequestType, downstreamRequests);
            System.debug('###eventMapper instance of Crt_PFEventMapper_Account: ' + (eventMapper instanceof Crt_PFEventMapper_Account) + ' ###');
            // Map generate platform event from downstream request as well as payload thanks to mapper
            List<SOBject> platformEventsToPublish = eventMapper.mapDownstreamRequestsToPlatformeEvents(listOfDownstreamRequests , mapOfDownstreamRequestIdAndOperation);
            System.debug('###Crt_DownstreamRequest_Service_NEW::handlePlatformEventGeneration - platformEventsToPublish for type ' + downstreamRequestType + ' - ' + platformEventsToPublish + ' ###');
            // Put it in a Map to publish later
            mapOfPlatformEventsToPublish.put(downstreamRequestType , platformEventsToPublish);
        }
        publishPlatformEvents(mapOfPlatformEventsToPublish);
    }

    private static void publishPlatformEvents(Map<String , List<SOBject>> mapOfPlatformEventsToPublish){
        
        for(String downstreamRequestType : mapOfPlatformEventsToPublish.keySet()){
            List<SOBject> listOfPlatformEventsToPublish = mapOfPlatformEventsToPublish.get(downstreamRequestType);
            
            // LOG the content
            String message = 'Publishing ' + listOfPlatformEventsToPublish.size() + ' events of DR Type ' + downstreamRequestType;
            Crt_Helper_LogManager.pushInfo(message, CLASS_NAME, null);
            // Compute the MAP of Platform Event ID <=> Downstream Request SF1 GUID to be used in callback and update downstream request after PF Event publication
            Map<String, String> uuidMap = computePFEventGuidToDRGuidMap(listOfPlatformEventsToPublish);
            Crt_PFEvent_FailureSuccessCallback callback = new Crt_PFEvent_FailureSuccessCallback(uuidMap);
            // we know we have a controlled amount of downstreamRequestType to push so no problem to hit governor limit
            List<Database.SaveResult> loopResults = EventBus.publish(listOfPlatformEventsToPublish , callback);
            // LOG the result of the publication if error
            Crt_Helper_LogManager.logSaveResultErrors(loopResults, CLASS_NAME, null);
        }
        
    }

    /**
     * 
     * Compute a Map of Platform Event ID <=> Downstream Request SF1 GUID to be used in callback and update downstream request after PF Event publication
     * 
     */
    private static Map<String, String> computePFEventGuidToDRGuidMap(List<SOBject> listOfPlatformEventsToPublish){
        Map<String, String> uuidMap = new Map<String, String>();
        for(SOBject platformEvent : listOfPlatformEventsToPublish){
            String drGuid = (String) platformEvent.get(ALL_PLATFORM_EVENTS_DOWNSTREAM_REQUEST_GUID_FIELD_API_NAME);
            String eventUuid = (String) platformEvent.get(PLATFORM_EVENT_UUID_FIELD);
            uuidMap.put(eventUuid, drGuid);
        }
        return uuidMap;
    }

    /**
     * 
     * Create a Map of Type => List of downstream request to be able to process them by type and to limit the number of mappers instance to create as each mapper can process multiple downstream request if they are of the same type
     * 
     */
    private static Map<String , List<Crt_Downstream_Request__c>> mapDownstreamRequestsByType(List<Crt_Downstream_Request__c> listOfDownstreamRequestsToMap){
        
        Map<String , List<Crt_Downstream_Request__c>> mapToReturn = new Map<String , List<Crt_Downstream_Request__c>>();
        for(Crt_Downstream_Request__c loopDownstreamRequest : listOfDownstreamRequestsToMap){
            if(!mapToReturn.containsKey(loopDownstreamRequest.Crt_Type__c)){
                mapToReturn.put(loopDownstreamRequest.Crt_Type__c , new List<Crt_Downstream_Request__c>());
            }

            mapToReturn.get(loopDownstreamRequest.Crt_Type__c).add(loopDownstreamRequest);
        }
        return mapToReturn;
    }

    /**
     * 
     * This is the factory of the mapper.
     * In case you need to introduce new mapper make sure it extends Crt_PFEventMapper_Abstract and to add it in the switch case with the appropriate type
     * 
     */
    @testVisible
    private static Crt_PFEventMapper_Abstract getMapper(String downstreamReqyestType,List<Crt_Downstream_Request__c> downstreamRequests) {
        Crt_PFEventMapper_Abstract eventMapperToReturn;
        switch on downstreamReqyestType {
            when 'Service Account Creation' {
                eventMapperToReturn = Crt_PFEventMapper_SAccount_Creation.getInstance(downstreamRequests);
            } 
            when 'Service Account Updated' {
                eventMapperToReturn = Crt_PFEventMapper_SAccountUpdate.getInstance(downstreamRequests);
            }
            when 'Subscription Init' { 
                eventMapperToReturn = Crt_PFEventMapper_SubscrCreate.getInstance(downstreamRequests);
            }
            when 'Subscription Update' { 
                eventMapperToReturn = Crt_PFEventMapper_SubscrUpdate.getInstance(downstreamRequests);
            }
            when 'Order Init' {
                eventMapperToReturn = Crt_PFEventMapper_Order.getInstance(downstreamRequests);
            }
            when 'Subscription Billing Contact' {
                eventMapperToReturn = Crt_PFEventMapper_Bill_Cont.getInstance(downstreamRequests);
            }
            when 'Lead Status Update' {
                eventMapperToReturn = Crt_PFEventMapper_LeadStatusUpd.getInstance(downstreamRequests);
            }
            when 'Lead Product Interest Update' {
                eventMapperToReturn = Crt_PFEventMapper_LeadProdIntUpd.getInstance(downstreamRequests);
            }
            when 'Lead Re-engagement Update' {
                eventMapperToReturn = Crt_PFEventMapper_LeadReEngagUpd.getInstance(downstreamRequests);
            }
            when 'Indirect Service Account Creation' {
                eventMapperToReturn = Crt_PFEventMapper_SAccount_Creation.getInstance(downstreamRequests);
            } 
            when 'Indirect Service Account Updated' {
                eventMapperToReturn = Crt_PFEventMapper_SAccountUpdate.getInstance(downstreamRequests);
            }
            //SF1-28627 - Start
            when 'Purchase Order Creation' {
                eventMapperToReturn = Crt_PFEventMapper_PO.getInstance(downstreamRequests);
            }
            when 'Purchase Order Update' {
                eventMapperToReturn = Crt_PFEventMapper_PO.getInstance(downstreamRequests);
            }
            when 'Purchase Order Removal' {
                eventMapperToReturn = Crt_PFEventMapper_PO.getInstance(downstreamRequests);
            }
             //SF1-28627 - End
            when 'KYC Verification' {
                System.debug('###Crt_DownstreamRequest_Service_NEW::getMapper - KYC VERIFICATION###');
                eventMapperToReturn = Crt_PFEventMapper_Account.getInstance(downstreamRequests);
                System.debug('###Crt_DownstreamRequest_Service_NEW::getMapper - KYC VERIFICATION - eventMapperToReturn ' + eventMapperToReturn + ' ###');
            }
            when else{
                throw new HandledException('No mapper found for type ' + downstreamReqyestType);
            }
        }
        return eventMapperToReturn;
    }
}