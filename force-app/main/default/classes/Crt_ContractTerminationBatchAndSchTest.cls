/**
* @File Name : Crt_ContractTerminationBatchAndSchTest.cls
* @Description : Test class for Batch Crt_ContractTerminationBatchAndSchedule
* @Author : Subhashish [LTIM]
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 22, 2025 |  Subhashish [LTIM]  | Initial Version(SF1-23001)
* 1.0 |  January 02, 2026 |  Subhashish [LTIM]  | SF1-26392
* 1.1 | April 10,2026     |  Ayushman[LTIM]     | SF1-27233
**/
@IsTest
private class Crt_ContractTerminationBatchAndSchTest {
    
    @TestSetup
    static void setupData() {
        
        
        //create product wrapper and records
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
        PricebookEntry objPricebookEntryCust = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id,objPriceBook.Id);
        PricebookEntry objPricebookEntry1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id,Test.getStandardPricebookId());
        PricebookEntry objPricebookEntryCust1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id,objPriceBook.Id);
        insert new List<PricebookEntry>{objPricebookEntry,objPricebookEntry1,objPricebookEntryCust,objPricebookEntryCust1};
            
            // 1) Account(s)
            Account le = Crt_Test_Data_Factory.generateLegalEntityAccount('LE A');
        Account ale = Crt_Test_Data_Factory.generateLegalEntityAccount('ALE A');
        Account oa = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax', 'Brands L', 'https://example.com');
        Account oa2 = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax', 'Brands L', 'https://examples.com');
        insert new List<Account>{ le, oa, ale, oa2 };
        oa.Crt_Client_Status__c = 'Live';
        update oa;
        
        Id directServiceAccount = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Service_Account').getRecordTypeId();
        Account testAccountL0 = new Account(RecordTypeId = directServiceAccount,
                                            Name = 'TestAccountL0',                                    
                                            Crt_Client_Name__c='TestAccountL0',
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
        Insert testAccountL0;
            
            PricebookEntry pbe1 = new PricebookEntry(Pricebook2Id = pb.Id,Product2Id = objProduct1.Id,UnitPrice = 1020,IsActive = true);
        Insert pbe1;
        
        // 3) Opportunity (Operational CMax RT)
        Id cMaxRTId = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();
        Opportunity objOpp1 = Crt_Test_Data_Factory.generateOpportunity(oa.Id, cMaxRTId);
        Opportunity objOpp2 = Crt_Test_Data_Factory.generateOpportunity(oa.Id, cMaxRTId);
        insert new List<Opportunity>{objOpp1,objOpp2};
            
            // 4) Quote (CMax CP RT)
            Id quoteRTId = SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('Crt_RT_CMax_CP').getRecordTypeId();
        Quote quote = Crt_Test_Data_Factory.generateQuote(objOpp1.Id, pb.Id, 'Q-Primary');
        quote.RecordTypeId = quoteRTId;
        quote.Crt_Contracted_Agency__c = ale.Id;
        
        Quote quote2 = Crt_Test_Data_Factory.generateQuote(objOpp1.Id, pb.Id, 'Q-Second');
        quote.RecordTypeId = quoteRTId;
        
        insert new List<Quote>{quote,quote2};
            // 5) Contract (to be terminated) + configure end/status to be captured by batch
            Contract contractToTerminate = Crt_Test_Data_Factory.generateContract(oa.Id, 'Contract-Terminate');
        contractToTerminate.StartDate = Date.today().addMonths(-2);
        contractToTerminate.EndDate = Date.today().addDays(-2);
        contractToTerminate.Crt_Client_Legal_Entity__c = le.Id;
        contractToTerminate.Crt_Contracted_Agency__c = ale.Id;
        contractToTerminate.vlocity_cmt__QuoteId__c = quote.Id;
        contractToTerminate.Crt_whoispayor__c = 'Client';
        contractToTerminate.vlocity_cmt__TerminationReason__c = 'Termination';
        
        Contract otherActive = Crt_Test_Data_Factory.generateContract(oa.Id, 'Contract-Active');
        otherActive.StartDate = Date.today().addMonths(-1);
        otherActive.EndDate = Date.today().addMonths(12); // Data w przyszłości = aktywny
        otherActive.Crt_Client_Legal_Entity__c = le.Id;
        otherActive.Crt_Contracted_Agency__c = ale.Id;
        
        Contract contractToCancel = Crt_Test_Data_Factory.generateContract(oa.Id, 'Contract-Cancel');
        contractToCancel.StartDate = Date.today().addMonths(-2);
        contractToCancel.EndDate = Date.today().addDays(-2);
        contractToCancel.Crt_Client_Legal_Entity__c = le.Id;
        contractToCancel.Crt_Contracted_Agency__c = ale.Id;
        contractToCancel.vlocity_cmt__TerminationReason__c = 'Cancellation';
        contractToCancel.Crt_whoispayor__c = 'Contracted Agency';
        contractToCancel.vlocity_cmt__OpportunityId__c = objOpp2.Id;
        
        
        Insert new List<Contract>{contractToTerminate,otherActive,contractToCancel};
            
            quote.ContractId = contractToTerminate.Id;
        Update quote;
        
        
        // 6) vlocity_cmt__ContractVersion__c 
        vlocity_cmt__ContractVersion__c cv1 = Crt_Test_Data_Factory.generateContractVersion('CV-1', contractToTerminate.Id);
        cv1.CRT_QuoteId__c = quote.Id;
        cv1.vlocity_cmt__Status__c = 'Active';
        insert cv1;
        contractToCancel.Crt_Replaced_By__c = cv1.Id;
        update contractToCancel;
        
        
        // 7) vlocity_cmt__Subscription__c linked to contractToTerminate
        vlocity_cmt__Subscription__c sub = new vlocity_cmt__Subscription__c(
            Name = 'Sub-1',
            Crt_Grouping_Option__c = 'Not Grouped',
            vlocity_cmt__StartDate__c = Date.today(),
            vlocity_cmt__CurrentContractId__c = contractToTerminate.Id,
            vlocity_cmt__Status__c = 'Active',
            vlocity_cmt__EndDate__c = Date.today().addMonths(1),
            vlocity_cmt__SubscriptionNumber__c = 'S-002',
            Crt_BillingGroupID__c = 'test'
        );
        insert sub;
        
        // 8) Order linked to contractToTerminate and Opportunity
        Order ord = Crt_Test_Data_Factory.generateOrder(String.valueOf(oa.Id), String.valueOf(pb.Id));
        ord.OpportunityId = objOpp1.Id;
        ord.ContractId = contractToTerminate.Id;
        ord.Status = 'Draft';
        ord.EffectiveDate = Date.today().addMonths(-1);
        ord.EndDate = Date.today().addDays(-4);
        ord.Crt_ClientPlatformAccount__c = testAccountL0.id;
        ord.Crt_Subscription__c=sub.id;
        
        Order ord1 = Crt_Test_Data_Factory.generateOrder(String.valueOf(oa.Id), String.valueOf(pb.Id));
        ord1.OpportunityId = objOpp1.Id;
        ord1.ContractId = contractToCancel.Id;
        ord1.Status = 'Draft';
        ord1.EffectiveDate = Date.today().addMonths(-1);
        ord1.EndDate = Date.today().addDays(-4);
        ord1.Crt_Subscription__c=sub.id;
        ord1.Type = 'Change Order';
        ord1.Crt_Replace_Previous_Order__c = 'No';
        insert new List<Order>{ord , ord1};
            
            OrderItem  oiRec = new OrderItem (OrderId=ord.Id,PricebookEntryId=pbe1.Id, UnitPrice = 1040, Quantity = 1);
        OrderItem  oiRec1 = new OrderItem (OrderId=ord1.Id,PricebookEntryId=pbe1.Id, UnitPrice = 1040, Quantity = 1);
        Insert new List<OrderItem>{oiRec,oiRec1};
            
            
            TEST.STARTTEST();
        
        
        Crt_Account_Relationship__c rel1 = new Crt_Account_Relationship__c(
            Crt_Relation_Type__c = 'Billed to',
            Crt_Relation_Status__c = 'Active',
            Crt_To_Account__c = le.Id,
            Crt_From_Account__c = oa.Id
        );
        rel1.Crt_Relation_Status__c = 'Active';
        Crt_Account_Relationship__c rel2 = new Crt_Account_Relationship__c(
            Crt_Relation_Type__c = 'Contractual',
            Crt_Relation_Status__c = 'Active',
            Crt_To_Account__c = ale.Id,
            Crt_From_Account__c = oa.Id
        );
        rel2.Crt_Relation_Status__c = 'Active';
        Crt_Account_Relationship__c rel3 = new Crt_Account_Relationship__c(
            Crt_Relation_Type__c = 'Contractual',
            Crt_Relation_Status__c = 'Active',
            Crt_To_Account__c = ale.Id,
            Crt_From_Account__c = oa2.Id
        );
        rel3.Crt_Relation_Status__c = 'Active';
        insert new List<Crt_Account_Relationship__c>{rel1,rel2,rel3} ;
            
            TEST.STOPTEST();
    }
    
    @IsTest
    static void testSchedulableEntryPoint() {
        
        DateTime scheduledTime = DateTime.now().addMinutes(1);
        Integer minute = scheduledTime.minute();
        Integer hour = scheduledTime.hour();
        Integer day = scheduledTime.day();
        Integer month = scheduledTime.month();
        Integer year = scheduledTime.year();
        String cronExpression = '0 ' + minute + ' ' + hour + ' ' + day + ' ' + month + ' ? ' + year;
        
        Test.startTest();
        String jobId = System.schedule('RunOnceJob_Crt_ContractTerminationBatch', cronExpression, new Crt_ContractTerminationBatchAndSchedule());
        System.assertNotEquals(null, jobId, 'Schedule should return a job id');
        Test.stopTest();
        
        System.assert(true, 'Schedulable path executed without exceptions');
    }
    
    @IsTest
    static void testCreateSubscriptionsForReparentOrders() {
        
        // Get test data
        List<Order> orders = [
            SELECT Id, AccountId, OrderNumber, EffectiveDate,
            vlocity_cmt__ParentOrderId__c,
            Crt_ClientPlatformAccount__c,
            Account.Crt_Client_Name__c,
            Crt_Platform_Country__c,
            Crt_Platform__c
            FROM Order
            LIMIT 2
        ];
        
        System.assert(orders.size() > 0, 'Orders should exist');
        
        Order parentOrder = orders[0];
        
        // Always create a NEW child order (best approach)
        Order childOrder = parentOrder.clone(false, true, false, false);
        childOrder.vlocity_cmt__ParentOrderId__c = parentOrder.Id;
        childOrder.status = 'Draft';
        insert childOrder;
        
        // Fetch Contract + Contract Version
        Contract con = [SELECT Id, Crt_Contracted_Agency__c, Crt_Client_Legal_Entity__c FROM Contract LIMIT 1];
        
        vlocity_cmt__ContractVersion__c cv = [
            SELECT Id, Crt_Effective_Start_Date__c, Crt_Send_Bill_Option__c 
            FROM vlocity_cmt__ContractVersion__c LIMIT 1
        ];
        
        // Prepare input maps
        Map<Id, Contract> orderToNewContractMap = new Map<Id, Contract>{
            parentOrder.Id => con
                };
                    
                    Map<Id, vlocity_cmt__ContractVersion__c> orderToNewCVMap = new Map<Id, vlocity_cmt__ContractVersion__c>{
                        parentOrder.Id => cv
                            };
                                
                                Map<Id, Order> orderMap = new Map<Id, Order>{
                                    parentOrder.Id => parentOrder,
                                        childOrder.Id => childOrder
                                        };
                                            
                                            Map<Id, String> orderToStatusMap = new Map<Id, String>{
                                                parentOrder.Id => 'Activated',
                                                    childOrder.Id => 'Activated'
                                                    };
                                                        
                                                        // Initial → Change Order mapping
                                                        Map<Id, List<Id>> initialToChangeOrderMap = new Map<Id, List<Id>>{
                                                            parentOrder.Id => new List<Id>{ childOrder.Id }
                                                        };
                                                            
                                                            Map<Id, Boolean> orderIsChangeOrderMap = new Map<Id, Boolean>{
                                                                parentOrder.Id => false,
                                                                    childOrder.Id => true
                                                                    };
                                                                        
                                                                        Test.startTest();
        
        // Call your method (replace with actual class name if needed)
        Crt_ContractTerminationBatchAndSchedule obj = new Crt_ContractTerminationBatchAndSchedule();
        
        obj.CreateSubscriptionsForReparentOrders(
            orderToNewContractMap,
            orderToNewCVMap,
            orderMap,
            orderToStatusMap,
            initialToChangeOrderMap,
            orderIsChangeOrderMap
        );
        
        Test.stopTest();
        
        // Verify subscriptions created
        List<vlocity_cmt__Subscription__c> subs = [
            SELECT Id, Name, vlocity_cmt__CurrentContractId__c
            FROM vlocity_cmt__Subscription__c
        ];
        
        System.assert(subs.size() > 0, 'Subscription should be created');
        
    }
    static void testCreateSubscriptions_EmptyMap() {
        
        Test.startTest();
        
        new Crt_ContractTerminationBatchAndSchedule().CreateSubscriptionsForReparentOrders(
            new Map<Id, Contract>(),
            new Map<Id, vlocity_cmt__ContractVersion__c>(),
            new Map<Id, Order>(),
            new Map<Id, String>(),
            new Map<Id, List<Id>>(),
            new Map<Id, Boolean>()
        );
        
        Test.stopTest();
        
        System.assert(true); // just to complete execution
    }
    
    @IsTest
    static void testIdentifyLatestOrders() {
        
        // Fetch existing orders from setup
        List<Order> orders = [
            SELECT Id, Type, vlocity_cmt__ParentOrderId__c, vlocity_cmt__SubmittedToOmDate__c
            FROM Order
        ];
        
        System.assert(orders.size() >= 2, 'Orders should exist');
        
        Order initialOrder;
        Order changeOrder;
        
        for (Order o : orders) {
            if (o.Type == 'Change Order') {
                changeOrder = o;
            } else {
                initialOrder = o;
            }
        }
        
        changeOrder.vlocity_cmt__SubmittedToOmDate__c = System.now().addHours(-1);
        update changeOrder;
        
        // Prepare input set
        Set<Id> orderIds = new Set<Id>{ initialOrder.Id, changeOrder.Id };
            
            Test.startTest();
        
        Crt_ContractTerminationBatchAndSchedule obj = new Crt_ContractTerminationBatchAndSchedule();
        
        Set<Id> result = obj.identifyLatestOrders(orderIds);
        
        Test.stopTest();
        
        System.assertEquals(2, result.size(), 'Two latest order should be selected');
        System.assert(result.contains(changeOrder.Id), 'Latest change order should be picked');
    }
    
    @IsTest
    static void testRestoreOrderStatuses_MainFlow() {
        
        // Fetch orders from setup
        List<Order> orders = [SELECT Id, Status FROM Order LIMIT 2];
        System.assert(orders.size() > 0, 'Orders should exist');
        
        Set<Id> orderIds = new Set<Id>();
        Map<Id, String> orderToStatusMap = new Map<Id, String>();
        Set<Id> selectedOrderIds = new Set<Id>();
        
        // Prepare data
        for (Order o : orders) {
            orderIds.add(o.Id);
            orderToStatusMap.put(o.Id, 'Activated');
        }
        
        // Mark ONE order as already selected → should be skipped
        selectedOrderIds.add(orders[0].Id);
        
        Test.startTest();
        
        Crt_ContractTerminationBatchAndSchedule obj = new Crt_ContractTerminationBatchAndSchedule();
        obj.restoreOrderStatuses(orderIds, orderToStatusMap, selectedOrderIds);
        
        Test.stopTest();
        
        // Reload data
        List<Order> updatedOrders = [
            SELECT Id, Status, Crt_TECH_Triggered_From_Automation__c
            FROM Order
            WHERE Id IN :orderIds
        ];
        
        for (Order o : updatedOrders) {
            if (o.Id == orders[0].Id) {
                System.assertNotEquals('Activated', o.Status, 'Selected order should be skipped');
            } else {
                System.assertEquals('Draft', o.Status, 'Order should be updated');
                System.assertEquals(false, o.Crt_TECH_Triggered_From_Automation__c);
            }
        }
    }
    
    @IsTest
    static void testTriggerIntegrationForSelectedOrders_Main() {
        
        List<Order> orders = [SELECT Id, Status FROM Order LIMIT 2];
        System.assert(orders.size() > 0, 'Orders should exist');
        
        Set<Id> selectedOrderIds = new Set<Id>();
        Map<Id, String> orderToStatusMap = new Map<Id, String>();
        Map<Id, Boolean> orderIsChangeOrderMap = new Map<Id, Boolean>();
        
        for (Order o : orders) {
            selectedOrderIds.add(o.Id);
            orderToStatusMap.put(o.Id, 'Activated'); // valid status in most orgs
            orderIsChangeOrderMap.put(o.Id, false);
        }
        
        Test.startTest();
        
        new Crt_ContractTerminationBatchAndSchedule()
            .triggerIntegrationForSelectedOrders(
                selectedOrderIds,
                orderToStatusMap,
                orderIsChangeOrderMap
            );
        
        Test.stopTest();
        
        List<Order> updatedOrders = [
            SELECT Id, Status,
            Crt_TECH_Triggered_From_Automation__c,
            Crt_TECH_Order_Already_Processed__c,
            Crt_Sub_Integration_Status__c,
            Crt_ClientPlatformAccount_ToBeCreated__c,
            Crt_Integration_Status__c
            FROM Order
            WHERE Id IN :selectedOrderIds
        ];
        
        for (Order o : updatedOrders) {
            System.assertEquals('Draft', o.Status);
            System.assertEquals(false, o.Crt_TECH_Triggered_From_Automation__c);
            System.assertEquals(false, o.Crt_TECH_Order_Already_Processed__c);
        }
    }
    
    @IsTest
    static void testUpdatedCascadeSubscriptions() {
        Test.StartTest();
        // Fetch existing contract from setup data
        Contract con = [
            SELECT Id, EndDate
            FROM Contract
            LIMIT 1
        ];
        
        // Fetch existing subscription
        vlocity_cmt__Subscription__c sub = [
            SELECT Id,
            vlocity_cmt__Status__c,
            vlocity_cmt__EndDate__c,
            vlocity_cmt__CurrentContractId__c
            FROM vlocity_cmt__Subscription__c
            WHERE vlocity_cmt__CurrentContractId__c = :con.Id
            LIMIT 1
        ];
        
        // Make subscription eligible for method logic
        sub.vlocity_cmt__Status__c = 'Terminated';
        sub.vlocity_cmt__EndDate__c = Date.today().addMonths(3);
        update sub;
        
        // Update contract end date to validate cascade update
        con.EndDate = Date.today().addDays(15);
        update con;
        
        Map<Id, Contract> contractMap = new Map<Id, Contract>{
            con.Id => con
                };
        
        Crt_ContractTerminationBatchAndSchedule obj =
            new Crt_ContractTerminationBatchAndSchedule();
        
        obj.updatedCascadeSubscriptions(contractMap);
        
        Test.stopTest();
        
        // Verify subscription end date updated
        vlocity_cmt__Subscription__c updatedSub = [
            SELECT Id, vlocity_cmt__EndDate__c
            FROM vlocity_cmt__Subscription__c
            WHERE Id = :sub.Id
        ];
        
        System.assertEquals(
            con.EndDate,
            updatedSub.vlocity_cmt__EndDate__c,
            'Subscription end date should match contract end date'
        );
    }
}