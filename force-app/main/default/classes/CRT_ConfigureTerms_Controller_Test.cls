@IsTest
private class CRT_ConfigureTerms_Controller_Test {
	private static final Id DIRECTOPSACC_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName()
		.get('Crt_RT_Account_Direct_Operation_Account')
		.getRecordTypeId();

	@IsTest
	static void getActiveContractTermsTest() {
		Account directAcc = new Account(
			RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
			Crt_Client_Name__c = 'DirectOpAccount',
			Crt_Platform__c = 'CGrowth',
			Crt_Client_Type__c = 'Retailer',
			Crt_Client_Sub_type__c = 'Retailer',
			Crt_Campaign_Currency__c = 'INR',
			Crt_Client_Status__c = 'New',
			Crt_Client_Segment__c = 'CGrowth L',
			Website = 'www.test.com',
			Crt_Sector__c = '1',
			Crt_Vertical__c = '200009',
			Crt_Sub_Vertical__c = '159',
			Crt_Region__c = 'APAC',
			Crt_Country__c = 'IN',
			Crt_Account_Level__c = 'L1'
		);
		insert directAcc;

		Contract contract = new Contract(Name = 'Test Contract', AccountId = directAcc.Id);
		insert contract;

		vlocity_cmt__ContractVersion__c version = new vlocity_cmt__ContractVersion__c(
			Name = 'Version 1',
			vlocity_cmt__ContractId__c = contract.Id,
			Crt_Send_Bill_Option__c = 'Client Only'
		);
		insert version;

		CalculationMatrix matrix = new CalculationMatrix(Name = 'Test Decision Matrix', UniqueName = 'Card1');
		insert matrix;

		vlocity_cmt__ContractType__c contractType = new vlocity_cmt__ContractType__c(Name = 'Contract Type 1');
		insert contractType;

		vlocity_cmt__ContractTypeTerm__c termCat = new vlocity_cmt__ContractTypeTerm__c(
			Name = 'Catalog 1',
			Crt_Term_IsActive__c = true,
			Crt_Term_Card_Name__c = matrix.Id,
			Crt_Term_DisplayOrder__c = 1,
			vlocity_cmt__ContractTypeId__c = contractType.Id,
			Crt_Term_Family__c = 'Payment and Billing Conditions',
			Crt_Term_Type__c = 'Accounts Payable Payment Terms',
			Crt_Term_Value_Type__c = 'Picklist',
			Crt_Term_Platform__c = 'CYield'
		);
		insert termCat;

		vlocity_cmt__ContractTerm__c term = new vlocity_cmt__ContractTerm__c(
			Name = 'Term 1',
			vlocity_cmt__ContractVersionId__c = version.Id,
			Crt_Contract_Term_Catalog__c = termCat.Id
		);
		insert term;

		Test.startTest();
		List<vlocity_cmt__ContractTerm__c> results = CRT_ConfigureTerms_Controller.getActiveContractTerms(version.Id);
		Test.stopTest();

		System.assertEquals(1, results.size(), 'Should return one active contract term');
		System.assertEquals(term.Id, results[0].Id, 'Returned term should match the inserted term');
	}

	@IsTest
	static void getTermTypeValueMapTest() {
		Test.startTest();
		Map<String, Map<String, String>> result = CRT_ConfigureTerms_Controller.getTermTypeValueMap();
		Test.stopTest();

		System.assert(result.size() > 0, 'Result map should not be empty');
		System.assert(result.get(result.keySet().iterator().next()).size() > 0, 'Result inner map should not be empty');
	}

