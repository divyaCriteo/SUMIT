/**
 * Unit tests for Crt_PFEventMapper_LeadReEngagUpd
 *
 * Verifies:
 *  - Singleton pattern via getInstance()
 *  - Correct DTO field mapping in computePayload() for custom and standard fields
 *  - Correct platform-event field mapping in mapDownstreamRequestToPlatformeEvent()
 *  - Null / blank Lead field handling (cleanString / cleanBoolean guards)
 *  - getClassNameForLoggin() return value
 */
@IsTest
private class Crt_PFEventMapper_LeadReEngagUpdTest {

    // -----------------------------------------------------------------------
    // Constants used as test-data sentinels
    // -----------------------------------------------------------------------
    private static final String LEAD_RECORD_TYPE_COMMERCIAL = 'CRT_RT_Lead_Commercial';
    private static final String DOWNSTREAM_REQUEST_OPERATION = 'Update';

    private static final String LEAD_EMAIL            = 'test.reengagupd@testcompany.com';
    private static final String LEAD_PRODUCT_INTEREST = 'Retail media for Brands';
    private static final String LEAD_COMPANY          = 'ReEngag Test Company';
    private static final String LEAD_FIRST_NAME       = 'Test';
    private static final String LEAD_LAST_NAME        = 'ReEngagUpd Lead';

    // -----------------------------------------------------------------------
    // @TestSetup — insert a Lead + linked Downstream Request once
    // -----------------------------------------------------------------------
    @TestSetup
    static void setupData() {
        Id commercialLeadRecTypeId = SObjectType.Lead.getRecordTypeInfosByDeveloperName().get(LEAD_RECORD_TYPE_COMMERCIAL).getRecordTypeId();

        Lead testLead = new Lead(
            RecordTypeId              = commercialLeadRecTypeId,
            FirstName                 = LEAD_FIRST_NAME,
            LastName                  = LEAD_LAST_NAME,
            Email                     = LEAD_EMAIL,
            Company                   = LEAD_COMPANY,
            Status                    = 'Open - Not Contacted',
            Crt_Client_Type__c        = 'Retailer',
            Crt_Client_Sub_type__c    = 'Retailer',
            Crt_Lead_Source_Detail__c = 'Social Media',
            Crt_Sector__c             = '1',
            Crt_Vertical__c           = '200009',
            Crt_Sub_Vertical__c       = '159',
            Crt_Lead_Country__c       = 'FR',
            Crt_Main_Language__c      = 'English',
            Crt_Region__c             = 'EMEA',
            Crt_Product_Interest__c   = LEAD_PRODUCT_INTEREST,
            Crt_MQL__c                = true,
            Crt_Back_to_MQL__c        = false,
            Crt_Newsletters_aba__c    = true,
            Crt_Request_Email_Opt_Out__c = false,
            Crt_Webinars_and_Events_aba__c = false,
            Crt_Marketing_Source__c   = 'Criteo Event',
            Crt_Self_Attributed_Source__c = 'Google',
            Crt_utm_campaign__c        = 'utm_test_campaign',
            Crt_utm_content__c         = 'utm_test_content',
            Crt_utm_medium__c          = 'cpc',
            Crt_utm_source__c          = 'google',
            Website                    = 'www.reengagtestcompany.com'
        );
        insert testLead;

        Id recordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Marketing_Management').getRecordTypeId();

        Crt_Downstream_Request__c dreq = new Crt_Downstream_Request__c(
            RecordTypeId    = recordTypeId,
            Crt_Status__c   = 'New',
            Crt_Type__c     = 'Lead Re-engagement Update',
            Crt_Lead__c     = testLead.Id,
            Crt_SF1_GUID__c = [SELECT Crt_SF1_GUID__c FROM Lead WHERE Id = :testLead.Id].Crt_SF1_GUID__c
        );
        insert dreq;
    }

