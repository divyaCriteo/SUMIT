@IsTest
public with sharing class Crt_OrderAutoSubmitFlowACTest {

    @IsTest
    static void flowStart_updatesDatesAndBillingCurrency_forCGrowthOrder() {
        String uniqueKey = String.valueOf(DateTime.now().getTime());

        Account orderAccount = Crt_Test_Data_Factory.generateDirectOperationAccount('CGrowth', 'CGrowth XL', 'www.test.com');
        orderAccount.Name = 'OA-' + uniqueKey;
        orderAccount.Crt_Client_Name__c = 'Client-' + uniqueKey;
        orderAccount.Website = 'https://oa-' + uniqueKey + '.example';
        insert orderAccount;

        Account serviceAccount = Crt_Test_Data_Factory.generateDirectOperationAccount('CGrowth', 'CGrowth XL', 'www.sa-test.com');
        serviceAccount.Name = 'SA-' + uniqueKey;
        serviceAccount.Crt_Client_Name__c = 'Service-' + uniqueKey;
        serviceAccount.Website = 'https://sa-' + uniqueKey + '.example';
        serviceAccount.ParentId = orderAccount.Id;
        insert serviceAccount;

        Pricebook2 pricebook = Crt_Test_Data_Factory.generateCustomPriceBook('PB_CGrowth_Test', 'PB for flow AC tests');
        insert pricebook;

        Product2 product = Crt_Test_Data_Factory.generateProduct(new Crt_Test_Data_Factory.ProductWrapper());
        product.Name = 'Flow AC Product';
        product.ProductCode = 'FLOW_AC_PRODUCT';
        product.Family = 'Media';
        product.vlocity_cmt__Type__c = 'Media';
        product.vlocity_cmt__SubType__c = 'Display';
        product.IsActive = true;
        insert product;

        insert new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id = product.Id,
            UnitPrice = 100,
            IsActive = true
        );

        PricebookEntry customPbe = Crt_Test_Data_Factory.genaratePricebookEntry(product.Id, pricebook.Id);
        customPbe.UnitPrice = 100;
        insert customPbe;

        Contract contractRec = Crt_Test_Data_Factory.generateContract(orderAccount.Id, 'Flow AC Contract');
        insert contractRec;

        Date contractStartDate = Date.today().addDays(10);

        vlocity_cmt__ContractVersion__c cv = Crt_Test_Data_Factory.generateContractVersion('Flow AC Contract Version', contractRec.Id);
        cv.Crt_Effective_Start_Date__c = contractStartDate;
        cv.Crt_Effective_End_Date__c = contractStartDate.addMonths(12);
        insert cv;

        Order orderRec = Crt_Test_Data_Factory.generateOrder(orderAccount.Id, pricebook.Id);
        orderRec.ContractId = contractRec.Id;
        orderRec.Crt_Contract_Version__c = cv.Id;
        orderRec.Crt_ClientPlatformAccount__c = serviceAccount.Id;
        orderRec.Crt_Platform__c = 'CGrowth';
        orderRec.Crt_Platform_Country__c = 'FR';
        orderRec.Crt_Platform_Currency__c = null;
        orderRec.EffectiveDate = contractStartDate.addDays(-5);
        orderRec.Crt_TECH_Reference_Number__c = 'FLOW-AC-' + String.valueOf(DateTime.now().getTime());
        insert orderRec;

        OrderItem oi = Crt_Test_Data_Factory.generateOrderItem(orderRec.Id, customPbe.Id);
        oi.ServiceDate = contractStartDate.addDays(-3);
        insert oi;

        vlocity_cmt__Subscription__c existingSubscription = new vlocity_cmt__Subscription__c(
            Name = 'Existing Subscription',
            Crt_Service_Account__c = serviceAccount.Id,
            vlocity_cmt__CurrentContractId__c = contractRec.Id,
            vlocity_cmt__Status__c = 'Active'
        );
        insert existingSubscription;

        vlocity_cmt__ContractType__c contractType = Crt_Test_Data_Factory.generateContractType();
        insert contractType;

        vlocity_cmt__ContractTypeTerm__c billingCurrencyCatalog = Crt_Test_Data_Factory.generateContractTermCatalog(
            contractType.Id,
            'Payment and Billing Conditions',
            'CGrowth',
            'Billing Currency',
            'Picklist'
        );
        insert billingCurrencyCatalog;

        vlocity_cmt__ContractTerm__c billingCurrencyTerm = Crt_Test_Data_Factory.generateContractTerm(
            cv.Id,
            billingCurrencyCatalog.Id,
            'EUR'
        );
        insert billingCurrencyTerm;

        Test.startTest();
        Flow.Interview.createInterview(
            'CRT_AUTO_Order_AutoSubmit_CGrowth',
            new Map<String, Object>{ 'orderId' => orderRec.Id }
        ).start();
        Test.stopTest();

        Order updatedOrder = [
            SELECT Id, EffectiveDate, Crt_Platform_Currency__c
            FROM Order
            WHERE Id = :orderRec.Id
        ];

        OrderItem updatedOi = [
            SELECT Id, ServiceDate
            FROM OrderItem
            WHERE Id = :oi.Id
        ];

        System.assertEquals(
            contractStartDate,
            updatedOrder.EffectiveDate,
            'Order EffectiveDate should be corrected to Contract Effective Start Date.'
        );
        System.assertEquals(
            contractStartDate,
            updatedOi.ServiceDate,
            'OrderItem ServiceDate should be corrected to Contract Effective Start Date.'
        );
        System.assertEquals(
            'EUR',
            updatedOrder.Crt_Platform_Currency__c,
            'Order platform currency should be synchronized with Billing Currency contract term.'
        );
    }
}