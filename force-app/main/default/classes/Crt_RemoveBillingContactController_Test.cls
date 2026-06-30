@IsTest
private class Crt_RemoveBillingContactController_Test {

   @TestSetup
    static void createTestData(){ 
        Id businessAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Business_Account').getRecordTypeId();
        Id indirectAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
        Id directOppAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
        Id indirectServiceAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Service_Account').getRecordTypeId();
        Id directServiceAccount = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Service_Account').getRecordTypeId();
        Id billingAccountLegalEntity = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Billing_Account_Legal_Entity').getRecordTypeId();

        List<Account> accList = new List<Account>();
        
        Account testAccountL00 = new Account(RecordTypeId = billingAccountLegalEntity,
                                                    Crt_Client_Name__c='Legal Entity Account100',
                                                    Crt_Platform__c = 'CMax',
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
                                            Crt_Platform__c = 'CMax',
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
                                            Crt_Platform__c = 'CMax',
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
                                            Crt_Platform__c = 'CMax',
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
                                          Email='test@example.com',
                                          vlocity_cmt__Status__c = 'Active');
        Insert conRec;
        
        Contact conRecDOA = new Contact(
                                          AccountId = testAccountL3.Id,
                                          Salutation = 'Ms.',
                                          LastName = 'testLastName1',
                                          FirstName='testFirstName1',
                                          Email='test1@example.com',
                                          vlocity_cmt__Status__c = 'Active');
        Insert conRecDOA;
        PriceBook2 pricebk = new PriceBook2(Name = 'CMax',
                                            Description = 'This pricebook is dedicated to all CMax products & related fees',
                                            IsActive = true
        );
        insert pricebk;
        Id cGrowthOpp = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();        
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
                                         AccountId = testAccountL1.Id,
                                         Crt_Client_Legal_Entity__c = testAccountL00.Id,
                                         Crt_whoispayor__c = 'Contracted Agency');
        insert contract;

