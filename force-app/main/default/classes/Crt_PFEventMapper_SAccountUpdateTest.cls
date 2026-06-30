@IsTest
public with sharing class Crt_PFEventMapper_SAccountUpdateTest {

	private static final String VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST = 'VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST';

	@TestSetup
	static void setupData() {
		Crt_Downstream_Request__c dreq = Crt_Test_Factory_DownstreamRequest.generateDownstreamRequest_ServiceAccount(VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST);
		dreq.Crt_Type__c = Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_TYPE_SERVICE_ACCOUNT_UPDATED;
		insert dreq;
	}


	@IsTest
	static void testComputePayloadAndSingleton() {
		Crt_Downstream_Request__c drMinimal = [
			SELECT Id FROM Crt_Downstream_Request__c
			WHERE Crt_RD_SA_ID__c = :VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST
			LIMIT 1
		];

		List<Crt_Downstream_Request__c> drs = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{drMinimal.Id});
		Assert.areEqual(1, drs.size(), 'Expecting a size of 1');

		Crt_PFEventMapper_SAccountUpdate mapper1 = Crt_PFEventMapper_SAccountUpdate.getInstance(drs);
		Crt_PFEventMapper_SAccountUpdate mapper2 = Crt_PFEventMapper_SAccountUpdate.getInstance(drs);
		Assert.areEqual(mapper1, mapper2, 'getInstance should return the same singleton instance');

		Crt_Downstream_Request__c singleDR = drs.get(0);
		Crt_DReq_PFEvent_Payloads_Wrap.ServiceAccount_DTO dto =
			(Crt_DReq_PFEvent_Payloads_Wrap.ServiceAccount_DTO) mapper1.computePayload(singleDR, null);

		Assert.isNotNull(dto, 'DTO must not be null');
		Assert.areEqual('TestAccount - IN - CMax', dto.AccountName);
		Assert.areEqual(Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PLATFORM_ACCOUNT_TYPE, dto.AccountType);
		Assert.areEqual(Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_CAMPAIGN_CURRENCY, dto.Crt_Currency);
		Assert.areEqual(Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PLATFORM_COUNTRY, dto.Country);
		Assert.areEqual(Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_TIME_ZONE, dto.TimeZone);
		Assert.areEqual(Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_SERVICE_PLATFORM_VALUE, dto.Platform);
	}


	@IsTest
	static void testPlatformEventMapping() {
		Crt_Downstream_Request__c drMinimal = [
			SELECT Id FROM Crt_Downstream_Request__c
			WHERE Crt_RD_SA_ID__c = :VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST
			LIMIT 1
		];

		List<Crt_Downstream_Request__c> drs = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{drMinimal.Id});
		Crt_PFEventMapper_SAccountUpdate mapper = Crt_PFEventMapper_SAccountUpdate.getInstance(drs);

		Crt_Downstream_Request__c singleDR = drs.get(0);
		String operation = 'Update';

		Crt_Service_Account_Update_Event__e event =
			(Crt_Service_Account_Update_Event__e) mapper.mapDownstreamRequestToPlatformeEvent(singleDR, operation);

		Assert.areEqual(singleDR.Crt_SF1_GUID__c, event.Crt_SF1_GUID__c);
		Assert.areEqual(operation, event.Crt_Operation__c);
		Assert.isNotNull(event.Crt_Payload__c, 'Payload must be generated');
		//Assert.isTrue(event.Crt_Payload__c.contains(Crt_Test_Factory_Account.SERVICE_ACCOUNT_NAME), 'Payload should include AccountName');
	}
}