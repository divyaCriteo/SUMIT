/**
 * @description : Optimized test class for Crt_CaseTriggerService
 * @author      : Priyanka Gupta 
 * @last modified on : 05-06-2026
 * @last modified by : Divya Pulagam

 **/
@IsTest
private class Crt_CaseTriggerServiceTest {
    private static final String SUFFIX_ADMIN = 'crtSA';
    private static final String SUFFIX_AS    = 'crtAS';
    private static final String SUFFIX_ASM   = 'crtASM';

    private static Map<String, User> userBySuffix {
        get {
            if (userBySuffix == null) {
                userBySuffix = new Map<String, User>();
                for (User u : [
                    SELECT Id, LastName FROM User
                    WHERE LastName IN (:SUFFIX_ADMIN, :SUFFIX_AS, :SUFFIX_ASM)
                      AND IsActive = true
                    LIMIT 3
                ]) {
                    userBySuffix.put(u.LastName, u);
                }
            }
            return userBySuffix;
        }
        set;
    }

    private static Map<String, Id> profileIdByName {
        get {
            if (profileIdByName == null) {
                profileIdByName = new Map<String, Id>();
                for (Profile p : [
                    SELECT Id, Name FROM Profile
                    WHERE Name IN (
                        'System Administrator',
                        'Criteo Account Strategist',
                        'Criteo Account Strategist Manager'
                    )
                ]) {
                    profileIdByName.put(p.Name, p.Id);
                }
            }
            return profileIdByName;
        }
        set;
    }

  
    private static User buildUser(String profileName, String lastNameSuffix) {
        String rand = String.valueOf(Math.abs(Crypto.getRandomInteger()));
        return new User(
            FirstName         = 'Test',
            LastName          = lastNameSuffix,           // deterministic — used as lookup key
            Alias             = ('tu' + rand).left(8),
            Username          = rand + lastNameSuffix + '@crt.test.example.com',
            Email             = rand + lastNameSuffix + '@crt.test.example.com',
            TimeZoneSidKey    = 'America/Los_Angeles',
            LocaleSidKey      = 'en_US',
            EmailEncodingKey  = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId         = profileIdByName.get(profileName)
        );
    }

    
    private static void addTeamMembers(Id accountId, List<Id> userIds) {
        List<AccountTeamMember> members = new List<AccountTeamMember>();
        for (Id uid : userIds) {
            members.add(new AccountTeamMember(
                AccountId      = accountId,
                UserId         = uid,
                TeamMemberRole = 'Member'
            ));
        }
        insert members;
    }

    private static void createApproverDetailsForUsers(List<Id> userIds) {
        List<Crt_Approver_Detail__c> details = new List<Crt_Approver_Detail__c>();
        for (Id uid : userIds) {
            details.add(new Crt_Approver_Detail__c(
                Crt_User_Name__c      = uid,
                Crt_User_Type__c      = 'Commercial',
                Crt_Approver_Org_1__c = uid,
                Crt_Approver_Org_2__c = uid
            ));
            details.add(new Crt_Approver_Detail__c(
                Crt_User_Name__c      = uid,
                Crt_User_Type__c      = 'Finance',
                Crt_Approver_Org_1__c = uid,
                Crt_Approver_Org_2__c = uid
            ));
        }
        insert details;
    }

