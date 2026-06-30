public inherited sharing class Crt_PFEventMapper_LeadStatusUpd extends Crt_PFEventMapper_LeadUpdate{
    private static Crt_PFEventMapper_LeadStatusUpd INSTANCE;

    public static Crt_PFEventMapper_LeadStatusUpd getInstance(List<Crt_Downstream_Request__c> allDownstreamRequests){
        if(INSTANCE == null){
            INSTANCE = new Crt_PFEventMapper_LeadStatusUpd(allDownstreamRequests);
        }
        return INSTANCE;
    }

    public Crt_PFEventMapper_LeadStatusUpd(List<Crt_Downstream_Request__c> allDownstreamRequests){
        super(allDownstreamRequests);
    }

    public override Object computePayload(Crt_Downstream_Request__c downstreamRequestToMap , String downstreamRequestOperation){
        Crt_DReq_PFEvent_Payloads_Wrap.LeadStatusUpdateDTO leadStatusUpdateDTO = new Crt_DReq_PFEvent_Payloads_Wrap.LeadStatusUpdateDTO();
        leadStatusUpdateDTO.Lead.GUID_crm_sfdc_custom_field_api_name         = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_SF1_GUID__c);
        leadStatusUpdateDTO.Lead.Status                                      = cleanString(downstreamRequestToMap.Crt_Lead__r?.Status);
        leadStatusUpdateDTO.Lead.TECH_MovedToSF1_sfdc_custom_field_api_name  = false;
        leadStatusUpdateDTO.Lead.ReasDisq_sfdc_custom_field_api_name         = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Lead_Sub_Status__c);
        leadStatusUpdateDTO.Lead.Id								         	= cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_SourceMigrationID__c);
        
        return leadStatusUpdateDTO;
    }

     

    public override String getClassNameForLoggin(){
        return 'Crt_PFEventMapper_LeadStatusUpd';
    }
}