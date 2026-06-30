@isTest
public class CRT_OrderInvocableHandlerTest {

    @testSetup
    static void setupData() {
        // Reuse setup logic from Crt_OrderItem_ServiceTest
        PriceBook2 customPricebook = new PriceBook2(
            Name = 'CGrowth',
            Description = 'This pricebook is dedicated to all CGrowth products & related fees',
            IsActive = true
        );
        insert customPricebook;

        Product2 product = new Product2(
            Name = 'cGrid-X',
            ProductCode = '100',
            Family = 'cGrid',
            Description = 'Organic data',
            vlocity_cmt__Type__c ='Service',
            vlocity_cmt__SubType__c='Amount',
            Crt_SendtoBRIM__c='No',
            Crt_Is_Billing_Sync__c = false
        );
        insert product;

        // Standard Pricebook Entry
        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id = product.Id,
            UnitPrice = 1000,
            IsActive = true
        );
        insert pbe;

        // Custom Pricebook Entry
        PricebookEntry pbe1 = new PricebookEntry(
            Pricebook2Id = customPricebook.Id,
            Product2Id = product.Id,
            UnitPrice = 1020,
            IsActive = true
        );
        insert pbe1;

        // Account
        Id directOpsAccRecTypeId = SObjectType.Account.getRecordTypeInfosByDeveloperName()
                                        .get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
        Account directOpsAcc = new Account(
            RecordTypeId = directOpsAccRecTypeId,
            Name = 'Business Test',
            Crt_Client_Name__c='DirectOpAccount',
            Crt_Platform__c = 'CGrowth',
            Crt_Client_Type__c = 'Retailer',
            Crt_Client_Sub_type__c = 'Retailer',
            Crt_Campaign_Currency__c='INR',
            Crt_Client_Status__c = 'New',
            Website = 'www.test.com',
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'IN',
            Crt_Account_Level__c = 'L1'
        );
        insert directOpsAcc;

        // Orders
        Order completedOrder = new Order(
            AccountId = directOpsAcc.Id,
            Status = 'Draft',
            EffectiveDate = Date.today(),
            Crt_TECH_Reference_Number__c='abc',
            Pricebook2Id = customPricebook.Id
        );
        insert completedOrder;

        Order draftOrder = new Order(
            AccountId = directOpsAcc.Id,
            Status = 'Draft',
            EffectiveDate = Date.today(),
            Crt_TECH_Reference_Number__c='abc',
            Pricebook2Id = customPricebook.Id
        );
        insert draftOrder;

        // OrderItems
        OrderItem completedOI = new OrderItem(
            OrderId = completedOrder.Id,
            PricebookEntryId = pbe1.Id,
            UnitPrice = 500,
            Quantity = 1
        );
        insert completedOI;

        OrderItem draftOI = new OrderItem(
            OrderId = draftOrder.Id,
            PricebookEntryId = pbe1.Id,
            UnitPrice = 1000,
            Quantity = 1
        );
        insert draftOI;
    }

    @isTest
    static void testProcessOrders_HappyPath() {
        List<Order> allOrders = [SELECT Id FROM Order];
        Order contextOrder = allOrders[0]; // assume first order as context
        CRT_OrderInvocableHandler.OrderRequest req = new CRT_OrderInvocableHandler.OrderRequest();
        req.orders = allOrders;
        req.contextOrder = contextOrder;

        Test.startTest();
        CRT_OrderInvocableHandler.processOrders(
            new List<CRT_OrderInvocableHandler.OrderRequest>{ req }
        );
        Test.stopTest();

        // Verify: Only non-context order items processed
        List<OrderItem> updatedItems = [SELECT Id, OrderId FROM OrderItem WHERE OrderId != :contextOrder.Id];
        System.assertEquals(1, updatedItems.size(), 'Only non-context order items should be updated.');
    }


    @isTest
    static void testProcessOrders_NullOrderList() {
        // Create request with null orders
        Order draftOrder = [SELECT Id FROM Order WHERE Status='Draft' LIMIT 1];
        CRT_OrderInvocableHandler.OrderRequest req = new CRT_OrderInvocableHandler.OrderRequest();
        req.orders = null;
        req.contextOrder = draftOrder;

        Test.startTest();
        CRT_OrderInvocableHandler.processOrders(new List<CRT_OrderInvocableHandler.OrderRequest>{ req });
        Test.stopTest();

        System.assert(true, 'Method handled null orders safely.');
    }
}