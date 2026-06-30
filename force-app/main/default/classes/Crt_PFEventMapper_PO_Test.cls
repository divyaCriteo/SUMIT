/* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
* Class Name      : Crt_PFEventMapper_PO_Test
* Author          : Ayushman Mishra
* Jira Ticket     : SF1-28627
* Created Date    : May 13, 2026
* Last Modified By: Ayushman Mishra
* Last Modified On: May 13, 2026
* Description     : Test Class for Crt_PFEventMapper_PO class
*  
* Change History  :
*  Date          │   Author            │   Change
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*  May 13, 2026  │ Ayushman Mishra   │ Initial implementation
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――― ―― ―― ―― ―― ―― ―― ―― ―― ――
*/
@IsTest
public with sharing class Crt_PFEventMapper_PO_Test {

	private static final String VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST = 'Test_For_Purchase_Order';
	public static final Id DOWNSTREAM_REQUEST_PLATFORM_SYNC_RECORD_TYPE_ID = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Platform_Sync').getRecordTypeId();
	@TestSetup
	static void setupData() {
        Account clientLegalEntity = Crt_Test_Factory_Account.generate_LegalEntityAccount();
        clientLegalEntity.Name = 'CONTRACTED_AGENCY';
        clientLegalEntity.Crt_Company_VAT_Number__c = '987';
        clientLegalEntity.Crt_Company_ID_Number__c = '9633';
        insert clientLegalEntity;
  
        Crt_Purchase_Order__c po = New Crt_Purchase_Order__c(
            Crt_PONumber__c = 'PO123456',
            Crt_StartDate__c = Date.today(),
            Crt_EndDate__c = Date.today().addDays(30),
            Crt_POLevel__c = 'Level 1',
            Crt_POScope__c = 'Scope A',
            Crt_AccountId__c = clientLegalEntity.Id
        );
        insert po;
         Crt_Downstream_Request__c ds1 = new Crt_Downstream_Request__c(
            RecordTypeId = DOWNSTREAM_REQUEST_PLATFORM_SYNC_RECORD_TYPE_ID,
            Crt_Type__c = 'Purchase Order Creation',
            Crt_RD_SA_ID__c = VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST,
            Crt_PurchaseOrder__c = po.Id,
            Crt_Operation__c = 'Create',
            Crt_SF1_GUID__c = 'GUID-12345',
            Crt_Status__c = 'In Progress'
        );
        insert ds1;
		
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

		Crt_PFEventMapper_Abstract mapper1 = Crt_PFEventMapper_PO.getInstance(drs);
		Crt_PFEventMapper_Abstract mapper2 = Crt_PFEventMapper_PO.getInstance(drs);
		Assert.areEqual(mapper1, mapper2, 'getInstance should return the same singleton instance');

		Crt_Downstream_Request__c singleDR = drs.get(0);
		Crt_DReq_PFEvent_Payloads_Wrap.PurchaseOrder_DTO  dto =
			(Crt_DReq_PFEvent_Payloads_Wrap.PurchaseOrder_DTO ) mapper1.computePayload(singleDR, null);

		Assert.isNotNull(dto, 'DTO must not be null');
		
	}


	@IsTest
	static void testPlatformEventMapping() {
		Crt_Downstream_Request__c drMinimal = [
			SELECT Id FROM Crt_Downstream_Request__c
			WHERE Crt_RD_SA_ID__c = :VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST
			LIMIT 1
		];

		List<Crt_Downstream_Request__c> drs = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{drMinimal.Id});
		Crt_PFEventMapper_Abstract mapper = Crt_PFEventMapper_PO.getInstance(drs);

		Crt_Downstream_Request__c singleDR = drs.get(0);
		String operation = 'Create';

		Crt_PO_Event__e  event =
			(Crt_PO_Event__e ) mapper.mapDownstreamRequestToPlatformeEvent(singleDR, operation);

		Assert.areEqual(singleDR.Crt_SF1_GUID__c, event.Crt_SF1_GUID__c);
		Assert.areEqual(operation, event.Crt_Operation__c);
		Assert.isNotNull(event.Crt_Payload__c, 'Payload must be generated');
	}

}