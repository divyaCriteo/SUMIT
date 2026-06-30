@IsTest
public class Crt_PFEventMapper_SubscrCreateTest {

	private static final String VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST = 'VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST';
	

	@TestSetup
	static void setupData() {
		Crt_Downstream_Request__c dreq = Crt_Test_Factory_DownstreamRequest.generateDownstreamRequest_Subscription(VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST);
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

		Crt_PFEventMapper_Abstract mapper1 = Crt_PFEventMapper_SubscrCreate.getInstance(drs);
		Crt_PFEventMapper_Abstract mapper2 = Crt_PFEventMapper_SubscrCreate.getInstance(drs);
		Assert.areEqual(mapper1, mapper2, 'getInstance should return the same singleton instance');

		Crt_Downstream_Request__c singleDR = drs.get(0);
		Crt_DReq_PFEvent_Payloads_Wrap.Subscription_DTO dto =
			(Crt_DReq_PFEvent_Payloads_Wrap.Subscription_DTO) mapper1.computePayload(singleDR, null);

		Assert.isNotNull(dto, 'DTO must not be null');
		Assert.areEqual(singleDR.Crt_Subscription__r.Name, dto.Base.Name, 'Subscription name should map');
		Assert.areEqual('Active', dto.BillingSetup.SubcriptionStatus, 'Subscription status should map');
		Assert.areEqual('Stripe ID', dto.PM.StripeID, 'Stripe ID should map');
		Assert.areEqual('TestAccount - IN - CMax', dto.OA.SA.Name, 'Service Account name should map');
		Assert.areEqual('CONTRACTED_AGENCY', dto.Agency.Base.Name, 'Agency name should map');
	}


	@IsTest
	static void testPlatformEventMapping() {
		Crt_Downstream_Request__c drMinimal = [
			SELECT Id FROM Crt_Downstream_Request__c
			WHERE Crt_RD_SA_ID__c = :VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST
			LIMIT 1
		];

		List<Crt_Downstream_Request__c> drs = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{drMinimal.Id});
		Crt_PFEventMapper_Abstract mapper = Crt_PFEventMapper_SubscrCreate.getInstance(drs);

		Crt_Downstream_Request__c singleDR = drs.get(0);
		String operation = 'Create';

		Crt_Subscription_Creation_Event__e event =
			(Crt_Subscription_Creation_Event__e) mapper.mapDownstreamRequestToPlatformeEvent(singleDR, operation);

		Assert.areEqual(singleDR.Crt_SF1_GUID__c, event.Crt_SF1_GUID__c);
		Assert.areEqual(operation, event.Crt_Operation__c);
		Assert.isNotNull(event.Crt_Payload__c, 'Payload must be generated');
		Assert.isTrue(event.Crt_Payload__c.contains('SUBSCRIPTION_NAME'), 'Payload should include subscription name');
	}
}