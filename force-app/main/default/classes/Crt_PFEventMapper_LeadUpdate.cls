/**
 * 
 * This class is in charge of the mapping of creating a platform event for lead events. It must be overriden for different business case
 */
public inherited sharing abstract class Crt_PFEventMapper_LeadUpdate extends Crt_PFEventMapper_Abstract{

    public Crt_PFEventMapper_LeadUpdate(List<Crt_Downstream_Request__c> allDownstreamRequests){
        super(allDownstreamRequests);
    }

    public override SObject mapDownstreamRequestToPlatformeEvent(Crt_Downstream_Request__c downstreamRequestToMap , String downstreamRequestOperation){
        Crt_Lead_Update_Event__e event = (Crt_Lead_Update_Event__e)Crt_Lead_Update_Event__e.sObjectType.newSObject(null, true);
        event.Crt_SF1_GUID__c = downstreamRequestToMap.Crt_SF1_GUID__c; 
        event.Crt_Operation__c = downstreamRequestOperation;
        event.Crt_Lead_ID__c = downstreamRequestToMap.Crt_Lead__c;
        event.Crt_Payload__c = generatePayloadAsAString(downstreamRequestToMap , downstreamRequestOperation);
        return event;
    }


    /**
     * 
     * This map will be used in the superclass to override the key values in the payload.
     * Since it's not possible to have __c fields in an Apex DTO class, we use that to override once the JSON in generated.
     * 
     * Have a new field ? just feel free to add the name of the field => the name it should have in JSON, process will automaticaly update the payload
     * 
     */
    protected override Map<String, String> getMapOfValuesToBeReplacedInThePayload() {
        Map<String, String> mapOfValuesToBeReplacedInThePayload = super.getMapOfValuesToBeReplacedInThePayload();

        mapOfValuesToBeReplacedInThePayload.putAll(new Map<String, String>{
                // ---- LeadReEngagementUpdateWrapper ----
                'NbEmployees_sfdc_custom_field_api_name'                      => 'NbEmployees__c',
                'Advertising_Budget_sfdc_custom_field_api_name'               => 'Advertising_Budget__c',
                'AgencyProductInterest_sfdc_custom_field_api_name'            => 'AgencyProductInterest__c',
                'BackToMQLStatus_sfdc_custom_field_api_name'                  => 'BackToMQLStatus__c',
                'Contact_type_sfdc_custom_field_api_name'                     => 'Contact_type__c',
                'Consent_Grounds_aba_sfdc_custom_field_api_name'              => 'Consent_Grounds_aba__c',
                'Consent_Grounds_Last_Update_Date_sfdc_custom_field_api_name' => 'Consent_Grounds_Last_Update_Date__c',
                'device_id_sfdc_custom_field_api_name'                        => 'device_id__c',
                'Email_Last_Verification_Date_sfdc_custom_field_api_name'     => 'Email_Last_Verification_Date__c',
                'Email_Status_sfdc_custom_field_api_name'                     => 'Email_Status__c',
                'Invalid_Email_Address_Status_sfdc_custom_field_api_name'     => 'Invalid_Email_Address_Status__c',
                'JobRole_sfdc_custom_field_api_name'                          => 'JobRole__c',
                'Country_sfdc_custom_field_api_name'                          => 'Country__c',
                'ReasDisq_sfdc_custom_field_api_name'                         => 'ReasDisq__c',
                'MainLanguage_crm_sfdc_custom_field_api_name'                 => 'MainLanguage_crm__c',
                'Marketing_Source_sfdc_custom_field_api_name'                 => 'Marketing_Source__c',
                'MQL_sfdc_custom_field_api_name'                              => 'MQL__c',
                'MQL_Most_recent_date_sfdc_custom_field_api_name'             => 'MQL_Most_recent_date__c',
                'MQL_Timestamp_sfdc_custom_field_api_name'                    => 'MQL_Timestamp__c',
                'Newsletters_aba_sfdc_custom_field_api_name'                  => 'Newsletters_aba__c',
                'Product_Interest_sfdc_custom_field_api_name'                 => 'Product_Interest__c',
                'ReEngagement_sfdc_custom_field_api_name'                     => 'ReEngagement__c',
                'ReEngagementDate_sfdc_custom_field_api_name'                 => 'ReEngagementDate__c',
                'ReasonsForReEngage_sfdc_custom_field_api_name'               => 'ReasonsForReEngage__c',
                'Region_sfdc_custom_field_api_name'                           => 'Region__c',
                'Request_Email_Opt_out_aba_sfdc_custom_field_api_name'        => 'Request_Email_Opt_out_aba__c',
                'LeadSourceDetail_sfdc_custom_field_api_name'                 => 'LeadSourceDetail__c',
                'Sector_crm_sfdc_custom_field_api_name'                       => 'Sector_crm__c',
                'SelfAttributedSource_sfdc_custom_field_api_name'             => 'SelfAttributedSource__c',
                'Self_Attributed_Source_Normalized_sfdc_custom_field_api_name'=> 'Self_Attributed_Source_Normalized__c',
                'SeniorityLevel_crm_sfdc_custom_field_api_name'               => 'SeniorityLevel_crm__c',
                'SubVertical_crm_sfdc_custom_field_api_name'                  => 'SubVertical_crm__c',
                'PardotUniqueVisitorsUV_sfdc_custom_field_api_name'           => 'PardotUniqueVisitorsUV__c',
                'utm_campaign_sfdc_custom_field_api_name'                     => 'utm_campaign__c',
                'utm_content_sfdc_custom_field_api_name'                      => 'utm_content__c',
                'utm_medium_sfdc_custom_field_api_name'                       => 'utm_medium__c',
                'utm_Paid_Media_Detail_sfdc_custom_field_api_name'            => 'utm_Paid_Media_Detail__c',
                'utm_source_sfdc_custom_field_api_name'                       => 'utm_source__c',
                'utm_campaign_concat_sfdc_custom_field_api_name'              => 'utm_campaign_concat__c',
                'VerticalLevel1_crm_sfdc_custom_field_api_name'               => 'VerticalLevel1_crm__c',
                'Webinars_and_Events_aba_sfdc_custom_field_api_name'          => 'Webinars_and_Events_aba__c',
                'TECH_MovedToSF1_sfdc_custom_field_api_name'                  => 'TECH_MovedToSF1__c',

                // ---- Shared across Lead* wrappers ----
                'GUID_crm_sfdc_custom_field_api_name'                         => 'GUID_crm__c'
                
            });
            return mapOfValuesToBeReplacedInThePayload;
        }

    
}