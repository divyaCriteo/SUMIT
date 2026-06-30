@isTest
private class Crt_ContractVersion_CloneForSubsTest {
    
    @TestSetup
    static void createTestData(){ 
        Crt_Trigger_Service.bypassTrigger = true;
        Id businessAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Business_Account').getRecordTypeId();
        Id indirectAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
        Id directOppAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
        Id indirectServiceAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Service_Account').getRecordTypeId();
        Id directServiceAccount = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Service_Account').getRecordTypeId();
        Id billingAccountLegalEntity = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Billing_Account_Legal_Entity').getRecordTypeId();
        
        List<Account> accList = new List<Account>();
        
        Account testAccountL00 = new Account(RecordTypeId = billingAccountLegalEntity,
                                             Crt_Client_Name__c='Legal Entity Account100',
                                             Crt_Platform__c = 'CGrowth',
                                             Website = 'www.test.com',
                                             Crt_Sector__c = '1',
                                             Crt_Region__c = 'EMEA',
                                             Crt_Country__c = 'UA',
                                             Crt_Integration_Status__c = Crt_Helper_Account.CONST_ACTIVE,
                                             BillingStreet = 'street',
                                             BillingPostalCode = '500049',
                                             BillingCity = 'Hyderabad',
                                             BillingCountry = 'Ukraine',
                                             Crt_SameAsBillingAddress__c = true,
                                             Name = 'Legal Entity Acc Name',
                                             Crt_Last_Modified_Date_for_BRIM__c=System.Now()
                                             
                                            );
        insert testAccountL00;
        Account testAccountL2 = new Account(RecordTypeId = indirectAccount,
                                            Crt_Client_Name__c='TestAccountL2',
                                            Name = 'TestAccountL2',
                                            Crt_Platform__c = 'Multiplatform',
                                            Crt_Client_Type__c = 'Agency',
                                            Crt_Client_Status__c = 'Live',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN',
                                            Crt_Account_Level__c = 'L1');
        Insert testAccountL2;
        
        Account testAccountL1 = new Account(RecordTypeId = indirectServiceAccount,
                                            Crt_Custom_Parent_Account__c = testAccountL2.Id,
                                            ParentId = testAccountL2.Id,
                                            Crt_Client_Name__c='TestAccountL1',
                                            Name = 'TestAccountL1',
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Type__c = 'Agency',
                                            Crt_Client_Sub_type__c = 'HoldCo’s',
                                            Crt_Client_Status__c = 'Live',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN',
                                            Crt_Hybrid_Account__c = 'No'
                                           );
        Insert testAccountL1;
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
        
        Account testAccountL3 = new Account(RecordTypeId = directOppAccount,
                                            Name = 'TestAccountL3',                                    
                                            Crt_Client_Name__c='TestAccountL3',
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Type__c = 'Advertiser',
                                            Crt_Client_Sub_type__c = 'Brand',
                                            Crt_Client_Status__c = 'Live',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN');
        Insert testAccountL3;
        
        
        Contact conRec = new Contact(
            AccountId = testAccountL2.Id,
            Salutation = 'Ms.',
            LastName = 'testLastName',
            FirstName='testFirstName',
            Email='pelika.gupta@salesforce.com',
            vlocity_cmt__Status__c = 'Active');
        Insert conRec;
        
        Contact conRecDOA = new Contact(
            AccountId = testAccountL3.Id,
            Salutation = 'Ms.',
            LastName = 'testLastName1',
            FirstName='testFirstName1',
            Email='pelika.gupta1@salesforce.com',
            vlocity_cmt__Status__c = 'Active');
        Insert conRecDOA;
        
        Crt_Test_Data_Factory.ProductWrapper objPWrap1= new Crt_Test_Data_Factory.ProductWrapper();
        objPWrap1.productName = 'Test pp';
        objPWrap1.productCode = 'dsp';
        objPWrap1.description =  'Test desc';
        objPWrap1.productFamily = 'cMax';
        objPWrap1.productType = 'Fee';
        objPWrap1.subtype = 'Percentage';
        objPWrap1.sendToBrim = 'No';
        
        Product2 objProduct1 = Crt_Test_Data_Factory.generateProduct(objPWrap1);
        Insert objProduct1;
        
        PricebookEntry objPricebookEntry1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id,Test.getStandardPricebookId());
        insert objPricebookEntry1;
        
        PriceBook2 pricebk = new PriceBook2(Name = 'CGrowth',
                                            Description = 'This pricebook is dedicated to all CGrowth products & related fees',
                                            IsActive = true
                                           );
        insert pricebk;
        
        PricebookEntry pbe1 = new PricebookEntry(Pricebook2Id = pricebk.Id,Product2Id = objProduct1.Id,UnitPrice = 1020,IsActive = true);
        Insert pbe1;
        
        Id cGrowthOpp = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CGrowth_Opportunity').getRecordTypeId();        
        Opportunity opp = new Opportunity(
            Name ='TestOpp',
            CloseDate = System.today().addDays(30),
            RecordTypeId = cGrowthOpp,
            Crt_Opportunity_Name_Suffix__c  = 'Loreal',
            AccountId = testAccountL3.id,
            StageName = 'Prospect Identified',
            Pricebook2Id = pricebk.Id,
            Crt_Deal_Closed_Date__c = System.today()+10
        );
        
        insert opp;
        Quote quoteRec = new Quote(
            Crt_Contracted_Agency__c = testAccountL00.Id,
            name = 'testQuote',
            OpportunityId = opp.Id );
        
        Insert quoteRec;
        
        
        Contract contract = new Contract(Name = 'Test Contract',
                                         AccountId = testAccountL3.Id,
                                         Crt_Client_Legal_Entity__c = testAccountL00.Id,
                                         Crt_whoispayor__c = 'Contracted Agency',
                                         Status = 'Draft'
                                        );
        insert contract;
        
        vlocity_cmt__ContractVersion__c version = new vlocity_cmt__ContractVersion__c(
            Name = 'Version 1',
            Crt_Send_Bill_Option__c = 'Client & Agency',
            vlocity_cmt__ContractId__c = contract.Id,
            CRT_QuoteId__c  = quoteRec.Id,
            vlocity_cmt__Status__c = 'Active'
            
        );
        insert version;
        
        contract.vlocity_cmt__ActiveContractVersionId__c = version.Id;
        contract.Status = 'Activated';
        update contract;
        
        vlocity_cmt__Subscription__c subscriptionRecord = new vlocity_cmt__Subscription__c(Name = 'TestSubscription',
                                                                                           Crt_SF1_GUID__c = 'Test001GUID',
                                                                                           vlocity_cmt__AccountId__c = testAccountL3.Id,
                                                                                           vlocity_cmt__StartDate__c = datetime.now(),
                                                                                           vlocity_cmt__EndDate__c = datetime.now().addDays(20),
                                                                                           Crt_Override_Criteo_Entity__c = 'CRITEO Advertising (Beijing)',
                                                                                           Crt_Grouping_Option__c = 'Client',
                                                                                           Crt_Send_Bill_Option__c = 'Client & Agency',
                                                                                           Crt_Custom_Billing_Group__c = 'test billing group',
                                                                                           //Crt_Split_Option__c = 'Campaign',
                                                                                           Crt_Payment_Method__c = 'Transfer',
                                                                                           Crt_StripeID__c = 'Stripe ID',
                                                                                           vlocity_cmt__SubscriptionNumber__c = '00600018-2025-09-24 08:20:55Z',
                                                                                           Crt_Integration_Status__c = 'Active',
                                                                                           Crt_Brim_Cutoff__c = datetime.now().addDays(25),
                                                                                           Crt_Service_Account__c = testAccountL0.Id,
                                                                                           Crt_Contract_Version__c =  version.Id);
        insert subscriptionRecord;
        
        Crt_Subscription_Contact_Relationship__c scr = 
            new Crt_Subscription_Contact_Relationship__c(
                Crt_Contact__c = conRec.Id,
                Crt_Subscription__c = subscriptionRecord.Id
            );
        insert scr;
        
        Crt_Subscription_Contact_Relationship__c scr2 = 
            new Crt_Subscription_Contact_Relationship__c(
                Crt_Contact__c = conRecDOA.Id,
                Crt_Subscription__c = subscriptionRecord.Id
            );
        insert scr2;
        
        Order orderRec = Crt_Test_Data_Factory.generateOrder(testAccountL3.id, pricebk.Id);
        orderRec.OpportunityId=opp.id;
        orderRec.ContractId=contract.id;
        orderRec.Crt_TECH_Reference_Number__c = 'C-1-OPP123';
        orderRec.Crt_Subscription__c = subscriptionRecord.Id;
        orderRec.Crt_Contract_Version__c = version.Id;
        orderRec.EffectiveDate = Date.today().addMonths(1);
        orderRec.EndDate = Date.today().addMonths(4);
        orderRec.Crt_ClientPlatformAccount__c = testAccountL0.id;
        insert orderRec;
        
        OrderItem  oiRec = new OrderItem (OrderId=orderRec.Id,PricebookEntryId=pbe1.Id, UnitPrice = 1040, Quantity = 1);
        insert oiRec;
        
        orderRec.Status = 'Submitted';
        orderRec.Crt_TECH_Triggered_From_Automation__c = true;
        update orderRec;
        
        
        
        
    }
    
