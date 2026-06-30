/**
 * 
 * This class ois responsible for mapping downstream requests of type 'Billing Contact' into the corresponding platform event and its payload.
 * 
 */
public inherited sharing class Crt_PFEventMapper_Bill_Cont extends Crt_PFEventMapper_Abstract{
    private static Crt_PFEventMapper_Bill_Cont INSTANCE;

    private Map<Id , List<Crt_Subscription_Contact_Relationship__c>> subscriptionContactRelationshipMap;

    public Crt_PFEventMapper_Bill_Cont(List<Crt_Downstream_Request__c> allDownstreamRequests){
        super(allDownstreamRequests);
    }

    public static Crt_PFEventMapper_Bill_Cont getInstance(List<Crt_Downstream_Request__c> allDownstreamRequests){
        if(INSTANCE == null){
            INSTANCE = new Crt_PFEventMapper_Bill_Cont(allDownstreamRequests);
        }
        return INSTANCE;
    }



    public override Object computePayload(Crt_Downstream_Request__c downstreamRequestToMap , String downstreamRequestOperation){
        Crt_DReq_PFEvent_Payloads_Wrap.BillingContact_DTO billingContactDTO = new Crt_DReq_PFEvent_Payloads_Wrap.BillingContact_DTO();
        // GUID
        billingContactDTO.Subscription.GUID = cleanString(downstreamRequestToMap?.Crt_Subscription__r?.Crt_SF1_GUID__c);
        
        // Relationships
        List<Crt_Subscription_Contact_Relationship__c> listOfSubscription = getSubscriptionContactRelationshipMap().get(downstreamRequestToMap.Crt_Subscription__c);
        if(! Crt_Helper_CommonUtils.isEmptyList(listOfSubscription)){
            for(Crt_Subscription_Contact_Relationship__c relationship : listOfSubscription){
                Crt_DReq_PFEvent_Payloads_Wrap.SubscriptionContactRelationship subScrToFill = new Crt_DReq_PFEvent_Payloads_Wrap.SubscriptionContactRelationship();

                subScrToFill.ContactGUID             = cleanString(relationship.Crt_Contact__r?.Crt_SF1_GUID__c);
                subScrToFill.FirstName               = cleanString(relationship.Crt_Contact__r?.FirstName);
                subScrToFill.LastName                = cleanString(relationship.Crt_Contact__r?.LastName);
                subScrToFill.Email                   = cleanString(relationship.Crt_Contact__r?.Email);
                subScrToFill.ContactStatus           = cleanString(relationship.Crt_Contact__r?.vlocity_cmt__Status__c);
                subScrToFill.LastModifiedDateForBRIM = cleanDateTime(relationship.Crt_Contact__r?.Crt_Last_Modified_Date_for_BRIM__c);
                subScrToFill.SCRGUID                 = cleanString(relationship.Crt_SF1_GUID__c);
                
                
                billingContactDTO.SubscriptionContactRelationship.add(subScrToFill);
            }
        }
        return billingContactDTO;
    }

    public override SObject mapDownstreamRequestToPlatformeEvent(Crt_Downstream_Request__c downstreamRequestToMap , String downstreamRequestOperation){
        Crt_Billing_Contact_Relationship_Event__e billingContactRelationshipEvent = (Crt_Billing_Contact_Relationship_Event__e)Crt_Billing_Contact_Relationship_Event__e.sObjectType.newSObject(null, true);
        billingContactRelationshipEvent.Crt_SF1_GUID__c = downstreamRequestToMap.Crt_SF1_GUID__c;
        billingContactRelationshipEvent.Crt_Operation__c = downstreamRequestOperation;
        billingContactRelationshipEvent.Crt_Payload__c = generatePayloadAsAString(downstreamRequestToMap , downstreamRequestOperation);
        return billingContactRelationshipEvent;
    }



    private Map<Id , List<Crt_Subscription_Contact_Relationship__c>> getSubscriptionContactRelationshipMap(){
        if(subscriptionContactRelationshipMap == null){
            
            String fieldName = Crt_Downstream_Request__c.Crt_Subscription__c.getDescribe().getName();
            // Extract ids
            Set<Id> subscriptionIds = Crt_Helper_FieldUtils.extractIdsFromListOfSOBjects(this.allDownstreamRequests, fieldName);
            List<Crt_Subscription_Contact_Relationship__c> listOfSubscriptionContactRelationship = Crt_DownstreamRequest_DAO.getSubscriptionContactRelationshipListofSubscriptions(subscriptionIds);
            
            // Convert it as Map
            subscriptionContactRelationshipMap = new Map<Id , List<Crt_Subscription_Contact_Relationship__c>>();
            for(Crt_Subscription_Contact_Relationship__c loopSubContRelationship : listOfSubscriptionContactRelationship){
                Boolean containsKey = subscriptionContactRelationshipMap.containsKey(loopSubContRelationship.Crt_Subscription__c);
                if(! containsKey){
                    subscriptionContactRelationshipMap.put(loopSubContRelationship.Crt_Subscription__c , new List<Crt_Subscription_Contact_Relationship__c>());
                }
                subscriptionContactRelationshipMap.get(loopSubContRelationship.Crt_Subscription__c).add(loopSubContRelationship);
            }
        }
        return subscriptionContactRelationshipMap;
    }

    public override String getClassNameForLoggin(){
        return 'Crt_PFEventMapper_Bill_Cont';
    }
}