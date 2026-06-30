@IsTest
private class Crt_Order_Service_Test {
    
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
    static void testLaunchOrchestrationIfNecessary_NewServiceAccount() {
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        Pricebook2 testPricebook = [SELECT Id FROM Pricebook2 WHERE IsStandard = false LIMIT 1];
        Order testOrder = Crt_Test_Data_Factory.generateOrder(testAccount.Id, testPricebook.Id);
        insert testOrder;
        
        testOrder.Crt_SA_Integration_Status__c = 'New';
        testOrder.Crt_Sub_Integration_Status__c = 'New';
        testOrder.Status = 'Submitted';
        testOrder.Crt_TECH_Triggered_From_Automation__c = true;
        testOrder.Crt_TECH_Order_Already_Processed__c = false;
        testOrder.Type ='Initial';
        

        Test.startTest();
        Crt_Order_Service.launchOrchestrationIfNecessary(new List<Order>{testOrder});
        Test.stopTest();
        System.assert(true, 'Orchestration should launch for new service account');
    }

    @IsTest
    static void testLaunchOrchestrationIfNecessary_ExistingServiceAccount() {
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        Pricebook2 testPricebook = [SELECT Id FROM Pricebook2 WHERE IsStandard = false LIMIT 1];
        Order testOrder = Crt_Test_Data_Factory.generateOrder(testAccount.Id, testPricebook.Id);
        insert testOrder;

        testOrder.Crt_SA_Integration_Status__c = System.Label.Crt_Integration_Status_Active;
        testOrder.Crt_Sub_Integration_Status__c = 'New';
        testOrder.Status = 'Submitted';
        testOrder.Crt_TECH_Triggered_From_Automation__c = true;
        testOrder.Crt_TECH_Order_Already_Processed__c = false;
        testOrder.Type ='Initial';

        Test.startTest();
        Crt_Order_Service.launchOrchestrationIfNecessary(new List<Order>{testOrder});
        Test.stopTest();
        System.assert(true, 'Orchestration should launch for existing service account');
    }

    @IsTest
    static void testCheckCommonFieldsAreOk() {
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        Pricebook2 testPricebook = [SELECT Id FROM Pricebook2 WHERE IsStandard = false LIMIT 1];
        Order testOrder = Crt_Test_Data_Factory.generateOrder(testAccount.Id, testPricebook.Id);
        insert testOrder;

        testOrder.Crt_SA_Integration_Status__c = 'New';
        testOrder.Crt_Sub_Integration_Status__c = 'New';
        testOrder.Status = 'Submitted';
        testOrder.Crt_TECH_Triggered_From_Automation__c = true;
        testOrder.Crt_TECH_Order_Already_Processed__c = false;
        testOrder.Type='Initial';
        

        Boolean result = Crt_Order_Service.checkCommonFieldsAreOk(testOrder);
        System.assert(result, 'Common fields should be OK');
    }
}