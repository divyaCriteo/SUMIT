/**
 * 
 * This class is responsible for mapping the Lead Product Interest Update downstream request to the corresponding platform event payload
 * 
 */
public inherited sharing class Crt_PFEventMapper_LeadProdIntUpd extends Crt_PFEventMapper_LeadUpdate {
    
    private static Crt_PFEventMapper_LeadProdIntUpd INSTANCE;

    public static Crt_PFEventMapper_LeadProdIntUpd getInstance(List<Crt_Downstream_Request__c> allDownstreamRequests){
        if(INSTANCE == null){
            INSTANCE = new Crt_PFEventMapper_LeadProdIntUpd(allDownstreamRequests);
        }
        return INSTANCE;
    }

    public Crt_PFEventMapper_LeadProdIntUpd(List<Crt_Downstream_Request__c> allDownstreamRequests){
        super(allDownstreamRequests);
    }

    public override Object computePayload(Crt_Downstream_Request__c downstreamRequestToMap , String downstreamRequestOperation){
        Crt_DReq_PFEvent_Payloads_Wrap.LeadProductInterestUpdateDTO leadProductInterestUpdateDTO = new Crt_DReq_PFEvent_Payloads_Wrap.LeadProductInterestUpdateDTO();
        leadProductInterestUpdateDTO.Lead.GUID_crm_sfdc_custom_field_api_name         = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_SF1_GUID__c);
        leadProductInterestUpdateDTO.Lead.Product_Interest_sfdc_custom_field_api_name = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Product_Interest__c);
        leadProductInterestUpdateDTO.Lead.Status                                      = cleanString(downstreamRequestToMap.Crt_Lead__r?.Status);
        leadProductInterestUpdateDTO.Lead.Id                                          = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_SourceMigrationID__c);
        leadProductInterestUpdateDTO.Lead.TECH_MovedToSF1_sfdc_custom_field_api_name  = false;
        return leadProductInterestUpdateDTO;
    }

     

    public override String getClassNameForLoggin(){
        return 'Crt_PFEventMapper_LeadProdIntUpd';
    }
}