        vlocity_cmt__ContractVersion__c version = new vlocity_cmt__ContractVersion__c(
            Name = 'Version 1',
            Crt_Send_Bill_Option__c = 'Client & Agency',
            vlocity_cmt__ContractId__c = contract.Id,
            CRT_QuoteId__c  = quoteRec.Id
            
        );
        insert version;
        
        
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
                vlocity_cmt__SubscriptionNumber__c = 'S-002',
                Crt_Integration_Status__c = 'Active',
                Crt_Brim_Cutoff__c = datetime.now().addDays(25),
                Crt_Service_Account__c = testAccountL0.Id,
                Crt_Contract_Version__c =  version.Id,
                Crt_Contracted_Agency__c = testAccountL00.Id);
            insert subscriptionRecord;
        
        
		Crt_Subscription_Contact_Relationship__c scr = new Crt_Subscription_Contact_Relationship__c(
            Crt_Subscription__c = subscriptionRecord.Id,
            Crt_Contact__c = conRec.Id,
            Crt_Source__c = 'Direct OA;Subscription;Indirect OA;Client LE;Agency LE'
        );
        insert scr;
        
        AccountContactRelation actConRelation = new AccountContactRelation();
        actConRelation.AccountId = testAccountL3.Id;
      	actConRelation.ContactId = conRec.Id;
      	actConRelation.Crt_CanReceiveInvoices__c = true;
        insert actConRelation;
    
    }

    @IsTest
    static void testGetRemoveContext() {
        Crt_Subscription_Contact_Relationship__c scr = [SELECT Id FROM Crt_Subscription_Contact_Relationship__c LIMIT 1];
        
        Test.startTest();
        Crt_RemoveBillingContactController.RemoveContextDTO dto = Crt_RemoveBillingContactController.getRemoveContext(scr.Id);
        Test.stopTest();

        Assert.areNotEqual(null, dto, 'DTO should not be null');
        Assert.areEqual(scr.Id, dto.scrId);
        Assert.areEqual('test@example.com', dto.contactEmail);
    }

    @IsTest
    static void testGetImpactedSubscriptions() {
        Crt_Subscription_Contact_Relationship__c scr = [SELECT Id FROM Crt_Subscription_Contact_Relationship__c LIMIT 1];
        
        Account billingAcc = [SELECT Id FROM Account WHERE Crt_Client_Name__c = 'TestAccountL1' LIMIT 1];
        Account agencyAcc = [SELECT Id FROM Account WHERE Crt_Client_Name__c = 'Legal Entity Account100' LIMIT 1];
        vlocity_cmt__Subscription__c sub2 = new vlocity_cmt__Subscription__c(
            Name = 'Impacted Sub',
            vlocity_cmt__Status__c = 'Active',
            Crt_Send_Bill_Option__c = 'Client & Agency',
            vlocity_cmt__BillingAccountId__c = billingAcc.Id,
            Crt_Contracted_Agency__c = agencyAcc.Id,
            vlocity_cmt__StartDate__c = datetime.now(),
            vlocity_cmt__EndDate__c = datetime.now().addDays(20),
            Crt_Override_Criteo_Entity__c = 'CRITEO Advertising (Beijing)',
            Crt_Grouping_Option__c = 'Client',
            Crt_Custom_Billing_Group__c = 'test billing group',
            Crt_Split_Option__c = 'By Campaign',
            Crt_Payment_Method__c = 'Transfer',
            Crt_StripeID__c = 'Stripe ID',
            vlocity_cmt__SubscriptionNumber__c = 'S-005',
            Crt_Integration_Status__c = 'Active',
            Crt_Brim_Cutoff__c = datetime.now().addDays(25)
        );
        insert sub2;

        Test.startTest();
        List<Crt_RemoveBillingContactController.ImpactedSubscriptionDTO> impacted = Crt_RemoveBillingContactController.getImpactedSubscriptions(scr.Id);
        Test.stopTest();

        Assert.isNotNull(impacted, 'Should return a list (even if empty)');
        Assert.isTrue(impacted.size() > 0, 'Should return impacted subscription');
        Assert.areEqual('Impacted Sub', impacted[0].name);
        Assert.areEqual('Client & Agency', impacted[0].whoReceivesBill);
    }

    @IsTest
    static void testRemoveSourceSubscriptionOnly() {
        Crt_Subscription_Contact_Relationship__c scr = [SELECT Id FROM Crt_Subscription_Contact_Relationship__c LIMIT 1];
        scr.Crt_Source__c = 'Subscription';
        update scr;

        Test.startTest();
        Crt_RemoveBillingContactController.remove(scr.Id);
        Test.stopTest();

        List<Crt_Subscription_Contact_Relationship__c> results = [SELECT Id FROM Crt_Subscription_Contact_Relationship__c WHERE Id = :scr.Id];
        Assert.isTrue(results.isEmpty(), 'SCR record should be deleted');
    }

    @IsTest
    static void testRemoveMultiSourceUpdateACR() {
        Crt_Subscription_Contact_Relationship__c scr = [SELECT Id, Crt_Contact__c, Crt_Subscription__c FROM Crt_Subscription_Contact_Relationship__c LIMIT 1];

        
        Account acc = [SELECT Id FROM Account WHERE Crt_Client_Name__c = 'Legal Entity Account100' LIMIT 1];
        Contact con = [SELECT Id FROM Contact WHERE Id = :scr.Crt_Contact__c];

        Test.startTest();
        Crt_RemoveBillingContactController.remove(scr.Id);
        Test.stopTest();

        Crt_Subscription_Contact_Relationship__c updatedScr = [SELECT Crt_Source__c FROM Crt_Subscription_Contact_Relationship__c WHERE Id = :scr.Id];
        Assert.isFalse(updatedScr.Crt_Source__c.contains('Subscription'), 'Subscription token should be removed');
    }

    @IsTest
    static void testRemoveExceptionHandling() {
        Test.startTest();
        try {

            Crt_RemoveBillingContactController.remove(null);
            Assert.fail('Should have thrown an exception');
        } catch (AuraHandledException e) {
            Assert.isNotNull(e.getMessage());
        }
        Test.stopTest();
    }

    @IsTest
    static void testGetRemoveContextAllTypes() {
        // Only lightweight SELECTs before startTest - no inserts here
        Crt_Subscription_Contact_Relationship__c scr = [SELECT Id, Crt_Subscription__c, Crt_Contact__c FROM Crt_Subscription_Contact_Relationship__c LIMIT 1];
        Account legalEntityAcc = [SELECT Id FROM Account WHERE Crt_Client_Name__c = 'Legal Entity Account100' LIMIT 1];
        Account directOAAccount = [SELECT Id FROM Account WHERE Crt_Client_Name__c = 'TestAccountL3' LIMIT 1];
        Account indirectAccount = [SELECT Id FROM Account WHERE Crt_Client_Name__c = 'TestAccountL2' LIMIT 1];
        vlocity_cmt__Subscription__c mainSubscription = [SELECT Id FROM vlocity_cmt__Subscription__c WHERE Name = 'TestSubscription' LIMIT 1];

        // Cache primitive Ids to use inside startTest - avoids cross-context reference issues
        Id scrId = scr.Id;
        Id contactId = scr.Crt_Contact__c;
        Id subscriptionId = mainSubscription.Id;
        Id legalEntityAccId = legalEntityAcc.Id;
        Id directOAAccountId = directOAAccount.Id;
        Id indirectAccountId = indirectAccount.Id;

        // ALL INSERTS INSIDE startTest to benefit from fresh governor limit budget
        Test.startTest();

        Contact con2 = new Contact(
            AccountId = indirectAccountId,
            Salutation = 'Mr.',
            LastName = 'testLastName2',
            FirstName = 'testFirstName2',
            Email = 'test2@example.com',
            vlocity_cmt__Status__c = 'Active'
        );
        Contact con3 = new Contact(
            AccountId = indirectAccountId,
            Salutation = 'Mr.',
            LastName = 'testLastName3',
            FirstName = 'testFirstName3',
            Email = 'test3@example.com',
            vlocity_cmt__Status__c = 'Active'
        );
        Contact con4 = new Contact(
            AccountId = indirectAccountId,
            Salutation = 'Mr.',
            LastName = 'testLastName4',
            FirstName = 'testFirstName4',
            Email = 'test4@example.com',
            vlocity_cmt__Status__c = 'Active'
        );
        insert new List<Contact>{con2, con3, con4};

        List<Crt_Subscription_Contact_Relationship__c> scrRecordsToInsert = new List<Crt_Subscription_Contact_Relationship__c>{
            new Crt_Subscription_Contact_Relationship__c(
                Crt_Subscription__c = subscriptionId,
                Crt_Contact__c = con2.Id,
                Crt_Source__c = 'Agency LE'
            ),
            new Crt_Subscription_Contact_Relationship__c(
                Crt_Subscription__c = subscriptionId,
                Crt_Contact__c = con3.Id,
                Crt_Source__c = 'Client LE'
            ),
            new Crt_Subscription_Contact_Relationship__c(
                Crt_Subscription__c = subscriptionId,
                Crt_Contact__c = con4.Id,
                Crt_Source__c = 'Indirect OA'
            ),
            new Crt_Subscription_Contact_Relationship__c(
                Crt_Subscription__c = subscriptionId,
                Crt_Contact__c = contactId,
                Crt_Source__c = 'Subscription'
            )
        };
        insert scrRecordsToInsert;

        Map<String, Id> scrIdByType = new Map<String, Id>();
        scrIdByType.put('Direct OA', scrId);
        List<Crt_Subscription_Contact_Relationship__c> insertedScrs = [
            SELECT Id, Crt_Source__c
            FROM Crt_Subscription_Contact_Relationship__c
            WHERE Id IN :scrRecordsToInsert
        ];
        for (Crt_Subscription_Contact_Relationship__c insertedScr : insertedScrs) {
            scrIdByType.put(insertedScr.Crt_Source__c, insertedScr.Id);
        }

        Map<String, Crt_RemoveBillingContactController.RemoveContextDTO> resultsByType = new Map<String, Crt_RemoveBillingContactController.RemoveContextDTO>();
        for (String type : new List<String>{'Direct OA', 'Agency LE', 'Client LE', 'Indirect OA', 'Subscription'}) {
            resultsByType.put(type, Crt_RemoveBillingContactController.getRemoveContext(scrIdByType.get(type)));
        }

        Test.stopTest();

        Assert.areEqual(directOAAccountId, resultsByType.get('Direct OA').targetAccountId, 'Should return Direct OA account');
        Assert.areEqual(legalEntityAccId, resultsByType.get('Agency LE').targetAccountId, 'Should return Agency LE account');
        Assert.areEqual(legalEntityAccId, resultsByType.get('Client LE').targetAccountId, 'Should return Client LE account');
        Assert.areEqual(legalEntityAccId, resultsByType.get('Indirect OA').targetAccountId, 'Should return Indirect OA account');
        Assert.areEqual(subscriptionId, resultsByType.get('Subscription').targetAccountId, 'Should return Subscription ID');
    }
}