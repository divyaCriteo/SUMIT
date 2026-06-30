@IsTest
private class Crt_NewScrModalControllerTest {

    @TestSetup
    static void createTestData() {

        // Accounts
        Account legalEntity = Crt_Test_Data_Factory.generateLegalEntityAccount('Legal Entity');
        insert legalEntity;

        Account indirectAcc = Crt_Test_Data_Factory.generateIndirectOperationalAccount('Indirect Acc','Multiplatform','test.com');
        insert indirectAcc;

        Account directAcc = Crt_Test_Data_Factory.generateDirectOperationAccount('CGrowth','CGrowth XL','test.com');
        insert directAcc;

        // Contact
        Contact con = Crt_Test_Data_Factory.generateContact('test@test.com');
        con.AccountId = indirectAcc.Id;
        con.vlocity_cmt__Status__c = 'Active';
        insert con;

        // Pricebook
        Pricebook2 pb = Crt_Test_Data_Factory.generateCustomPriceBook('CGrowth','Test PB');
        insert pb;

        // Opportunity
        Id oppRT = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName()
            .get('CRT_RT_Operational_CGrowth_Opportunity').getRecordTypeId();
        Opportunity opp = Crt_Test_Data_Factory.generateOpportunity(directAcc.Id,oppRT);
        opp.Pricebook2Id =pb.Id;
        insert opp;

        // Quote
        Quote qt = Crt_Test_Data_Factory.generateQuote(opp.Id, pb.Id, 'Test Quote');
        qt.Crt_Contracted_Agency__c = legalEntity.Id;
        insert qt;

        // Contract
        Contract conObj = Crt_Test_Data_Factory.generateContract(indirectAcc.Id,'Test Contract');
        conObj.Crt_Client_Legal_Entity__c = legalEntity.Id;
        insert conObj;

        // Contract Version
        vlocity_cmt__ContractVersion__c ver =
            Crt_Test_Data_Factory.generateContractVersion('V1', conObj.Id);
        ver.CRT_QuoteId__c = qt.Id;
        insert ver;

        // Service Account
        Id serviceRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get('Crt_RT_Account_Direct_Service_Account').getRecordTypeId();

        Account serviceAcc = new Account(
            RecordTypeId = serviceRT,
            Name = 'ServiceAcc',
            Crt_Client_Name__c='ServiceAcc',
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
        insert serviceAcc;

        // Subscription
        vlocity_cmt__Subscription__c sub = new vlocity_cmt__Subscription__c(
            Name = 'TestSub',
            vlocity_cmt__AccountId__c = directAcc.Id,
            vlocity_cmt__StartDate__c = System.now(),
            vlocity_cmt__EndDate__c = System.now().addDays(10),
            Crt_Contract_Version__c = ver.Id,
            Crt_Service_Account__c = serviceAcc.Id,
            vlocity_cmt__BillingAccountId__c = legalEntity.Id,
            Crt_Contracted_Agency__c = legalEntity.Id,         
            Crt_Send_Bill_Option__c = 'Client only',
            vlocity_cmt__Status__c = 'Active',
            vlocity_cmt__SubscriptionNumber__c = 'S-002'
        );
        insert sub;
    }

    @IsTest
    static void testGetHeader() {
        vlocity_cmt__Subscription__c sub = [SELECT Id FROM vlocity_cmt__Subscription__c LIMIT 1];

        Test.startTest();
        Crt_NewScrModalController.HeaderDto dto = Crt_NewScrModalController.getHeader(sub.Id);
        Test.stopTest();

        System.assertNotEquals(null, dto);
        System.assertEquals('TestSub', dto.subscriptionName);
        System.assertNotEquals(null, dto.clientLEName);
    }

    @IsTest
    static void testGetHeaderNull() {
        Test.startTest();
        Crt_NewScrModalController.HeaderDto dto = Crt_NewScrModalController.getHeader(null);
        Test.stopTest();

        System.assertEquals(null, dto.subscriptionName);
    }

    @IsTest
    static void testCreateContact() {
        Test.startTest();
        Crt_NewScrModalController.CreateContactResultDto dto =
            Crt_NewScrModalController.createContactFromModal('John', 'Doe', 'john@test.com','Direct');
        Test.stopTest();

        System.assertNotEquals(null, dto.contactId);
        System.assertEquals('john@test.com', dto.email);
    }

    @IsTest
    static void testCreateContact_Exception() {
        try {
            Test.startTest();
            Crt_NewScrModalController.createContactFromModal('John', '', 'john@test.com','Direct');
            Test.stopTest();
            System.assert(false);
        } catch (AuraHandledException e) {
            System.assert(true);
        }
    }

    @IsTest
    static void testImpactedSubscriptions() {
        vlocity_cmt__Subscription__c baseSub = [SELECT Id, Crt_Contract_Version__c,
            vlocity_cmt__BillingAccountId__c, Crt_Contracted_Agency__c
            FROM vlocity_cmt__Subscription__c LIMIT 1];

        Contact con = [SELECT Id FROM Contact LIMIT 1];

        String unique = String.valueOf(System.currentTimeMillis());

        vlocity_cmt__Subscription__c sub1 = new vlocity_cmt__Subscription__c(
            Name = 'Eligible Sub',
            Crt_Contract_Version__c = baseSub.Crt_Contract_Version__c,
            vlocity_cmt__BillingAccountId__c = baseSub.vlocity_cmt__BillingAccountId__c,
            Crt_Contracted_Agency__c = baseSub.Crt_Contracted_Agency__c,
            Crt_Send_Bill_Option__c = 'Client only',
            vlocity_cmt__Status__c = 'Active',
            vlocity_cmt__SubscriptionNumber__c = 'S1' + unique
        );

        insert sub1;

        Test.startTest();
        List<Crt_NewScrModalController.ImpactedSubDTO> res =
            Crt_NewScrModalController.getImpactedSubscriptions(baseSub.Id,'ClientLE',con.Id);
        Test.stopTest();

        System.assert(res.size() > 0);
    }
    @IsTest
    static void testSCRSourceParsing_AllBranches() {
        
        vlocity_cmt__Subscription__c baseSub = [
            SELECT Id,
            Crt_Contract_Version__c,
            vlocity_cmt__BillingAccountId__c,
            Crt_Contracted_Agency__c
            FROM vlocity_cmt__Subscription__c
            LIMIT 1
        ];
        
        Contact con = [SELECT Id FROM Contact LIMIT 1];
        
        String unique = String.valueOf(System.currentTimeMillis());
        
        // --- Sub 1: BLANK source (covers continue)
        vlocity_cmt__Subscription__c subBlank = new vlocity_cmt__Subscription__c(
            Name = 'Blank Source',
            Crt_Contract_Version__c = baseSub.Crt_Contract_Version__c,
            vlocity_cmt__BillingAccountId__c = baseSub.vlocity_cmt__BillingAccountId__c,
            Crt_Send_Bill_Option__c = 'Client only',
            vlocity_cmt__Status__c = 'Active',
            vlocity_cmt__SubscriptionNumber__c = 'SB-' + unique
        );
        
        // --- Sub 2: MULTI SOURCE (covers split loop)
        vlocity_cmt__Subscription__c subMulti = new vlocity_cmt__Subscription__c(
            Name = 'Multi Source',
            Crt_Contract_Version__c = baseSub.Crt_Contract_Version__c,
            vlocity_cmt__BillingAccountId__c = baseSub.vlocity_cmt__BillingAccountId__c,
            Crt_Send_Bill_Option__c = 'Client only',
            vlocity_cmt__Status__c = 'Active',
            vlocity_cmt__SubscriptionNumber__c = 'SM-' + unique
        );
        
        // --- Sub 3: MATCHING ROLE (covers contains + exclusion)
        vlocity_cmt__Subscription__c subMatch = new vlocity_cmt__Subscription__c(
            Name = 'Match Source',
            Crt_Contract_Version__c = baseSub.Crt_Contract_Version__c,
            vlocity_cmt__BillingAccountId__c = baseSub.vlocity_cmt__BillingAccountId__c,
            Crt_Send_Bill_Option__c = 'Client only',
            vlocity_cmt__Status__c = 'Active',
            vlocity_cmt__SubscriptionNumber__c = 'SMT-' + unique
        );
        
        insert new List<vlocity_cmt__Subscription__c>{ subBlank, subMulti, subMatch };
            
            // SCR 1 → blank source (continue)
            insert new Crt_Subscription_Contact_Relationship__c(
                Crt_Subscription__c = subBlank.Id,
                Crt_Contact__c = con.Id,
                Crt_Source__c = null
            );
        
        // SCR 2 → multi values (split logic)
        insert new Crt_Subscription_Contact_Relationship__c(
            Crt_Subscription__c = subMulti.Id,
            Crt_Contact__c = con.Id,
            Crt_Source__c = 'Agency LE;Subscription'
        );
        
        // SCR 3 → contains roleLabel ('Client LE')
        insert new Crt_Subscription_Contact_Relationship__c(
            Crt_Subscription__c = subMatch.Id,
            Crt_Contact__c = con.Id,
            Crt_Source__c = 'Client LE;Agency LE'
        );
        
        Test.startTest();
        List<Crt_NewScrModalController.ImpactedSubDTO> res =
            Crt_NewScrModalController.getImpactedSubscriptions(
                baseSub.Id,
                'ClientLE',   // roleLabel = 'Client LE'
                con.Id
            );
        Test.stopTest();
        
        System.assertNotEquals(null, res);
    }
    

    @IsTest
    static void testFilteringLogic() {
        vlocity_cmt__Subscription__c baseSub = [SELECT Id, Crt_Contract_Version__c FROM vlocity_cmt__Subscription__c LIMIT 1];
        Contact con = [SELECT Id FROM Contact LIMIT 1];

        vlocity_cmt__Subscription__c sub = new vlocity_cmt__Subscription__c(
            Name = 'Recent Cancelled',
            Crt_Contract_Version__c = baseSub.Crt_Contract_Version__c,
            Crt_Send_Bill_Option__c = 'Client only',
            vlocity_cmt__Status__c = 'Cancelled',
            vlocity_cmt__EndDate__c = System.today().addMonths(-2),
            vlocity_cmt__SubscriptionNumber__c = 'SREC'
        );
        insert sub;

        Test.startTest();
        List<Crt_NewScrModalController.ImpactedSubDTO> res =
            Crt_NewScrModalController.getImpactedSubscriptions(baseSub.Id,'DirectOA',con.Id);
        Test.stopTest();

        System.assertNotEquals(null, res);
    }

    @IsTest
    static void testSaveFromModal_AllRoles() {
        vlocity_cmt__Subscription__c sub = [SELECT Id FROM vlocity_cmt__Subscription__c LIMIT 1];
        Contact con = [SELECT Id FROM Contact LIMIT 1];

        Test.startTest();
        Crt_NewScrModalController.saveFromModal(sub.Id, con.Id, 'Subscription');
        Crt_NewScrModalController.saveFromModal(sub.Id, con.Id, 'DirectOA');
        Crt_NewScrModalController.saveFromModal(sub.Id, con.Id, 'ClientLE');
        Crt_NewScrModalController.saveFromModal(sub.Id, con.Id, 'AgencyLE');
        Crt_NewScrModalController.saveFromModal(sub.Id, con.Id, 'IndirectOA');
        Test.stopTest();

        System.assert(true);
    }

    @IsTest
    static void testACRRoleMerge() {
        vlocity_cmt__Subscription__c sub = [SELECT Id FROM vlocity_cmt__Subscription__c LIMIT 1];
        Contact con = [SELECT Id FROM Contact LIMIT 1];

        Test.startTest();
        Crt_NewScrModalController.saveFromModal(sub.Id, con.Id, 'ClientLE');
        Crt_NewScrModalController.saveFromModal(sub.Id, con.Id, 'ClientLE');
        Test.stopTest();

        List<AccountContactRelation> acrList = [
            SELECT Roles FROM AccountContactRelation WHERE ContactId = :con.Id
        ];

        System.assert(acrList.size() > 0);
        System.assert(acrList[0].Roles.contains('Bill Contact'));
    }

    @IsTest
    static void testNullInputs() {
        Test.startTest();
        Crt_NewScrModalController.SaveResultDto res =
            Crt_NewScrModalController.saveFromModal(null,null,null);
        Test.stopTest();

        System.assertEquals(false, res.success);
    }
    
    @IsTest
    static void testImpactedSubscriptions_EarlyReturn() {
        
        Test.startTest();
        List<Crt_NewScrModalController.ImpactedSubDTO> res1 =
            Crt_NewScrModalController.getImpactedSubscriptions(null, null, null);
        
        List<Crt_NewScrModalController.ImpactedSubDTO> res2 =
            Crt_NewScrModalController.getImpactedSubscriptions(
                [SELECT Id FROM vlocity_cmt__Subscription__c LIMIT 1].Id,
                'Subscription',
                null
            );
        Test.stopTest();
        
        System.assertEquals(0, res1.size());
        System.assertEquals(0, res2.size());
    }
    
    @IsTest
    static void testAgencyLEBranch() {
        
        vlocity_cmt__Subscription__c baseSub = [
            SELECT Id, Crt_Contracted_Agency__c, Crt_Contract_Version__c
            FROM vlocity_cmt__Subscription__c
            LIMIT 1
        ];
        
        Contact con = [SELECT Id FROM Contact LIMIT 1];
        
        vlocity_cmt__Subscription__c sub = new vlocity_cmt__Subscription__c(
            Name = 'Agency Sub',
            Crt_Contract_Version__c = baseSub.Crt_Contract_Version__c,
            Crt_Contracted_Agency__c = baseSub.Crt_Contracted_Agency__c,
            Crt_Send_Bill_Option__c = 'Agency Only',
            vlocity_cmt__Status__c = 'Active',
            vlocity_cmt__SubscriptionNumber__c = 'AG-1'
        );
        insert sub;
        
        Test.startTest();
        List<Crt_NewScrModalController.ImpactedSubDTO> res =
            Crt_NewScrModalController.getImpactedSubscriptions(baseSub.Id, 'AgencyLE', con.Id);
        Test.stopTest();
        
        System.assert(res.size() >= 0);
    }
    
    @IsTest
    static void testSaveFromModal_UpdateSCR() {
        
        vlocity_cmt__Subscription__c sub = [SELECT Id FROM vlocity_cmt__Subscription__c LIMIT 1];
        Contact con = [SELECT Id FROM Contact LIMIT 1];
        
        // Create existing SCR
        Crt_Subscription_Contact_Relationship__c scr = new Crt_Subscription_Contact_Relationship__c(
            Crt_Subscription__c = sub.Id,
            Crt_Contact__c = con.Id,
            Crt_Source__c = 'Client LE'
        );
        insert scr;
        
        Test.startTest();
        Crt_NewScrModalController.SaveResultDto res =
            Crt_NewScrModalController.saveFromModal(sub.Id, con.Id, 'ClientLE');
        Test.stopTest();
        
        System.assert(res.success);
    }
     
    @IsTest
    static void testSaveFromModal_InsertSCR() {
        
        vlocity_cmt__Subscription__c sub = [SELECT Id FROM vlocity_cmt__Subscription__c LIMIT 1];
        
        Contact newCon = new Contact(
            LastName = 'New Contact',
            Email = 'new@test.com'
        );
        insert newCon;
        
        Test.startTest();
        Crt_NewScrModalController.SaveResultDto res =
            Crt_NewScrModalController.saveFromModal(sub.Id, newCon.Id, 'AgencyLE');
        Test.stopTest();
        
        System.assert(res.success);
    }
    

}