/**
 * Unit tests for Crt_PFEventMapper_LeadProdIntUpd
 *
 * Verifies:
 *  - Singleton pattern via getInstance()
 *  - Correct DTO field mapping in computePayload()
 *  - Correct platform-event field mapping in mapDownstreamRequestToPlatformeEvent()
 *  - Null / blank Lead field handling (cleanString guard)
 *  - getClassNameForLoggin() return value
 */
@IsTest
private class Crt_PFEventMapper_LeadProdIntUpdTest {

    // -----------------------------------------------------------------------
    // Constants used as test-data sentinels
    // -----------------------------------------------------------------------
    private static final String LEAD_RECORD_TYPE_COMMERCIAL = 'CRT_RT_Lead_Commercial';
    private static final String DOWNSTREAM_REQUEST_OPERATION = 'Update';

    private static final String LEAD_EMAIL             = 'test.prodintupd@testcompany.com';
    private static final String LEAD_PRODUCT_INTEREST = 'Retail media for Brands';
    private static final String LEAD_STATUS           = 'Open - Not Contacted';

    // -----------------------------------------------------------------------
    // @TestSetup — insert a Lead + linked Downstream Request once
    // -----------------------------------------------------------------------
    @TestSetup
    static void setupData() {
        Id commercialLeadRecTypeId = SObjectType.Lead.getRecordTypeInfosByDeveloperName().get(LEAD_RECORD_TYPE_COMMERCIAL).getRecordTypeId();

        Lead testLead = new Lead(
            RecordTypeId            = commercialLeadRecTypeId,
            FirstName               = 'Test',
            LastName                = 'ProdIntUpd Lead',
            Email                   = LEAD_EMAIL,
            Company                 = 'Test Company',
            Status                  = LEAD_STATUS,
            Crt_Client_Type__c      = 'Retailer',
            Crt_Client_Sub_type__c  = 'Retailer',
            Crt_Lead_Source_Detail__c = 'Social Media',
            Website                 = 'www.testcompany.com',
            Crt_Sector__c           = '1',
            Crt_Vertical__c         = '200009',
            Crt_Sub_Vertical__c     = '159',
            Crt_Lead_Country__c     = 'FR',
            Crt_Main_Language__c    = 'English',
            Crt_Region__c           = 'EMEA',
            Crt_Product_Interest__c = LEAD_PRODUCT_INTEREST
        );
        insert testLead;

        Id recordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Marketing_Management').getRecordTypeId();

        Crt_Downstream_Request__c dreq = new Crt_Downstream_Request__c(
            RecordTypeId  = recordTypeId,
            Crt_Status__c = 'New',
            Crt_Lead__c   = testLead.Id,
            Crt_SF1_GUID__c = [SELECT Crt_SF1_GUID__c FROM Lead WHERE Id = :testLead.Id].Crt_SF1_GUID__c,
            Crt_Type__c = 'Lead Product Interest Update'
        );
        insert dreq;
    }

    // -----------------------------------------------------------------------
    // Helper — retrieve a fully-loaded Downstream Request via the DAO
    // -----------------------------------------------------------------------
    private static List<Crt_Downstream_Request__c> fetchDownstreamRequests() {
        Crt_Downstream_Request__c drMinimal = [
            SELECT Id
            FROM   Crt_Downstream_Request__c
            WHERE  Crt_Lead__r.Email = :LEAD_EMAIL
            LIMIT  1
        ];
        return Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(
            new Set<Id>{ drMinimal.Id }
        );
    }

    // -----------------------------------------------------------------------
    // Test 1 : computePayload — correct DTO field mapping + singleton check
    // -----------------------------------------------------------------------
    @IsTest
    static void testComputePayloadAndSingleton() {
        List<Crt_Downstream_Request__c> drs = fetchDownstreamRequests();
        Assert.areEqual(1, drs.size(), 'Expecting exactly one Downstream Request');

        // Verify singleton contract
        Crt_PFEventMapper_LeadProdIntUpd mapper1 = Crt_PFEventMapper_LeadProdIntUpd.getInstance(drs);
        Crt_PFEventMapper_LeadProdIntUpd mapper2 = Crt_PFEventMapper_LeadProdIntUpd.getInstance(drs);
        Assert.areEqual(mapper1, mapper2, 'getInstance() must return the same singleton instance');

        // Invoke computePayload and cast
        Crt_Downstream_Request__c singleDR = drs.get(0);
        Crt_DReq_PFEvent_Payloads_Wrap.LeadProductInterestUpdateDTO dto = (Crt_DReq_PFEvent_Payloads_Wrap.LeadProductInterestUpdateDTO) mapper1.computePayload(singleDR, DOWNSTREAM_REQUEST_OPERATION);

        String leadStatus = [SELECT Status FROM Lead WHERE Id = :singleDR.Crt_Lead__c].Status;

        // Assertions on the Lead wrapper fields
        Assert.isNotNull(dto, 'DTO must not be null');
        Assert.areEqual(LEAD_PRODUCT_INTEREST, dto.Lead.Product_Interest_sfdc_custom_field_api_name, 'Product_Interest should match the Lead Crt_Product_Interest__c');
        Assert.areEqual(leadStatus,            dto.Lead.Status, 'Status should match the Lead Status');
        Assert.areEqual(false,                 dto.Lead.TECH_MovedToSF1_sfdc_custom_field_api_name, 'TECH_MovedToSF1 must always be false');
    }