    // -----------------------------------------------------------------------
    // Helper — retrieve a fully-loaded Downstream Request via the DAO
    // -----------------------------------------------------------------------
    private static List<Crt_Downstream_Request__c> fetchDownstreamRequests() {
        Crt_Downstream_Request__c drMinimal = [SELECT Id FROM Crt_Downstream_Request__c WHERE Crt_Lead__r.Email = :LEAD_EMAIL LIMIT 1];
        return Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{ drMinimal.Id });
    }

    // -----------------------------------------------------------------------
    // Test 1 : computePayload — DTO field mapping + singleton contract
    // -----------------------------------------------------------------------
    @IsTest
    static void testComputePayloadAndSingleton() {
        List<Crt_Downstream_Request__c> drs = fetchDownstreamRequests();
        Assert.areEqual(1, drs.size(), 'Expecting exactly one Downstream Request');

        Crt_PFEventMapper_LeadReEngagUpd mapper1 = Crt_PFEventMapper_LeadReEngagUpd.getInstance(drs);
        Crt_PFEventMapper_LeadReEngagUpd mapper2 = Crt_PFEventMapper_LeadReEngagUpd.getInstance(drs);
        Assert.areEqual(mapper1, mapper2, 'getInstance() must return the same singleton instance');

        Crt_Downstream_Request__c singleDR = drs.get(0);
        Crt_DReq_PFEvent_Payloads_Wrap.LeadReEngagementUpdateDTO dto = (Crt_DReq_PFEvent_Payloads_Wrap.LeadReEngagementUpdateDTO) mapper1.computePayload(singleDR, DOWNSTREAM_REQUEST_OPERATION);

        String leadStatus = [SELECT Status FROM Lead WHERE Id = :singleDR.Crt_Lead__c].Status;

        Assert.isNotNull(dto, 'DTO must not be null');

        Assert.areEqual('Retailer',            dto.Lead.Contact_type_sfdc_custom_field_api_name,          'Contact_type should map from Crt_Client_Type__c');
        Assert.areEqual(LEAD_PRODUCT_INTEREST, dto.Lead.Product_Interest_sfdc_custom_field_api_name,      'Product_Interest should map from Crt_Product_Interest__c');
        Assert.areEqual('EMEA',                dto.Lead.Region_sfdc_custom_field_api_name,                'Region should map from Crt_Region__c');
        Assert.areEqual('English',             dto.Lead.MainLanguage_crm_sfdc_custom_field_api_name,      'MainLanguage should map from Crt_Main_Language__c');
        Assert.areEqual('Social Media',        dto.Lead.LeadSourceDetail_sfdc_custom_field_api_name,      'LeadSourceDetail should map from Crt_Lead_Source_Detail__c');
        Assert.areEqual('1',                   dto.Lead.Sector_crm_sfdc_custom_field_api_name,            'Sector should map from Crt_Sector__c');
        Assert.areEqual('200009',              dto.Lead.VerticalLevel1_crm_sfdc_custom_field_api_name,    'VerticalLevel1 should map from Crt_Vertical__c');
        Assert.areEqual('159',                 dto.Lead.SubVertical_crm_sfdc_custom_field_api_name,       'SubVertical should map from Crt_Sub_Vertical__c');
        Assert.areEqual('FR',                  dto.Lead.Country_sfdc_custom_field_api_name,               'Country custom should map from Crt_Lead_Country__c');
        Assert.areEqual('Criteo Event',        dto.Lead.Marketing_Source_sfdc_custom_field_api_name,      'Marketing_Source should map from Crt_Marketing_Source__c');
        Assert.areEqual('Google',              dto.Lead.SelfAttributedSource_sfdc_custom_field_api_name,  'SelfAttributedSource should map from Crt_Self_Attributed_Source__c');
        Assert.areEqual('utm_test_campaign',   dto.Lead.utm_campaign_sfdc_custom_field_api_name,          'utm_campaign should map from Crt_utm_campaign__c');
        Assert.areEqual('utm_test_campaign',   dto.Lead.utm_campaign_concat_sfdc_custom_field_api_name,   'utm_campaign_concat is mapped from the same Crt_utm_campaign__c field');
        Assert.areEqual('utm_test_content',    dto.Lead.utm_content_sfdc_custom_field_api_name,           'utm_content should map from Crt_utm_content__c');
        Assert.areEqual('cpc',                 dto.Lead.utm_medium_sfdc_custom_field_api_name,            'utm_medium should map from Crt_utm_medium__c');
        Assert.areEqual('google',              dto.Lead.utm_source_sfdc_custom_field_api_name,            'utm_source should map from Crt_utm_source__c');
        Assert.areEqual(true,                  dto.Lead.MQL_sfdc_custom_field_api_name,                   'MQL should map from Crt_MQL__c');
        Assert.areEqual(false,                 dto.Lead.BackToMQLStatus_sfdc_custom_field_api_name,       'BackToMQLStatus should map from Crt_Back_to_MQL__c');
        Assert.areEqual(true,                  dto.Lead.Newsletters_aba_sfdc_custom_field_api_name,       'Newsletters_aba should map from Crt_Newsletters_aba__c');
        Assert.areEqual(false,                 dto.Lead.Request_Email_Opt_out_aba_sfdc_custom_field_api_name, 'Request_Email_Opt_out should map from Crt_Request_Email_Opt_Out__c');
        Assert.areEqual(false,                 dto.Lead.Webinars_and_Events_aba_sfdc_custom_field_api_name,   'Webinars_and_Events_aba should map from Crt_Webinars_and_Events_aba__c');
        Assert.areEqual(false,                 dto.Lead.TECH_MovedToSF1_sfdc_custom_field_api_name,       'TECH_MovedToSF1 must always be false');
        Assert.areEqual(leadStatus,            dto.Lead.Status,    'Status should map from Lead.Status');
        Assert.areEqual(LEAD_COMPANY,          dto.Lead.Company,   'Company should map from Lead.Company');
        Assert.areEqual(LEAD_EMAIL,            dto.Lead.Email,     'Email should map from Lead.Email');
        Assert.areEqual(LEAD_FIRST_NAME,       dto.Lead.FirstName, 'FirstName should map from Lead.FirstName');
        Assert.areEqual(LEAD_LAST_NAME,        dto.Lead.LastName,  'LastName should map from Lead.LastName');
    }

    // -----------------------------------------------------------------------
    // Test 2 : mapDownstreamRequestToPlatformeEvent — platform event fields
    // -----------------------------------------------------------------------
    @IsTest
    static void testPlatformEventMapping() {
        List<Crt_Downstream_Request__c> drs = fetchDownstreamRequests();
        Crt_PFEventMapper_LeadReEngagUpd mapper = Crt_PFEventMapper_LeadReEngagUpd.getInstance(drs);
        Crt_Downstream_Request__c singleDR = drs.get(0);

        Crt_Lead_Update_Event__e event = (Crt_Lead_Update_Event__e) mapper.mapDownstreamRequestToPlatformeEvent(singleDR, DOWNSTREAM_REQUEST_OPERATION);

        Assert.areEqual(singleDR.Crt_SF1_GUID__c,     event.Crt_SF1_GUID__c,  'SF1 GUID on the event should match the Downstream Request');
        Assert.areEqual(singleDR.Crt_Lead__c,         event.Crt_Lead_ID__c,   'Lead ID on the event should match the Downstream Request');
        Assert.areEqual(DOWNSTREAM_REQUEST_OPERATION, event.Crt_Operation__c, 'Operation on the event should match the passed operation');
        Assert.isNotNull(event.Crt_Payload__c,                                 'Payload must be generated and must not be null');
        Assert.isTrue(event.Crt_Payload__c.contains(LEAD_PRODUCT_INTEREST),    'Payload JSON must contain the Product Interest value');
        Assert.isTrue(event.Crt_Payload__c.contains(LEAD_EMAIL),               'Payload JSON must contain the Lead email');
        Assert.isTrue(event.Crt_Payload__c.contains(LEAD_COMPANY),             'Payload JSON must contain the company name');
    }

    // -----------------------------------------------------------------------
    // Test 3 : null / blank Lead field handling — cleanString / cleanBoolean
    // -----------------------------------------------------------------------
    @IsTest
    static void testComputePayloadWithNullLeadFields() {
        Crt_Downstream_Request__c drWithNullLead = new Crt_Downstream_Request__c();
        Crt_PFEventMapper_LeadReEngagUpd mapper = new Crt_PFEventMapper_LeadReEngagUpd(new List<Crt_Downstream_Request__c>{ drWithNullLead });
        Crt_DReq_PFEvent_Payloads_Wrap.LeadReEngagementUpdateDTO dto = (Crt_DReq_PFEvent_Payloads_Wrap.LeadReEngagementUpdateDTO) mapper.computePayload(drWithNullLead, DOWNSTREAM_REQUEST_OPERATION);

        Assert.isNotNull(dto, 'DTO must not be null even when Lead fields are null');
        Assert.areEqual('',    dto.Lead.Product_Interest_sfdc_custom_field_api_name, 'Null Product_Interest should be cleaned to empty string');
        Assert.areEqual('',    dto.Lead.Region_sfdc_custom_field_api_name,           'Null Region should be cleaned to empty string');
        Assert.areEqual('',    dto.Lead.Status,                                      'Null Status should be cleaned to empty string');
        Assert.areEqual('',    dto.Lead.Company,                                     'Null Company should be cleaned to empty string');
        Assert.areEqual('',    dto.Lead.Email,                                       'Null Email should be cleaned to empty string');
        Assert.areEqual(false, dto.Lead.MQL_sfdc_custom_field_api_name,              'Null MQL should be cleaned to false');
        Assert.areEqual(false, dto.Lead.BackToMQLStatus_sfdc_custom_field_api_name,  'Null BackToMQLStatus should be cleaned to false');
        Assert.areEqual(false, dto.Lead.Newsletters_aba_sfdc_custom_field_api_name,  'Null Newsletters_aba should be cleaned to false');
        Assert.areEqual(false, dto.Lead.TECH_MovedToSF1_sfdc_custom_field_api_name,  'TECH_MovedToSF1 must always be false');
    }

    // -----------------------------------------------------------------------
    // Test 4 : getClassNameForLoggin — return value
    // -----------------------------------------------------------------------
    @IsTest
    static void testGetClassNameForLogging() {
        Crt_PFEventMapper_LeadReEngagUpd mapper = new Crt_PFEventMapper_LeadReEngagUpd(new List<Crt_Downstream_Request__c>());
        Assert.areEqual('Crt_PFEventMapper_LeadReEngagUpd', mapper.getClassNameForLoggin(), 'getClassNameForLoggin() must return the correct class name');
    }
}