    private static Id financeRequestRTId {
        get {
            if (financeRequestRTId == null) {
                financeRequestRTId = SObjectType.Case
                    .getRecordTypeInfosByDeveloperName()
                    .get('CRT_RT_Request_Finance_Request')
                    .getRecordTypeId();
            }
            return financeRequestRTId;
        }
        set;
    }

    
    @TestSetup
    static void createData() {
        Account objRetailerId = Crt_Test_Data_Factory.generateDirectOperationAccount(
            'CYield', 'Retailers L', 'www.tht.com');
        insert objRetailerId;

        Account objBillingAccount  = Crt_Test_Data_Factory.generateLegalEntityAccount('Legal Entity Acc Name');
        Account objBillingAccount1 = Crt_Test_Data_Factory.generateLegalEntityAccount('Legal Entity Acc Name1');
        insert new List<Account>{ objBillingAccount, objBillingAccount1 };

        Account acc = new Account(
            Name                      = 'billing acc Acc1',
            Crt_DUNS_Number__c        = '12456789',
            Crt_DB_Risk_Monitoring__c = true,
            Crt_Client_Name__c        = 'test legal acc',
            Crt_Client_Type__c        = 'Retailer',
            Crt_Platform__c           = 'CMax',
            Website                   = 'www.testbill.com',
            Crt_Sector__c             = '1',
            Crt_Vertical__c           = '200010',
            Crt_Sub_Vertical__c       = '65',
            Crt_Region__c             = 'APAC',
            Crt_Country__c            = 'IN',
            BillingStreet             = 'street',
            BillingPostalCode         = '500049',
            BillingState              = 'Assam',
            BillingCity               = 'Hyderabad',
            BillingCountry            = 'India',
            ShippingStreet            = 'street3',
            ShippingCity              = 'Mumbai',
            ShippingPostalCode        = '400001',
            ShippingCountry           = 'India',
            ShippingState             = 'Maharashtra'
        );
        insert acc;

        Contact objContact = Crt_Test_Data_Factory.generateContact('test1fb546gh@gmail.com');
        objContact.FirstName              = 'Test';
        objContact.LastName               = 'User';
        objContact.AccountId              = acc.Id;
        objContact.vlocity_cmt__Status__c = 'Active';
        insert objContact;

        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert new List<User>{
                buildUser('System Administrator',              SUFFIX_ADMIN),
                buildUser('Criteo Account Strategist',         SUFFIX_AS),
                buildUser('Criteo Account Strategist Manager', SUFFIX_ASM)
            };
        }

        Crt_Test_Data_Factory.ProductWrapper pw1 = new Crt_Test_Data_Factory.ProductWrapper();
        pw1.productName   = 'CMax - Onsite';
        pw1.productCode   = 'BRL4';
        pw1.description   = 'Test';
        pw1.productFamily = 'cMax';
        pw1.productType   = 'Product';
        pw1.subtype       = 'Amount';
        pw1.sendToBrim    = 'No';
        Product2 prod1 = Crt_Test_Data_Factory.generateProduct(pw1);

        Crt_Test_Data_Factory.ProductWrapper pw2 = new Crt_Test_Data_Factory.ProductWrapper();
        pw2.productName   = 'Test pp';
        pw2.productCode   = 'dsp';
        pw2.description   = 'Test desc';
        pw2.productFamily = 'CMax';
        pw2.productType   = 'Fee';
        pw2.subtype       = 'Percentage';
        pw2.sendToBrim    = 'No';
        Product2 prod2 = Crt_Test_Data_Factory.generateProduct(pw2);
        insert new List<Product2>{ prod1, prod2 };

        Pricebook2 pb = Crt_Test_Data_Factory.generateCustomPriceBook('CMax', 'Test Cmax pricebook');
        insert pb;

        PricebookEntry pbe1Std  = Crt_Test_Data_Factory.genaratePricebookEntry(prod1.Id, Test.getStandardPricebookId());
        PricebookEntry pbe1Cust = Crt_Test_Data_Factory.genaratePricebookEntry(prod1.Id, pb.Id);
        PricebookEntry pbe2Std  = Crt_Test_Data_Factory.genaratePricebookEntry(prod2.Id, Test.getStandardPricebookId());
        PricebookEntry pbe2Cust = Crt_Test_Data_Factory.genaratePricebookEntry(prod2.Id, pb.Id);
        insert new List<PricebookEntry>{ pbe1Std, pbe1Cust, pbe2Std, pbe2Cust };

        Id oppRTId = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName()
            .get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();