	@IsTest
	static void saveTermsTest() {
		Account directAcc = new Account(
			RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
			Crt_Client_Name__c = 'DirectOpAccount',
			Crt_Platform__c = 'CGrowth',
			Crt_Client_Type__c = 'Retailer',
			Crt_Client_Sub_type__c = 'Retailer',
			Crt_Campaign_Currency__c = 'INR',
			Crt_Client_Status__c = 'New',
			Crt_Client_Segment__c = 'CGrowth L',
			Website = 'www.test.com',
			Crt_Sector__c = '1',
			Crt_Vertical__c = '200009',
			Crt_Sub_Vertical__c = '159',
			Crt_Region__c = 'APAC',
			Crt_Country__c = 'IN',
			Crt_Account_Level__c = 'L1'
		);
		insert directAcc;

		Contract contract = new Contract(Name = 'Test Contract', AccountId = directAcc.Id);
		insert contract;

		vlocity_cmt__ContractVersion__c version = new vlocity_cmt__ContractVersion__c(
			Name = 'Version 1',
			vlocity_cmt__ContractId__c = contract.Id,
			Crt_Send_Bill_Option__c = 'Client Only'
		);
		insert version;

		CalculationMatrix matrix = new CalculationMatrix(Name = 'Test Decision Matrix', UniqueName = 'Card1');
		insert matrix;

		vlocity_cmt__ContractType__c contractType = new vlocity_cmt__ContractType__c(Name = 'Contract Type 1');
		insert contractType;

		vlocity_cmt__ContractTypeTerm__c termCat = new vlocity_cmt__ContractTypeTerm__c(
			Name = 'Catalog 1',
			Crt_Term_IsActive__c = true,
			Crt_Term_Card_Name__c = matrix.Id,
			Crt_Term_DisplayOrder__c = 1,
			vlocity_cmt__ContractTypeId__c = contractType.Id,
			Crt_Term_Family__c = 'Payment and Billing Conditions',
			Crt_Term_Type__c = 'Accounts Payable Payment Terms',
			Crt_Term_Value_Type__c = 'Picklist',
			Crt_Term_Platform__c = 'CYield'
		);
		insert termCat;

		vlocity_cmt__ContractTerm__c term = new vlocity_cmt__ContractTerm__c(
			Name = 'Term 1',
			vlocity_cmt__ContractVersionId__c = version.Id,
			Crt_Contract_Term_Catalog__c = termCat.Id
		);
		insert term;

		term.Crt_Contract_Term_Value__c = 'Updated';
		version.Crt_Send_Bill_Option__c = 'Client Only';

		Test.startTest();
		List<vlocity_cmt__ContractTerm__c> updated = CRT_ConfigureTerms_Controller.saveTerms(
			new List<vlocity_cmt__ContractTerm__c>{ term }, 
			version,
			directAcc,
			''
		);
		Test.stopTest();

		vlocity_cmt__ContractTerm__c termAfter = [SELECT Crt_Contract_Term_Value__c FROM vlocity_cmt__ContractTerm__c WHERE Id = :term.Id];
		vlocity_cmt__ContractVersion__c versionAfter = [SELECT Crt_IsContractTermsPopulated_Tech__c, Crt_Send_Bill_Option__c FROM vlocity_cmt__ContractVersion__c WHERE Id = :version.Id];

		System.assertEquals('Updated', termAfter.Crt_Contract_Term_Value__c, 'Term value should be updated');
		System.assertEquals(true, versionAfter.Crt_IsContractTermsPopulated_Tech__c, 'Flag should be set to true');
		System.assertEquals('Client only', versionAfter.Crt_Send_Bill_Option__c, 'Send Bill Option should be updated');
		System.assertEquals(1, updated.size(), 'Returned list should contain one element');
	}

	@IsTest
	static void getContractVersionTest() {
		Account acc = new Account(
			RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
			Crt_Client_Name__c = 'Acc',
			Crt_Platform__c = 'CGrowth',
			Crt_Client_Type__c = 'Retailer',
			Crt_Client_Sub_type__c = 'Retailer',
			Crt_Campaign_Currency__c = 'INR',
			Crt_Client_Status__c = 'New',
			Crt_Client_Segment__c = 'CGrowth L',
			Website = 'www.test.com',
			Crt_Sector__c = '1',
			Crt_Vertical__c = '200009',
			Crt_Sub_Vertical__c = '159',
			Crt_Region__c = 'APAC',
			Crt_Country__c = 'IN',
			Crt_Account_Level__c = 'L1'
		);
		insert acc;

		Contract con = new Contract(Name = 'C1', AccountId = acc.Id);
		insert con;

		vlocity_cmt__ContractVersion__c ver = new vlocity_cmt__ContractVersion__c(
			Name = 'V1',
			vlocity_cmt__ContractId__c = con.Id,
			Crt_Send_Bill_Option__c = 'Client Only'
		);
		insert ver;

		Test.startTest();
			vlocity_cmt__ContractVersion__c result = CRT_ConfigureTerms_Controller.getContractVersion(ver.Id);
		Test.stopTest();

		System.assertEquals(ver.Id, result.Id, 'ContractVersion should be returned');
		System.assertEquals('Client only', result.Crt_Send_Bill_Option__c);
	}

	@IsTest
	static void saveTermsErrorTest() {
		Account acc = new Account(
			Name = 'A1',
			RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
			Crt_Client_Name__c = 'X',
			Crt_Platform__c = 'CGrowth',
			Crt_Client_Type__c = 'Retailer',
			Crt_Client_Sub_type__c = 'Retailer',
			Crt_Campaign_Currency__c = 'INR',
			Crt_Client_Status__c = 'New',
			Crt_Client_Segment__c = 'CGrowth L',
			Website = 'www.test.com',
			Crt_Sector__c = '1',
			Crt_Vertical__c = '200009',
			Crt_Sub_Vertical__c = '159',
			Crt_Region__c = 'APAC',
			Crt_Country__c = 'IN',
			Crt_Account_Level__c = 'L1'
		);
		insert acc;

		Contract con = new Contract(Name = 'C1', AccountId = acc.Id);
		insert con;

		vlocity_cmt__ContractVersion__c version = new vlocity_cmt__ContractVersion__c(
			Name = 'V1',
			vlocity_cmt__ContractId__c = con.Id,
			Crt_Send_Bill_Option__c = 'Client Only'
		);
		insert version;

		vlocity_cmt__ContractTerm__c badTerm = new vlocity_cmt__ContractTerm__c(
			Name = 'BadTerm'
		);

		Boolean exceptionThrown = false;

		try {
			Test.startTest();
			CRT_ConfigureTerms_Controller.saveTerms(
				new List<vlocity_cmt__ContractTerm__c>{ badTerm },
				version,
				null,
				''
			);
			Test.stopTest();
		} catch (AuraHandledException e) {
			exceptionThrown = true;
		}
		System.assertEquals(true, exceptionThrown, 'Catch block must be triggered');
	}
}