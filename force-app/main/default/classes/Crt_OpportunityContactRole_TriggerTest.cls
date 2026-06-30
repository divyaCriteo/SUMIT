@isTest
public class Crt_OpportunityContactRole_TriggerTest {

    
     
    @isTest
     static void createOpportunityContactRecordTest() {
     Id directAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
        List<Account> accList = new List<Account>();
       
        Account directAccountL1 = new Account(RecordTypeId = directAccount,
                                            Crt_Client_Name__c='DirectAccountL1',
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
        
         PriceBook2 pricebk = new PriceBook2(Name = 'CGrowth',
                                            Description = 'This pricebook is dedicated to all CGrowth products & related fees',
                                            IsActive = true
        );
        insert pricebk;
        
        Product2 product = new Product2(Name = 'cGrid-X',ProductCode='100',Family='cGrid', Description='Organic data',vlocity_cmt__Type__c ='Service' , vlocity_cmt__SubType__c='Amount',Crt_SendtoBRIM__c='No',CanUseRevenueSchedule = true  );
     Insert product;
        
        /* Create Standard Pricebook Entry*/
        PricebookEntry pbe = new PricebookEntry(Pricebook2Id =Test.getStandardPricebookId(),Product2Id = product.Id,UnitPrice = 1000,IsActive = true);
        Insert pbe;
        
        /* Create Custom Pricebook Entry*/
        PricebookEntry pbe1 = new PricebookEntry(Pricebook2Id = pricebk.Id,Product2Id = product.Id,UnitPrice = 1020,IsActive = true);
        Insert pbe1;
        
        
        
        Contact conRec = new Contact(	 AccountId = directAccountL1.Id,
                                          Salutation = 'Ms.',
                                          LastName = 'testLastName',
                                          FirstName='testFirstName',
                                          Email='pelika.gupta@salesforce.com');
        Insert conRec;
         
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
         
       //List<Opportunity> oppList = [Select id from opportunity where Crt_Opportunity_Name_Suffix__c = 'Loreal'];
		//List<Contact> conList = [Select id from Contact ];         
         OpportunityContactRole opConRole = new OpportunityContactRole(
             ContactId = conRec.id,
             OpportunityId  = opp.id
         );
         
        Insert opConRole;
          List<OpportunityContactRole> opConRoleList = [Select id from OpportunityContactRole ];
        System.assertEquals(true,opConRoleList.size() > 0,'OpportunityContactRole created');    
     }
}