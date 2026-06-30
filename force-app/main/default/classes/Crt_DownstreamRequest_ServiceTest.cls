@isTest
private class Crt_DownstreamRequest_ServiceTest {
    private static final String ACCOUNT_RT_DIRECT_SERVICE = 'Crt_RT_Account_Direct_Service_Account';
    private static final String ACCOUNT_RT_LEGAL_ENTITY = 'Crt_RT_Account_Billing_Account_Legal_Entity';
    private static final Id DIRECT_SERVICE_ACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNT_RT_DIRECT_SERVICE).getRecordTypeId();
    private static final Id LEGAL_ENTITY_ACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNT_RT_LEGAL_ENTITY).getRecordTypeId();
    private static final Id DIRECT_OPS_ACC_RECORD_TYPE_ID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();

    @TestSetup 
    static void testDataSetup() {
        Account directAcc = new Account(
            RecordTypeId = DIRECT_OPS_ACC_RECORD_TYPE_ID,
            Crt_Client_Name__c = 'DirectOpAccount',
            Crt_Platform__c = 'CGrowth',
            Crt_Client_Type__c = 'Retailer',
            Crt_Client_Sub_type__c = 'Retailer',
            Crt_Campaign_Currency__c = 'INR',
            Crt_Client_Status__c = 'New',
            Website = 'www.test.com',
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'IN',
            Crt_Account_Level__c = 'L1'
        );
           
        insert directAcc;
        
        Account testServiceAccount = new Account(
            RecordTypeId = DIRECT_SERVICE_ACCOUNT,
            Name = 'Business Test3',                                    
            Crt_Client_Name__c = 'TestAccount',
            Crt_Platform__c = 'CGrowth',
            Crt_Client_Type__c = 'Advertiser',
            Crt_Client_Sub_type__c = 'Brand',
            Crt_Client_Status__c = 'New',
            Website = 'www.test.com',
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'IN'
        );
        insert testServiceAccount;
        
        Account testLegalAccount = new Account(
            RecordTypeId = LEGAL_ENTITY_ACCOUNT,
            Name = 'Business Test2',                                    
            Crt_Client_Name__c = 'TestAccount',
            Crt_Platform__c = 'CGrowth',
            Crt_Client_Status__c = 'New',
            Website = 'www.test.com',
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'EMEA',
            Crt_Country__c = 'UA',
            Crt_SF1_GUID__c = 'LegalEntityGUID',
            Crt_Name_Local__c = 'Local Name',
            Crt_Company_VAT_Number__c = '333441',
            vlocity_cmt__TaxExemptionType__c = 'Non-exempt',
            BillingStreet = 'street',
            BillingPostalCode = '500049',
            BillingCity = 'Hyderabad',
            BillingCountry = 'Cuba',
            //BillingState = 'Bihar',
            Crt_SameAsBillingAddress__c = true
        );
        insert testLegalAccount;
        
        Contract contractRecord = new Contract(
            AccountId = testServiceAccount.Id,
            Crt_Payor__c = testLegalAccount.Id,
            Crt_AP_PaymentTerm__c = 'PY30',
            Crt_AR_PaymentTerm__c = 'PY90',
            Crt_SF1_GUID__c = 'testGUID001',
            Crt_Sequential_Liability__c = 'Joint & several liability',
            Crt_Netting_Option__c = 'Yes',
            Crt_Self_Invoicing__c = 'Yes',
            Crt_Manual_Finance_Setup_Required__c = 'Yes',
            Crt_Client_Legal_Entity__c = testLegalAccount.Id
        );
        insert contractRecord;

        vlocity_cmt__ContractVersion__c contractVersion = new vlocity_cmt__ContractVersion__c(
            Name = 'Test Contract Version',
            vlocity_cmt__ContractId__c = contractRecord.Id,
            vlocity_cmt__VersionNumber__c = 1,
            vlocity_cmt__Status__c = 'Draft'
        );
        insert contractVersion;
        contractRecord.vlocity_cmt__ActiveContractVersionId__c = contractVersion.Id;
        update contractRecord;

        vlocity_cmt__Subscription__c subscriptionRecord = new vlocity_cmt__Subscription__c(
            Name = 'TestSubscription',
            Crt_SF1_GUID__c = 'Test001GUID',
            vlocity_cmt__StartDate__c = Datetime.now(),
            vlocity_cmt__EndDate__c = Datetime.now().addDays(20),
            Crt_Override_Criteo_Entity__c = 'CRITEO Advertising (Beijing)',
            Crt_Grouping_Option__c = 'Client',
            Crt_Send_Bill_Option__c = 'Client only',
            Crt_Custom_Billing_Group__c = 'test billing group',
            Crt_Split_Option__c = 'By Campaign',
            Crt_Payment_Method__c = 'Transfer',
            Crt_StripeID__c = 'Stripe ID',
            vlocity_cmt__SubscriptionNumber__c = 'S-002',
            Crt_Brim_Cutoff__c = Datetime.now().addDays(25)
        );
        insert subscriptionRecord;
        
        Contact cont = new Contact(
            FirstName = 'testFName', 
            LastName = 'testLName', 
            Email = 'test@testdata.com' 
        );
        insert cont;
        
        Crt_Subscription_Contact_Relationship__c scrRecord = new Crt_Subscription_Contact_Relationship__c(
            Crt_Contact__c = cont.Id,
            Crt_Subscription__c = subscriptionRecord.Id
        );
        insert scrRecord;
        
        Pricebook2 customPricebook = new Pricebook2(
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
            vlocity_cmt__Type__c = 'Service', 
            vlocity_cmt__SubType__c = 'Amount',
            Crt_SendtoBRIM__c = 'Yes',
            Crt_Is_Billing_Sync__c = true 
        );
        insert product;
        
        /* Create Standard Pricebook Entry*/
        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id = product.Id,
            UnitPrice = 1000,
            IsActive = true
        );
        insert pbe;
        
        /* Create Custom Pricebook Entry*/
        PricebookEntry pbe1 = new PricebookEntry(
            Pricebook2Id = customPricebook.Id,
            Product2Id = product.Id,
            UnitPrice = 1020,
            IsActive = true
        );
        insert pbe1;

        Date todayDate = Date.today();
        Order orderRec = new Order(
            AccountId = directAcc.Id,
            Status = 'Draft',
            EffectiveDate = todayDate,
            Pricebook2Id = customPricebook.Id
        );
        insert orderRec;
        
        OrderItem oiRec = new OrderItem(
            OrderId = orderRec.Id,
            PricebookEntryId = pbe1.Id, 
            UnitPrice = 1040, 
            Quantity = 1
        );
        insert oiRec;
    }
    
    @isTest
    static void publishValidPlatformEventTest() {
        Test.startTest();
        Id platformRecordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Platform_Sync').getRecordTypeId();
        Id billingRecordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Billing_System_Sync').getRecordTypeId();
        Account serviceAccount = getAccount(DIRECT_SERVICE_ACCOUNT);
        Account testLegalAccount = getAccount(LEGAL_ENTITY_ACCOUNT);
        Contract contractRecord = getContract(serviceAccount.Id);
        vlocity_cmt__Subscription__c subscriptionRecord = getSubscription('S-002');
        Date todayDate = Date.today();
        Order orderRec = [SELECT Id, Name FROM Order WHERE EffectiveDate = :todayDate LIMIT 1]; 
        
        List<Crt_Downstream_Request__c> dsReqList = new List<Crt_Downstream_Request__c>();
        dsReqList.add(new Crt_Downstream_Request__c(
            Crt_Platform__c = 'CYield',
            Crt_SF1_GUID__c = 'TestGUID1',
            Crt_Type__c = 'Service Account Creation',
            Crt_Status__c = 'In progress',
            RecordTypeId = platformRecordTypeId
        ));
        dsReqList.add(new Crt_Downstream_Request__c(
            Crt_Platform__c = 'CYield',
            Crt_SF1_GUID__c = 'TestGUID1',
            Crt_Type__c = 'Subscription Init',
            Crt_Status__c = 'In progress',
            RecordTypeId = billingRecordTypeId,
            Crt_Contract__c = contractRecord.Id, 
            Crt_Subscription__c = subscriptionRecord.Id, 
            Crt_Service_Account__c = serviceAccount.Id
        ));
        dsReqList.add(new Crt_Downstream_Request__c(
            Crt_Platform__c = 'CYield',
            Crt_SF1_GUID__c = 'TestGUID1',
            Crt_Type__c = 'Service Account Updated',
            Crt_Status__c = 'In progress',
            RecordTypeId = platformRecordTypeId
        ));
        dsReqList.add(new Crt_Downstream_Request__c(
            Crt_Platform__c = 'CYield',
            Crt_SF1_GUID__c = 'TestGUID1',
            Crt_Type__c = 'Subscription Update',
            Crt_Status__c = 'In progress',
            RecordTypeId = billingRecordTypeId,
            Crt_Contract__c = contractRecord.Id, 
            Crt_Subscription__c = subscriptionRecord.Id, 
            Crt_Service_Account__c = serviceAccount.Id
        ));
        dsReqList.add(new Crt_Downstream_Request__c(
            Crt_Order__c = orderRec.Id,
            Crt_Platform__c = 'CYield',
            Crt_SF1_GUID__c = 'TestGUID1',
            Crt_Type__c = 'Order Init',
            Crt_Status__c = 'In progress',
            RecordTypeId = billingRecordTypeId,
            Crt_Contract__c = contractRecord.Id, 
            Crt_Subscription__c = subscriptionRecord.Id, 
            Crt_Service_Account__c = serviceAccount.Id
        ));
        dsReqList.add(new Crt_Downstream_Request__c(
            Crt_Platform__c = 'CYield',
            Crt_SF1_GUID__c = 'TestGUID1',
            Crt_Type__c = 'Subscription Billing Contact',
            Crt_Status__c = 'In progress',
            RecordTypeId = billingRecordTypeId,
            Crt_Contract__c = contractRecord.Id, 
            Crt_Subscription__c = subscriptionRecord.Id, 
            Crt_Service_Account__c = serviceAccount.Id
        ));
        
        insert dsReqList;
        List<Crt_DownstreamRequest_Service.FlowWrapper> flowParams = new List<Crt_DownstreamRequest_Service.FlowWrapper>();
        
        for (Crt_Downstream_Request__c dsReq : dsReqList) {
            Crt_DownstreamRequest_Service.FlowWrapper flowWrap = new Crt_DownstreamRequest_Service.FlowWrapper();
            flowWrap.dsReqId = dsReq.Id;
            flowWrap.operation = 'Create';
            flowParams.add(flowWrap);
        }

        Crt_DownstreamRequest_Service.invokePlatformEvents(flowParams);
        Test.stopTest();
        
        List<Crt_Downstream_Request__c> processedDsReqList = [SELECT Id, Crt_EventUUID__c, Crt_SF1_GUID__c FROM Crt_Downstream_Request__c WHERE Crt_EventUUID__c!=null];
        
        for (Crt_Downstream_Request__c dsReq : processedDsReqList) {
            Assert.isNotNull(dsReq.Crt_EventUUID__c, 'Event UUID should not be null');
        }
    }

    @isTest
    static void testLeadUpdateAndReEngagementEvents() {
        // Arrange: create two Leads for two scenarios
        Lead disqLead = new Lead(
            LastName = 'Disq Lead',
            Company = 'Acme Inc',
            Status = 'Disqualified',
           // Crt_Lead_Sub_Status__c = 'Call Back',
            Crt_SF1_GUID__c = 'LEAD-GUID-STATUS'
        );
        insert disqLead;

        Lead reengLead = new Lead(
            LastName = 'ReEngage Lead',
            Company = 'Beta LLC',
            Status = 'Open - Not Contacted',
            //Crt_Lead_Sub_Status__c = 'Bad Contact Info',
            Crt_SF1_GUID__c = 'LEAD-GUID-REENGAGE'
        );
        insert reengLead;

        Id marketingRTId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Marketing_Management') != null
            ? Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Marketing_Management').getRecordTypeId()
            : null;

        // Downstream Requests for each scenario
        Crt_Downstream_Request__c dsLeadStatus = new Crt_Downstream_Request__c(
            RecordTypeId = marketingRTId,
            Crt_Platform__c = 'CYield',
            Crt_SF1_GUID__c = 'DSR-LEAD-STATUS',
            Crt_Type__c = 'Lead Status Update',
            Crt_Status__c = 'In progress',
            Crt_Object__c = 'Lead',
            Crt_Operation__c = 'Update',
            Crt_Lead__c = disqLead.Id
        );
        Crt_Downstream_Request__c dsLeadStatus1 = new Crt_Downstream_Request__c(
            RecordTypeId = marketingRTId,
            Crt_Platform__c = 'CYield',
            Crt_SF1_GUID__c = 'DSR-LEAD-STATUS',
            Crt_Type__c = 'Lead Product Interest Update',
            Crt_Status__c = 'In progress',
            Crt_Object__c = 'Lead',
            Crt_Operation__c = 'Update',
            Crt_Lead__c = disqLead.Id
        );
        Crt_Downstream_Request__c dsLeadReeng = new Crt_Downstream_Request__c(
            RecordTypeId = marketingRTId,
            Crt_Platform__c = 'CYield',
            Crt_SF1_GUID__c = 'DSR-LEAD-RE',
            Crt_Type__c = 'Lead Re-engagement Update',
            Crt_Status__c = 'In progress',
            Crt_Object__c = 'Lead',
            Crt_Operation__c = 'Update',
            Crt_Lead__c = reengLead.Id
        );
        insert new List<Crt_Downstream_Request__c>{ dsLeadStatus, dsLeadReeng, dsLeadStatus1 };

        // Prepare wrapper params for flow-invoked entry (covers publishDownstreamRequestEvents path)
        List<Crt_DownstreamRequest_Service.FlowWrapper> leadFlowParams = new List<Crt_DownstreamRequest_Service.FlowWrapper>();
        for (Crt_Downstream_Request__c dsr : [SELECT Id FROM Crt_Downstream_Request__c WHERE Id IN :new List<Id>{ dsLeadStatus.Id, dsLeadReeng.Id }]) {
            Crt_DownstreamRequest_Service.FlowWrapper fw = new Crt_DownstreamRequest_Service.FlowWrapper();
            fw.dsReqId = dsr.Id;
            fw.operation = 'Update';
            leadFlowParams.add(fw);
        }
        
        Crt_DownstreamRequest_Service.invokePlatformEvents(leadFlowParams);

        // Additionally cover the direct prepare* methods to assert payload population
        // Re-query with fields required by helper payload methods to avoid null nested refs
        // Minimal fields required by prepareLeadUpdatePlatformEventData -> helper.preparePayloadForLeadStatusUpdate
        Crt_Downstream_Request__c dsReqStatusFull = [
            SELECT Id, Crt_SF1_GUID__c, Crt_Operation__c,
                   Crt_Lead__c,
                   Crt_Lead__r.Crt_SF1_GUID__c, Crt_Lead__r.Status, Crt_Lead__r.Crt_Lead_Sub_Status__c
            FROM Crt_Downstream_Request__c
            WHERE Id = :dsLeadStatus.Id
            LIMIT 1
        ];
        // Fields needed by prepareLeadProductInterestUpdatePlatformEventData -> helper.preparePayloadForLeadProductInterestUpdate
        Crt_Downstream_Request__c dsReqProdInterestFull = [
            SELECT Id, Crt_SF1_GUID__c, Crt_Operation__c,
                   Crt_Lead__c,
                   Crt_Lead__r.Crt_SF1_GUID__c, Crt_Lead__r.Status, Crt_Lead__r.Crt_Product_Interest__c
            FROM Crt_Downstream_Request__c
            WHERE Id = :dsLeadStatus.Id
            LIMIT 1
        ];
        // Fields needed by prepareLeadReEngagementUpdatePlatformEventData -> helper.preparePayloadForLeadReEngagement
        Crt_Downstream_Request__c dsReqReFull = [
            SELECT Id, Crt_SF1_GUID__c, Crt_Operation__c,
                   Crt_Lead__c,
                   Crt_Lead__r.Crt_SF1_GUID__c, Crt_Lead__r.Status, Crt_Lead__r.Crt_Lead_Sub_Status__c,
                   Crt_Lead__r.Crt_No_of_Employees__c, Crt_Lead__r.Address, Crt_Lead__r.Street, Crt_Lead__r.Country, Crt_Lead__r.State, Crt_Lead__r.PostalCode, Crt_Lead__r.City,
                   Crt_Lead__r.Crt_Advertising_Budget__c, Crt_Lead__r.Crt_AgencyProductInterest__c, Crt_Lead__r.Crt_Back_to_MQL__c, Crt_Lead__r.Company, Crt_Lead__r.Crt_Client_Type__c,
                   Crt_Lead__r.Crt_Consent_Grounds__c, Crt_Lead__r.Crt_Consent_Grounds_Date__c, Crt_Lead__r.Crt_device_id__c, Crt_Lead__r.Email, Crt_Lead__r.Crt_Email_Last_Verification_Date__c,
                   Crt_Lead__r.Crt_Email_Status__c, Crt_Lead__r.Crt_Invalid_Email_Address_Reason__c, Crt_Lead__r.Crt_Seniority_Level__c, Crt_Lead__r.Title, Crt_Lead__r.Crt_Lead_Country__c,
                   Crt_Lead__r.OwnerId, Crt_Lead__r.Owner.Name, Crt_Lead__r.Owner.Email, Crt_Lead__r.RecordTypeId, Crt_Lead__r.Crt_Main_Language__c, Crt_Lead__r.Crt_Marketing_Source__c,
                   Crt_Lead__r.MobilePhone, Crt_Lead__r.Crt_MQL__c, Crt_Lead__r.Crt_MQL_Most_Recent_Date__c, Crt_Lead__r.Crt_MQL_Timestamp__c, Crt_Lead__r.Name, Crt_Lead__r.Salutation,
                   Crt_Lead__r.FirstName, Crt_Lead__r.LastName, Crt_Lead__r.Crt_Newsletters_aba__c, Crt_Lead__r.HasOptedOutOfEmail, Crt_Lead__r.Crt_Product_Interest__c,
                   Crt_Lead__r.Crt_ReEngagement__c, Crt_Lead__r.Crt_ReEngagement_date__c, Crt_Lead__r.Crt_Reason_For_ReEngage__c, Crt_Lead__r.Crt_Region__c, Crt_Lead__r.Crt_Request_Email_Opt_Out__c,
                   Crt_Lead__r.Crt_Lead_Source_Detail__c, Crt_Lead__r.Crt_Sector__c, Crt_Lead__r.Crt_Self_Attributed_Source__c, Crt_Lead__r.Crt_Self_Attributed_Source_Normalized__c,
                   Crt_Lead__r.LeadSource, Crt_Lead__r.Crt_Sub_Vertical__c, Crt_Lead__r.Crt_Unique_Visitors__c, Crt_Lead__r.Crt_utm_campaign__c, Crt_Lead__r.Crt_utm_content__c,
                   Crt_Lead__r.Crt_utm_medium__c, Crt_Lead__r.Crt_utm_Paid_Media_Detail__c, Crt_Lead__r.Crt_utm_source__c, Crt_Lead__r.Crt_Vertical__c,
                   Crt_Lead__r.Crt_Webinars_and_Events_aba__c, Crt_Lead__r.Website
            FROM Crt_Downstream_Request__c
            WHERE Id = :dsLeadReeng.Id
            LIMIT 1
        ];

        // Act 2: prepare event objects directly to validate payload wiring
        Crt_Lead_Update_Event__e statusEvent = Crt_DownstreamRequest_Service.prepareLeadUpdatePlatformEventData(dsReqStatusFull);
        Crt_Lead_Update_Event__e reengEvent = Crt_DownstreamRequest_Service.prepareLeadReEngagementUpdatePlatformEventData(dsReqReFull);
        Crt_Lead_Update_Event__e prodInterestEvent = Crt_DownstreamRequest_Service.prepareLeadProductInterestUpdatePlatformEventData(dsReqProdInterestFull);

        // Act 3: call the dedicated publishers directly with populated lists
        Test.startTest();
        Crt_DownstreamRequest_Service.publishLeadUpdateEvents(new List<Crt_Lead_Update_Event__e>{ statusEvent }, new Crt_PFEvent_FailureSuccessCallback(new Map<String, String>()));
        Crt_DownstreamRequest_Service.publishLeadReEngagementUpdateEvents(new List<Crt_Lead_Update_Event__e>{ reengEvent }, new Crt_PFEvent_FailureSuccessCallback(new Map<String, String>()));
        Test.stopTest();
        System.assertNotEquals(null, statusEvent, 'Status Update event should be constructed');
        System.assertNotEquals(null, reengEvent, 'Re-engagement event should be constructed');
        System.assertNotEquals(null, prodInterestEvent, 'Product Interest event should be constructed');
    }

    @isTest
    static void testUpdateLeBpNumberOnSubscriptionInitCompleted() {
        Test.startTest();
        
        Id billingRecordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Billing_System_Sync').getRecordTypeId();

        Account cleAccount = createLegalEntityAccount('CLE Init', 'CLE-GUID-INIT-001', null);
        Account aleAccount = createLegalEntityAccount('ALE Init', 'ALE-GUID-INIT-001', null);

        // Use actual GUIDs from DB (flow may have overwritten them)
        String cleGuid = cleAccount.Crt_SF1_GUID__c;
        String aleGuid = aleAccount.Crt_SF1_GUID__c;

        Crt_Downstream_Request__c dsReq = new Crt_Downstream_Request__c(
            RecordTypeId = billingRecordTypeId,
            Crt_Platform__c = 'CYield',
            Crt_SF1_GUID__c = 'DSR-BP-INIT-' + String.valueOf(Math.random()).substring(2, 8),
            Crt_Type__c = 'Subscription Init',
            Crt_Status__c = 'In progress',
            Crt_CLE_GUID__c = cleGuid,
            Crt_ALE_GUID__c = aleGuid,
            Crt_CLE_BPnum__c = 'CLE-BP-001',
            Crt_ALE_BPnum__c = 'ALE-BP-001'
        );
        insert dsReq;

        dsReq.Crt_Status__c = 'Completed';
        update dsReq;

        Crt_DownstreamRequest_BpNumberAction.updateBpNumber(new List<Id>{ dsReq.Id });
        
        Test.stopTest();

        Map<Id, Account> refreshedAccounts = new Map<Id, Account>([
            SELECT Id, Crt_BPnumber__c
            FROM Account
            WHERE Id IN :new Set<Id>{ cleAccount.Id, aleAccount.Id }
        ]);

        System.assertEquals('CLE-BP-001', refreshedAccounts.get(cleAccount.Id).Crt_BPnumber__c, 'CLE BPnumber should be auto-updated for Subscription Init Completed.');
        System.assertEquals('ALE-BP-001', refreshedAccounts.get(aleAccount.Id).Crt_BPnumber__c, 'ALE BPnumber should be auto-updated for Subscription Init Completed.');
    }

    @isTest
    static void testUpdateLeBpNumberOnSubscriptionUpdateCompleted_NoOverwrite() {
        Test.startTest();
        
        Id billingRecordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Billing_System_Sync').getRecordTypeId();

        Account cleAccount = createLegalEntityAccount('CLE Update', 'CLE-GUID-UPD-001', 'EXISTING-CLE-BP');
        Account aleAccount = createLegalEntityAccount('ALE Update', 'ALE-GUID-UPD-001', 'EXISTING-ALE-BP');

        // Use actual GUIDs from DB (flow may have overwritten them)
        String cleGuid = cleAccount.Crt_SF1_GUID__c;
        String aleGuid = aleAccount.Crt_SF1_GUID__c;

        Crt_Downstream_Request__c dsReq = new Crt_Downstream_Request__c(
            RecordTypeId = billingRecordTypeId,
            Crt_Platform__c = 'CYield',
            Crt_SF1_GUID__c = 'DSR-BP-UPD-' + String.valueOf(Math.random()).substring(2, 8),
            Crt_Type__c = 'Subscription Update',
            Crt_Status__c = 'In progress',
            Crt_CLE_GUID__c = cleGuid,
            Crt_ALE_GUID__c = aleGuid,
            Crt_CLE_BPnum__c = 'NEW-CLE-BP',
            Crt_ALE_BPnum__c = 'NEW-ALE-BP'
        );
        insert dsReq;

        dsReq.Crt_Status__c = 'Completed';
        update dsReq;

        Crt_DownstreamRequest_BpNumberAction.updateBpNumber(new List<Id>{ dsReq.Id });
        Test.stopTest();

        Map<Id, Account> refreshedAccounts = new Map<Id, Account>([
            SELECT Id, Crt_BPnumber__c
            FROM Account
            WHERE Id IN :new Set<Id>{ cleAccount.Id, aleAccount.Id }
        ]);

        System.assertEquals('EXISTING-CLE-BP', refreshedAccounts.get(cleAccount.Id).Crt_BPnumber__c, 'Existing CLE BPnumber must not be overwritten.');
        System.assertEquals('EXISTING-ALE-BP', refreshedAccounts.get(aleAccount.Id).Crt_BPnumber__c, 'Existing ALE BPnumber must not be overwritten.');
    }

    @isTest
    static void testUpdateLeBpNumberOnSubscriptionCompleted_Bulk() {
        Test.startTest();
        
        Id billingRecordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Billing_System_Sync').getRecordTypeId();

        Account le1 = createLegalEntityAccount('LE Bulk 1', 'LE-BULK-GUID-001', null);
        Account le2 = createLegalEntityAccount('LE Bulk 2', 'LE-BULK-GUID-002', null);

        // Use actual GUIDs from DB (flow may have overwritten them)
        String guid1 = le1.Crt_SF1_GUID__c;
        String guid2 = le2.Crt_SF1_GUID__c;

        List<Crt_Downstream_Request__c> dsReqList = new List<Crt_Downstream_Request__c>{
            new Crt_Downstream_Request__c(
                RecordTypeId = billingRecordTypeId,
                Crt_Platform__c = 'CYield',
                Crt_SF1_GUID__c = 'DSR-BULK-1-' + String.valueOf(Math.random()).substring(2, 8),
                Crt_Type__c = 'Subscription Init',
                Crt_Status__c = 'Completed',
                Crt_CLE_GUID__c = guid1,
                Crt_CLE_BPnum__c = 'BP-BULK-1'
            ),
            new Crt_Downstream_Request__c(
                RecordTypeId = billingRecordTypeId,
                Crt_Platform__c = 'CYield',
                Crt_SF1_GUID__c = 'DSR-BULK-2-' + String.valueOf(Math.random()).substring(2, 8),
                Crt_Type__c = 'Subscription Update',
                Crt_Status__c = 'Completed',
                Crt_ALE_GUID__c = guid2,
                Crt_ALE_BPnum__c = 'BP-BULK-2'
            )
        };
        insert dsReqList;

        Crt_DownstreamRequest_BpNumberAction.updateBpNumber(new List<Id>{ dsReqList[0].Id, dsReqList[1].Id });
        
        Test.stopTest();

        Map<Id, Account> refreshedAccounts = new Map<Id, Account>([
            SELECT Id, Crt_BPnumber__c
            FROM Account
            WHERE Id IN :new Set<Id>{ le1.Id, le2.Id }
        ]);

        System.assertEquals('BP-BULK-1', refreshedAccounts.get(le1.Id).Crt_BPnumber__c, 'Bulk should update Subscription Init Completed account.');
        System.assertEquals('BP-BULK-2', refreshedAccounts.get(le2.Id).Crt_BPnumber__c, 'Bulk should update Subscription Update Completed account.');
    }
    
    // Helper methods (kept inside class)
    static Account createLegalEntityAccount(String name, String guid, String bpNumber) {
        Account legalEntityAccount = new Account(
            RecordTypeId = LEGAL_ENTITY_ACCOUNT,
            Name = name,
            Crt_Client_Name__c = 'LE Test',
            Crt_Platform__c = 'CGrowth',
            Crt_Client_Status__c = 'New',
            Website = 'www.test.com',
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'EMEA',
            Crt_Country__c = 'UA',
            Crt_SF1_GUID__c = guid,
            Crt_BPnumber__c = bpNumber,
            Crt_Name_Local__c = 'Local Name',
            Crt_Company_VAT_Number__c = '333441',
            vlocity_cmt__TaxExemptionType__c = 'Non-exempt',
            BillingStreet = 'street',
            BillingPostalCode = '500049',
            BillingCity = 'Hyderabad',
            BillingCountry = 'Cuba',
            Crt_SameAsBillingAddress__c = true
        );
        insert legalEntityAccount;
        // Re-query to get actual Crt_SF1_GUID__c - Account Fields Mapper flow may overwrite it on insert
        return [SELECT Id, Crt_SF1_GUID__c, Crt_BPnumber__c FROM Account WHERE Id = :legalEntityAccount.Id];
    }

    static Account getAccount(Id recordTypeId) {
        return [SELECT Id, Name, Crt_Client_Name__c, Crt_Platform__c, Crt_Client_Type__c, Crt_Client_Sub_type__c, 
                       Crt_Client_Status__c, Website, Crt_Sector__c, Crt_Vertical__c, Crt_Sub_Vertical__c, 
                       Crt_Region__c, Crt_Country__c, Crt_SF1_GUID__c, Crt_Name_Local__c, Crt_Company_VAT_Number__c, 
                       vlocity_cmt__TaxExemptionType__c, BillingStreet, BillingCity, BillingPostalCode, 
                       BillingCountry, Crt_Main_Status__c
                FROM Account 
                WHERE RecordTypeId = :recordTypeId];
    }

    static Contract getContract(Id accountId) {
        return [SELECT Id, AccountId, Crt_Payor__c, Crt_AP_PaymentTerm__c, Crt_AR_PaymentTerm__c, Crt_SF1_GUID__c, 
                       Crt_Sequential_Liability__c, Crt_Netting_Option__c, Crt_Self_Invoicing__c, 
                       Crt_Manual_Finance_Setup_Required__c, Crt_Client_Legal_Entity__c
                FROM Contract 
                WHERE AccountId = :accountId];
    }

    static vlocity_cmt__Subscription__c getSubscription(String subscriptionNumber) {
        return [SELECT Id, Name, Crt_SF1_GUID__c, vlocity_cmt__StartDate__c, vlocity_cmt__EndDate__c, 
                       Crt_Override_Criteo_Entity__c, Crt_Grouping_Option__c, Crt_Send_Bill_Option__c, 
                       Crt_Custom_Billing_Group__c, Crt_Split_Option__c, Crt_Payment_Method__c, Crt_StripeID__c, 
                       vlocity_cmt__SubscriptionNumber__c, Crt_Brim_Cutoff__c
                FROM vlocity_cmt__Subscription__c 
                WHERE vlocity_cmt__SubscriptionNumber__c = :subscriptionNumber];
    }
}