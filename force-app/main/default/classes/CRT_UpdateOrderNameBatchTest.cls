@IsTest
private class CRT_UpdateOrderNameBatchTest {
    private static final Id LEGALENTITYACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Billing_Account_Legal_Entity').getRecordTypeId();
    private static final Id cGrowthOpp = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CGrowth_Opportunity').getRecordTypeId();        
    private static final Id directAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();        
    
    @IsTest
    static void testBatchSuccess() {
        //Insert Direct Account
        Account directAccountL1 = new Account(RecordTypeId = directAccount,
                                              Crt_Client_Name__c='DirectAccountL1',
                                              Name = 'DirectAccountL1',
                                              Crt_Platform__c = 'CGrowth',
                                              Crt_Client_Type__c = 'Retailer',
                                              Crt_Client_Sub_type__c = 'Retailer',
                                              Crt_Client_Status__c = 'Live',
                                              Website = 'www.test.com',
                                              Crt_Sector__c = '1',
                                              Crt_Vertical__c = '200009',
                                              Crt_Sub_Vertical__c = '159',
                                              Crt_Region__c = 'APAC',
                                              Crt_Country__c = 'IN',
                                              Crt_Account_Level__c = 'L1');
        Insert directAccountL1;
        Account testLegalAccount = new Account(RecordTypeId = LEGALENTITYACCOUNT,
                                               Crt_Client_Name__c = 'Legal Entity Account1',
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
                                               Crt_Last_Modified_Date_for_BRIM__c = System.Now()
                                              );
        insert testLegalAccount;
        
        PriceBook2 pricebk = new PriceBook2(Name = 'CGrowth',
                                            Description = 'This pricebook is dedicated to all CGrowth products & related fees',
                                            IsActive = true
                                           );
        insert pricebk;
        
        Opportunity opp = new Opportunity(
            Name ='TestOpp',
            CloseDate = System.today().addDays(30),
            RecordTypeId = cGrowthOpp,
            Crt_Opportunity_Name_Suffix__c  = 'Loreal',
            AccountId = directAccountL1.id,
            StageName = 'Prospect Identified',
            Crt_Deal_Closed_Date__c = System.today()+10
        );
        insert opp;
        
        Opportunity opp1 = new Opportunity(
            Name ='TestOpp',
            CloseDate = System.today().addDays(30),
            RecordTypeId = cGrowthOpp,
            Crt_Opportunity_Name_Suffix__c  = 'Loreal',
            AccountId = directAccountL1.id,
            StageName = 'Deal Closed',
            Crt_Deal_Closed_Date__c = System.today()+10
        );
        insert opp1;
        
        Quote quoteRec = new Quote(
            Crt_Contracted_Agency__c = testLegalAccount.Id,
            name = 'testQuote',
            OpportunityId =opp.Id );
        
        Insert quoteRec;
        
        //Insert Contract
        Contract con = new Contract(Name = 'TestContract', 
                                    AccountId = directAccountL1.Id);
        insert con;
        
        //Insert Contract Version
        vlocity_cmt__ContractVersion__c contractVersion = new vlocity_cmt__ContractVersion__c(
            Name = 'Test Contract Version',
            vlocity_cmt__ContractId__c = con.Id,
            Crt_Has_File__c = true,
            CRT_QuoteId__c = quoteRec.Id
        );
        insert contractVersion;
        
        //Insert Order
        Date todayDate = Date.today();
        Order  ord = new Order (AccountId  = directAccountL1.Id,
                                     Status ='Draft',
                                     EffectiveDate = todayDate,
                                     Pricebook2Id=pricebk.Id,
                                     Crt_Client_Signature_Status__c = 'Signed',
                                     Crt_Order_Document_Type__c =  'Criteo Document',
                                     Crt_IsOrderModified__c = false,
                                     Crt_Client_Signature_Date__c = todayDate,
                                     OpportunityId = opp1.id
                                    );
        Insert ord;

        Test.startTest();
        Database.executeBatch(new CRT_UpdateOrderNameBatch(), 1);
        Test.stopTest();

        // Verify
        Order updatedOrder = [
            SELECT Name, OrderNumber, Account.Name
            FROM Order
            WHERE Id = :ord.Id
        ];

        Account ordAccount = [
            SELECT Name
            FROM Account
            WHERE Id = :directAccountL1.Id
        ];

        System.assertEquals(
            'Order - ' + ordAccount.Name + ' - ' + updatedOrder.OrderNumber,
            updatedOrder.Name
        );
    }
}