    // -----------------------------------------------------------------------
    // Test 2 : mapDownstreamRequestToPlatformeEvent — event field mapping
    // -----------------------------------------------------------------------
    @IsTest
    static void testPlatformEventMapping() {
        List<Crt_Downstream_Request__c> drs = fetchDownstreamRequests();
        Crt_PFEventMapper_LeadProdIntUpd mapper = Crt_PFEventMapper_LeadProdIntUpd.getInstance(drs);
        Crt_Downstream_Request__c singleDR = drs.get(0);

        Crt_Lead_Update_Event__e event = (Crt_Lead_Update_Event__e) mapper.mapDownstreamRequestToPlatformeEvent( singleDR, DOWNSTREAM_REQUEST_OPERATION);

        Assert.areEqual(singleDR.Crt_SF1_GUID__c, event.Crt_SF1_GUID__c, 'SF1 GUID on the event should match the Downstream Request');
        Assert.areEqual(singleDR.Crt_Lead__c, event.Crt_Lead_ID__c, 'Lead ID on the event should match the Downstream Request');
        Assert.areEqual(DOWNSTREAM_REQUEST_OPERATION, event.Crt_Operation__c, 'Operation on the event should match the passed operation');
        Assert.isNotNull(event.Crt_Payload__c, 'Payload must be generated and must not be null');
        Assert.isTrue(event.Crt_Payload__c.contains(LEAD_PRODUCT_INTEREST), 'Payload JSON must contain the Product Interest value');
    }

    // -----------------------------------------------------------------------
    // Test 3 : null / blank Lead field handling — cleanString guard
    // -----------------------------------------------------------------------
    @IsTest
    static void testComputePayloadWithNullLeadFields() {
        // Build a Downstream Request with no Lead relationship (all Lead fields null)
        Crt_Downstream_Request__c drWithNullLead = new Crt_Downstream_Request__c();

        Crt_PFEventMapper_LeadProdIntUpd mapper = new Crt_PFEventMapper_LeadProdIntUpd(new List<Crt_Downstream_Request__c>{ drWithNullLead });

        Crt_DReq_PFEvent_Payloads_Wrap.LeadProductInterestUpdateDTO dto = (Crt_DReq_PFEvent_Payloads_Wrap.LeadProductInterestUpdateDTO) mapper.computePayload(drWithNullLead, DOWNSTREAM_REQUEST_OPERATION);

        Assert.isNotNull(dto, 'DTO must not be null even when Lead fields are null');
        Assert.areEqual('', dto.Lead.GUID_crm_sfdc_custom_field_api_name, 'Null GUID should be cleaned to an empty string');
        Assert.areEqual('', dto.Lead.Product_Interest_sfdc_custom_field_api_name, 'Null Product_Interest should be cleaned to an empty string');
        Assert.areEqual('', dto.Lead.Status, 'Null Status should be cleaned to an empty string');
        Assert.areEqual(false, dto.Lead.TECH_MovedToSF1_sfdc_custom_field_api_name, 'TECH_MovedToSF1 must always be false regardless of Lead data');
    }

    // -----------------------------------------------------------------------
    // Test 4 : getClassNameForLoggin — return value
    // -----------------------------------------------------------------------
    @IsTest
    static void testGetClassNameForLogging() {
        Crt_PFEventMapper_LeadProdIntUpd mapper = new Crt_PFEventMapper_LeadProdIntUpd(new List<Crt_Downstream_Request__c>());
        Assert.areEqual( 'Crt_PFEventMapper_LeadProdIntUpd', mapper.getClassNameForLoggin(), 'getClassNameForLoggin() must return the correct class name' );
    }
}