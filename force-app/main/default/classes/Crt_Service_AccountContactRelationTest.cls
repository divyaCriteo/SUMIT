/**
 * @description       : This class is used to test and cover Crt_Service_AccountContactRelation
 * @author            : Sumit Otari(Salesforce)
 * @group             : 
 * @last modified on  : 27-05-2025
 * @last modified by  :Sumit Otari(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   27-05-2025   Sumit Otari(Salesforce)   Initial Version
**/
@isTest
public class Crt_Service_AccountContactRelationTest {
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
                                            Crt_Platform__c = 'CGrowth',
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
        Insert testAccountL0;
        
        Account testAccountL3 = new Account(RecordTypeId = directOppAccount,
                                            Name = 'TestAccountL3',                                    
                                            Crt_Client_Name__c='TestAccountL3',
                                            Crt_Platform__c = 'CGrowth',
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
                                          Email='pelika.gupta@salesforce.com',
                                          vlocity_cmt__Status__c = 'Active');
        Insert conRec;
        
        Contact conRecDOA = new Contact(
                                          AccountId = testAccountL3.Id,
                                          Salutation = 'Ms.',
                                          LastName = 'testLastName1',
                                          FirstName='testFirstName1',
                                          Email='pelika.gupta1@salesforce.com',
                                          vlocity_cmt__Status__c = 'Active');
        Insert conRecDOA;
        PriceBook2 pricebk = new PriceBook2(Name = 'CGrowth',
                                            Description = 'This pricebook is dedicated to all CGrowth products & related fees',
                                            IsActive = true
        );
        insert pricebk;
        Id cGrowthOpp = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CGrowth_Opportunity').getRecordTypeId();        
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
                Crt_Contract_Version__c =  version.Id);
            insert subscriptionRecord;
        
        

    
    }
    
    @isTest
    static void createACRForInvoiceTest() {
        Test.startTest();
        List<Account> acctList = [Select id, ParentId, Crt_Client_Name__c from Account where Crt_Client_Name__c = 'TestAccountL1'];
        List<Contact> contactList = [Select id, LastName from Contact where LastName = 'testLastName'];
        AccountContactRelation actConRelation = new AccountContactRelation();
       
        actConRelation.AccountId = acctList[0].Id;
        actConRelation.ContactId = contactList[0].Id;
        actConRelation.Crt_CanReceiveInvoices__c = true;
        insert actConRelation;
        Test.stopTest();
        List<AccountContactRelation> actConRel = [Select id from AccountContactRelation where AccountId =: acctList[0].ParentId];
        System.assertEquals(actConRel.size() > 0,true,'Account Contact Relation created');
	}
    
    @isTest
    static void updateACRForInvoiceTest() {
        List<Account> acctList = [Select id, ParentId, Crt_Client_Name__c from Account where Crt_Client_Name__c = 'TestAccountL1'];
        List<Contact> contactList = [Select id, LastName from Contact where LastName = 'testLastName'];
        AccountContactRelation actConRelation = new AccountContactRelation();
        
        actConRelation.AccountId = acctList[0].Id;
        actConRelation.ContactId = contactList[0].Id;
        actConRelation.Crt_CanReceiveInvoices__c = false;
        insert actConRelation;
        Test.startTest();
        actConRelation.Crt_CanReceiveInvoices__c = true;
        update actConRelation;
        Test.stopTest();
        List<AccountContactRelation> actConRel = [Select id from AccountContactRelation where AccountId =: acctList[0].ParentId];
        System.assertEquals(actConRel.size() > 0,true,'Account Contact Relation updated');
	}

  @isTest
    static void deleteACRForInvoiceTest() {
      List<Account> acctList = [Select id, ParentId, Crt_Client_Name__c from Account where Crt_Client_Name__c = 'TestAccountL1'];
      List<Contact> contactList = [Select id, LastName from Contact where LastName = 'testLastName'];
      AccountContactRelation actConRelation = new AccountContactRelation();
      
        actConRelation.AccountId = acctList[0].Id;
      	actConRelation.ContactId = contactList[0].Id;
      	actConRelation.Crt_CanReceiveInvoices__c = true;
      insert actConRelation;
      Test.startTest();
      delete actConRelation;
      Test.stopTest();
      List<AccountContactRelation> actConRel = [Select id, EndDate from AccountContactRelation where AccountId =: acctList[0].ParentId];
      System.assertEquals(actConRel[0].endDate == null, true, 'Account Contact Relation endDate updated.');
	}
    
    @isTest
    static void updateACRForBillContactRole() {
        List<Account> acctList = [Select id, ParentId, Crt_Client_Name__c from Account where Crt_Client_Name__c = 'TestAccountL3'];
        List<Contact> contactList = [Select id, LastName from Contact where LastName = 'testLastName1'];
        List<AccountContactRelation> acrList = [Select id, Roles from AccountContactRelation where AccountId =: acctList[0].Id];
        AccountContactRelation actConRelation = new AccountContactRelation();
        
        actConRelation.Id = acrList[0].Id;
        actConRelation.Roles = 'Bill Contact';
        Test.startTest();
        update actConRelation;
        
        Test.stopTest();
        List<Crt_Subscription_Contact_Relationship__c> subConRel = [Select id from Crt_Subscription_Contact_Relationship__c where Crt_Contact__c =: contactList[0].Id];
        System.assertEquals(subConRel.size() > 0,true,'Subscription Contact Relation created');
	}
    
    @isTest
    static void updateACRForBillContactRoleExistingSCR() {
        Test.startTest();
        List<Account> acctList = [Select id, ParentId, Crt_Client_Name__c from Account where Crt_Client_Name__c = 'TestAccountL3'];
        List<Contact> contactList = [Select id, LastName from Contact where LastName = 'testLastName1'];
        List<AccountContactRelation> acrList = [Select id, Roles from AccountContactRelation where AccountId =: acctList[0].Id];
        List<vlocity_cmt__Subscription__c> subscriptionRecord = [Select id from vlocity_cmt__Subscription__c where vlocity_cmt__AccountId__c =: acctList[0].Id];
        
        Crt_Subscription_Contact_Relationship__c sCRRecord = new Crt_Subscription_Contact_Relationship__c(Crt_Contact__c  = contactList[0].Id,
                                                                                                          Crt_Subscription__c  = subscriptionRecord[0].Id);
        insert sCRRecord;
        AccountContactRelation actConRelation = new AccountContactRelation();
        
        actConRelation.Id = acrList[0].Id;
        actConRelation.Roles = 'Bill Contact';

        update actConRelation;
        
        Test.stopTest();
        List<Crt_Subscription_Contact_Relationship__c> subConRel = [Select id from Crt_Subscription_Contact_Relationship__c where Crt_Contact__c =: contactList[0].Id];
        System.assertEquals(subConRel.size() > 0,true,'Subscription Contact Relation created');
	}

  @isTest
  static void testLegalEntityBranchCreatesSCR() {
    Id billingLeRtId = SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Crt_RT_Account_Billing_Account_Legal_Entity').getRecordTypeId();
       Test.startTest();
    Account legalEntityAccount = new Account(
        RecordTypeId = billingLeRtId,
        Name = 'Seed Legal Entity Acc',
        Crt_Client_Name__c = 'Seed Legal Entity Acc',
        Crt_Platform__c = 'CGrowth',
        Website = 'www.test.com',
        Crt_Sector__c = '1',
        Crt_Region__c = 'EMEA',
        Crt_Country__c = 'UA',
        Crt_Integration_Status__c = 'Active',
        BillingStreet = 'street',
        BillingPostalCode = '500049',
        BillingCity = 'Hyderabad',
        BillingCountry = 'Ukraine',
        Crt_SameAsBillingAddress__c = true,
        Crt_Last_Modified_Date_for_BRIM__c = System.Now()
    );
    insert legalEntityAccount;

    Contact leContact = new Contact(
        AccountId = legalEntityAccount.Id,
        LastName = 'LEContact',
        FirstName = 'Test',
        Email = 'le@example.com',
        vlocity_cmt__Status__c = 'Active'
    );
    insert leContact;

    vlocity_cmt__Subscription__c leSub = new vlocity_cmt__Subscription__c(
        Name = 'LE Sub',
        Crt_SF1_GUID__c = 'LEGUID1',
        vlocity_cmt__AccountId__c = legalEntityAccount.Id,
        Crt_Contracted_Agency__c = legalEntityAccount.Id,
        vlocity_cmt__StartDate__c = DateTime.now(),
        vlocity_cmt__EndDate__c = DateTime.now().addDays(5),
        vlocity_cmt__Status__c = 'Active',
        Crt_Override_Criteo_Entity__c = 'CRITEO Advertising (Beijing)',
        Crt_Grouping_Option__c = 'Client',
        Crt_Send_Bill_Option__c = 'Client & Agency',
        Crt_Custom_Billing_Group__c = 'LE Billing Group',
        Crt_Payment_Method__c = 'Transfer',
        Crt_StripeID__c = 'StripeLE',
        vlocity_cmt__SubscriptionNumber__c = 'S-LE-001',
        Crt_Integration_Status__c = 'Active',
        Crt_Brim_Cutoff__c = DateTime.now().addDays(25)
    );
    insert leSub;

    AccountContactRelation acr = [
        SELECT Id, Roles
        FROM AccountContactRelation 
        WHERE AccountId = :legalEntityAccount.Id 
        LIMIT 1
    ];
    acr.Roles = 'Bill Contact';

 
    update acr;
    Test.stopTest();

    List<Crt_Subscription_Contact_Relationship__c> scrs = [SELECT Id FROM Crt_Subscription_Contact_Relationship__c WHERE Crt_Contact__c = :leContact.Id];

    Assert.isTrue(scrs.size() > 0, 'Expected at least one SCR for legal entity branch');
  }
    
    
   @isTest
    static void insertACRForBillContactRoleExistingSCR() {
             Test.startTest();
        List<Account> acctList = [Select id, ParentId, Crt_Client_Name__c from Account where Crt_Client_Name__c = 'Legal Entity Account100'];
        List<Contact> contactList = [Select id, LastName from Contact where LastName = 'testLastName1'];
        List<AccountContactRelation> acrList = [Select id, Roles from AccountContactRelation where AccountId =: acctList[0].Id];
        Integer beforeInsertCount = [Select Count() from Crt_Subscription_Contact_Relationship__c];
        
        List<Account> acctList0 = [Select id, ParentId, Crt_Client_Name__c from Account where Crt_Client_Name__c = 'TestAccountL0'];

        
        AccountContactRelation actConRelation = new AccountContactRelation();
            actConRelation.AccountId = acctList[0].Id;
            actConRelation.ContactId = contactList[0].Id;
            actConRelation.Crt_CanReceiveInvoices__c = true;
        	actConRelation.Roles = 'Bill Contact';
        	actConRelation.StartDate = Date.today();
        insert actConRelation;
        AccountContactRelation actConRelation0 = new AccountContactRelation();
            actConRelation0.AccountId = acctList0[0].Id;
            actConRelation0.ContactId = contactList[0].Id;
        	actConRelation0.Roles = 'Bill Contact';
        	actConRelation0.StartDate = Date.today();
   
        	insert actConRelation0;
        Test.stopTest();
        Integer afterInsertCount = [Select Count() from Crt_Subscription_Contact_Relationship__c];
        List<Crt_Subscription_Contact_Relationship__c> subConRel = [Select id from Crt_Subscription_Contact_Relationship__c where Crt_Contact__c =: contactList[0].Id];
        System.assertEquals(beforeInsertCount < afterInsertCount,true,'Subscription Contact Relation created');
	}
	
	@isTest
    static void deleteACRForBillContactRoleExistingSCR() {
          Test.startTest();
        List<Account> acctList = [Select id, ParentId, Crt_Client_Name__c from Account where Crt_Client_Name__c = 'Legal Entity Account100'];
        List<Contact> contactList = [Select id, LastName from Contact where LastName = 'testLastName1'];
        List<AccountContactRelation> acrList = [Select id, Roles from AccountContactRelation where AccountId =: acctList[0].Id];
        
        List<Account> acctList0 = [Select id, ParentId, Crt_Client_Name__c from Account where Crt_Client_Name__c = 'TestAccountL0'];

        
        AccountContactRelation actConRelation = new AccountContactRelation();
            actConRelation.AccountId = acctList[0].Id;
            actConRelation.ContactId = contactList[0].Id;
            actConRelation.Crt_CanReceiveInvoices__c = true;
        	actConRelation.Roles = 'Bill Contact';
        insert actConRelation;
        AccountContactRelation actConRelation0 = new AccountContactRelation();
            actConRelation0.AccountId = acctList0[0].Id;
            actConRelation0.ContactId = contactList[0].Id;
        	actConRelation0.Roles = 'Bill Contact';
        insert actConRelation0;
        Integer beforeDeleteCount = [Select Count() from Crt_Subscription_Contact_Relationship__c];
      
        	delete actConRelation0;
        Test.stopTest();
        Integer afterDeleteCount = [Select Count() from Crt_Subscription_Contact_Relationship__c];
        List<Crt_Subscription_Contact_Relationship__c> subConRel = [Select id from Crt_Subscription_Contact_Relationship__c where Crt_Contact__c =: contactList[0].Id];
        System.assertEquals(beforeDeleteCount == afterDeleteCount,true,'Subscription Contact Relation created');
	}    
    
    @IsTest
    static void testMultiPicklistHelpers() {
        String v = 'A;B';

        v = Crt_Service_AccountContactRelation.addMultiPicklistValues(v, 'B;C');
        System.assertEquals('A;B;C', v);

        v = Crt_Service_AccountContactRelation.removeMultiPicklistValues(v, 'B');
        System.assertEquals('A;C', v);

        v = Crt_Service_AccountContactRelation.removeMultiPicklistValues(v, 'A;C');
        System.assertEquals(null, v);
    }
}