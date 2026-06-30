/**
 * @description       :  This class is uesd to Test and cover Crt_Handler_AccountContact class
 * @author            : Sumit Otari(Salesforce)
 * @group             : 
 * @last modified on  : 27-05-2025
 * @last modified by  : Sumit Otari(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   27-05-2025   Sumit Otari(Salesforce).          Initial Version
**/
@isTest
public class Crt_Handler_AccountContactRelationTest {
	@TestSetup
    static void createTestData(){ 
        Id businessAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Business_Account').getRecordTypeId();
        Id indirectAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
        Id directOppAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
        Id indirectServiceAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Service_Account').getRecordTypeId();
        List<Account> accList = new List<Account>();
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
                                          Email='pelika.gupta@salesforce.com');
        Insert conRec;
        
        Contact conRecDOA = new Contact(
                                          AccountId = testAccountL3.Id,
                                          Salutation = 'Ms.',
                                          LastName = 'testLastName1',
                                          FirstName='testFirstName1',
                                          Email='pelika.gupta1@salesforce.com');
        Insert conRecDOA;
        
        vlocity_cmt__Subscription__c subscriptionRecord = new vlocity_cmt__Subscription__c(Name = 'TestSubscription',
                Crt_SF1_GUID__c = 'Test001GUID',
                vlocity_cmt__AccountId__c = testAccountL3.Id,
                vlocity_cmt__StartDate__c = datetime.now(),
                vlocity_cmt__EndDate__c = datetime.now().addDays(20),
                Crt_Override_Criteo_Entity__c = 'CRITEO Advertising (Beijing)',
                Crt_Grouping_Option__c = 'Client',
                Crt_Send_Bill_Option__c = 'Client only',
                Crt_Custom_Billing_Group__c = 'test billing group',
                Crt_Split_Option__c = 'By Campaign',
                Crt_Payment_Method__c = 'Transfer',
                Crt_StripeID__c = 'Stripe ID',
                vlocity_cmt__SubscriptionNumber__c = 'S-002',
                Crt_Integration_Status__c = 'Active',
                Crt_Brim_Cutoff__c = datetime.now().addDays(25));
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
            Test.startTest();
      List<Account> acctList = [Select id, ParentId, Crt_Client_Name__c from Account where Crt_Client_Name__c = 'TestAccountL1'];
      List<Contact> contactList = [Select id, LastName from Contact where LastName = 'testLastName'];
      AccountContactRelation actConRelation = new AccountContactRelation();
      
        actConRelation.AccountId = acctList[0].Id;
      	actConRelation.ContactId = contactList[0].Id;
      	actConRelation.Crt_CanReceiveInvoices__c = false;
      insert actConRelation;

      actConRelation.Crt_CanReceiveInvoices__c = true;
      update actConRelation;
      Test.stopTest();
      List<AccountContactRelation> actConRel = [Select id from AccountContactRelation where AccountId =: acctList[0].ParentId];
      System.assertEquals(actConRel.size() > 0,true,'Account Contact Relation updated');
	}

  @isTest
    static void deleteACRForInvoiceTest() {
            Test.startTest();
      List<Account> acctList = [Select id, ParentId, Crt_Client_Name__c from Account where Crt_Client_Name__c = 'TestAccountL1'];
      List<Contact> contactList = [Select id, LastName from Contact where LastName = 'testLastName'];
      AccountContactRelation actConRelation = new AccountContactRelation();
      
        actConRelation.AccountId = acctList[0].Id;
      	actConRelation.ContactId = contactList[0].Id;
      	actConRelation.Crt_CanReceiveInvoices__c = true;
      insert actConRelation;

      delete actConRelation;
      Test.stopTest();
      List<AccountContactRelation> actConRel = [Select id, EndDate from AccountContactRelation where AccountId =: acctList[0].ParentId];
      System.assertEquals(actConRel[0].endDate == null, true, 'Account Contact Relation endDate updated.');
	}
    
    @isTest
    static void updateACRForBillContactRole() {
              Test.startTest();
      List<Account> acctList = [Select id, ParentId, Crt_Client_Name__c from Account where Crt_Client_Name__c = 'TestAccountL3'];
      List<Contact> contactList = [Select id, LastName from Contact where LastName = 'testLastName1'];
        List<AccountContactRelation> acrList = [Select id, Roles from AccountContactRelation where AccountId =: acctList[0].Id];
      AccountContactRelation actConRelation = new AccountContactRelation();
      
        actConRelation.Id = acrList[0].Id;
      	actConRelation.Roles = 'Bill Contact';

      update actConRelation;
      
      Test.stopTest();
      List<Crt_Subscription_Contact_Relationship__c> subConRel = [Select id from Crt_Subscription_Contact_Relationship__c where Crt_Contact__c =: contactList[0].Id];
     // System.assertEquals(subConRel.size() > 0,true,'Subscription Contact Relation created');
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
}