/**
* @File Name : Crt_OpportunityContractControllerTest.cls
* @Description : Test class for Crt_OpportunityContractController
* @Author : Subhashish [LTIM]
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | February 20, 2026 |  Subhashish [LTIM]  | SF1-26522
**/

@IsTest
private class Crt_OpportunityContractControllerTest {

    @TestSetup
    static void setupTestData() {

		Crt_Test_Data_Factory.ProductWrapper objPWrap= new Crt_Test_Data_Factory.ProductWrapper();
        objPWrap.productName = 'CMax - Onsite';
        objPWrap.productCode = 'BRL4';
        objPWrap.description =  'Test';
        objPWrap.productFamily = 'cMax';
        objPWrap.productType = 'Product';
        objPWrap.subtype = 'Amount';
        objPWrap.sendToBrim = 'No';
        
        Product2 objProduct = Crt_Test_Data_Factory.generateProduct(objPWrap);
        
        Crt_Test_Data_Factory.ProductWrapper objPWrap1= new Crt_Test_Data_Factory.ProductWrapper();
        objPWrap1.productName = 'Test pp';
        objPWrap1.productCode = 'dsp';
        objPWrap1.description =  'Test desc';
        objPWrap1.productFamily = 'cMax';
        objPWrap1.productType = 'Fee';
        objPWrap1.subtype = 'Percentage';
        objPWrap1.sendToBrim = 'No';
        
        Product2 objProduct1 = Crt_Test_Data_Factory.generateProduct(objPWrap1);
        insert new List<Product2>{objProduct,objProduct1};
        
        Pricebook2 objPriceBook = Crt_Test_Data_Factory.generateCustomPriceBook('CMax', 'Test Cmax pricebook');
        insert objPriceBook;
		Pricebook2 pb = Crt_Test_Data_Factory.generateCustomPriceBook('PB - CMax', 'Test custom PB');
        insert pb;

		// create pricebookentries
        PricebookEntry objPricebookEntry = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id,Test.getStandardPricebookId());
		//PricebookEntry objPricebookEntryCust = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id,objPriceBook.Id);
        PricebookEntry objPricebookEntry1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id,Test.getStandardPricebookId());
        //PricebookEntry objPricebookEntryCust1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id,objPriceBook.Id);
        insert new List<PricebookEntry>{objPricebookEntry,objPricebookEntry1};

		Account operationalAccount = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax','Brands L', 'https://example.com');
        operationalAccount.Name = 'DirectOpAccount2';
        
        insert new List<Account>{ operationalAccount };

		PricebookEntry pbe1 = new PricebookEntry(Pricebook2Id = pb.Id,Product2Id = objProduct1.Id,UnitPrice = 1020,IsActive = true);
        Insert pbe1;

		Id cMaxRTId = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();
        Opportunity objOpp1 = Crt_Test_Data_Factory.generateOpportunity(operationalAccount.Id, cMaxRTId);
		objOpp1.Crt_Opportunity_Name_Suffix__c = 'Test Opp on Contract';
        Opportunity objOpp2 = Crt_Test_Data_Factory.generateOpportunity(operationalAccount.Id, cMaxRTId);
        objOpp2.Crt_Opportunity_Name_Suffix__c = 'Test No Contract Opp';
		insert new List<Opportunity>{objOpp1,objOpp2};

		// 4) Quote (CMax CP RT)
        Id quoteRTId = SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('Crt_RT_CMax_CP').getRecordTypeId();
        Quote quote = Crt_Test_Data_Factory.generateQuote(objOpp1.Id, pb.Id, 'Q-Primary');
        quote.RecordTypeId = quoteRTId;
        insert new List<Quote>{quote};
        
		// 5) Contract (to be terminated) + configure end/status to be captured by batch
        Contract contractRec = Crt_Test_Data_Factory.generateContract(operationalAccount.Id, 'Contract-Oppty');
        contractRec.StartDate = Date.today().addMonths(-2);
        contractRec.EndDate = Date.today().addDays(-2);
        //contractRec.Crt_Client_Legal_Entity__c = le.Id;
        //contractRec.Crt_Contracted_Agency__c = ale.Id;
		contractRec.vlocity_cmt__OpportunityId__c = objOpp1.Id;
        contractRec.vlocity_cmt__QuoteId__c = quote.Id;
        contractRec.Crt_whoispayor__c = 'Client';
		
		insert contractRec;

		quote.ContractId = contractRec.Id;
        Update quote;

		// 6) vlocity_cmt__ContractVersion__c 
        vlocity_cmt__ContractVersion__c cv1 = Crt_Test_Data_Factory.generateContractVersion('CV-1', contractRec.Id);
        cv1.CRT_QuoteId__c = quote.Id;
        cv1.vlocity_cmt__Status__c = 'Active';
        insert cv1;

		Order ord = Crt_Test_Data_Factory.generateOrder(String.valueOf(operationalAccount.Id), String.valueOf(pb.Id));
        ord.OpportunityId = objOpp1.Id;
        ord.ContractId = contractRec.Id;
        ord.Status = 'Draft';
        ord.EffectiveDate = Date.today().addMonths(-1);
        ord.EndDate = Date.today().addDays(-4);
        ord.Crt_Contract_Version__c =cv1.id;
        insert ord;
    }

    @IsTest
    static void testGetContractsByOpportunity_Success() {
        // Get the opportunity created in setup
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Crt_Opportunity_Name_Suffix__c = 'Test Opp on Contract' LIMIT 1];
        
        Test.startTest();
        List<Crt_OpportunityContractController.ContractWrapper> result = Crt_OpportunityContractController.getContractsByOpportunity(opp.Id);
        Test.stopTest();

        // Verify results
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.size() > 0, 'Should return at least one contract');
        
        // Verify contract wrapper properties
        Crt_OpportunityContractController.ContractWrapper wrapper = result[0];
        System.assertNotEquals(null, wrapper.contractId, 'Contract ID should not be null');
        System.assertNotEquals(null, wrapper.contractNumber, 'Contract Number should not be null');
        
    }

    @IsTest
    static void testGetContractsByOpportunity_NullOpportunityId() {
        Test.startTest();
        List<Crt_OpportunityContractController.ContractWrapper> result = Crt_OpportunityContractController.getContractsByOpportunity(null);
        Test.stopTest();

        // Verify results
        System.assertEquals(0, result.size(), 'Should return empty list for null opportunity ID');
    }

    @IsTest
    static void testGetContractsByOpportunity_NoContracts() {
        // Create a new opportunity without contracts
        /*Account acc = [SELECT Id FROM Account LIMIT 1];
        Id oppRTId = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();
        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity Without Contracts',
            AccountId = acc.Id,
            RecordTypeId = oppRTId,
            CloseDate = Date.today(),
            StageName = 'Closed Won'
        );
        insert opp;*/
		Opportunity opp = [SELECT Id FROM Opportunity WHERE Crt_Opportunity_Name_Suffix__c = 'Test No Contract Opp' LIMIT 1];

        Test.startTest();
        List<Crt_OpportunityContractController.ContractWrapper> result = Crt_OpportunityContractController.getContractsByOpportunity(opp.Id);
        Test.stopTest();

        // Verify results
        System.assertEquals(0, result.size(), 'Should return empty list for opportunity with no contracts');
    }
}