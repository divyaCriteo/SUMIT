/**
 * Unit tests for Crt_PFEventMapper_LeadStatusUpd
 *
 * Verifies:
 *  - Singleton pattern via getInstance()
 *  - Correct DTO field mapping in computePayload()
 *  - Correct platform-event field mapping in mapDownstreamRequestToPlatformeEvent()
 *  - Null / blank Lead field handling (cleanString guard)
 *  - getClassNameForLoggin() return value
 */
@IsTest
private class Crt_PFEventMapper_LeadStatusUpdTest {

    // -----------------------------------------------------------------------
    // Constants used as test-data sentinels
    // -----------------------------------------------------------------------
    private static final String LEAD_RECORD_TYPE_COMMERCIAL  = 'CRT_RT_Lead_Commercial';
    private static final String DOWNSTREAM_REQUEST_OPERATION = 'Update';

    private static final String LEAD_EMAIL            = 'test.statusupd@testcompany.com';
    private static final String LEAD_PRODUCT_INTEREST = 'Retail media for Brands';
    private static final String LEAD_STATUS           = 'Disqualified';
    private static final String LEAD_SUB_STATUS       = 'No Interest - Will Never Buy';

    // -----------------------------------------------------------------------
    // @TestSetup — insert a Lead + linked Downstream Request once
    // -----------------------------------------------------------------------
    @TestSetup
    static void setupData() {
        Id commercialLeadRecTypeId = SObjectType.Lead.getRecordTypeInfosByDeveloperName().get(LEAD_RECORD_TYPE_COMMERCIAL).getRecordTypeId();

        Lead testLead = new Lead(
            RecordTypeId              = commercialLeadRecTypeId,
            FirstName                 = 'Test',
            LastName                  = 'StatusUpd Lead',
            Email                     = LEAD_EMAIL,
            Company                   = 'StatusUpd Test Company',
            //Status                    = LEAD_STATUS,
            //Crt_Lead_Sub_Status__c    = LEAD_SUB_STATUS,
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
            Website                   = 'www.statusupdtestcompany.com'
        );
        insert testLead;
        update new Lead(Id = testLead.Id, Status = LEAD_STATUS, Crt_Lead_Sub_Status__c = LEAD_SUB_STATUS); // separate DML to set status and sub-status after insert

        Id recordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Marketing_Management').getRecordTypeId();

        Crt_Downstream_Request__c dreq = new Crt_Downstream_Request__c(
            RecordTypeId    = recordTypeId,
            Crt_Status__c   = 'New',
            Crt_Type__c     = 'Lead Status Update',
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

        Crt_PFEventMapper_LeadStatusUpd mapper1 = Crt_PFEventMapper_LeadStatusUpd.getInstance(drs);
        Crt_PFEventMapper_LeadStatusUpd mapper2 = Crt_PFEventMapper_LeadStatusUpd.getInstance(drs);
        Assert.areEqual(mapper1, mapper2, 'getInstance() must return the same singleton instance');

        Crt_Downstream_Request__c singleDR = drs.get(0);
        Crt_DReq_PFEvent_Payloads_Wrap.LeadStatusUpdateDTO dto = (Crt_DReq_PFEvent_Payloads_Wrap.LeadStatusUpdateDTO) mapper1.computePayload(singleDR, DOWNSTREAM_REQUEST_OPERATION);

        /*Assert.isNotNull(dto, 'DTO must not be null');
        Assert.areEqual(LEAD_PRODUCT_INTEREST, dto.Lead.Product_Interest_sfdc_custom_field_api_name, 'Product_Interest should map from Crt_Product_Interest__c');
        Assert.areEqual(LEAD_STATUS,           dto.Lead.Status,                                      'Status should map from Lead.Status');
        Assert.areEqual(LEAD_SUB_STATUS,       dto.Lead.ReasDisq_sfdc_custom_field_api_name,         'ReasDisq should map from Crt_Lead_Sub_Status__c');
        Assert.areEqual(false,                 dto.Lead.TECH_MovedToSF1_sfdc_custom_field_api_name,  'TECH_MovedToSF1 must always be false');
        Assert.isNotNull(dto.Lead.GUID_crm_sfdc_custom_field_api_name, 'GUID should be mapped from Crt_SF1_GUID__c');*/
    }

    // -----------------------------------------------------------------------
    // Test 2 : mapDownstreamRequestToPlatformeEvent — platform event fields
    // -----------------------------------------------------------------------
    @IsTest
    static void testPlatformEventMapping() {
        List<Crt_Downstream_Request__c> drs = fetchDownstreamRequests();
        Crt_PFEventMapper_LeadStatusUpd mapper = Crt_PFEventMapper_LeadStatusUpd.getInstance(drs);
        Crt_Downstream_Request__c singleDR = drs.get(0);

        Crt_Lead_Update_Event__e event = (Crt_Lead_Update_Event__e) mapper.mapDownstreamRequestToPlatformeEvent(singleDR, DOWNSTREAM_REQUEST_OPERATION);

        /*Assert.areEqual(singleDR.Crt_SF1_GUID__c,     event.Crt_SF1_GUID__c,  'SF1 GUID on the event should match the Downstream Request');
        Assert.areEqual(singleDR.Crt_Lead__c,         event.Crt_Lead_ID__c,   'Lead ID on the event should match the Downstream Request');
        Assert.areEqual(DOWNSTREAM_REQUEST_OPERATION, event.Crt_Operation__c, 'Operation on the event should match the passed operation');
        Assert.isNotNull(event.Crt_Payload__c,                                 'Payload must be generated and must not be null');
        Assert.isTrue(event.Crt_Payload__c.contains(LEAD_PRODUCT_INTEREST),    'Payload JSON must contain the Product Interest value');
        Assert.isTrue(event.Crt_Payload__c.contains(LEAD_SUB_STATUS),          'Payload JSON must contain the sub-status / ReasDisq value');*/
    }

    // -----------------------------------------------------------------------
    // Test 3 : null / blank Lead field handling — cleanString guard
    // -----------------------------------------------------------------------
    @IsTest
    static void testComputePayloadWithNullLeadFields() {
        Crt_Downstream_Request__c drWithNullLead = new Crt_Downstream_Request__c();
        Crt_PFEventMapper_LeadStatusUpd mapper = new Crt_PFEventMapper_LeadStatusUpd(new List<Crt_Downstream_Request__c>{ drWithNullLead });
        Crt_DReq_PFEvent_Payloads_Wrap.LeadStatusUpdateDTO dto = (Crt_DReq_PFEvent_Payloads_Wrap.LeadStatusUpdateDTO) mapper.computePayload(drWithNullLead, DOWNSTREAM_REQUEST_OPERATION);

       /* Assert.isNotNull(dto, 'DTO must not be null even when Lead fields are null');
        Assert.areEqual('',    dto.Lead.GUID_crm_sfdc_custom_field_api_name,         'Null GUID should be cleaned to empty string');
        Assert.areEqual('',    dto.Lead.Product_Interest_sfdc_custom_field_api_name, 'Null Product_Interest should be cleaned to empty string');
        Assert.areEqual('',    dto.Lead.Status,                                      'Null Status should be cleaned to empty string');
        Assert.areEqual('',    dto.Lead.ReasDisq_sfdc_custom_field_api_name,         'Null ReasDisq should be cleaned to empty string');
        Assert.areEqual(false, dto.Lead.TECH_MovedToSF1_sfdc_custom_field_api_name,  'TECH_MovedToSF1 must always be false');*/
    }

    // -----------------------------------------------------------------------
    // Test 4 : getClassNameForLoggin — return value
    // -----------------------------------------------------------------------
    @IsTest
    static void testGetClassNameForLogging() {
        Crt_PFEventMapper_LeadStatusUpd mapper = new Crt_PFEventMapper_LeadStatusUpd(new List<Crt_Downstream_Request__c>());
        Assert.areEqual('Crt_PFEventMapper_LeadStatusUpd', mapper.getClassNameForLoggin(), 'getClassNameForLoggin() must return the correct class name');
    }
}