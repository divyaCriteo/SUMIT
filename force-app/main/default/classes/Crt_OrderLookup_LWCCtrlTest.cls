@IsTest
public class Crt_OrderLookup_LWCCtrlTest {

    @TestSetup
    static void setupTestData() {
        // --- Pricebook: Standard + Custom ---
        PriceBook2 customPricebook = new PriceBook2(
            Name = 'CGrowth',
            Description = 'This pricebook is dedicated to all CGrowth products & related fees',
            IsActive = true
        );
        insert customPricebook;

        // Product
        Product2 product = new Product2(
            Name = 'cGrid-X',
            ProductCode = '100',
            Family = 'cGrid',
            Description = 'Organic data',
            vlocity_cmt__Type__c = 'Service',
            vlocity_cmt__SubType__c = 'Amount',
            Crt_SendtoBRIM__c = 'No',
            Crt_Is_Billing_Sync__c = false
        );
        insert product;

        // Pricebook entries
        PricebookEntry pbeStandard = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id   = product.Id,
            UnitPrice    = 1000,
            IsActive     = true
        );
        insert pbeStandard;

        PricebookEntry pbeCustom = new PricebookEntry(
            Pricebook2Id = customPricebook.Id,
            Product2Id   = product.Id,
            UnitPrice    = 1020,
            IsActive     = true
        );
        insert pbeCustom;

        // --- Account (Retailer/Client) ---
        Id directOpsAccRecTypeId = SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();

        Account retailer = new Account(
            RecordTypeId             = directOpsAccRecTypeId,
            Name                     = 'Business Test',
            Crt_Client_Name__c       = 'DirectOpAccount',
            Crt_Platform__c          = 'CGrowth',
            Crt_Client_Type__c       = 'Retailer',
            Crt_Client_Sub_type__c   = 'Retailer',
            Crt_Campaign_Currency__c = 'INR',
            Crt_Client_Status__c     = 'New',
            Website                  = 'www.test.com',
            Crt_Sector__c            = '1',
            Crt_Vertical__c          = '200009',
            Crt_Sub_Vertical__c      = '159',
            Crt_Region__c            = 'APAC',
            Crt_Country__c           = 'IN',
            Crt_Account_Level__c     = 'L1'
        );
        insert retailer;

        // (Optional) a second retailer to demonstrate composite key split by Crt_Retailer__c
        Account retailer2 = new Account(
            RecordTypeId             = directOpsAccRecTypeId,
            Name                     = 'Business Test 2',
            Crt_Client_Name__c       = 'DirectOpAccount2',
            Crt_Platform__c          = 'CGrowth',
            Crt_Client_Type__c       = 'Retailer',
            Crt_Client_Sub_type__c   = 'Retailer',
            Crt_Campaign_Currency__c = 'INR',
            Crt_Client_Status__c     = 'New',
            Website                  = 'www.test2.com',
            Crt_Sector__c            = '1',
            Crt_Vertical__c          = '200009',
            Crt_Sub_Vertical__c      = '159',
            Crt_Region__c            = 'APAC',
            Crt_Country__c           = 'IN',
            Crt_Account_Level__c     = 'L1'
        );
        insert retailer2;

        // --- Orders (create as Draft, then set to Completed under runAs)
        Order ordA = new Order(
            AccountId                = retailer.Id,
            Status                   = 'Draft',
            EffectiveDate            = Date.today(),
            Crt_TECH_Reference_Number__c = 'abc',
            Pricebook2Id             = customPricebook.Id
        );
        insert ordA;

        Order ordB = new Order(
            AccountId                = retailer.Id,
            Status                   = 'Draft',
            EffectiveDate            = Date.today(),
            Crt_TECH_Reference_Number__c = 'abc', // same tech ref as ordA
            Pricebook2Id             = customPricebook.Id
        );
        insert ordB;

        // A Draft order with the same TechRef (to ensure it is excluded)
        Order ordDraft = new Order(
            AccountId                = retailer.Id,
            Status                   = 'Draft',
            EffectiveDate            = Date.today(),
            Crt_TECH_Reference_Number__c = 'abc',
            Pricebook2Id             = customPricebook.Id
        );
        insert ordDraft;

        // --- OrderItems BEFORE activation (allowed)
        // ordA: 2 items SAME composite key (same product + retailer) to test sum within same order
        insert new OrderItem(
            OrderId = ordA.Id,
            PricebookEntryId = pbeCustom.Id,
            UnitPrice = 500,
            Quantity = 1,
            Crt_Retailer__c = retailer.Id
        );
        insert new OrderItem(
            OrderId = ordA.Id,
            PricebookEntryId = pbeCustom.Id,
            UnitPrice = 200,
            Quantity = 1,
            Crt_Retailer__c = retailer.Id
        );

        // ordB: 1 item SAME composite key (so totals across orders add up when replacePreviousOrder='No')
        insert new OrderItem(
            OrderId = ordB.Id,
            PricebookEntryId = pbeCustom.Id,
            UnitPrice = 300,
            Quantity = 1,
            Crt_Retailer__c = retailer.Id
        );

        // ordB: another item with different retailer -> different composite key
        insert new OrderItem(
            OrderId = ordB.Id,
            PricebookEntryId = pbeCustom.Id,
            UnitPrice = 150,
            Quantity = 1,
            Crt_Retailer__c = retailer2.Id
        );

