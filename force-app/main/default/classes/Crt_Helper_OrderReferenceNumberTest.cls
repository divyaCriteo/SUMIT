@isTest
private class Crt_Helper_OrderReferenceNumberTest {
   private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Service_Account').getRecordTypeId();
    
    @testSetup
    static void testSetup() {
        // Create Accounts
        Account objDirectOA = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax', 'Brands L', 'www.gg.com');
        Account objRetailerId = Crt_Test_Data_Factory.generateDirectOperationAccount('CYield', 'Retailers L', 'www.thh.com');
        Account indirectOAObj = Crt_Test_Data_Factory.generateIndirectOperationalAccount('Tesjk cc', 'Multiplatform', 'www.gggll.com');
        Account objBillingAccount = Crt_Test_Data_Factory.generateLegalEntityAccount('Legal Entity Acc Name');
        Account objBillingAccount1 = Crt_Test_Data_Factory.generateLegalEntityAccount('Legal Entity Acc Name1');
        insert new List<Account>{objDirectOA, objRetailerId, indirectOAObj, objBillingAccount, objBillingAccount1};
            
        Account newAccount = new Account();
        newAccount.ParentId = objDirectOA.Id;
        newAccount.Name = 'Test Account';
        newAccount.Crt_Platform__c = 'CMax';
        newAccount.Crt_Platform_Account_Type__c = 'Seller';
        newAccount.Crt_Region__c = 'APAC';
        newAccount.Crt_Country__c = 'IN';
        newAccount.Crt_Campaign_Currency__c = 'INR';
        newAccount.Crt_Platform_ID__c = 'PlatformID123';
        newAccount.RecordTypeId = DIRECTSERVICEACCOUNT;
        insert newAccount;
        
         // Create Contact
        Contact objContact = Crt_Test_Data_Factory.generateContact('test1fb546gh@gmail.com');
        objContact.FirstName = 'Test';
        objContact.LastName = 'User';
        objContact.AccountId = objBillingAccount.Id;
        objContact.vlocity_cmt__Status__c = 'Active';
        insert objContact;
        
        // Create Products
        Crt_Test_Data_Factory.ProductWrapper objPWrap = new Crt_Test_Data_Factory.ProductWrapper();
        objPWrap.productName = 'CMax - Onsite';
        objPWrap.productCode = 'BRL4';
        objPWrap.description = 'Test';
        objPWrap.productFamily = 'cMax';
        objPWrap.productType = 'Product';
        objPWrap.subtype = 'Amount';
        objPWrap.sendToBrim = 'No';
        Product2 objProduct = Crt_Test_Data_Factory.generateProduct(objPWrap);
        
        Crt_Test_Data_Factory.ProductWrapper objPWrap1 = new Crt_Test_Data_Factory.ProductWrapper();
        objPWrap1.productName = 'Test pp';
        objPWrap1.productCode = 'dsp';
        objPWrap1.description = 'Test desc';
        objPWrap1.productFamily = 'cMax';
        objPWrap1.productType = 'Fee';
        objPWrap1.subtype = 'Percentage';
        objPWrap1.sendToBrim = 'No';
        Product2 objProduct1 = Crt_Test_Data_Factory.generateProduct(objPWrap1);
        insert new List<Product2>{objProduct, objProduct1};
            
        // Create Pricebook and Entries
        Pricebook2 objPriceBook = Crt_Test_Data_Factory.generateCustomPriceBook('CMax', 'Test Cmax pricebook');
        insert objPriceBook;
        
        PricebookEntry objPricebookEntry = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id, Test.getStandardPricebookId());
        PricebookEntry objPricebookEntryCust = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id, objPriceBook.Id);
        PricebookEntry objPricebookEntry1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id, Test.getStandardPricebookId());
        PricebookEntry objPricebookEntryCust1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id, objPriceBook.Id);
        insert new List<PricebookEntry>{objPricebookEntry, objPricebookEntry1, objPricebookEntryCust, objPricebookEntryCust1};
            
        // Create Opportunity with crt_Private_Market__c = true
        Id cMaxRecordTypeId = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();
        Opportunity objOpp = Crt_Test_Data_Factory.generateOpportunity(objDirectOA.Id, cMaxRecordTypeId);
        objOpp.crt_Private_Market__c = true;
        insert objOpp;
        
        // Create Opportunity with crt_Private_Market__c = false
        Id cMaxRecordTypeId1 = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();
        Opportunity objOpp1 = Crt_Test_Data_Factory.generateOpportunity(objDirectOA.Id, cMaxRecordTypeId1);
        objOpp1.crt_Private_Market__c = false;
        insert objOpp1;
        
        // Create OpportunityLineItem
        OpportunityLineItem objOpportunityLineItem = Crt_Test_Data_Factory.generateOpportunityLineItem(objOpp.Id, objPricebookEntryCust.Id, objRetailerId.Id);
        insert objOpportunityLineItem;
        
        // Create Quote
        Id cMaxQuoteRecordTypeId = SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('Crt_RT_CMax_CP').getRecordTypeId();
        Quote objQuote = Crt_Test_Data_Factory.generateQuote(objOpp.Id, objPriceBook.Id, 'Test Quote Name');
        objQuote.RecordTypeId = cMaxQuoteRecordTypeId;
        insert objQuote;
        
        // Create QuoteLineItem
        Crt_Test_Data_Factory.QuoteLineItemWrapper objQLIWrap = new Crt_Test_Data_Factory.QuoteLineItemWrapper();
        objQLIWrap.quoteId = objQuote.Id;
        objQLIWrap.opportunityId = objOpp.Id;
        objQLIWrap.productId = objProduct1.Id;
        objQLIWrap.pricebookEntryId = objPricebookEntryCust1.Id;
        QuoteLineItem objQuoteLineitem = Crt_Test_Data_Factory.generateQuoteLineitem(objQLIWrap);
        insert objQuoteLineitem;
        
        // Create Contract
        Contract contractToInsert = Crt_Test_Data_Factory.generateContract(objDirectOA.Id, 'Test con');
        contractToInsert.Crt_Contracted_Agency__c = objBillingAccount1.Id;
        contractToInsert.Crt_Client_Legal_Entity__c = objBillingAccount.Id;
        insert contractToInsert;
        
        // Create ContractVersion
        vlocity_cmt__ContractVersion__c version = Crt_Test_Data_Factory.generateContractVersion('Test con version', contractToInsert.Id);
        version.CRT_QuoteId__c = objQuote.Id;
        version.Crt_Contact_Signer__c = objContact.Id;
        version.Crt_OpportunityId__c = objOpp.Id;
        insert version;

        // Create Order
        Order orderRec = Crt_Test_Data_Factory.generateOrder(objDirectOA.id, objPriceBook.Id);
        orderRec.OpportunityId=objOpp.id;
        orderRec.ContractId=contractToInsert.id;
        insert orderRec;
    }

    @isTest
    private static void generateAndSaveReference_ContractVersion() {
        Test.startTest();
        vlocity_cmt__ContractVersion__c cv =
            [SELECT Id, CRT_QuoteId__c, Crt_TECH_Reference_Number__c
             FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        Map<String, Object> inputMap = new Map<String, Object>{
            'recordId'              => cv.Id,
            'objectName'            => 'ContractVersion',
            'opportunityReference'  => 'OPP123',
            'contractVersionNumber' => '1',
            'crtReference'          => null
        };
        Map<String, Object> outputMap = new Map<String, Object>();

        Crt_Helper_OrderReferenceNumber helper = new Crt_Helper_OrderReferenceNumber();
        helper.invokeMethod('generateAndSaveReference', inputMap, outputMap, inputMap);

        cv = [SELECT Crt_TECH_Reference_Number__c FROM vlocity_cmt__ContractVersion__c WHERE Id = :cv.Id];
        System.assertEquals('C-1-OPP123', cv.Crt_TECH_Reference_Number__c, 'Contract Version reference number not generated as expected.');
        Test.stopTest();
    }

    @isTest
    private static void generateAndSaveReference_Order() {
        Test.startTest();

        Order o =
            [SELECT Id, ContractId, OpportunityId, Crt_TECH_Reference_Number__c
             FROM Order LIMIT 1];
        vlocity_cmt__ContractVersion__c cv =
            [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];
        Opportunity opp =
            [SELECT Id, Crt_OrderIncrementalNumber__c FROM Opportunity LIMIT 1];

        Map<String, Object> inputMap = new Map<String, Object>{
            'recordId'              => o.Id,
            'objectName'            => 'Order',
            'opportunityReference'  => 'OPP123',
            'contractVersionNumber' => '1',
            'orderIncrementalNumber'=> 5,
            'crtReference'          => null,
            'contractVersionId'     => cv.Id
        };
        Map<String, Object> outputMap = new Map<String, Object>();

        Crt_Helper_OrderReferenceNumber helper = new Crt_Helper_OrderReferenceNumber();
        helper.invokeMethod('generateAndSaveReference', inputMap, outputMap, inputMap);

        o = [SELECT Crt_TECH_Reference_Number__c FROM Order WHERE Id = :o.Id];
        System.assertEquals('C-1-OPP1235', o.Crt_TECH_Reference_Number__c, 'Order reference number not generated as expected.');

        opp = [SELECT Crt_OrderIncrementalNumber__c FROM Opportunity WHERE Id = :opp.Id];
        System.assertEquals(6, opp.Crt_OrderIncrementalNumber__c, 'Order Incremental Number not incremented as expected.');
        Test.stopTest();
    }

    @isTest
    private static void generateAndSaveReference_Order_FastTrack() {
        Test.startTest();
        Order o =
            [SELECT Id, ContractId, OpportunityId, Crt_TECH_Reference_Number__c
             FROM Order LIMIT 1];
        Opportunity opp =
            [SELECT Id, Crt_OrderIncrementalNumber__c FROM Opportunity LIMIT 1];
        vlocity_cmt__ContractVersion__c cv =
            [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        Map<String, Object> inputMap = new Map<String, Object>{
            'recordId'              => o.Id,
            'objectName'            => 'Order_FastTrack',
            'opportunityReference'  => 'OPP777',
            'orderIncrementalNumber'=> 9,
            'contractVersionId'     => cv.Id
        };
        Map<String, Object> outputMap = new Map<String, Object>();

        Crt_Helper_OrderReferenceNumber helper = new Crt_Helper_OrderReferenceNumber();
        helper.invokeMethod('generateAndSaveReference', inputMap, outputMap, inputMap);

        o = [SELECT Crt_TECH_Reference_Number__c FROM Order WHERE Id = :o.Id];
        System.assertEquals('O-OPP7779', o.Crt_TECH_Reference_Number__c, 'Order reference number not generated as expected.');

        opp = [SELECT Crt_OrderIncrementalNumber__c FROM Opportunity WHERE Id = :opp.Id];
        System.assertEquals(10, opp.Crt_OrderIncrementalNumber__c, 'Order Incremental Number not incremented as expected.');
        Test.stopTest();
    }

        @isTest
    private static void generateAndSaveReference_ContractVersion_WithCustomReference() {
        Test.startTest();
        vlocity_cmt__ContractVersion__c cv =
            [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        Map<String, Object> inputMap = new Map<String, Object>{
            'recordId'              => cv.Id,
            'objectName'            => 'ContractVersion',
            'opportunityReference'  => 'OPP555',
            'contractVersionNumber' => 10,
            'crtReference'          => 'STATIC-REF-999'
        };
        Map<String, Object> outputMap = new Map<String, Object>();

        Crt_Helper_OrderReferenceNumber helper = new Crt_Helper_OrderReferenceNumber();
        helper.invokeMethod('generateAndSaveReference', inputMap, outputMap, inputMap);

        cv = [SELECT Crt_TECH_Reference_Number__c FROM vlocity_cmt__ContractVersion__c WHERE Id = :cv.Id];
        System.assertEquals('STATIC-REF-999', cv.Crt_TECH_Reference_Number__c,
            'Explicit reference should override auto-generated.');
            Test.stopTest();
    }

    @isTest
    private static void generateAndSaveReference_Order_TypeConversions() {
        Test.startTest();
        Order o =
            [SELECT Id, ContractId, OpportunityId FROM Order LIMIT 1];

        vlocity_cmt__ContractVersion__c cv =
            [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        // contractVersionNumber as String, orderIncrementalNumber as Decimal
        Map<String, Object> inputMap = new Map<String, Object>{
            'recordId'              => o.Id,
            'objectName'            => 'Order',
            'opportunityReference'  => 'OREF',
            'contractVersionNumber' => '3',
            'orderIncrementalNumber'=> Decimal.valueOf('4.0'),
            'contractVersionId'     => cv.Id
        };

        Map<String, Object> outputMap = new Map<String, Object>();

        Crt_Helper_OrderReferenceNumber helper = new Crt_Helper_OrderReferenceNumber();
        helper.invokeMethod('generateAndSaveReference', inputMap, outputMap, inputMap);

        o = [SELECT Crt_TECH_Reference_Number__c FROM Order WHERE Id = :o.Id];
        System.assertEquals('C-3-OREF4', o.Crt_TECH_Reference_Number__c,
            'Reference number should be composed correctly from converted types.');
            Test.stopTest();
    }

    @isTest
    private static void invalidMethodName_ReturnsError() {
        Test.startTest();
        Crt_Helper_OrderReferenceNumber helper = new Crt_Helper_OrderReferenceNumber();
        Map<String, Object> outputMap = new Map<String, Object>();

        Boolean result = helper.invokeMethod(
            'UNKNOWN_METHOD',
            new Map<String,Object>(),
            outputMap,
            new Map<String,Object>()
        );
        Test.stopTest();
        System.assertEquals(false, result);
        System.assertEquals('error', outputMap.get('result'));
        System.assertNotEquals(null, outputMap.get('error'));
    }

    @isTest
    private static void generateAndSaveReference_ThrowsException() {
        Test.startTest();

        Crt_Helper_OrderReferenceNumber helper = new Crt_Helper_OrderReferenceNumber();

        Boolean exceptionThrown = false;

        try {
            // invalid recordId -> update fails -> exception path is hit
            Map<String,Object> badInputs = new Map<String,Object>{
                'recordId' => 'NOT_A_REAL_ID',
                'objectName' => 'Order'
            };
            helper.invokeMethod('generateAndSaveReference', badInputs, new Map<String,Object>(), badInputs);

        } catch (Crt_Helper_OrderReferenceNumber.OrderReferenceException e) {
            exceptionThrown = true;
        }
        Test.stopTest();
        System.assertEquals(true, exceptionThrown,
            'Exception should be thrown when update fails.');
    }

    @isTest
    private static void incrementOrderNumber_Order_FastTrack_FullPath() {
        Test.startTest();
        Order o =
            [SELECT Id, OpportunityId, Crt_TECH_Reference_Number__c FROM Order LIMIT 1];

        Opportunity opp =
            [SELECT Id, Crt_OrderIncrementalNumber__c FROM Opportunity LIMIT 1];

        Integer current = opp.Crt_OrderIncrementalNumber__c == null
            ? 0
            : Integer.valueOf(opp.Crt_OrderIncrementalNumber__c);

        Map<String, Object> inputMap = new Map<String, Object>{
            'recordId'              => o.Id,
            'objectName'            => 'Order_FastTrack',
            'opportunityReference'  => 'FASTX',
            'orderIncrementalNumber'=> current
        };

        Crt_Helper_OrderReferenceNumber helper = new Crt_Helper_OrderReferenceNumber();
        helper.invokeMethod('generateAndSaveReference', inputMap, new Map<String,Object>(), inputMap);

        Opportunity updatedOpp =
            [SELECT Crt_OrderIncrementalNumber__c FROM Opportunity WHERE Id = :opp.Id];
        Test.stopTest();
        System.assertEquals(current + 1, updatedOpp.Crt_OrderIncrementalNumber__c,
            'Increment should work for FastTrack path as well.');
    }
}