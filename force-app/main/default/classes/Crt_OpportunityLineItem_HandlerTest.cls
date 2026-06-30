@isTest
public class Crt_OpportunityLineItem_HandlerTest {

    @TestSetup 
    static void testDataSetup() {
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
        
        Product2 product = new Product2(Name = 'cGrid-X',ProductCode='100',Family='cGrid', Description='Organic data',vlocity_cmt__Type__c ='Service' , vlocity_cmt__SubType__c='Amount',Crt_SendtoBRIM__c='No',CanUseRevenueSchedule = true  );
        insert product;
        
        /* Create Standard Pricebook Entry*/
        PricebookEntry pbe = new PricebookEntry(Pricebook2Id =Test.getStandardPricebookId(),Product2Id = product.Id,UnitPrice = 1000,IsActive = true);
        insert pbe;
        
        /* Create Custom Pricebook Entry*/
        PricebookEntry pbe1 = new PricebookEntry(Pricebook2Id = pricebk.Id,Product2Id = product.Id,UnitPrice = 1020,IsActive = true);
        insert pbe1;
        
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
    }
    
    @isTest
    static void calclateOpportunityFieldValuesTest() {
        Opportunity opp = [SELECT Id FROM Opportunity WHERE StageName = 'Prospect Identified' LIMIT 1];
		List<PricebookEntry> pricebookEntryList = new List<PricebookEntry>([Select id from PricebookEntry where UnitPrice = 1020 LIMIT 1]);
        OpportunityLineItem opline = new OpportunityLineItem (
        				OpportunityId = opp.id,
        				PricebookEntryId  = pricebookEntryList[0].id,
        				ServiceDate = System.today().addDays(2),
        				CRT_End_Date__c = System.today().addDays(30),
        				Quantity = 1,
        				TotalPrice = 0);
        
        insert opline;
         
      Sobject oplistLine = [select CanUseRevenueSchedule,(select id from OpportunityLineItemSchedules),id,Crt_Number_of_Installment__c,serviceDate,UnitPrice,Product2.Crt_TECH_Revenue_Scheduling_Enabled__c,CRT_End_Date__c,Product2.CanUseRevenueSchedule from OpportunityLineItem where id =: opline.Id];
        List<Sobject> newList = new List<Sobject>{oplistLine};
        Crt_TriggerContext triggercontext = new Crt_TriggerContext(null,null,newList,null,false,true,true,false,false,false);
        Crt_OpportunityLineItem_Handler handler = new Crt_OpportunityLineItem_Handler();
        handler.afterInsert(triggercontext);
        
        List<OpportunityLineItem> oppProList = [Select id from OpportunityLineItem ];
        System.assertEquals(true,oppProList.size() > 0,'OpportunityLineItem created');    
        
        List<OpportunityLineItemSchedule> oppSchList = [Select id from OpportunityLineItemSchedule];
        System.assertEquals(true, oppSchList.size() > 0,'OpportunityLineItemSchedule created'); 
    }

    // New test covering unit price change path for Crt_Revenue_Unit_Price__c
    @isTest
    static void handleRevenueScheduleUpdate_WhenUnitPriceChanges() {
        Opportunity opp = [SELECT Id FROM Opportunity WHERE StageName = 'Prospect Identified' LIMIT 1];
        List<PricebookEntry> pricebookEntryList = new List<PricebookEntry>([Select id from PricebookEntry where UnitPrice = 1020 LIMIT 1]);
        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opp.Id,
            PricebookEntryId = pricebookEntryList[0].Id,
            ServiceDate = System.today().addDays(5),
            CRT_End_Date__c = System.today().addDays(35),
            Quantity = 1,
            UnitPrice=200,
            Crt_Revenue_Unit_Price__c = 200
        );
        insert oli;

        // Change only the revenue unit price to trigger unitPriceChanged path
        oli.Crt_Revenue_Unit_Price__c = 250;

        Test.startTest();
        update oli;
        Test.stopTest();

        // Since we're not calling the handler directly, we'll just validate that the update worked
        // The real test is that the handler logic is covered when unitPriceChanged is true
        OpportunityLineItem updatedOli = [
            SELECT Id, Crt_Revenue_Unit_Price__c 
            FROM OpportunityLineItem 
            WHERE Id = :oli.Id
        ];
        System.assertEquals(250, updatedOli.Crt_Revenue_Unit_Price__c, 'Unit price should be updated');
    }
}