        // ordDraft: should be excluded regardless of items
        insert new OrderItem(
            OrderId = ordDraft.Id,
            PricebookEntryId = pbeCustom.Id,
            UnitPrice = 999,
            Quantity = 1,
            Crt_Retailer__c = retailer.Id
        );

        // --- runAs user to set orders to Completed (bypass potential validations)
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User u = new User(
            Alias              = 'standt',
            Email              = 'standarduser@testorg.com',
            EmailEncodingKey   = 'UTF-8',
            LastName           = 'Testing',
            LanguageLocaleKey  = 'en_US',
            LocaleSidKey       = 'en_US',
            ProfileId          = p.Id,
            TimeZoneSidKey     = 'America/Los_Angeles',
            UserName           = 'testetete' + System.now().getTime() + '@testorg.com',
            Crt_Bypass_Validation_Rules__c = true
        );
        insert u;

        System.runAs(u) {
            ordA.Status = 'Completed';
            ordB.Status = 'Completed';
            update new List<Order>{ ordA, ordB };
            // ordDraft remains Draft on purpose
        }
    }

    @IsTest
    static void testGetProductAggregationsByReference_NullOrderId() {
        List<Crt_OrderLookup_LWCCtrl.ProductAggregationDTO> result =
            Crt_OrderLookup_LWCCtrl.getProductAggregationsByReference(null, 'abc', 'No');
        System.assertEquals(0, result.size(), 'Result should be empty when orderId is null');
    }

    @IsTest
    static void testGetProductAggregationsByReference_BlankTechReference() {
        Order anyOrder = [SELECT Id FROM Order LIMIT 1];
        List<Crt_OrderLookup_LWCCtrl.ProductAggregationDTO> result =
            Crt_OrderLookup_LWCCtrl.getProductAggregationsByReference(anyOrder.Id, '', 'No');
        System.assertEquals(0, result.size(), 'Result should be empty when TechReference is blank');
    }

    @IsTest
    static void testGetProductAggregationsByReference_ReplaceNo_AllCompletedIncluded() {
        // Use a Completed order id
        Order completedOrder = [SELECT Id FROM Order WHERE Status = 'Completed' LIMIT 1];

        // Call with replacePreviousOrder = 'No' -> include ALL completed orders with TechRef 'abc'
        List<Crt_OrderLookup_LWCCtrl.ProductAggregationDTO> result =
            Crt_OrderLookup_LWCCtrl.getProductAggregationsByReference(completedOrder.Id, 'abc', 'No');

        // Build expected aggregate exactly as controller does
        Map<String, Decimal> expected = new Map<String, Decimal>();
        for (OrderItem oi : [
            SELECT Product2Id, UnitPrice, Crt_Retailer__c
            FROM OrderItem
            WHERE Order.Status = 'Completed'
              AND Order.Crt_TECH_Reference_Number__c = 'abc'
        ]) {
            String key = String.valueOf(oi.Product2Id) + '*' + oi.Crt_Retailer__c;
            expected.put(key, (expected.containsKey(key) ? expected.get(key) : 0) + oi.UnitPrice);
        }

        System.assertEquals(expected.size(), result.size(),
            'Result size should match the number of composite keys in completed orders with the Tech Reference');

        for (Crt_OrderLookup_LWCCtrl.ProductAggregationDTO dto : result) {
            System.assert(expected.containsKey(dto.compositeKey),
                'Unexpected composite key returned: ' + dto.compositeKey);
            System.assertEquals(String.valueOf(expected.get(dto.compositeKey)), dto.totalUnitPrice,
                'Total does not match for composite key: ' + dto.compositeKey);
        }
    }

    @IsTest
    static void testGetProductAggregationsByReference_ReplaceYes_ExcludeCurrentOrder() {
        // Pick one of the completed orders to exclude
        Order excludeOrder = [SELECT Id FROM Order WHERE Status = 'Completed' LIMIT 1];

        // Call with replacePreviousOrder = 'Yes' -> exclude the selected orderId
        List<Crt_OrderLookup_LWCCtrl.ProductAggregationDTO> result =
            Crt_OrderLookup_LWCCtrl.getProductAggregationsByReference(excludeOrder.Id, 'abc', 'Yes');

        // Build expected aggregate for all completed orders with TechRef 'abc' EXCLUDING excludeOrder.Id
        Map<String, Decimal> expected = new Map<String, Decimal>();
        for (OrderItem oi : [
            SELECT Product2Id, UnitPrice, Crt_Retailer__c, OrderId
            FROM OrderItem
            WHERE Order.Status = 'Completed'
              AND Order.Crt_TECH_Reference_Number__c = 'abc'
              AND OrderId != :excludeOrder.Id
        ]) {
            String key = String.valueOf(oi.Product2Id) + '*' + oi.Crt_Retailer__c;
            expected.put(key, (expected.containsKey(key) ? expected.get(key) : 0) + oi.UnitPrice);
        }

        System.assertEquals(expected.size(), result.size(),
            'Result size should match the number of composite keys after excluding the current order');

        for (Crt_OrderLookup_LWCCtrl.ProductAggregationDTO dto : result) {
            System.assert(expected.containsKey(dto.compositeKey),
                'Unexpected composite key returned: ' + dto.compositeKey);
            System.assertEquals(String.valueOf(expected.get(dto.compositeKey)), dto.totalUnitPrice,
                'Total does not match for composite key after exclusion: ' + dto.compositeKey);
        }
    }
}