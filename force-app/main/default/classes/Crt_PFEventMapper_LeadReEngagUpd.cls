public inherited sharing class Crt_PFEventMapper_LeadReEngagUpd extends Crt_PFEventMapper_LeadUpdate{
    private static Crt_PFEventMapper_LeadReEngagUpd INSTANCE;

    public static Crt_PFEventMapper_LeadReEngagUpd getInstance(List<Crt_Downstream_Request__c> allDownstreamRequests){
        if(INSTANCE == null){
            INSTANCE = new Crt_PFEventMapper_LeadReEngagUpd(allDownstreamRequests);
        }
        return INSTANCE;
    }

    public Crt_PFEventMapper_LeadReEngagUpd(List<Crt_Downstream_Request__c> allDownstreamRequests){
        super(allDownstreamRequests);
    }

    public override Object computePayload(Crt_Downstream_Request__c downstreamRequestToMap, String downstreamRequestOperation) {
        Crt_DReq_PFEvent_Payloads_Wrap.LeadReEngagementUpdateDTO leadReEngagementUpdateDTO =
            new Crt_DReq_PFEvent_Payloads_Wrap.LeadReEngagementUpdateDTO();

        // ------------------------------
        // Custom fields (__c targets)
        // ------------------------------
        leadReEngagementUpdateDTO.Lead.NbEmployees_sfdc_custom_field_api_name              = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_No_of_Employees__c);
        leadReEngagementUpdateDTO.Lead.Advertising_Budget_sfdc_custom_field_api_name       = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Advertising_Budget__c);
        leadReEngagementUpdateDTO.Lead.AgencyProductInterest_sfdc_custom_field_api_name    = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_AgencyProductInterest__c);
        leadReEngagementUpdateDTO.Lead.BackToMQLStatus_sfdc_custom_field_api_name          = cleanBoolean(downstreamRequestToMap.Crt_Lead__r?.Crt_Back_to_MQL__c);
        leadReEngagementUpdateDTO.Lead.Contact_type_sfdc_custom_field_api_name             = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Client_Type__c);
        leadReEngagementUpdateDTO.Lead.Consent_Grounds_aba_sfdc_custom_field_api_name      = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Consent_Grounds__c);
        leadReEngagementUpdateDTO.Lead.Consent_Grounds_Last_Update_Date_sfdc_custom_field_api_name
                                                                                        = cleanString(String.valueOf(downstreamRequestToMap.Crt_Lead__r?.Crt_Consent_Grounds_Date__c));
        leadReEngagementUpdateDTO.Lead.device_id_sfdc_custom_field_api_name                = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_device_id__c);
        leadReEngagementUpdateDTO.Lead.Email_Last_Verification_Date_sfdc_custom_field_api_name
                                                                                        = cleanString(String.valueOf(downstreamRequestToMap.Crt_Lead__r?.Crt_Email_Last_Verification_Date__c));
        leadReEngagementUpdateDTO.Lead.Email_Status_sfdc_custom_field_api_name             = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Email_Status__c);
        leadReEngagementUpdateDTO.Lead.Invalid_Email_Address_Status_sfdc_custom_field_api_name
                                                                                        = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Invalid_Email_Address_Reason__c);
        leadReEngagementUpdateDTO.Lead.JobRole_sfdc_custom_field_api_name                  = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Seniority_Level__c);
        leadReEngagementUpdateDTO.Lead.Country_sfdc_custom_field_api_name                  = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Lead_Country__c);
        leadReEngagementUpdateDTO.Lead.ReasDisq_sfdc_custom_field_api_name                 = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Lead_Sub_Status__c);
        leadReEngagementUpdateDTO.Lead.MainLanguage_crm_sfdc_custom_field_api_name         = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Main_Language__c);
        leadReEngagementUpdateDTO.Lead.Marketing_Source_sfdc_custom_field_api_name         = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Marketing_Source__c);
        leadReEngagementUpdateDTO.Lead.MQL_sfdc_custom_field_api_name                      = cleanBoolean(downstreamRequestToMap.Crt_Lead__r?.Crt_MQL__c);
        leadReEngagementUpdateDTO.Lead.MQL_Most_recent_date_sfdc_custom_field_api_name     = cleanString(String.valueOf(downstreamRequestToMap.Crt_Lead__r?.Crt_MQL_Most_Recent_Date__c));
        leadReEngagementUpdateDTO.Lead.MQL_Timestamp_sfdc_custom_field_api_name            = cleanString(String.valueOf(downstreamRequestToMap.Crt_Lead__r?.Crt_MQL_Timestamp__c));
        leadReEngagementUpdateDTO.Lead.Newsletters_aba_sfdc_custom_field_api_name          = cleanBoolean(downstreamRequestToMap.Crt_Lead__r?.Crt_Newsletters_aba__c);
        leadReEngagementUpdateDTO.Lead.Product_Interest_sfdc_custom_field_api_name         = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Product_Interest__c);
        leadReEngagementUpdateDTO.Lead.ReEngagement_sfdc_custom_field_api_name             = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_ReEngagement__c);
        leadReEngagementUpdateDTO.Lead.ReEngagementDate_sfdc_custom_field_api_name         = cleanString(String.valueOf(downstreamRequestToMap.Crt_Lead__r?.Crt_ReEngagement_date__c));
        leadReEngagementUpdateDTO.Lead.ReasonsForReEngage_sfdc_custom_field_api_name       = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Reason_For_ReEngage__c);
        leadReEngagementUpdateDTO.Lead.Region_sfdc_custom_field_api_name                   = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Region__c);
        leadReEngagementUpdateDTO.Lead.Request_Email_Opt_out_aba_sfdc_custom_field_api_name
                                                                                        = cleanBoolean(downstreamRequestToMap.Crt_Lead__r?.Crt_Request_Email_Opt_Out__c);
        leadReEngagementUpdateDTO.Lead.LeadSourceDetail_sfdc_custom_field_api_name         = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Lead_Source_Detail__c);
        leadReEngagementUpdateDTO.Lead.Sector_crm_sfdc_custom_field_api_name               = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Sector__c);
        leadReEngagementUpdateDTO.Lead.SelfAttributedSource_sfdc_custom_field_api_name     = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Self_Attributed_Source__c);
        leadReEngagementUpdateDTO.Lead.Self_Attributed_Source_Normalized_sfdc_custom_field_api_name
                                                                                        = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Self_Attributed_Source_Normalized__c);
        leadReEngagementUpdateDTO.Lead.SeniorityLevel_crm_sfdc_custom_field_api_name       = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Seniority_Level__c);
        leadReEngagementUpdateDTO.Lead.SubVertical_crm_sfdc_custom_field_api_name          = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Sub_Vertical__c);
        leadReEngagementUpdateDTO.Lead.PardotUniqueVisitorsUV_sfdc_custom_field_api_name   = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Unique_Visitors__c);
        leadReEngagementUpdateDTO.Lead.utm_campaign_sfdc_custom_field_api_name             = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_utm_campaign__c);
        leadReEngagementUpdateDTO.Lead.utm_content_sfdc_custom_field_api_name              = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_utm_content__c);
        leadReEngagementUpdateDTO.Lead.utm_medium_sfdc_custom_field_api_name               = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_utm_medium__c);
        leadReEngagementUpdateDTO.Lead.utm_Paid_Media_Detail_sfdc_custom_field_api_name    = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_utm_Paid_Media_Detail__c);
        leadReEngagementUpdateDTO.Lead.utm_source_sfdc_custom_field_api_name               = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_utm_source__c);
        leadReEngagementUpdateDTO.Lead.utm_campaign_concat_sfdc_custom_field_api_name      = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_utm_campaign__c);
        leadReEngagementUpdateDTO.Lead.VerticalLevel1_crm_sfdc_custom_field_api_name       = cleanString(downstreamRequestToMap.Crt_Lead__r?.Crt_Vertical__c);
        leadReEngagementUpdateDTO.Lead.Webinars_and_Events_aba_sfdc_custom_field_api_name  = cleanBoolean(downstreamRequestToMap.Crt_Lead__r?.Crt_Webinars_and_Events_aba__c);
		// Always set to false as per original generator.writeBooleanField('TECH_MovedToSF1__c', false)
        leadReEngagementUpdateDTO.Lead.TECH_MovedToSF1_sfdc_custom_field_api_name          = cleanBoolean(false);

        // ------------------------------
        // Standard / non-__c fields
        // ------------------------------
        leadReEngagementUpdateDTO.Lead.Address       = cleanString(String.valueOf(downstreamRequestToMap.Crt_Lead__r?.Address));
        leadReEngagementUpdateDTO.Lead.Street        = cleanString(downstreamRequestToMap.Crt_Lead__r?.Street);
        leadReEngagementUpdateDTO.Lead.Country       = cleanString(downstreamRequestToMap.Crt_Lead__r?.Country);
        leadReEngagementUpdateDTO.Lead.State         = cleanString(downstreamRequestToMap.Crt_Lead__r?.State);
        leadReEngagementUpdateDTO.Lead.PostalCode    = cleanString(downstreamRequestToMap.Crt_Lead__r?.PostalCode);
        leadReEngagementUpdateDTO.Lead.City          = cleanString(downstreamRequestToMap.Crt_Lead__r?.City);
        leadReEngagementUpdateDTO.Lead.Company       = cleanString(downstreamRequestToMap.Crt_Lead__r?.Company);
        leadReEngagementUpdateDTO.Lead.Email         = cleanString(downstreamRequestToMap.Crt_Lead__r?.Email);
        leadReEngagementUpdateDTO.Lead.Title         = cleanString(downstreamRequestToMap.Crt_Lead__r?.Title);
        leadReEngagementUpdateDTO.Lead.OwnerId       = cleanString(String.valueOf(downstreamRequestToMap.Crt_Lead__r?.OwnerId));
        leadReEngagementUpdateDTO.Lead.Owner_Name    = cleanString(downstreamRequestToMap.Crt_Lead__r?.Owner?.Name);
        leadReEngagementUpdateDTO.Lead.Owner_Email   = cleanString(downstreamRequestToMap.Crt_Lead__r?.Owner?.Email);
        leadReEngagementUpdateDTO.Lead.RecordTypeId  = cleanString(String.valueOf(downstreamRequestToMap.Crt_Lead__r?.RecordTypeId));
        leadReEngagementUpdateDTO.Lead.Status        = cleanString(downstreamRequestToMap.Crt_Lead__r?.Status);
        leadReEngagementUpdateDTO.Lead.MobilePhone   = cleanString(String.valueOf(downstreamRequestToMap.Crt_Lead__r?.MobilePhone));
        leadReEngagementUpdateDTO.Lead.Name          = cleanString(downstreamRequestToMap.Crt_Lead__r?.Name);
        leadReEngagementUpdateDTO.Lead.Salutation    = cleanString(downstreamRequestToMap.Crt_Lead__r?.Salutation);
        leadReEngagementUpdateDTO.Lead.FirstName     = cleanString(downstreamRequestToMap.Crt_Lead__r?.FirstName);
        leadReEngagementUpdateDTO.Lead.LastName      = cleanString(downstreamRequestToMap.Crt_Lead__r?.LastName);
        leadReEngagementUpdateDTO.Lead.HasOptedOutOfEmail = cleanBoolean(downstreamRequestToMap.Crt_Lead__r?.HasOptedOutOfEmail);
        leadReEngagementUpdateDTO.Lead.LeadSource    = cleanString(downstreamRequestToMap.Crt_Lead__r?.LeadSource);
        leadReEngagementUpdateDTO.Lead.Website       = cleanString(String.valueOf(downstreamRequestToMap.Crt_Lead__r?.Website));
        leadReEngagementUpdateDTO.Lead.Id			 = cleanString(String.valueOf(downstreamRequestToMap.Crt_Lead__r?.Crt_SourceMigrationID__c));
        return leadReEngagementUpdateDTO;
    }


     

    public override String getClassNameForLoggin(){
        return 'Crt_PFEventMapper_LeadReEngagUpd';
    }
    
}