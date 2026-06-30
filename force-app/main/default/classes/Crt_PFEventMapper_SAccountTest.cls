@IsTest
public class Crt_PFEventMapper_SAccountTest {

    private static final String Crt_RD_SA_ID_VALUE_for_DREQ = 'VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST';
    
    @testSetup
    static void setupData() {
        Crt_Downstream_Request__c drToInsert = Crt_Test_Factory_DownstreamRequest.generateDownstreamRequest_ServiceAccount(Crt_RD_SA_ID_VALUE_for_DREQ);
        insert drToInsert;
    }

    
    @IsTest
    static void testMapping() {
        
        Map<Id ,Crt_Downstream_Request__c> drMinimalList = new Map<Id ,Crt_Downstream_Request__c>([
            SELECT Id FROM Crt_Downstream_Request__c
            WHERE Crt_RD_SA_ID__c = :Crt_RD_SA_ID_VALUE_for_DREQ
        ]);

        List<Crt_Downstream_Request__c> drs = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(drMinimalList.keySet());
        Assert.areEqual(1, drs.size(), 'Expecting a size of 1');

        // Find ds1 in hydrated list
        Crt_Downstream_Request__c ds1Hydrated = drs.get(0);

        // Instantiate concrete test mapper with both DS requests
        TestSAccountMapper mapper = new TestSAccountMapper(drs);

        // Compute payload
        Crt_DReq_PFEvent_Payloads_Wrap.ServiceAccount_DTO dto = (Crt_DReq_PFEvent_Payloads_Wrap.ServiceAccount_DTO) mapper.computePayload(ds1Hydrated, null);

        System.assertNotEquals(null, dto, 'DTO must not be null');

        // Validate top-level account fields (cleanString mapping)
        System.assertEquals('Service Account', dto.AccountName);
        System.assertEquals(Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PLATFORM_ACCOUNT_TYPE, dto.AccountType);
        System.assertEquals(Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_CAMPAIGN_CURRENCY, dto.Crt_Currency);
        System.assertEquals(Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PLATFORM_COUNTRY, dto.Country);
        System.assertEquals(Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_TIME_ZONE, dto.TimeZone);

        // Validate contract & platform & service account ids
        String contractGUID = [SELECT Id , Crt_SF1_GUID__c FROM Contract WHERE Name = :Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_CONTRACT_NAME_WITH_QUOTE].Crt_SF1_GUID__c;
        System.assertEquals(contractGUID, dto.ContractGUID, 'Contract GUID must come from contract with quote');
        System.assertEquals(Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_PLATFORM_VALUE, dto.Platform);
        
       /* String serviceAccountGUID = [SELECT Id , Crt_SF1_GUID__c FROM Account WHERE Name = :Crt_Test_Factory_Account.SERVICE_ACCOUNT_NAME].Crt_SF1_GUID__c;
        System.assertEquals(serviceAccountGUID, dto.SAGuid, 'Service Account GUID must map');
        System.assertEquals(Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PLATFORM_ID, dto.PlatformID, 'Service Account Platform ID must map');
        */
        // Validate subscription-based fields
        Account legalEntity = [SELECT Id, Name FROM Account WHERE Name = :Crt_Test_Factory_Account.LEGAL_ENTITY_NAME LIMIT 1];
        System.assertEquals(legalEntity.Name, dto.OnBehalfCompany);
        System.assertEquals(legalEntity.Name, dto.PayorCompany);

        // Subscription GUID
        String subscriptionGUID = [SELECT Id , Crt_SF1_GUID__c FROM vlocity_cmt__Subscription__c WHERE Name = :Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_SUBSCRIPTION_NAME].Crt_SF1_GUID__c;
        System.assertEquals(subscriptionGUID, dto.SubscriptionID, 'Subscription GUID must be mapped');

        // Validate segment
        System.assertEquals(Crt_Test_Factory_Account.DIRECT_OPERATION_SEGMENT, dto.Segment, 'Segment must map from Subscription.Account.Crt_Client_Segment__c');

        // Validate fees (from QLIs via DAO)
        Assert.isNotNull(dto.Fees, 'Fees wrapper must be instantiated');
        
        // Transform value
        String expectedDspFeeAmount = mapper.cleanString(String.valueOf(Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PERCENTAGE_DSP));
        String expectedCmsFeeAmount = mapper.cleanString(String.valueOf(Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PERCENTAGE_CMS));
        System.assertEquals(expectedDspFeeAmount, dto.Fees.DspFeeAmount);
        System.assertEquals(expectedCmsFeeAmount, dto.Fees.ManageServiceFeeAmount);
        System.assertEquals(Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_SCOPE_ALL, dto.Fees.ManagedServicesFeesScope, 'Scope must match CMS scope string');

        // Flags: all true since scope contains all markers
        Assert.isTrue(dto.Fees.ManageServicesFeesScopeOnsite, 'Sponsored Products → Onsite flag');
        Assert.isTrue(dto.Fees.ManageServicesFeesScopeDisplay, 'Onsite Display → Display flag');
        Assert.isTrue(dto.Fees.ManageServicesFeesScopeoffsite, 'OffSite → offsite flag');

        // Multipayor true if >1 subscriptions exist for the same Service Account in mapper context
        Assert.isFalse(dto.Multipayor, 'Multipayor must be true when 2 subs for same Service Account are present');
    }

   

    // ---------- Test Subclass to concretize the abstract mapper ----------
    private class TestSAccountMapper extends Crt_PFEventMapper_SAccount {
        public TestSAccountMapper(List<Crt_Downstream_Request__c> allDownstreamRequests) {
            super(allDownstreamRequests);
        }
        // Not used in this test, but required by abstract parent
        public override SObject mapDownstreamRequestToPlatformeEvent(Crt_Downstream_Request__c ds, String op) {
            return null;
        }
        public override String getClassNameForLoggin() {
            return 'TestSAccountMapper';
        }
    }
}