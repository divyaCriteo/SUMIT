@isTest
private class CRT_UpdatePoNumberControllerTest {

    private static final String ACCOUNTRTDIRECTSERVICE = 'Crt_RT_Account_Direct_Service_Account';
    private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTSERVICE).getRecordTypeId();
    private static final Id DIRECTOPSACC_RECORDTYPEID =SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();

    @testSetup
    static void setupData() {

        /* ---------------- Pricebook + Product ---------------- */

        PriceBook2 customPricebook = new PriceBook2(
            Name = 'CGrowth',
            Description = 'Test pricebook',
            IsActive = true
        );
        insert customPricebook;

        /* ---------------- Accounts ---------------- */

        Account operationalAccount = new Account(
            RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
            Name = 'Operational Account',
            Crt_Client_Name__c='TestAccount',
            Crt_Platform__c = 'CGrowth',
            Crt_Client_Type__c = 'Advertiser',
            Crt_Client_Sub_type__c = 'Brand',
            Crt_Client_Status__c = 'Live',
            Website = 'www.test.com',
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'IN'
        );
        insert operationalAccount;

        Account serviceAccount = new Account(
            RecordTypeId = DIRECTSERVICEACCOUNT,
            Name = 'Service Account',
            Crt_Client_Name__c='TestAccount',
            Crt_Client_Type__c = 'Advertiser',
            Crt_Client_Sub_type__c = 'Brand',
            Crt_Client_Status__c = 'New',
            Website = 'www.test.com',
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'IN',
            Crt_Platform__c = 'Cmax',
            Crt_Platform_ID__c = '378542025156714496',
            ParentId = operationalAccount.Id
        );
        insert serviceAccount;

        /* ---------------- Subscription ---------------- */

        vlocity_cmt__Subscription__c subscriptionRecord =
            new vlocity_cmt__Subscription__c(
                Name = 'TestSubscription',
                Crt_SF1_GUID__c = 'Test001GUID',
                vlocity_cmt__StartDate__c = datetime.now(),
                vlocity_cmt__EndDate__c = datetime.now().addDays(20),
                vlocity_cmt__AccountId__c = operationalAccount.Id,
                Crt_Service_Account__c = serviceAccount.Id,
                Crt_Override_Criteo_Entity__c = 'CRITEO Advertising (Beijing)',
                Crt_Grouping_Option__c = 'Client',
                Crt_Send_Bill_Option__c = 'Client & Agency',
                Crt_Custom_Billing_Group__c = 'test billing group',
                Crt_Split_Option__c = 'By Campaign',
                Crt_Payment_Method__c = 'Transfer',
                Crt_StripeID__c = 'Stripe ID',
                vlocity_cmt__SubscriptionNumber__c = 'S-002',
                Crt_Integration_Status__c = 'Active',
                vlocity_cmt__Status__c = 'Active',
                Crt_Brim_Cutoff__c = datetime.now().addDays(25)
            );
        insert subscriptionRecord;

        /* ---------------- Order ---------------- */

        Order testOrder = new Order(
            AccountId = operationalAccount.Id,
            Status = 'Draft',
            EffectiveDate = Date.today(),
            Crt_TECH_Reference_Number__c='abc',
            Pricebook2Id = customPricebook.Id
        );
        insert testOrder;

        /* ---------------- Contract ---------------- */

        Contract con = new Contract(
            AccountId = operationalAccount.Id,
            Status = 'Draft',
            StartDate = Date.today()
        );
        insert con;
    }

    /* ---------------------------------------------------------
       TEST updatePONumber
    ---------------------------------------------------------- */

    @isTest
    static void testUpdatePONumber() {

        Order ord = [SELECT Id, Crt_PO_Number__c FROM Order LIMIT 1];

        Test.startTest();

        CRT_UpdatePoNumberController.updatePONumber(
            ord.Id,
            'PO-999'
        );

        Test.stopTest();

        Order updatedOrder =
            [SELECT Crt_PO_Number__c FROM Order WHERE Id = :ord.Id];

        System.assertEquals('PO-999', updatedOrder.Crt_PO_Number__c);
    }

    /* ---------------------------------------------------------
       TEST createDownstreamRequest
    ---------------------------------------------------------- */

    @isTest
    static void testCreateDownstreamRequest() {

        Order ord = [SELECT Id FROM Order LIMIT 1];
        Contract con = [SELECT Id FROM Contract LIMIT 1];
        vlocity_cmt__Subscription__c sub =
            [SELECT Id FROM vlocity_cmt__Subscription__c LIMIT 1];

        Test.startTest();

        CRT_UpdatePoNumberController.createDownstreamRequest(
            con.Id,
            ord.Id,
            sub.Id,
            'CGrowth'
        );

        Test.stopTest();

        List<Crt_Downstream_Request__c> drList =
            [SELECT Id, Crt_Order__c FROM Crt_Downstream_Request__c];

        System.assertEquals(1, drList.size());
        System.assertEquals(ord.Id, drList[0].Crt_Order__c);
    }
    
    @isTest
    static void testUpdatePONumber_Exception() {
        
        Test.startTest();
        
        try {
            CRT_UpdatePoNumberController.updatePONumber(null, 'PO-ERROR');
        } catch (AuraHandledException e) {
            
            System.assertNotEquals(null, e.getMessage());
        }
        
        Test.stopTest();
    }
}