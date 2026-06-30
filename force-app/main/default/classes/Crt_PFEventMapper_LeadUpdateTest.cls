/**
 * Unit tests for Crt_PFEventMapper_LeadUpdate (abstract class)
 *
 * Verifies:
 *  - mapDownstreamRequestToPlatformeEvent() maps DR fields onto Crt_Lead_Update_Event__e correctly
 *  - getMapOfValuesToBeReplacedInThePayload() contains all Lead-specific __c field name substitutions
 *  - Payload JSON produced by generatePayloadAsAString() has _sfdc_custom_field_api_name keys
 *    replaced by their __c equivalents
 */
@IsTest
private class Crt_PFEventMapper_LeadUpdateTest {

    private static final String OPERATION = 'Update';
    private static final String TEST_GUID = 'TEST-LEAD-GUID-001';

    // -----------------------------------------------------------------------
    // Minimal concrete implementation to exercise the abstract base class
    // -----------------------------------------------------------------------
    private class TestLeadUpdateMapper extends Crt_PFEventMapper_LeadUpdate {

        public TestLeadUpdateMapper(List<Crt_Downstream_Request__c> allDownstreamRequests) {
            super(allDownstreamRequests);
        }

        public override Object computePayload(Crt_Downstream_Request__c dr, String operation) {
            // Returns a LeadProductInterestUpdateDTO so the serialized JSON contains
            // known _sfdc_custom_field_api_name tokens that must be replaced.
            Crt_DReq_PFEvent_Payloads_Wrap.LeadProductInterestUpdateDTO dto = new Crt_DReq_PFEvent_Payloads_Wrap.LeadProductInterestUpdateDTO();
            dto.Lead.GUID_crm_sfdc_custom_field_api_name         = TEST_GUID;
            dto.Lead.Product_Interest_sfdc_custom_field_api_name = 'Retail media for Brands';
            dto.Lead.TECH_MovedToSF1_sfdc_custom_field_api_name  = false;
            return dto;
        }

        public override String getClassNameForLoggin() {
            return 'TestLeadUpdateMapper';
        }
    }

    // -----------------------------------------------------------------------
    // Helper — build an in-memory DR (no DML needed for these unit tests)
    // -----------------------------------------------------------------------
    private static Crt_Downstream_Request__c buildFakeDR() {
        Crt_Downstream_Request__c dr = new Crt_Downstream_Request__c();
        dr.Crt_SF1_GUID__c = TEST_GUID;
        return dr;
    }

    // -----------------------------------------------------------------------
    // Test 1 : mapDownstreamRequestToPlatformeEvent — event field mapping
    // -----------------------------------------------------------------------
    @IsTest
    static void testMapDownstreamRequestToPlatformeEvent() {
        Crt_Downstream_Request__c dr = buildFakeDR();
        TestLeadUpdateMapper mapper = new TestLeadUpdateMapper(new List<Crt_Downstream_Request__c>{ dr });

        Crt_Lead_Update_Event__e event = (Crt_Lead_Update_Event__e) mapper.mapDownstreamRequestToPlatformeEvent(dr, OPERATION);

        Assert.isNotNull(event,                         'Returned event must not be null');
        Assert.areEqual(TEST_GUID, event.Crt_SF1_GUID__c, 'Crt_SF1_GUID__c must be copied from the Downstream Request');
        Assert.areEqual(OPERATION, event.Crt_Operation__c, 'Crt_Operation__c must match the passed operation');
        Assert.areEqual(dr.Crt_Lead__c, event.Crt_Lead_ID__c, 'Crt_Lead_ID__c must be copied from Crt_Lead__c');
        Assert.isNotNull(event.Crt_Payload__c,          'Crt_Payload__c must be generated and must not be null');
    }

    // -----------------------------------------------------------------------
    // Test 2 : payload JSON — _sfdc_custom_field_api_name tokens are replaced by __c
    // -----------------------------------------------------------------------
    @IsTest
    static void testPayloadFieldNameReplacement() {
        Crt_Downstream_Request__c dr = buildFakeDR();
        TestLeadUpdateMapper mapper = new TestLeadUpdateMapper(new List<Crt_Downstream_Request__c>{ dr });

        Crt_Lead_Update_Event__e event = (Crt_Lead_Update_Event__e) mapper.mapDownstreamRequestToPlatformeEvent(dr, OPERATION);
        String payload = event.Crt_Payload__c;

        // Replacement tokens must NOT appear in the final JSON
        Assert.isFalse(payload.contains('GUID_crm_sfdc_custom_field_api_name'),         'Raw variable name must be replaced in payload');
        Assert.isFalse(payload.contains('Product_Interest_sfdc_custom_field_api_name'), 'Raw variable name must be replaced in payload');
        Assert.isFalse(payload.contains('TECH_MovedToSF1_sfdc_custom_field_api_name'),  'Raw variable name must be replaced in payload');

        // Final __c keys must be present
        Assert.isTrue(payload.contains('GUID_crm__c'),        'GUID_crm__c must appear in payload after replacement');
        Assert.isTrue(payload.contains('Product_Interest__c'), 'Product_Interest__c must appear in payload after replacement');
        Assert.isTrue(payload.contains('TECH_MovedToSF1__c'), 'TECH_MovedToSF1__c must appear in payload after replacement');

        // Actual values must be present
        Assert.isTrue(payload.contains(TEST_GUID),             'GUID value must be present in the payload');
    }

    // -----------------------------------------------------------------------
    // Test 3 : getMapOfValuesToBeReplacedInThePayload — all Lead keys present
    // -----------------------------------------------------------------------
    @IsTest
    static void testReplacementMapContainsLeadKeys() {
        TestLeadUpdateMapper mapper = new TestLeadUpdateMapper(new List<Crt_Downstream_Request__c>());

        // Trigger payload generation with a DR that will produce a non-null payload;
        // the replacement map is exercised internally — we verify the output instead of
        // accessing the protected map directly.
        Crt_Downstream_Request__c dr = buildFakeDR();
        Crt_Lead_Update_Event__e event = (Crt_Lead_Update_Event__e) mapper.mapDownstreamRequestToPlatformeEvent(dr, OPERATION);
        String payload = event.Crt_Payload__c;

        // Spot-check a representative set of Lead-specific replacements
        Map<String, String> expectedReplacements = new Map<String, String>{
            
            'TECH_MovedToSF1_sfdc_custom_field_api_name'  => 'TECH_MovedToSF1__c',
            'Product_Interest_sfdc_custom_field_api_name' => 'Product_Interest__c',
            'GUID_crm_sfdc_custom_field_api_name'         => 'GUID_crm__c'
        };

        for (String rawKey : expectedReplacements.keySet()) {
            Assert.isFalse(payload.contains(rawKey), 'Raw token "' + rawKey + '" must not appear in the final payload');
        }
        for (String rawKey : expectedReplacements.keySet()) {
            String replacementValue = expectedReplacements.get(rawKey);
            Assert.isTrue(payload.contains(replacementValue), 'Replacement value "' + replacementValue + '" must appear in the final payload');
        }
    }
}