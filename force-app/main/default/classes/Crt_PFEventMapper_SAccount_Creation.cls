/**
 * 
 * This class is responsible for mapping Platform events for SAccount Creation.
 * Data transfer object logic is done in the superclass Crt_PFEventMapper_SAccount since the payload is the same as SAccount PF event, only the type of PF event created is different.
 * 
 */
public inherited sharing class Crt_PFEventMapper_SAccount_Creation extends Crt_PFEventMapper_SAccount{
    private static Crt_PFEventMapper_Abstract INSTANCE;

    public Crt_PFEventMapper_SAccount_Creation(List<Crt_Downstream_Request__c> allDownstreamRequests){
        super(allDownstreamRequests);
    }

    public static Crt_PFEventMapper_Abstract getInstance(List<Crt_Downstream_Request__c> allDownstreamRequests){
        if(INSTANCE == null){
            INSTANCE = new Crt_PFEventMapper_SAccount_Creation(allDownstreamRequests);
        }
        return INSTANCE;
    }
    
    public override SObject mapDownstreamRequestToPlatformeEvent(Crt_Downstream_Request__c downstreamRequestToMap , String downstreamRequestOperation){
        // Create PF Event with default fields
        Crt_Service_Account_Creation_Event__e eventToReturn = (Crt_Service_Account_Creation_Event__e) Crt_Service_Account_Creation_Event__e.sObjectType.newSObject(null, true);
        eventToReturn.Crt_SF1_GUID__c = downstreamRequestToMap.Crt_SF1_GUID__c;
        eventToReturn.Crt_Operation__c = downstreamRequestOperation;
        eventToReturn.Crt_Payload__c = generatePayloadAsAString(downstreamRequestToMap , downstreamRequestOperation);
        return eventToReturn;
    }

    public override String getClassNameForLoggin(){
        return 'Crt_PFEventMapper_SAccount_Creation';
    }
    

}