    @isTest
    static void shouldCloneRecordsSuccessfully() {
        Test.startTest();
        vlocity_cmt__ContractVersion__c cv = [SELECT Id, Crt_Effective_Start_Date__c FROM vlocity_cmt__ContractVersion__c LIMIT 1];
        List<vlocity_cmt__Subscription__c> subs = [SELECT Id,Crt_SF1_GUID__c,
                                                   vlocity_cmt__StartDate__c,Crt_Override_Criteo_Entity__c,Crt_Brim_Cutoff__c,Crt_Contract_Version__c,
                                                   vlocity_cmt__EndDate__c,Crt_Grouping_Option__c,Crt_Send_Bill_Option__c,Crt_Service_Account__c,
                                                   Crt_Custom_Billing_Group__c,Crt_StripeID__c,vlocity_cmt__SubscriptionNumber__c,
                                                   Crt_Integration_Status__c, Crt_Payment_Method__c,Name, vlocity_cmt__AccountId__c FROM vlocity_cmt__Subscription__c];
        List<Crt_Subscription_Contact_Relationship__c> scrs = [SELECT Id, Crt_Subscription__c, Crt_Contact__c FROM Crt_Subscription_Contact_Relationship__c];
        List<Order> orders = [SELECT Id, AccountId, ContractId, Crt_Subscription__c, OrderNumber, Type,
                              EffectiveDate, EndDate, Status, Crt_TECH_Reference_Number__c,
                              vlocity_cmt__ParentOrderId__c, Crt_Sub_Status__c,
                              Crt_ClientPlatformAccount__c,ActivatedDate, Crt_ClientPlatformAccount_ToBeCreated__c
                              FROM Order];
        
        Crt_ContractVersion_CloneForSubs.CloneRequest request = new Crt_ContractVersion_CloneForSubs.CloneRequest();
        request.contractVersion = cv;
        request.subscriptions = subs;
        request.relationships = scrs;
        request.orders = orders;
        
        List<Crt_ContractVersion_CloneForSubs.CloneRequest> requests = new List<Crt_ContractVersion_CloneForSubs.CloneRequest>{request};
            
            
            List<Crt_ContractVersion_CloneForSubs.CloneResponse> results = Crt_ContractVersion_CloneForSubs.cloneAndAssociateRecords(requests);
        Test.stopTest();
        
        Assert.areNotEqual(0, results.get(0).orders.size(), 'One cloned order Should occur');
        
        List<vlocity_cmt__Subscription__c> clonedSubs = [SELECT Id, Crt_Contract_Version__c, vlocity_cmt__Status__c,
                                                         vlocity_cmt__SubscriptionNumber__c
                                                         FROM vlocity_cmt__Subscription__c 
                                                         WHERE Id NOT IN :subs];
        
        Assert.areEqual(subs.size(), clonedSubs.size(), 'Number of cloned subscriptions should match the original number');
        Assert.areEqual(cv.Id, clonedSubs[0].Crt_Contract_Version__c);
        Assert.areEqual('Active', clonedSubs[0].vlocity_cmt__Status__c);
        
        // Sprawdzenie relacji SCR
        List<Crt_Subscription_Contact_Relationship__c> clonedSCRs = [SELECT Id FROM Crt_Subscription_Contact_Relationship__c WHERE Id NOT IN :scrs];
        //Assert.areEqual(scrs.size(), clonedSCRs.size(), 'SCR should be cloned');
    }
    
