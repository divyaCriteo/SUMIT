@isTest
public class Crt_QuoteLineItem_TriggerTest {
    
    @isTest 
    static void qliInsertTest() {
        
        Id directAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
        List<Account> accList = new List<Account>();
        
        Account directAccountL1 = new Account(RecordTypeId = directAccount,
                                              Crt_Client_Name__c='DirectAccountL1',
                                              Crt_Platform__c = 'CGrowth',
                                              Crt_Client_Type__c = 'Retailer',
                                              Crt_Client_Sub_type__c = 'Retailer',
                                              Crt_Client_Status__c = 'New',
                                              Website = 'www.test.com',
                                              Crt_Sector__c = '1',
                                              Crt_Vertical__c = '200009',
                                              Crt_Sub_Vertical__c = '159',
                                              Crt_Region__c = 'APAC',
                                              Crt_Country__c = 'IN',
                                              Crt_Account_Level__c = 'L1');
        Insert directAccountL1;
        
        PriceBook2 pricebk = new PriceBook2(Name = 'CGrowth',
                                            Description = 'This pricebook is dedicated to all CGrowth products & related fees',
                                            IsActive = true
        );
        insert pricebk;
        
        Product2 product = new Product2(Name = 'cGrid-X',ProductCode='100',Family='cGrid', Description='Organic data',vlocity_cmt__Type__c ='Service' , vlocity_cmt__SubType__c='Amount',Crt_SendtoBRIM__c='No' );
     Insert product;
        
        /* Create Standard Pricebook Entry*/
        PricebookEntry pbe = new PricebookEntry(Pricebook2Id =Test.getStandardPricebookId(),Product2Id = product.Id,UnitPrice = 1000,IsActive = true);
        Insert pbe;
        
        /* Create Custom Pricebook Entry*/
        PricebookEntry pbe1 = new PricebookEntry(Pricebook2Id = pricebk.Id,Product2Id = product.Id,UnitPrice = 1020,IsActive = true);
        Insert pbe1;
        
        Id cGrowthOpp = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CGrowth_Opportunity').getRecordTypeId();        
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
        
       
        
        
        
         Quote quoteRec = new Quote(
            Crt_IsStandard__c = 'Standard',
            Crt_EcommerceSales__c = 10,
            Crt_AdditionalConisderations__c  = 'test',
            Crt_ImplementationTimeline__c  ='Test Implimentation',
            Crt_AnyLimitationsSellTo__c	 = 'Test Limitations',
            name = 'testQuote',
            OpportunityId =opp.Id,
        Pricebook2Id = pricebk.Id);
        
        Insert quoteRec;
        
        QuoteLineitem qli = new QuoteLineitem(
            QuoteId  = quoteRec.Id,
            Product2Id =  product.Id,
             Crt_OpportunityId__c = opp.Id,
             Crt_IsFeeStandard__c = 'Standard',
             Crt_FeeType__c = 'Tiered',
             Quantity = 1,
             UnitPrice = 0,
            PricebookEntryId=pbe1.Id
            );
        
        Insert qli;
        
         List<QuoteLineitem> qliList = [Select id from QuoteLineitem ];
        System.assertEquals(true,qliList.size() > 0,'QuoteLineItem is created'); 
        
        
    }
    
}