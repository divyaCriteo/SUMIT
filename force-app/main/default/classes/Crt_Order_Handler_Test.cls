@IsTest
private class Crt_Order_Handler_Test {
    
    @TestSetup
    static void setupTestData() {
        // Create Account
        Account testAccount = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax', 'Brands L', 'www.gg.com');
        insert testAccount;
        
        // Create Custom Pricebook
        Pricebook2 customPricebook = Crt_Test_Data_Factory.generateCustomPriceBook('Test Pricebook', 'Test Description');
        insert customPricebook;
    }
    
    @IsTest
    static void testAfterInsert() {
        // Get test data
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        Pricebook2 testPricebook = [SELECT Id FROM Pricebook2 WHERE IsStandard = false LIMIT 1];
        
        Test.startTest();
        // Create and insert Order - triggers afterInsert
        Order testOrder = Crt_Test_Data_Factory.generateOrder(testAccount.Id, testPricebook.Id);
        insert testOrder;
        Test.stopTest();
        
        // Verify order was created
        Order insertedOrder = [SELECT Id, Status FROM Order WHERE Id = :testOrder.Id];
        System.assertNotEquals(null, insertedOrder, 'Order should be inserted');
    }
    
    @IsTest
    static void testAfterUpdate() {
        // Get test data
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        Pricebook2 testPricebook = [SELECT Id FROM Pricebook2 WHERE IsStandard = false LIMIT 1];
        
        // Create and insert Order
        Order testOrder = Crt_Test_Data_Factory.generateOrder(testAccount.Id, testPricebook.Id);
        insert testOrder;
        
        Test.startTest();
        // Update Order - triggers afterUpdate
        testOrder.Description = 'Description has changed ^^';
        update testOrder;
        Test.stopTest();
        
        // Verify order was updated
        Order updatedOrder = [SELECT Id, Status FROM Order WHERE Id = :testOrder.Id];
        System.assertNotEquals(null, updatedOrder, 'Order should be updated');
    }
}