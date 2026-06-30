/*
* Description     : Test class for Crt_PFEventMapper_Account which creates Platform Events for Account KYC Verification related downstream requests.
*
*/
@IsTest
public with sharing class Crt_PFEventMapper_Account_Test {

    private static final String VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST = 'DR_Account_Relationship';
    
    @TestSetup
	static void setupData() {
        Crt_Downstream_Request__c dsrRecord = Crt_Test_Factory_DownstreamRequest.generateDownstreamRequest_Account_Relationship('DR_Account_Relationship');
        insert dsrRecord;
	}


	@IsTest
	static void testComputePayloadAndSingleton() {
		Crt_Downstream_Request__c dsr = [
			SELECT Id FROM Crt_Downstream_Request__c
			WHERE Crt_RD_SA_ID__c = :VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST
			LIMIT 1
		];

        Test.startTest();
		List<Crt_Downstream_Request__c> drs = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dsr.Id});
		Assert.areEqual(1, drs.size(), 'Expecting a size of 1');

		Crt_PFEventMapper_Abstract mapper1 = Crt_PFEventMapper_Account.getInstance(drs);
		Crt_PFEventMapper_Abstract mapper2 = Crt_PFEventMapper_Account.getInstance(drs);
		Assert.areEqual(mapper1, mapper2, 'getInstance should return the same singleton instance');

		Crt_Downstream_Request__c singleDR = drs.get(0);
		Crt_DReq_PFEvent_Payloads_Wrap.AccountKYCVerification_DTO  dto =
			(Crt_DReq_PFEvent_Payloads_Wrap.AccountKYCVerification_DTO ) mapper1.computePayload(singleDR, null);
		Assert.isNotNull(dto, 'DTO must not be null');
        Test.stopTest();
	}


	@IsTest
	static void testPlatformEventMapping() {
		Crt_Downstream_Request__c dsr = [
			SELECT Id FROM Crt_Downstream_Request__c
			WHERE Crt_RD_SA_ID__c = :VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST
			LIMIT 1
		];
        Test.startTest();
		List<Crt_Downstream_Request__c> drs = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dsr.Id});
		Crt_PFEventMapper_Abstract mapper = Crt_PFEventMapper_Account.getInstance(drs);

		Crt_Downstream_Request__c singleDR = drs.get(0);
		String operation = 'Send';

		Crt_Eclerx_KYC_Verification__e  event = (Crt_Eclerx_KYC_Verification__e ) mapper.mapDownstreamRequestToPlatformeEvent(singleDR, operation);
		Assert.isNotNull(event.Crt_Payload__c, 'Payload must be generated');
        Test.stopTest();
	}

}