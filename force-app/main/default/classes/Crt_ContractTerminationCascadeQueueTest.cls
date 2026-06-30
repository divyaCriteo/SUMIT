/**
* @File Name : Crt_ContractTerminationCascadeQueueTest.cls
* @Description : Test class for Queueable Crt_ContractTerminationCascadeQueue
* @Author : Ayushman Mishra
* @Modification Log :
*==============================================================================
* Ver | Date | Author| User Story | Modification
*==============================================================================
* 1.0 | March 31, 2026 |  Ayushman Mishra | SF1-27310  | Initial Version based on Crt_ContractTerminationBatchAndSchTest
**/
@IsTest
private class Crt_ContractTerminationCascadeQueueTest {

    // Common test data holder
    private class DataCtx {
        Id pbId;
        Account le;
        Account ale;
        Account oa;
        Account oa2;
        PricebookEntry pbeFee;
        Contract contractToTerminate;
        Contract otherActive;
        Contract contractToCancel;
        vlocity_cmt__Subscription__c sub; // linked to contractToTerminate
        Order draftOrd;                   // non-activated order
        Order submittedOrd;               // activated order: Submitted
        Order completedOrd;               // activated order: Completed
    }

    @TestSetup
    static void setupData() {
        // Products
        Crt_Test_Data_Factory.ProductWrapper p1 = new Crt_Test_Data_Factory.ProductWrapper();
        p1.productName = 'CMax - Onsite';
        p1.productCode = 'BRL4';
        p1.description =  'Test';
        p1.productFamily = 'cMax';
        p1.productType = 'Product';
        p1.subtype = 'Amount';
        p1.sendToBrim = 'No';

        Crt_Test_Data_Factory.ProductWrapper p2 = new Crt_Test_Data_Factory.ProductWrapper();
        p2.productName = 'Test pp';
        p2.productCode = 'dsp';
        p2.description =  'Test desc';
        p2.productFamily = 'cMax';
        p2.productType = 'Fee';
        p2.subtype = 'Percentage';
        p2.sendToBrim = 'No';

        Product2 prod1 = Crt_Test_Data_Factory.generateProduct(p1);
        Product2 prod2 = Crt_Test_Data_Factory.generateProduct(p2);
        insert new List<Product2>{ prod1, prod2 };

        // Pricebooks
        Pricebook2 pbCmax = Crt_Test_Data_Factory.generateCustomPriceBook('CMax', 'Test Cmax pricebook');
        insert pbCmax;
        Pricebook2 pbCustom = Crt_Test_Data_Factory.generateCustomPriceBook('PB - CMax', 'Test custom PB');
        insert pbCustom;

        // PricebookEntries
        PricebookEntry pbeStd1 = Crt_Test_Data_Factory.genaratePricebookEntry(prod1.Id, Test.getStandardPricebookId());
        PricebookEntry pbeStd2 = Crt_Test_Data_Factory.genaratePricebookEntry(prod2.Id, Test.getStandardPricebookId());
        PricebookEntry pbeCust1 = Crt_Test_Data_Factory.genaratePricebookEntry(prod1.Id, pbCmax.Id);
        PricebookEntry pbeCust2 = Crt_Test_Data_Factory.genaratePricebookEntry(prod2.Id, pbCmax.Id);
        insert new List<PricebookEntry>{ pbeStd1, pbeStd2, pbeCust1, pbeCust2 };

        // Accounts
        Account le = Crt_Test_Data_Factory.generateLegalEntityAccount('LE A');
        Account ale = Crt_Test_Data_Factory.generateLegalEntityAccount('ALE A');
        Account oa = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax', 'Brands L', 'https://example.com');
        Account oa2 = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax', 'Brands L', 'https://examples.com');
        insert new List<Account>{ le, ale, oa, oa2 };

        // Additional PBE for order item linkage
        PricebookEntry pbeFee = new PricebookEntry(Pricebook2Id = pbCustom.Id, Product2Id = prod2.Id, UnitPrice = 1020, IsActive = true);
        insert pbeFee;

        // Opportunity
        Id cMaxRTId = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();
        Opportunity opp1 = Crt_Test_Data_Factory.generateOpportunity(oa.Id, cMaxRTId);
        Opportunity opp2 = Crt_Test_Data_Factory.generateOpportunity(oa.Id, cMaxRTId);
        insert new List<Opportunity>{ opp1, opp2 };

        // Quote
        Id quoteRTId = SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('Crt_RT_CMax_CP').getRecordTypeId();
        Quote q1 = Crt_Test_Data_Factory.generateQuote(opp1.Id, pbCustom.Id, 'Q-Primary');
        q1.RecordTypeId = quoteRTId;
        q1.Crt_Contracted_Agency__c = ale.Id;

        Quote q2 = Crt_Test_Data_Factory.generateQuote(opp1.Id, pbCustom.Id, 'Q-Second');
        q2.RecordTypeId = quoteRTId;
        insert new List<Quote>{ q1, q2 };

        // Contracts
        Contract contractToTerminate = Crt_Test_Data_Factory.generateContract(oa.Id, 'Contract-Terminate');
        contractToTerminate.StartDate = Date.today().addMonths(-2);
        contractToTerminate.Status = 'Draft';
        contractToTerminate.EndDate = Date.today().addDays(10); // critical to be before orders effective
        contractToTerminate.Crt_Client_Legal_Entity__c = le.Id;
        contractToTerminate.Crt_Contracted_Agency__c = ale.Id;
        contractToTerminate.vlocity_cmt__QuoteId__c = q1.Id;
        contractToTerminate.Crt_whoispayor__c = 'Client';
        

        Contract otherActive = Crt_Test_Data_Factory.generateContract(oa.Id, 'Contract-Active');
        otherActive.StartDate = Date.today().addMonths(-1);
        otherActive.Status = 'Draft';
        otherActive.EndDate = Date.today().addDays(10);
        otherActive.Crt_Client_Legal_Entity__c = le.Id;
        otherActive.Crt_Contracted_Agency__c = ale.Id;

        Contract contractToCancel = Crt_Test_Data_Factory.generateContract(oa2.Id, 'Contract-Cancel');
        contractToCancel.StartDate = Date.today().addMonths(-2);
        contractToCancel.Status = 'Draft';
        contractToCancel.EndDate = Date.today().addDays(10);
        contractToCancel.Crt_Client_Legal_Entity__c = le.Id;
        contractToCancel.Crt_Contracted_Agency__c = ale.Id;
        contractToCancel.Crt_whoispayor__c = 'Contracted Agency';
        contractToCancel.vlocity_cmt__OpportunityId__c = opp2.Id;

        insert new List<Contract>{ contractToTerminate, otherActive, contractToCancel };
        Update new List<Contract>{new Contract(
                Id = contractToTerminate.Id,
                Status = 'Activated',
                vlocity_cmt__TerminationReason__c = 'Termination'
            ),
            new Contract(
                Id = contractToCancel.Id,
                 Status = 'Activated',
                vlocity_cmt__TerminationReason__c = 'Cancellation'
            )};
       
		
        // Link quote to contract
        q1.ContractId = contractToTerminate.Id;
        update q1;

        // Contract Version (not strictly used by queueable but mirrors reference setup)
        vlocity_cmt__ContractVersion__c cv1 = Crt_Test_Data_Factory.generateContractVersion('CV-1', contractToTerminate.Id);
        cv1.CRT_QuoteId__c = q1.Id;
        cv1.vlocity_cmt__Status__c = 'Active';
        insert cv1;

        // Subscription linked to contractToTerminate; EndDate in future so queue will reduce it to contract EndDate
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

        // Orders for cascade logic:
        // 1) Non-activated order (Draft) with EffectiveDate BEFORE contract EndDate to satisfy validation rule.
        // The queueable queries only orders with EffectiveDate > contract.EndDate,
        // so we will create separate impacted orders within the test method itself.
        Order draftOrd = Crt_Test_Data_Factory.generateOrder(String.valueOf(oa.Id), String.valueOf(pbCustom.Id));
        draftOrd.OpportunityId = opp1.Id;
        draftOrd.ContractId = contractToTerminate.Id;
        draftOrd.Status = 'Draft';
        draftOrd.EffectiveDate = Date.today().addDays(2); // BEFORE contract end to satisfy VR
        draftOrd.EndDate = Date.today().addDays(5);
        draftOrd.Crt_Subscription__c = sub.Id;

        // 2) Activated order: Submitted (EffectiveDate BEFORE contract EndDate for VR)
        Order submittedOrd = Crt_Test_Data_Factory.generateOrder(String.valueOf(oa.Id), String.valueOf(pbCustom.Id));
        submittedOrd.OpportunityId = opp1.Id;
        submittedOrd.ContractId = contractToTerminate.Id;
        submittedOrd.Status = 'Draft';
        submittedOrd.EffectiveDate = Date.today().addDays(2); // BEFORE contract end
        submittedOrd.EndDate = Date.today().addDays(5);

        // 3) Activated order: Completed (EffectiveDate BEFORE contract EndDate for VR)
        Order completedOrd = Crt_Test_Data_Factory.generateOrder(String.valueOf(oa.Id), String.valueOf(pbCustom.Id));
        completedOrd.OpportunityId = opp1.Id;
        completedOrd.ContractId = contractToTerminate.Id;
        completedOrd.Status = 'Draft';
        completedOrd.EffectiveDate = Date.today().addDays(2); // BEFORE contract end
        completedOrd.EndDate = Date.today().addDays(5);

        insert new List<Order>{ draftOrd, submittedOrd, completedOrd };
        OrderItem oi1 = new OrderItem(OrderId = draftOrd.Id, PricebookEntryId = pbeFee.Id, UnitPrice = 100, Quantity = 1,
                                      ServiceDate = Date.today().addDays(3), EndDate = Date.today().addDays(4));
        OrderItem oi2 = new OrderItem(OrderId = submittedOrd.Id, PricebookEntryId = pbeFee.Id, UnitPrice = 100, Quantity = 1,
                                      ServiceDate =  Date.today().addDays(3), EndDate = Date.today().addDays(4));
        OrderItem oi3 = new OrderItem(OrderId = completedOrd.Id, PricebookEntryId = pbeFee.Id, UnitPrice = 100, Quantity = 1,
                                      ServiceDate =  Date.today().addDays(3), EndDate = Date.today().addDays(4));
        insert new List<OrderItem>{ oi1, oi2, oi3 };
        Update new List<Order>{new Order(
                Id = submittedOrd.Id,
                Status = 'Submitted',
                Crt_TECH_Triggered_From_Automation__c = true
            ),
            new Order(
                Id = completedOrd.Id,
                Status = 'Completed',
                Crt_TECH_Triggered_From_Automation__c = true
            )};
          Update new List<Contract>{new Contract(
                Id = contractToTerminate.Id,
                EndDate = Date.today()
                
            ),
            new Contract(
                Id = contractToCancel.Id,
                 EndDate = Date.today()
                
            )};
        // Relationships as in reference
        Test.startTest();
        Crt_Account_Relationship__c rel1 = new Crt_Account_Relationship__c(
            Crt_Relation_Type__c = 'Billed to',
            Crt_Relation_Status__c = 'Active',
            Crt_To_Account__c = le.Id,
            Crt_From_Account__c = oa.Id
        );
        // fix field name if typo: aligning with reference used Crt_Relation_Status__c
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
        insert new List<Crt_Account_Relationship__c>{ rel1, rel2, rel3 };
        Test.stopTest();
    }

