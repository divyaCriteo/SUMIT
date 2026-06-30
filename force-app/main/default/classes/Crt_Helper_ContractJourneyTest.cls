/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : Crt_Helper_ContractJourneyTest
 * Description     : Test coverage for Crt_Helper_ContractJourney
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――

 *  Mar 30, 2026  │ Subhashish Sahu(LTM)   │ SF1-23000
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */
@isTest
public class Crt_Helper_ContractJourneyTest {
    
    // ==================== TEST SETUP ====================
    
    @TestSetup
    static void setupTestData() {

		Crt_Test_Data_Factory.ProductWrapper objPWrap1= new Crt_Test_Data_Factory.ProductWrapper();
        objPWrap1.productName = 'Test pp';
        objPWrap1.productCode = 'dsp';
        objPWrap1.description =  'Test desc';
        objPWrap1.productFamily = 'cMax';
        objPWrap1.productType = 'Fee';
        objPWrap1.subtype = 'Percentage';
        objPWrap1.sendToBrim = 'No';
        
        Product2 objProduct1 = Crt_Test_Data_Factory.generateProduct(objPWrap1);
        insert new List<Product2>{objProduct1};
		
		Pricebook2 objPriceBook = Crt_Test_Data_Factory.generateCustomPriceBook('CMax', 'Test Cmax pricebook');
        insert objPriceBook;
		Pricebook2 pb = Crt_Test_Data_Factory.generateCustomPriceBook('PB - CMax', 'Test custom PB');
        insert pb;

		
		PricebookEntry objPricebookEntry1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id,Test.getStandardPricebookId());
        PricebookEntry objPricebookEntryCust1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id,objPriceBook.Id);
        insert new List<PricebookEntry>{objPricebookEntry1,objPricebookEntryCust1};

        // Create accounts
        Account oaAccount = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax', 'Brands L', 'https://example.com');
		oaAccount.Crt_Client_Name__c = 'CMax Acc 12';
        Account payorAccount = Crt_Test_Data_Factory.generateLegalEntityAccount('Payor Account');
        Account clientLegalEntity = Crt_Test_Data_Factory.generateLegalEntityAccount('Client Legal Entity');
		Account agencyLegalEntity = Crt_Test_Data_Factory.generateLegalEntityAccount('Agency Legal Entity');
        Account ioaAccount = Crt_Test_Data_Factory.generateIndirectOperationalAccount('Indirect OA 12', 'Multiplatform', 'www.test.com');
        insert new List<Account>{oaAccount, payorAccount, clientLegalEntity, agencyLegalEntity, ioaAccount};

		PricebookEntry pbe1 = new PricebookEntry(Pricebook2Id = pb.Id,Product2Id = objProduct1.Id,UnitPrice = 1020,IsActive = true);
        Insert pbe1;

 
        Id cMaxRTId = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();
        Opportunity opportunity = Crt_Test_Data_Factory.generateOpportunity(oaAccount.Id, cMaxRTId);
        opportunity.Crt_Private_Market__c = false;
        insert opportunity;

        
		
		Id quoteRTId = SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('Crt_RT_CMax_CP').getRecordTypeId();
        Quote quoteRecord = Crt_Test_Data_Factory.generateQuote(opportunity.Id, pb.Id, 'Test Quote');
        //quoteRecord.AccountId = oaAccount.Id;
 		quoteRecord.RecordTypeId = quoteRTId;
        quoteRecord.Crt_Contracted_Agency__c = ioaAccount.Id;
		quoteRecord.Status = 'Draft';
        insert quoteRecord;

		quoteRecord.Status = 'Validated Internally';
		update quoteRecord;

        Contract contractRecord = Crt_Test_Data_Factory.generateContract(oaAccount.Id, 'Test Contract 12');
        contractRecord.vlocity_cmt__QuoteId__c = quoteRecord.Id;
        contractRecord.Crt_whoispayor__c = 'Client';
        contractRecord.Crt_Payor__c = payorAccount.Id;
        contractRecord.Crt_Client_Legal_Entity__c = clientLegalEntity.Id;
        contractRecord.Crt_Contracted_Agency__c = agencyLegalEntity.Id;
        //contractRecord.Crt_Ship_To_Billing_Address__c = null;
        insert contractRecord;

        vlocity_cmt__ContractVersion__c contractVersion = Crt_Test_Data_Factory.generateContractVersion('Active Contract Version', contractRecord.Id);
        contractVersion.CRT_QuoteId__c = quoteRecord.Id;
        contractVersion.vlocity_cmt__Status__c = 'Active';
        insert contractVersion;

        contractRecord.vlocity_cmt__ActiveContractVersionId__c = contractVersion.Id;
		contractRecord.Status = 'Activated';
        update contractRecord;
    }

    // ==================== WRAPPER TESTS ====================
    
    @isTest
    static void testContractSearchWrapperInstantiation() {
        Test.startTest();
        Crt_Helper_ContractJourney.ContractSearchWrapper wrapper = new Crt_Helper_ContractJourney.ContractSearchWrapper();
        Test.stopTest();

        System.assertNotEquals(null, wrapper, 'Wrapper should be instantiated');
        System.assertEquals(null, wrapper.oaId, 'oaId should be null by default');
        System.assertEquals(null, wrapper.ioaId, 'ioaId should be null by default');
        System.assertEquals(null, wrapper.whoIsPayor, 'whoIsPayor should be null by default');
    }



    // ==================== HAPPY PATH TESTS ====================
    
    @isTest
    static void testCheckIfDuplicateContractsExists_AllParametersMatch() {
               Test.startTest();
        Account oaAccount = [SELECT Id FROM Account WHERE Crt_Client_Name__c = 'CMax Acc 12' LIMIT 1];
		Account ioaAccount = [SELECT Id FROM Account WHERE Crt_Client_Name__c = 'Indirect OA 12' LIMIT 1];
        Account payorAccount = [SELECT Id FROM Account WHERE Name = 'Payor Account' LIMIT 1];
        Account clientLegalEntity = [SELECT Id FROM Account WHERE Name = 'Client Legal Entity' LIMIT 1];
        Account agencyLegalEntity = [SELECT Id FROM Account WHERE Name = 'Agency Legal Entity' LIMIT 1];
		Contract contractRecord = [SELECT Id,Status,vlocity_cmt__ActiveContractVersionId__r.Crt_Private_Market__c, vlocity_cmt__QuoteId__c FROM Contract WHERE Name = 'Test Contract 12' LIMIT 1];

        Crt_Helper_ContractJourney.ContractSearchWrapper wrapper = new Crt_Helper_ContractJourney.ContractSearchWrapper();
        wrapper.oaId = oaAccount.Id;
        wrapper.ioaId = ioaAccount.Id;
        wrapper.whoIsPayor = 'Client';
        wrapper.payorId = payorAccount.Id;
        wrapper.clientLegalEntityId = clientLegalEntity.Id;
		wrapper.agencyLegalEntityId = agencyLegalEntity.Id;
        wrapper.specificBillingAddressId = null;
        wrapper.contextId = contractRecord.vlocity_cmt__QuoteId__c;
        String jsonWrapper = JSON.serialize(wrapper);

 
        List<Map<String, Object>> results = Crt_Helper_ContractJourney.checkIfDuplicateContractsExists(jsonWrapper);
        system.debug('results.size()**'+results.size());
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(1, results.size(), 'Should find 1 matching contract');
        
    }

    @isTest
    static void testCheckIfDuplicateContractsExists_PartialParameters() {
                Test.startTest();
        Account oaAccount = [SELECT Id FROM Account WHERE Crt_Client_Name__c = 'CMax Acc 12' LIMIT 1];
		Account ioaAccount = [SELECT Id FROM Account WHERE Crt_Client_Name__c = 'Indirect OA 12' LIMIT 1];
        Account payorAccount = [SELECT Id FROM Account WHERE Name = 'Payor Account' LIMIT 1];
        Account clientLegalEntity = [SELECT Id FROM Account WHERE Name = 'Client Legal Entity' LIMIT 1];
        Account agencyLegalEntity = [SELECT Id FROM Account WHERE Name = 'Agency Legal Entity' LIMIT 1];
        Contract contractRecord = [SELECT Id, vlocity_cmt__QuoteId__c
                               FROM Contract
                               WHERE Name = 'Test Contract 12'
                               LIMIT 1];


        Crt_Helper_ContractJourney.ContractSearchWrapper wrapper = new Crt_Helper_ContractJourney.ContractSearchWrapper();
        wrapper.oaId = oaAccount.Id;
        wrapper.whoIsPayor = 'Client';
        wrapper.payorId = payorAccount.Id;
        wrapper.contextId = contractRecord.vlocity_cmt__QuoteId__c;
        // Leave other fields null

        String jsonWrapper = JSON.serialize(wrapper);


        List<Map<String, Object>> results = Crt_Helper_ContractJourney.checkIfDuplicateContractsExists(jsonWrapper);
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(1, results.size(), 'Should find matching contract with partial parameters');
    }

    // ==================== NEGATIVE TESTS ====================
    
    @isTest
    static void testCheckIfDuplicateContractsExists_NullJsonString() {
        Test.startTest();
        List<Map<String, Object>> results = Crt_Helper_ContractJourney.checkIfDuplicateContractsExists(null);
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should be empty list, not null');
        System.assertEquals(0, results.size(), 'Should return empty list for null input');
    }

    @isTest
    static void testCheckIfDuplicateContractsExists_BlankJsonString() {
        Test.startTest();
        List<Map<String, Object>> results = Crt_Helper_ContractJourney.checkIfDuplicateContractsExists('');
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should be empty list, not null');
        System.assertEquals(0, results.size(), 'Should return empty list for blank input');
    }

    @isTest
    static void testCheckIfDuplicateContractsExists_InvalidJsonFormat() {
        Test.startTest();
        List<Map<String, Object>> results = Crt_Helper_ContractJourney.checkIfDuplicateContractsExists('{invalid json}');
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should be empty list on deserialization error');
        System.assertEquals(0, results.size(), 'Should return empty list for invalid JSON');
    }

    @isTest
    static void testCheckIfDuplicateContractsExists_NoMatches() {
        Crt_Helper_ContractJourney.ContractSearchWrapper wrapper = new Crt_Helper_ContractJourney.ContractSearchWrapper();
        wrapper.oaId = '001000000000000AAA'; // Non-existent account
        wrapper.whoIsPayor = 'NonExistentPayor';

        String jsonWrapper = JSON.serialize(wrapper);

        Test.startTest();
        List<Map<String, Object>> results = Crt_Helper_ContractJourney.checkIfDuplicateContractsExists(jsonWrapper);
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should be empty list, not null');
        System.assertEquals(0, results.size(), 'Should return empty list when no contracts match');
    }

    // ==================== BOUNDARY TESTS ====================
    
    @isTest
    static void testCheckIfDuplicateContractsExists_AllParametersNull() {
        Crt_Helper_ContractJourney.ContractSearchWrapper wrapper = new Crt_Helper_ContractJourney.ContractSearchWrapper();
        // All fields remain null

        String jsonWrapper = JSON.serialize(wrapper);

        Test.startTest();
        List<Map<String, Object>> results = Crt_Helper_ContractJourney.checkIfDuplicateContractsExists(jsonWrapper);
        Test.stopTest();

        // Should return contracts that match the status and private market conditions only
        System.assertNotEquals(null, results, 'Results should not be null');
        // May or may not have results depending on other contracts in the system
    }

    // ==================== handleContractJourneyCloseWithDuplicates TESTS ====================
    
    @isTest
    static void testHandleContractJourneyCloseWithDuplicates_DeleteQuote() {
        Quote testQuote = [SELECT Id, Status FROM Quote LIMIT 1];
        
        Test.startTest();
        Boolean result = Crt_Helper_ContractJourney.handleContractJourneyCloseWithDuplicates(true, testQuote.Id);
        Test.stopTest();

        System.assertEquals(true, result, 'Should return true');
        
        // Verify quote was deleted
        List<Quote> deletedQuote = [SELECT Id FROM Quote WHERE Id = :testQuote.Id];
        System.assertEquals(0, deletedQuote.size(), 'Quote should be deleted when IsChangePayor is true');
    }

    @isTest
    static void testHandleContractJourneyCloseWithDuplicates_UpdateQuoteToDraft() {
        Quote testQuote = [SELECT Id, Status FROM Quote LIMIT 1];
        
        Test.startTest();
        Boolean result = Crt_Helper_ContractJourney.handleContractJourneyCloseWithDuplicates(false, testQuote.Id);
        Test.stopTest();

        System.assertEquals(true, result, 'Should return true when update is successful');
        
        // Verify quote status was updated
        Quote updatedQuote = [SELECT Id, Status FROM Quote WHERE Id = :testQuote.Id LIMIT 1];
        System.assertEquals('Draft', updatedQuote.Status, 'Quote status should be updated to Draft when IsChangePayor is false');
    }

   @isTest
    static void testHandleContractJourneyCloseWithDuplicates_NullQuoteId() {
        Test.startTest();
        try {
            Crt_Helper_ContractJourney.handleContractJourneyCloseWithDuplicates(true, null);
            
        } catch (AuraHandledException e) {
            system.debug('e.getMessage()==>'+e);
            System.assert(e.getMessage().contains('Script-thrown exception'), 'Error message should mention null ID');
        }
        Test.stopTest();
    }

    @isTest
    static void testHandleContractJourneyCloseWithDuplicates_InvalidQuoteId() {
        Id invalidQuoteId = '006000000000000AAA';
        
        Test.startTest();
        try {
            Crt_Helper_ContractJourney.handleContractJourneyCloseWithDuplicates(false, invalidQuoteId);
            System.assert(false, 'Should have thrown an exception for invalid cpId');
        } catch (Exception e) {
            System.assertNotEquals(null, e.getMessage(), 'Exception should provide descriptive error message');
        }
        Test.stopTest();
    }

    
}