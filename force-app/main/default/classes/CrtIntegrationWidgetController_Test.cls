/**
 * Test class for CrtIntegrationRequestWidgetController
 * Authors: Ayushman Mishra, LTM
 * Date: 2024-06-04
 * Version: 1.0
 * Description: Comprehensive test coverage for integration request widget controller
 * Jira: SF1-29338
 */
@IsTest
private class CrtIntegrationWidgetController_Test {
    
    // Constants for Record Types
    private static final String ACCOUNTRTDIRECTSERVICE = 'Crt_RT_Account_Direct_Service_Account';
    private static final String ACCOUNTRTLEGALENTITY = 'Crt_RT_Account_Billing_Account_Legal_Entity';
    private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTSERVICE).getRecordTypeId();
    private static final Id LEGALENTITYACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTLEGALENTITY).getRecordTypeId();
    private static final Id DIRECTOPSACC_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
    private static final Id INDIRECTACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
    private static final Id CGROWTH_OPP_RT = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CGrowth_Opportunity').getRecordTypeId();
    
    // Test data constants
    private static final String TEST_INTEGRATION_INFO = 'Test Integration Request Information';
    private static final String TEST_TECH_OPS_TEAM = 'Test Technical Operations Team';
    private static final Integer BULK_SIZE = 251;
    
    /**
     * Setup comprehensive test data using TestDataFactory pattern
     */
    @TestSetup
    static void setupTestData() {
        //Create an Admin User
         Profile sysAdminProfile = Crt_Test_Factory_User.sysAdminProfile();

        String orgId = UserInfo.getOrganizationId();

        String dateString = String.valueOf(Datetime.now())
            .replace(' ', '')
            .replace(':', '')
            .replace('-', '');

        Integer randomInt =
            Integer.valueOf(Math.rint(Math.random() * 100000));

        String uniqueName = orgId + dateString + randomInt;

        String username =
            uniqueName + '@testint' + orgId + '.org';

        User adminUser = Crt_Test_Factory_User.generateUser(
            username,
            sysAdminProfile.Id
        );
        insert adminUser;

        PermissionSetGroup psg2 = [
            SELECT Id, Status
            FROM PermissionSetGroup
            WHERE DeveloperName = 'CRT_PSG_System_Administrator'
            LIMIT 1
        ];

        if (psg2.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg2.Id);
        }

        insert new PermissionSetAssignment(
            PermissionSetGroupId = psg2.Id,
            AssigneeId = adminUser.Id
        );

        // Create Direct Operations Account
       System.runAs(adminUser) {
        Account directAcc = new Account(
            RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
            Crt_Client_Name__c = 'DirectOpAccount',
            Crt_Platform__c = 'CGrowth',
            Crt_Client_Type__c = 'Retailer',
            Crt_Client_Sub_type__c = 'Retailer',
            Crt_Campaign_Currency__c = 'INR',
            Crt_Client_Status__c = 'Live',
            Website = 'www.test.com',
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'IN',
            Crt_Account_Level__c = 'L1'
        );
        insert directAcc;

        // Create Legal Entity Account
        Account testLegalAccount = new Account(
            RecordTypeId = LEGALENTITYACCOUNT,
            Name = 'Business Test2',
            Crt_Client_Name__c = 'TestAccount',
            Crt_Platform__c = 'CGrowth',
            Crt_Client_Status__c = 'Live',
            Website = 'www.test.com',
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'AMERICAS',
            Crt_Country__c = 'CU',
            Crt_SF1_GUID__c = 'LegalEntityGUID',
            Crt_Name_Local__c = 'Local Name',
            Crt_Company_VAT_Number__c = '333441',
            vlocity_cmt__TaxExemptionType__c = 'Non-exempt',
            BillingStreet = 'street',
            BillingPostalCode = '500049',
            BillingCity = 'Hyderabad',
            BillingCountry = 'Cuba',
            ShippingStreet = 'street',
            ShippingCity = 'Hyderabad',
            ShippingPostalCode = '500049',
            ShippingCountry = 'India'
        );
        insert testLegalAccount;
        
        // Create Contact
        Contact conRecDOA = new Contact(
            AccountId = directAcc.Id,
            Salutation = 'Ms.',
            LastName = 'testLastName1',
            FirstName = 'testFirstName1',
            Email = 'pelika.gupta1@salesforce.com'
        );
        insert conRecDOA;
        
        // Create PriceBook
        PriceBook2 pricebk = new PriceBook2(
            Name = 'CGrowth',
            Description = 'This pricebook is dedicated to all CGrowth products & related fees',
            IsActive = true
        );
        insert pricebk;
        
        // Create Opportunity
        Opportunity opp = new Opportunity(
            Name = 'TestOpp',
            CloseDate = System.today().addDays(30),
            RecordTypeId = CGROWTH_OPP_RT,
            Crt_Opportunity_Name_Suffix__c = 'Loreal',
            AccountId = directAcc.Id,
            StageName = 'Prospect Identified',
            Pricebook2Id = pricebk.Id,
            Crt_Deal_Closed_Date__c = System.today() + 10
        );
        insert opp;
        
        // Create Quote
        Quote quoteRec = new Quote(
            Crt_Contracted_Agency__c = testLegalAccount.Id,
            Name = 'testQuote',
            OpportunityId = opp.Id
        );
        insert quoteRec;
        
        // Create Contract
        Contract contractRecord = new Contract(
            AccountId = directAcc.Id,
            Crt_Payor__c = testLegalAccount.Id,
            Crt_AP_PaymentTerm__c = 'PY30',
            Crt_AR_PaymentTerm__c = 'PY90',
            Crt_SF1_GUID__c = 'testGUID001',
            Crt_Sequential_Liability__c = 'Joint & several liability',
            Crt_Netting_Option__c = 'Yes',
            Crt_Self_Invoicing__c = 'Yes',
            Crt_Manual_Finance_Setup_Required__c = 'Yes',
            Crt_Client_Legal_Entity__c = testLegalAccount.Id,
            Crt_whoispayor__c = 'Contracted Agency',
            vlocity_cmt__QuoteId__c = quoteRec.Id
        );
        insert contractRecord;

        // Create Contract Version with Order
        vlocity_cmt__ContractVersion__c contractVersion = new vlocity_cmt__ContractVersion__c(
            Name = 'Test Contract Version',
            vlocity_cmt__ContractId__c = contractRecord.Id,
            vlocity_cmt__VersionNumber__c = 1,
            vlocity_cmt__Status__c = 'Draft',
            CRT_QuoteId__c = quoteRec.Id,
            Crt_Hybrid_Account__c = false,
            Crt_Effective_Start_Date__c = System.today()
        );
        insert contractVersion;
        
        contractRecord.vlocity_cmt__ActiveContractVersionId__c = contractVersion.Id;
        update contractRecord;
        
        // Create Contract Contact Relationship
        Crt_Contract_Contact_Relationship__c ccr = new Crt_Contract_Contact_Relationship__c(
            Crt_Contact__c = conRecDOA.Id,
            Crt_Contract_Version__c = contractVersion.Id,
            Crt_Contact_Role__c = 'Receives Invoice',
            Crt_Contract_OA_Type__c = 'Client'
        );
        insert ccr;
        
        // Create Order with Integration Request Information
        Date todayDate = Date.today();
        Order orderRec = new Order(
            AccountId = directAcc.Id,
            Status = 'Draft',
            EffectiveDate = todayDate,
            EndDate = todayDate.addDays(30),
            Crt_TECH_Reference_Number__c = 'abc',
            Pricebook2Id = pricebk.Id,
            ContractId = contractRecord.Id,
            Crt_Contract_Version__c = contractVersion.Id,
            Crt_Integration_Request_Information__c = TEST_INTEGRATION_INFO,
            Crt_Technical_operation_team__c = adminUser.Id
        );
        insert orderRec;

        
        // Update Contract with Order reference
        contractRecord.vlocity_cmt__OrderId__c = orderRec.Id;
        update contractRecord;
       }
        
    }
    
    /**
     * Test getIntegrationRequestDetails - Success scenario with complete data
     */
    @IsTest
    static void testGetIntegrationRequestDetails_Success_CompleteData() {
        // Given
        vlocity_cmt__ContractVersion__c cv = [
            SELECT Id 
            FROM vlocity_cmt__ContractVersion__c 
            LIMIT 1
        ];
        User userId = [Select Id From User Where Username like '%@testint%'limit 1];
        // When
        Test.startTest();
        Map<String, Object> result = 
            CrtIntegrationRequestWidgetController.getIntegrationRequestDetails(cv.Id);
        Test.stopTest();
        System.debug('Results:'+result);
        
        // Then
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(TEST_INTEGRATION_INFO, result.get('integrationRequestInfo'), 'Integration Request Info should match');
        System.assertEquals(userId.Id, result.get('technicalOperationTeam'),'Technical Operation Team should match');
        System.assertNotEquals(null, result.get('orderId'), 
            'Order Id should not be null');
    }
    
    /**
     * Test getIntegrationRequestDetails - Null contractVersionId
     */
    @IsTest
    static void testGetIntegrationRequestDetails_NullContractVersionId() {
        // Given
        Id nullId = null;
        
        // When
        Test.startTest();
        Map<String, Object> result = 
            CrtIntegrationRequestWidgetController.getIntegrationRequestDetails(nullId);
        Test.stopTest();
        
        // Then
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(null, result.get('integrationRequestInfo'), 
            'Integration Request Info should be null');
        System.assertEquals(null, result.get('technicalOperationTeam'), 
            'Technical Operation Team should be null');
        System.assertEquals(null, result.get('orderId'), 
            'Order Id should be null');
    }
    
    /**
     * Test getIntegrationRequestDetails - Exception handling
     */
    @IsTest
    static void testGetIntegrationRequestDetails_ExceptionHandling() {
        // Given
        vlocity_cmt__ContractVersion__c cv = [
            SELECT Id 
            FROM vlocity_cmt__ContractVersion__c 
            LIMIT 1
        ];
        
        // When
        Test.startTest();
        Boolean exceptionCaught = false;
        Map<String, Object> result;
        
        try {
            result = CrtIntegrationRequestWidgetController.getIntegrationRequestDetails(cv.Id);
        } catch (AuraHandledException e) {
            exceptionCaught = true;
        }
        Test.stopTest();
        
        // Then
        System.assertEquals(false, exceptionCaught, 
            'No exception should be thrown for valid data');
        System.assertNotEquals(null, result, 
            'Result should not be null');
    }
    
}