    @isTest
    static void shouldHandleEmptyListsGracefully() {
        
        Test.startTest();
        vlocity_cmt__ContractVersion__c cv = [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];
        
        Crt_ContractVersion_CloneForSubs.CloneRequest request = new Crt_ContractVersion_CloneForSubs.CloneRequest();
        request.contractVersion = cv;
        request.subscriptions = new List<vlocity_cmt__Subscription__c>();
        request.relationships = new List<Crt_Subscription_Contact_Relationship__c>();
        request.orders = new List<Order>();
        
        List<Crt_ContractVersion_CloneForSubs.CloneResponse> results = Crt_ContractVersion_CloneForSubs.cloneAndAssociateRecords(new List<Crt_ContractVersion_CloneForSubs.CloneRequest>{request});
        Test.stopTest();
        
        Assert.isTrue(results.get(0).orders.isEmpty(), 'For empty lists, no orders should be cloned');
    }
    
    @isTest
    static void shouldUpdateTerminatedSubscriptionsForSpecialAmendment() {
        
        // Existing contract + version from setup
        Contract cont = [
            SELECT Id
            FROM Contract
            LIMIT 1
        ];
        
        vlocity_cmt__ContractVersion__c baseCV = [
            SELECT Id,
            vlocity_cmt__ContractId__c,
            vlocity_cmt__VersionNumber__c,
            Crt_IsSpecialAmendment__c
            FROM vlocity_cmt__ContractVersion__c
            LIMIT 1
        ];
        
        // Make base version non-special amendment
        baseCV.vlocity_cmt__VersionNumber__c = 1;
        baseCV.Crt_IsSpecialAmendment__c = false;
        update baseCV;
        
        // Create Special Amendment CV
        vlocity_cmt__ContractVersion__c amendmentCV =
            new vlocity_cmt__ContractVersion__c(
                Name = 'Special Amendment CV',
                vlocity_cmt__ContractId__c = cont.Id,
                vlocity_cmt__VersionNumber__c = 2,
                vlocity_cmt__Status__c = 'Active',
                Crt_IsSpecialAmendment__c = true,
                Crt_Effective_Start_Date__c = Date.today()
            );
        insert amendmentCV;
        
        // Existing subscription from setup
        vlocity_cmt__Subscription__c existingSub = [
            SELECT Id,
            Name,
            vlocity_cmt__AccountId__c,
            Crt_Service_Account__c
            FROM vlocity_cmt__Subscription__c
            LIMIT 1
        ];
        
        
        DateTime myDate = Date.today();
        String strDate = String.valueOf(myDate);
        
        
        // Create terminated subscription tied to old CV
        vlocity_cmt__Subscription__c terminatedSub =
            new vlocity_cmt__Subscription__c(
                Name = 'Terminated Subscription',
                Crt_SF1_GUID__c = 'TERM-GUID-001',
                vlocity_cmt__AccountId__c = existingSub.vlocity_cmt__AccountId__c,
                Crt_Service_Account__c = existingSub.Crt_Service_Account__c,
                Crt_Contract_Version__c = baseCV.Id,
                vlocity_cmt__Status__c = 'Terminated',
                vlocity_cmt__StartDate__c = System.now().addMonths(-2),
                vlocity_cmt__EndDate__c = System.now().addDays(15),
                vlocity_cmt__SubscriptionNumber__c = strDate               
            );
        insert terminatedSub;
        
        // Prepare request
        Crt_ContractVersion_CloneForSubs.CloneRequest req =
            new Crt_ContractVersion_CloneForSubs.CloneRequest();
        
        req.contractVersion = amendmentCV;
        
        Test.startTest();
        
        Crt_ContractVersion_CloneForSubs.cloneAndAssociateRecords(
            new List<Crt_ContractVersion_CloneForSubs.CloneRequest>{ req }
        );
        
        Test.stopTest();
        
        // Validate end date updated
        vlocity_cmt__Subscription__c updatedSub = [
            SELECT Id,
            vlocity_cmt__EndDate__c
            FROM vlocity_cmt__Subscription__c
            WHERE Id = :terminatedSub.Id
        ];
        
        Assert.areEqual(
            amendmentCV.Crt_Effective_Start_Date__c.addDays(-1),
            updatedSub.vlocity_cmt__EndDate__c.date(),
            'Terminated subscription end date should be updated'
        );
    }
    
