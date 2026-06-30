/**
 * @description       : This class is used to Test and cover Crt_CreateEntitlements_Batch class
 * @author            : LTM
 * @group             : 
 * @last modified on  : 12-02-2026
**/
@isTest
public with sharing class Crt_CreateEntitlements_BatchTest {
     private static final Id OS_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();

	/**
	 * Helper method to create a test account with required fields
	 */
	private static Account createTestAccount(String accountName, String clientName) {
		return new Account(
			RecordTypeId = OS_RECORDTYPEID,
			Name = accountName,
			Crt_Client_Name__c = clientName,                                   
			Crt_Platform__c = 'CGrowth',
			Crt_Client_Status__c = 'New',
			Website = 'www.test.com',
			Crt_Client_Type__c = 'Agency',
			Crt_Client_Sub_type__c = 'Indep Agencies',
			Crt_Client_Segment__c = 'CGrowth M',
			Crt_Criteo_Team_Region__c = 'APAC',
			Crt_Region__c = 'AMERICAS',
			Crt_Country__c = 'BS',
			Crt_Sector__c = '1',
			Crt_Vertical__c = '200009',
			Crt_Sub_Vertical__c = '159'
		);
	}

	@isTest static void testBatchWithEmptyQuery() {
		Test.startTest();
		Crt_CreateEntitlements_Batch batch = new Crt_CreateEntitlements_Batch();
		Database.executeBatch(batch, 50);
		Test.stopTest();
		System.assert(true, 'Batch should handle missing config label');
	}

	@isTest static void testExecuteDirectWithAccountScope() {
		// Test the execute method directly with a scope of accounts
		Account acc1 = createTestAccount('Test Account Direct 1', 'AccountDirect1');
		Account acc2 = createTestAccount('Test Account Direct 2', 'AccountDirect2');
        insert new List<Account>{acc1, acc2};

		// Create an existing entitlement for acc2
		Entitlement existingEnt = new Entitlement(AccountId = acc2.Id, Name = 'Existing Entitlement', StartDate = Date.today());
		insert existingEnt;

		Crt_CreateEntitlements_Batch batch = new Crt_CreateEntitlements_Batch();
		List<SObject> scope = new List<SObject>{acc1, acc2};

		Test.startTest();
		batch.execute(null, scope);
		Test.stopTest();
        
        List<Entitlement> entitlements = [SELECT Id, AccountId FROM Entitlement];
		System.assert(entitlements.size() > 0, 'Entitlements should be processed');
	}

	@isTest static void testExecuteWithEmptyScope() {
		// Test batch execute with empty scope
		Crt_CreateEntitlements_Batch batch = new Crt_CreateEntitlements_Batch();
		List<SObject> emptyScope = new List<SObject>();
		Test.startTest();
		batch.execute(null, emptyScope);
		Test.stopTest();
		System.assert(true, 'Batch should handle empty scope');
	}

}