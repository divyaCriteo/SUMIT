/**
 * 
 * This class is responsible for mapping downstream requests of type Subscription Creation into the corresponding platform event and its payload.
 * The logic for mapping the payload is in the superclass since it is the same as Subscription Update, only the type of PF event created is different.
 * Hence Platform event is managed in this subclass while the payload is managed in the superclass.
 */
public inherited sharing class Crt_PFEventMapper_SubscrCreate extends Crt_PFEventMapper_Subscr{
    private static Crt_PFEventMapper_Abstract INSTANCE;

    public Crt_PFEventMapper_SubscrCreate(List<Crt_Downstream_Request__c> allDownstreamRequests){
        super(allDownstreamRequests);
    }

    public static Crt_PFEventMapper_Abstract getInstance(List<Crt_Downstream_Request__c> allDownstreamRequests){
        if(INSTANCE == null){
            INSTANCE = new Crt_PFEventMapper_SubscrCreate(allDownstreamRequests);
        }
        return INSTANCE;
    }

    public override SObject mapDownstreamRequestToPlatformeEvent(Crt_Downstream_Request__c downstreamRequestToMap , String downstreamRequestOperation){
        Crt_Subscription_Creation_Event__e createSubscriptionEvent = (Crt_Subscription_Creation_Event__e)Crt_Subscription_Creation_Event__e.sObjectType.newSObject(null, true);
        createSubscriptionEvent.Crt_SF1_GUID__c = downstreamRequestToMap.Crt_SF1_GUID__c;
        createSubscriptionEvent.Crt_Operation__c = downstreamRequestOperation;
        createSubscriptionEvent.Crt_Payload__c = generatePayloadAsAString(downstreamRequestToMap , downstreamRequestOperation);
        return createSubscriptionEvent;
    }

    public override String getClassNameForLoggin(){
        return 'Crt_PFEventMapper_SubscrCreate';
    }
}