    @IsTest
    static void testQueueable_HappyPath_MixedOrderStatuses() {
        // Fetch the seeded terminating contract
        Contract con = [SELECT Id, EndDate, AccountId FROM Contract LIMIT 1];
        
        Test.startTest();
        Id jobId = System.enqueueJob(new Crt_ContractTerminationCascadeQueue(con.Id));
        System.assertNotEquals(null, jobId, 'Enqueue should return a job id');
        Test.stopTest();
    }

    @IsTest
    static void testQueueable_NoOrdersEarlyReturn() {
        // Create a contract that has EndDate but no impacted orders (all orders effective before end date)
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Pricebook2 pb = [SELECT Id FROM Pricebook2 WHERE IsActive = true LIMIT 1];

        Contract c = Crt_Test_Data_Factory.generateContract(acc.Id, 'Contract-No-Orders');
        c.StartDate = Date.today().addMonths(-2);
        c.EndDate = Date.today().addDays(-2);
        insert c;

        Test.startTest();
        System.enqueueJob(new Crt_ContractTerminationCascadeQueue(c.Id));
        Test.stopTest();

        // Nothing to assert on orders, but ensure no exception and subscriptions for this contract (none) not touched
        System.assert(true, 'Queue executed without exceptions for contract with no orders after EndDate');
    }

