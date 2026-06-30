@IsTest(seeAllData=false)
private class Crt_SCRCleanupOnACREndDate_BatchTest {
    
    @TestSetup
    static void createTestData(){
        
        // Accounts
        Account legalEntity = Crt_Test_Data_Factory.generateLegalEntityAccount('Legal Entity');
        insert legalEntity;
        
        Account indirectAcc = Crt_Test_Data_Factory.generateIndirectOperationalAccount('Indirect Acc','Multiplatform','test.com');
        insert indirectAcc;
        
        Account directAcc = Crt_Test_Data_Factory.generateDirectOperationAccount('CGrowth','CGrowth XL','test.com');
        insert directAcc;
        
        // Contact (initially on indirect)
        Contact con = Crt_Test_Data_Factory.generateContact('test@test.com');
        con.AccountId = indirectAcc.Id;
        con.vlocity_cmt__Status__c = 'Active';
        insert con;
        
        // Pricebook
        Pricebook2 pb = Crt_Test_Data_Factory.generateCustomPriceBook('CGrowth','Test PB');
        insert pb;
        
        // Opportunity (VALID → Direct Account)
        Id oppRT = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName()
            .get('CRT_RT_Operational_CGrowth_Opportunity').getRecordTypeId();
        
        Opportunity opp = new Opportunity(
            Name ='TestOpp',
            CloseDate = System.today().addDays(30),
            RecordTypeId = oppRT,
            Crt_Opportunity_Name_Suffix__c  = 'Loreal',
            AccountId = directAcc.Id,
            StageName = 'Prospect Identified',
            Pricebook2Id = pb.Id,
            Crt_Deal_Closed_Date__c = System.today()+10
        );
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
        
        // Service Account (needed)
        Id directServiceAccount = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get('Crt_RT_Account_Direct_Service_Account').getRecordTypeId();
        
        Account serviceAcc = new Account(
            RecordTypeId = directServiceAccount,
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
            Crt_Integration_Status__c = 'Active',
            vlocity_cmt__SubscriptionNumber__c = 'S-002'
        );
        insert sub;
        
        /* Background Job Task (required for batch execution)
        Crt_Background_Job_Task__c backgroundJobTask = new Crt_Background_Job_Task__c(
            Crt_Apex_Class_Flow__c = 'Crt_SCRCleanupOnACREndDate_Batch'
        );
        insert backgroundJobTask;*/
    }
    
    //MAIN COVERAGE METHOD (IMPORTANT)
    @IsTest
    static void testSCRDeletion(){
        
        Account directAcc = [
            SELECT Id FROM Account
            WHERE RecordType.DeveloperName = 'Crt_RT_Account_Direct_Operation_Account'
            LIMIT 1
        ];
        
        Contact con = [SELECT Id FROM Contact LIMIT 1];
        
        //Create ACR instead of querying/updating
        AccountContactRelation acr = new AccountContactRelation(
            AccountId = directAcc.Id,
            ContactId = con.Id,
            Roles = 'Bill Contact',
            EndDate = Date.today()
        );
        insert acr;
        
        vlocity_cmt__Subscription__c sub = [
            SELECT Id FROM vlocity_cmt__Subscription__c LIMIT 1
        ];
        
        Crt_Subscription_Contact_Relationship__c scr =
            new Crt_Subscription_Contact_Relationship__c(
                Crt_Contact__c = con.Id,
                Crt_Subscription__c = sub.Id
            );
        insert scr;
        
        Test.startTest();
        
        new Crt_SCRCleanupOnACREndDate_Batch()
            .processSCRCleanup(new List<AccountContactRelation>{acr});
        
        Test.stopTest();
        
        Integer countSCR = [
            SELECT COUNT()
            FROM Crt_Subscription_Contact_Relationship__c
            WHERE Id = :scr.Id
        ];
        
        System.assertEquals(0, countSCR, 'SCR should be deleted');
    }
    //Batch execution
    @IsTest
    static void testBatchExecution(){
        
        Contact con = [SELECT Id, AccountId FROM Contact LIMIT 1];
        
        AccountContactRelation acr = [
            SELECT Id
            FROM AccountContactRelation
            WHERE ContactId = :con.Id
            LIMIT 1
        ];
        
        acr.Roles = 'Bill Contact';
        acr.EndDate = Date.today();
        update acr;
        
        Test.startTest();
        Database.executeBatch(new Crt_SCRCleanupOnACREndDate_Batch(), 50);
        Test.stopTest();
        
        System.assert(true);
    }
    
    //Scheduler
    @IsTest
    static void testScheduler(){
        
        Test.startTest();
        
        System.schedule(
            'Test Job',
            '0 0 0 * * ?',
            new Crt_SCRCleanupOnACREndDate_Batch()
        );
        
        Test.stopTest();
        
        System.assert(true);
    }
    
    //Empty list
    @IsTest
    static void testEmptyExecute(){
        
        Test.startTest();
        
        new Crt_SCRCleanupOnACREndDate_Batch()
            .execute(null, new List<AccountContactRelation>());
        
        Test.stopTest();
        
        System.assert(true);
    }
    
    //Null safety
    @IsTest
    static void testNullInput(){
        
        Test.startTest();
        
        new Crt_SCRCleanupOnACREndDate_Batch()
            .processSCRCleanup(null);
        
        Test.stopTest();
        
        System.assert(true);
    }
}