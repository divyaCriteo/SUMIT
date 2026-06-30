/* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
* Class Name      : Crt_PFEventMapper_PO
* Author          : Ayushman Mishra
* Jira Ticket     : SF1-28627
* Created Date    : May 11, 2026
* Last Modified By: Ayushman Mishra
* Last Modified On: May 11, 2026
* Description     : Create PF Events for Purchase Order related downstream requests. 
*  
* Change History  :
*  Date          │   Author            │   Change
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*  May 11, 2026  │ Ayushman Mishra   │ Initial implementation
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――― ―― ―― ―― ―― ―― ―― ―― ―― ――
*/
public inherited sharing class Crt_PFEventMapper_PO extends Crt_PFEventMapper_Abstract {

    private static Crt_PFEventMapper_PO INSTANCE;

    public static Crt_PFEventMapper_PO getInstance(List<Crt_Downstream_Request__c> allDownstreamRequests){
        if(INSTANCE == null){
            INSTANCE = new Crt_PFEventMapper_PO(allDownstreamRequests);
        }
        return INSTANCE;
    }

    public Crt_PFEventMapper_PO(List<Crt_Downstream_Request__c> allDownstreamRequests){
        super(allDownstreamRequests);
    }

    public override Object computePayload(Crt_Downstream_Request__c dr, String operation){

        if(operation == 'Delete'){
            return null;
        }

        Crt_DReq_PFEvent_Payloads_Wrap.PurchaseOrder_DTO dto =
            new Crt_DReq_PFEvent_Payloads_Wrap.PurchaseOrder_DTO();

        dto.PoNumber  = cleanString(dr.Crt_PurchaseOrder__r?.Crt_PONumber__c);
        dto.StartDate = cleanDate(dr.Crt_PurchaseOrder__r?.Crt_StartDate__c);
        dto.EndDate   = cleanDate(dr.Crt_PurchaseOrder__r?.Crt_EndDate__c);
        dto.POLevel   = cleanString(dr.Crt_PurchaseOrder__r?.Crt_POLevel__c);
        dto.POScope   = cleanString(dr.Crt_PurchaseOrder__r?.Crt_POScope__c);
        dto.Client    = cleanString(dr.Crt_PurchaseOrder__r?.Crt_ClientLegalEntity__r?.Crt_SF1_GUID__c);

        return dto;
    }

    public override SObject mapDownstreamRequestToPlatformeEvent(
        Crt_Downstream_Request__c dr,
        String operation
    ){
        Crt_PO_Event__e poEvent =
            (Crt_PO_Event__e) Crt_PO_Event__e.sObjectType.newSObject(null, true);

        poEvent.Crt_SF1_GUID__c = dr.Crt_SF1_GUID__c;
        poEvent.Crt_Operation__c = operation;
        poEvent.Crt_Payload__c = generatePayloadAsAString(dr, operation);

        return poEvent;
    }

    public override String getClassNameForLoggin(){
        return 'Crt_PFEventMapper_PO';
    }
}