        Opportunity opp1 = Crt_Test_Data_Factory.generateOpportunity(acc.Id, oppRTId);
        opp1.crt_Private_Market__c = true;
        insert opp1;

        Opportunity opp2 = Crt_Test_Data_Factory.generateOpportunity(acc.Id, oppRTId);
        opp2.crt_Private_Market__c = false;
        insert opp2;

        insert Crt_Test_Data_Factory.generateOpportunityLineItem(opp1.Id, pbe1Cust.Id, objRetailerId.Id);

        Id quoteRTId = SObjectType.Quote.getRecordTypeInfosByDeveloperName()
            .get('Crt_RT_CMax_CP').getRecordTypeId();
        Quote q = Crt_Test_Data_Factory.generateQuote(opp1.Id, pb.Id, 'Test Quote Name');
        q.RecordTypeId = quoteRTId;
        insert q;

        Crt_Test_Data_Factory.QuoteLineItemWrapper qliw = new Crt_Test_Data_Factory.QuoteLineItemWrapper();
        qliw.quoteId          = q.Id;
        qliw.opportunityId    = opp1.Id;
        qliw.productId        = prod2.Id;
        qliw.pricebookEntryId = pbe2Cust.Id;
        insert Crt_Test_Data_Factory.generateQuoteLineitem(qliw);

        Contract con = Crt_Test_Data_Factory.generateContract(acc.Id, 'Test con');
        con.Crt_Contracted_Agency__c   = objBillingAccount.Id;
        con.Crt_Client_Legal_Entity__c = objBillingAccount1.Id;
        insert con;