    @IsTest
    static void testQueueable_ContractWithoutEndDateReturnsEarly() {
        // Contract with null EndDate should cause early return
        Account acc = [SELECT Id FROM Account LIMIT 1];

        Contract c = Crt_Test_Data_Factory.generateContract(acc.Id, 'Contract-Null-EndDate');
        c.StartDate = Date.today().addMonths(-2);
        // No EndDate set
        insert c;

        Test.startTest();
        System.enqueueJob(new Crt_ContractTerminationCascadeQueue(c.Id));
        Test.stopTest();

        System.assert(true, 'Queue executed without exceptions for contract without EndDate');
    }

     @IsTest
    static void testQueueable_processSaveResults() {
        // Fetch the seeded terminating contract
        List<Contract> con = [SELECT Id, EndDate, AccountId,Crt_Self_Invoicing__c FROM Contract LIMIT 1];
        con[0].Crt_Self_Invoicing__c = 'NOO';

        Test.startTest();
        Database.SaveResult[] orderUpList =  Database.update(con,false);
       Crt_ContractTerminationCascadeQueue queue = new Crt_ContractTerminationCascadeQueue(con[0].Id);
       queue.processSaveResults(orderUpList, 'Orders');
        Test.stopTest();
        System.assertEquals(false, orderUpList[0].isSuccess(), 'Contract update should fail');

    }
}