    @isTest
    static void shouldRestoreOrderStatuses() {
        
        // Existing order from setup
        Order existingOrder = [
            SELECT Id, Status, AccountId, ContractId, Pricebook2Id,
            EffectiveDate, EndDate
            FROM Order
            LIMIT 1
        ];
        
        // Create second order
        Order secondOrder = new Order(
            AccountId = existingOrder.AccountId,
            ContractId = existingOrder.ContractId,
            Pricebook2Id = existingOrder.Pricebook2Id,
            Status = 'Draft',
            EffectiveDate = Date.today(),
            EndDate = Date.today().addMonths(1)
        );
        
        insert secondOrder;
        
        // Set both to Draft initially
        existingOrder.Status = 'Draft';
        update existingOrder;
        
        Set<Id> orderIds = new Set<Id>{
            existingOrder.Id,
                secondOrder.Id
                };
                    
                    // Only existingOrder should be restored
                    Map<Id, String> orderToStatusMap = new Map<Id, String>{
                        existingOrder.Id => 'Activated'
                            };
                                
                                // secondOrder skipped
                                Set<Id> selectedOrderIds = new Set<Id>{
                                    secondOrder.Id
                                        };
                                            
                                            Test.startTest();
        
        Crt_ContractVersion_CloneForSubs.restoreOrderStatuses(
            orderIds,
            orderToStatusMap,
            selectedOrderIds
        );
        
        Test.stopTest();
        
        Map<Id, Order> updatedOrders = new Map<Id, Order>([
            SELECT Id, Status, Crt_TECH_Triggered_From_Automation__c
            FROM Order
            WHERE Id IN :orderIds
        ]);
        
        // existingOrder updated
        System.assertEquals(
            'Activated',
            updatedOrders.get(existingOrder.Id).Status
        );
        
        System.assertEquals(
            true,
            updatedOrders.get(existingOrder.Id).Crt_TECH_Triggered_From_Automation__c
        );
        
        // secondOrder skipped
        System.assertEquals(
            'Draft',
            updatedOrders.get(secondOrder.Id).Status
        );
    }
    @isTest
    static void shouldIdentifyChangeOrders() {
        
        // Fetch normal parent order
        Order parentOrder = [
            SELECT Id,
            Status,
            Type,
            AccountId,
            ContractId,
            Pricebook2Id,
            vlocity_cmt__ParentOrderId__c
            FROM Order
            WHERE (Type = null OR Type != 'Change Order')
            LIMIT 1
        ];
        
        // Fetch change order
        Order changeOrder = new Order(
            AccountId = parentOrder.AccountId,
            ContractId = parentOrder.ContractId,
            Pricebook2Id = parentOrder.Pricebook2Id,
            Status = 'Draft',
            Type = 'Change Order',
            EffectiveDate = Date.today(),
            EndDate = Date.today().addMonths(1),
            Crt_Replace_Previous_Order__c = 'No',
            vlocity_cmt__ParentOrderId__c = parentOrder.Id
        );
        
        insert changeOrder;
        
        System.assertNotEquals(null, parentOrder, 'Parent order should exist');
        System.assertNotEquals(null, changeOrder, 'Change order should exist');
        
        // In-memory cancelled order for coverage
        Order cancelledOrder = new Order(
            Id = '801000000000001AAA',
            Status = 'Cancelled'
        );
        
        // Prepare request
        Crt_ContractVersion_CloneForSubs.CloneRequest req =
            new Crt_ContractVersion_CloneForSubs.CloneRequest();
        
        req.orders = new List<Order>{
            parentOrder,
                changeOrder,
                cancelledOrder
                };
                    
                    List<Crt_ContractVersion_CloneForSubs.CloneRequest> requests =
                    new List<Crt_ContractVersion_CloneForSubs.CloneRequest>{ req };
                        
                        Map<Id, List<Order>> parentToChangeOrdersMap =
                        new Map<Id, List<Order>>();
        
        Map<Id, Boolean> orderIsChangeOrderMap =
            new Map<Id, Boolean>();
        
        Test.startTest();
        
        Crt_ContractVersion_CloneForSubs.identifyChangeOrders(
            requests,
            parentToChangeOrdersMap,
            orderIsChangeOrderMap
        );
        
        Test.stopTest();
        
        // Validate parent mapping
        System.assert(
            parentToChangeOrdersMap.containsKey(parentOrder.Id),
            'Parent order should exist in map'
        );
        
        // Validate one change order added
        System.assertEquals(
            1,
            parentToChangeOrdersMap.get(parentOrder.Id).size()
        );
        
        // Validate flags
        System.assertEquals(
            true,
            orderIsChangeOrderMap.get(changeOrder.Id)
        );
        
        System.assertEquals(
            false,
            orderIsChangeOrderMap.get(parentOrder.Id)
        );
        
        // Cancelled skipped
        System.assertEquals(
            null,
            orderIsChangeOrderMap.get(cancelledOrder.Id)
        );
    }
    