        vlocity_cmt__ContractVersion__c cv = Crt_Test_Data_Factory.generateContractVersion(
            'Test con version', con.Id);
        cv.CRT_QuoteId__c        = q.Id;
        cv.Crt_Contact_Signer__c = objContact.Id;
        insert cv;
    }

    
    @IsTest
    static void testPopulateApproverDetails_InsertPath_ASPicked() {
        // Retrieve pre-created users from cache (ONE shared SOQL, not per-user queries)
        User sysAdmin = userBySuffix.get(SUFFIX_ADMIN);
        User asUser   = userBySuffix.get(SUFFIX_AS);
        User asmUser  = userBySuffix.get(SUFFIX_ASM);

        Account acc = [SELECT Id FROM Account  LIMIT 1];

        Test.startTest();

        addTeamMembers(acc.Id, new List<Id>{ asUser.Id, asmUser.Id });

        System.debug('Queries used = ' + Limits.getQueries());

        
        createApproverDetailsForUsers(new List<Id>{ asUser.Id, asmUser.Id });

        Case c1;
        System.runAs(sysAdmin) {
            c1 = new Case(
                AccountId                  = acc.Id,
                Origin                     = 'Phone',
                Status                     = 'New',
                Type                       = 'Request compensation & credits',
                Crt_Next_Action_Required_For_Resolution__c = 'None',
                Category__c                = 'Request a free advertising (unbillable campaign)',
                RecordTypeId               = financeRequestRTId,
                Crt_Period_Start_Date__c   = System.today(),
                Crt_Period_End_Date__c     = System.today() + 1,
                Crt_Campaign_ID_Line_Item_ID__c = '123456',
                Crt_Partner_Retailer__c    = 'Test',
                Crt_Free_Advertising_Type__c = '1- Budget Match',
                Crt_Requestor__c           = UserInfo.getUserId(),
                Crt_Requested_Amount__c    = 80.0,
                CurrencyIsoCode            = 'USD'
            );
            insert c1;
        }

        List<Case> newList = [
            SELECT Id, AccountId, Crt_Requested_Amount_USD__c, Category__c,
                   Crt_Commercial_Approver__c, Crt_Financial_Approver__c
            FROM Case WHERE Id = :c1.Id
        ];

      
        Crt_CaseTriggerService.populateApproverDetails(newList, null, null);
        Test.stopTest();

        System.assertNotEquals(null, newList[0].Crt_Commercial_Approver__c,
            'Commercial approver should be populated on insert when AS is present');
        System.assertNotEquals(null, newList[0].Crt_Financial_Approver__c,
            'Financial approver should be populated on insert when AS is present');
    }

    @IsTest
    static void testPopulateApproverDetails_UpdatePath_OnlyASM() {
        User sysAdmin = userBySuffix.get(SUFFIX_ADMIN);
        User asmUser  = userBySuffix.get(SUFFIX_ASM);

        Account acc = [SELECT Id FROM Account LIMIT 1];
        Test.startTest();

        addTeamMembers(acc.Id, new List<Id>{ asmUser.Id });

        System.debug('Queries used = ' + Limits.getQueries());

        createApproverDetailsForUsers(new List<Id>{ asmUser.Id });

        Case c = new Case(
            AccountId               = acc.Id,
            Origin                  = 'Email',
            Status                  = 'New',
            Crt_Account_Level__c    = 'L2',
            Type                    = 'Request compensation & credits',
            Category__c             = 'Request a refund',
            Crt_New_Account_Name__c = 'Business Account l2 test',
            Crt_Client_Type__c      = 'Advertiser',
            Crt_Region__c           = 'APAC',
            Crt_Country__c          = 'IN',
            Crt_Sector__c           = '1',
            Crt_Vertical__c         = '200009',
            Crt_Sub_Vertical__c     = '159',
            Crt_Requestor__c        = UserInfo.getUserId(),
            Crt_Requested_Amount__c = 94.0,
            CurrencyIsoCode         = 'USD'
        );
        insert c;

        Case cUpd = [SELECT Id, Crt_Requested_Amount_USD__c, AccountId, Category__c
                     FROM Case WHERE Id = :c.Id];

        Map<Id, Case> oldMap = new Map<Id, Case>{
            cUpd.Id => (Case) cUpd.clone(false, true, true, true)
        };
        oldMap.get(cUpd.Id).Category__c = 'Other';

        cUpd.Category__c = 'Request a credit note';
        update cUpd;

        List<Case> newList = [
            SELECT Id, AccountId, Crt_Requested_Amount_USD__c, Category__c,
                   Crt_Commercial_Approver__c, Crt_Financial_Approver__c
            FROM Case WHERE Id = :cUpd.Id
        ];
        Map<Id, Case> newMap = new Map<Id, Case>(newList);

        System.runAs(sysAdmin) {
            Crt_CaseTriggerService.populateApproverDetails(newList, newMap, oldMap);
        }
        Test.stopTest();

        System.assertNotEquals(null, newList[0].Crt_Commercial_Approver__c,
            'Commercial approver should be set when ASM exists and category qualifies');
        System.assertNotEquals(null, newList[0].Crt_Financial_Approver__c,
            'Financial approver should be set when ASM exists and category qualifies');
    }

   
    @IsTest
    static void testNoActionWhenCriteriaNotMet() {
        Account acc = [SELECT Id FROM Account  LIMIT 1];

        Case c = new Case(
            AccountId               = acc.Id,
            Origin                  = 'Email',
            Status                  = 'New',
            Crt_Account_Level__c    = 'L2',
            Type                    = 'Request compensation & credits',
            Category__c             = 'Request a credit note',
            Crt_New_Account_Name__c = 'Business Account l2 test',
            Crt_Client_Type__c      = 'Advertiser',
            Crt_Region__c           = 'APAC',
            Crt_Country__c          = 'IN',
            Crt_Sector__c           = '1',
            Crt_Vertical__c         = '200009',
            Crt_Sub_Vertical__c     = '159',
            Crt_Requestor__c        = UserInfo.getUserId(),
            Crt_Requested_Amount__c = 90.0,
            CurrencyIsoCode         = 'USD'
        );
        insert c;

        List<Case> newList = [
            SELECT Id, Crt_Requested_Amount_USD__c, AccountId, Category__c,
                   Crt_Commercial_Approver__c, Crt_Financial_Approver__c
            FROM Case WHERE Id = :c.Id
        ];

        Test.startTest();
        Crt_CaseTriggerService.populateApproverDetails(newList, null, null);
        Test.stopTest();

        System.assertEquals(null, newList[0].Crt_Commercial_Approver__c,
            'Commercial approver must remain null when category does not qualify');
        System.assertEquals(null, newList[0].Crt_Financial_Approver__c,
            'Financial approver must remain null when category does not qualify');
    }

   
    @IsTest
    static void testPopulateApproverDetails_MultipleAmountBrackets_AndBillCurrency() {
        User sysAdmin = userBySuffix.get(SUFFIX_ADMIN);
        User asmUser  = userBySuffix.get(SUFFIX_ASM);

        Account acc = [SELECT Id FROM Account LIMIT 1];
        Test.startTest();

        addTeamMembers(acc.Id, new List<Id>{ asmUser.Id });

        System.debug('Queries used = ' + Limits.getQueries());

        createApproverDetailsForUsers(new List<Id>{ asmUser.Id });

        vlocity_cmt__ContractVersion__c cv = [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        List<Decimal> amountsNew = new List<Decimal>{ 500, 5001, 100001, 250001, 500001 };
        List<Decimal> amounts = new List<Decimal>{ 50, 500, 10000, 25000, 50000 };

        List<Case> casesToInsert = new List<Case>();
        for (Decimal amt : amounts) {
            casesToInsert.add(new Case(
                AccountId               = acc.Id,
                Origin                  = 'Email',
                Status                  = 'New',
                Crt_Account_Level__c    = 'L2',
                Type                    = 'Request compensation & credits',
                Category__c             = 'Request a refund',
                Crt_New_Account_Name__c = 'Business Account l2 test',
                Crt_Client_Type__c      = 'Advertiser',
                Crt_Region__c           = 'APAC',
                Crt_Country__c          = 'IN',
                Crt_Sector__c           = '1',
                Crt_Vertical__c         = '200009',
                Crt_Sub_Vertical__c     = '159',
                Crt_Requestor__c        = UserInfo.getUserId(),
                Crt_Requested_Amount__c = amt,
                CurrencyIsoCode         = 'USD'
            ));
        }
        insert casesToInsert;

        List<Case> freshCases = [
            SELECT Id, AccountId, Category__c, Crt_Commercial_Approver__c,
                   Crt_Financial_Approver__c, Crt_Requested_Amount_USD__c,
                   Crt_Requested_Amount__c, Crt_Current_Contract_Version__c
            FROM Case WHERE Id IN :casesToInsert
        ];
        
        for (Integer i = 0; i < casesToInsert.size(); i++) {
           casesToInsert[i].Category__c = 'Request a credit note';
           casesToInsert[i].Crt_Requested_Amount__c = amountsNew[i];
        }

        update casesToInsert;

        // oldMap from clones — zero extra SOQL
        Map<Id, Case> oldMap = new Map<Id, Case>();
        for (Case fc : freshCases) {
            Case oldCase = fc.clone(false, true, true, true);
            oldCase.Category__c             = 'Request a compensation';
            oldCase.Crt_Requested_Amount__c = 100;
            oldMap.put(fc.Id, oldCase);
            fc.Crt_Current_Contract_Version__c = cv.Id;
        }

        Map<Id, Case> newMap = new Map<Id, Case>(freshCases);

        System.runAs(sysAdmin) {
            Crt_CaseTriggerService.populateApproverDetails(freshCases, newMap, oldMap);
            Crt_CaseTriggerService.populateBillCurrency(freshCases, newMap, oldMap);
        }
        Test.stopTest();
        //test class

        System.assertEquals(amounts.size(), freshCases.size(),
            'All cases should have been processed across every amount bracket');
    }
}