    @isTest
    static void shouldUpdateSubscriptionsRelatedData() {
        
        // Fetch order having subscription
        Order ord = [
            SELECT Id,
            OrderNumber,
            Crt_Subscription__c
            FROM Order
            WHERE Crt_Subscription__c != null
            LIMIT 1
        ];
        
        System.assertNotEquals(
            null,
            ord.Crt_Subscription__c,
            'Order should have subscription'
        );
        
        // Old subscription number
        vlocity_cmt__Subscription__c oldSub = [
            SELECT Id,
            vlocity_cmt__SubscriptionNumber__c
            FROM vlocity_cmt__Subscription__c
            WHERE Id = :ord.Crt_Subscription__c
            LIMIT 1
        ];
        
        String oldSubNumber = oldSub.vlocity_cmt__SubscriptionNumber__c;
        
        Test.startTest();
        
        Crt_ContractVersion_CloneForSubs.updateSubscriptionsRelatedData(
            new Set<Id>{ ord.Id }
        );
        
        Test.stopTest();
        
        // Validate update
        vlocity_cmt__Subscription__c updatedSub = [
            SELECT Id,
            vlocity_cmt__SubscriptionNumber__c
            FROM vlocity_cmt__Subscription__c
            WHERE Id = :ord.Crt_Subscription__c
        ];
        
        System.assertNotEquals(
            oldSubNumber,
            updatedSub.vlocity_cmt__SubscriptionNumber__c,
            'Subscription number should be updated'
        );
        
        System.assert(
            updatedSub.vlocity_cmt__SubscriptionNumber__c.contains(ord.OrderNumber),
            'Subscription number should contain order number'
        );
    }
}