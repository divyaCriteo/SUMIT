/**
 * @description       : Test Class for Account Trigger 
 * @author            : Vasantha Shanmukha(Salesforce)
 * @group             : 
 * @last modified on  : 29-11-2024
 * @last modified by  : Vasantha Shanmukha(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   29-11-2024   Vasantha Shanmukha(Salesforce)   Initial Version
 * 2.0   30-01-2023   Dinesh Kumar Voonna(Salesforce)  Created Setup Method and update the class to cover SF1-554 changes
 * 3.0   10-03-2025   Sumit Otari(Salesforce)          Added method to the class to cover SF1-496 changes
 * 4.0   01-04-2025   Kalyani Vairagade (LTIM)         Added method to the class to cover SF1-1038 changes
**/

@isTest
public class Crt_Account_HandlerTest {
    private static final Id LEGALENTITY_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Crt_Helper_Account.RECTYPE_ACCLEGALENTITY).getRecordTypeId(); 
    private static final Id BILLINGADDRESS_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Crt_Helper_Account.RECTYPE_BILLINGACCADD).getRecordTypeId();
    private static final Id DIRECTOPSACC_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
    private static final String NO_BYPASS_USERNAME = 'pasdebypass@sysadmincriteo.user';
    private static final String ACCOUNTRTDIRECTSERVICE = 'Crt_RT_Account_Direct_Service_Account';
    private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTSERVICE).getRecordTypeId();
    @TestSetup
    static void makeData(){
        // Configure DMLOptions to bypass duplicate detection during test setup
        Database.DMLOptions dml = new Database.DMLOptions();
        dml.DuplicateRuleHeader.allowSave = true;
        dml.DuplicateRuleHeader.runAsCurrentUser = true;
        
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(NO_BYPASS_USERNAME);
        userWithByPassToInsert.Crt_Bypass_Validation_Rules__c = TRUE;
        insert userWithByPassToInsert;

        Crt_Test_Factory_User.assignSystemAdminPermissionSetGroup(userWithByPassToInsert.Id);
        

        System.runAs(userWithByPassToInsert){
            List<Account> accountList = new list<Account>();

            Account legalEntityAcc = new Account(RecordTypeId = LEGALENTITY_RECORDTYPEID,
                                                    Crt_Client_Name__c='Legal Entity Account1',
                                                    Crt_Platform__c = 'CGrowth',
                                                    Website = 'www.test.com',
                                                    Crt_Sector__c = '1',
                                                   // Crt_Vertical__c = '200009',
                                                   // Crt_Sub_Vertical__c = '159',
                                                    Crt_Region__c = 'APAC',
                                                    Crt_Country__c = 'IN',
                                                    BillingStreet = 'street',
                                                    BillingPostalCode = '500049',
                                                    BillingState = 'Andaman and Nicobar Islands',
                                                    BillingCity = 'Hyderabad',
                                                    BillingCountry = 'India',
                                                    Crt_Integration_Status__c = Crt_Helper_Account.CONST_ACTIVE,
                                                    ShippingStreet = 'street',
                                                    ShippingCity = 'Hyderabad',
                                                    ShippingPostalCode = '500049',
                                                    ShippingCountryCode = 'IN',
                                                    ShippingStateCode = 'AN',
                                                    Name = 'Legal Entity Acc Name',
                                                    Crt_Last_Modified_Date_for_BRIM__c=System.Now()
                                                    );

            Account legalEntityAcc2 = new Account(RecordTypeId = LEGALENTITY_RECORDTYPEID,
                                                    Crt_Client_Name__c='Legal Entity Account2',
                                                    Crt_Platform__c = 'CGrowth',
                                                    Website = 'www.test.com',
                                                   // Crt_Sector__c = '1',
                                                   // Crt_Vertical__c = '200009',
                                                   // Crt_Sub_Vertical__c = '159',
                                                    Crt_Region__c = 'AMERICAS',
                                                    Crt_Country__c = 'CU',
                                                    BillingStreet = 'street',
                                                    BillingPostalCode = '500049',
                                                    BillingState = '',
                                                    BillingCity = 'Hyderabad',
                                                    BillingCountry = 'Cuba',
                                                    Crt_Integration_Status__c = Crt_Helper_Account.CONST_ACTIVE,
                                                    ShippingStreet = 'street',
                                                    ShippingCity = 'Hyderabad',
                                                    ShippingPostalCode = '500049',
                                                    ShippingCountryCode = 'IN',
                                                    ShippingStateCode = 'AN',
                                                    Name = 'Legal Entity Acc Name2',
                                                    Crt_Last_Modified_Date_for_BRIM__c=System.Now()
                                                    );
            accountList.add(legalEntityAcc2);

            Account directAcc = new Account(RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
                                                    Crt_Client_Name__c='DirectOpAccount',
                                                    Crt_Platform__c = 'CGrowth',
                                                    Crt_Client_Type__c = 'Retailer',
                                                    Crt_Client_Sub_type__c = 'Retailer',
                                                    Crt_Campaign_Currency__c='INR',
                                                    Crt_Client_Status__c = 'New',
                                                    Crt_Client_Segment__c='CGrowth L',
                                                    Website = 'www.test.com',
                                                    Crt_Sector__c = '1',
                                                    Crt_Vertical__c = '200009',
                                                    Crt_Sub_Vertical__c = '159',
                                                    Crt_Region__c = 'APAC',
                                                    Crt_Country__c = 'IN',
                                                    Crt_Account_Level__c = 'L1');
           
            
            accountList.add(legalEntityAcc);
            accountList.add(directAcc);
            Database.insert(accountList, dml);
            
            Account billingAddressAcc = new Account(RecordTypeId = BILLINGADDRESS_RECORDTYPEID,
                                                    Crt_Client_Name__c='Billing Address Account',
                                                    Crt_Platform__c = 'CGrowth',
                                                    Website = 'www.test.com',
                                                   // Crt_Sector__c = '1',
                                                   // Crt_Vertical__c = '200009',
                                                    //Crt_Sub_Vertical__c = '159',
                                                    Crt_Region__c = 'APAC',
                                                    Crt_Country__c = 'IN',
                                                    BillingStreet = 'street',
                                                    BillingPostalCode = '500049',
                                                    BillingCity = 'Hyderabad',
                                                    BillingCountryCode = 'IN',
                                                    ShippingStreet = 'street',
                                                    ShippingPostalCode = '500049',
                                                    ShippingStateCode = 'AN',
                                                    ShippingCity = 'Hyderabad',
                                                    ShippingCountryCode = 'IN',
                                                    Crt_Custom_Parent_Account__c = accountList[0].Id,
                                                    Name = 'Billing Account Name'
                                                    );
            System.debug('In make data billing account');
            System.debug('billingAddressAcc: ' + billingAddressAcc);
            Database.insert(billingAddressAcc, dml);
            System.debug('billingAddressAcc: ' + billingAddressAcc);
			
			Account operationalAccount = new Account(RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
                                            Name = 'Operational Account',                                    
                                            Crt_Client_Name__c='TestAccount890',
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
        Database.insert(operationalAccount, dml);
			Account serviceAccount = new Account(RecordTypeId = DIRECTSERVICEACCOUNT,
                                            Name = 'Service Account',                                    
                                            Crt_Client_Name__c='TestAccount',
                                            Crt_Client_Type__c = 'Advertiser',
                                            Crt_Client_Sub_type__c = 'Brand',
                                            Crt_Client_Status__c = 'New',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN',
                                            Crt_Platform__c = 'Cmax',
                                            Crt_Platform_ID__c = '378542025156714496',
                                            ParentId = operationalAccount.Id);
        Database.insert(serviceAccount, dml);
			vlocity_cmt__Subscription__c subscriptionRecord = new vlocity_cmt__Subscription__c(Name = 'TestSubscription',
                                                        Crt_SF1_GUID__c = 'Test001GUID',
                                                        vlocity_cmt__StartDate__c = datetime.now(),
                                                        vlocity_cmt__EndDate__c = datetime.now().addDays(20),
                                                        vlocity_cmt__AccountId__c = operationalAccount.Id,
                                                        Crt_Service_Account__c = serviceAccount.Id,                                
                                                        Crt_Override_Criteo_Entity__c = 'CRITEO Advertising (Beijing)',
                                                        Crt_Grouping_Option__c = 'Client',
                                                        Crt_Send_Bill_Option__c = 'Client & Agency',
                                                        Crt_Custom_Billing_Group__c = 'test billing group',
                                                        Crt_Split_Option__c = 'By Campaign',
                                                        Crt_Payment_Method__c = 'Transfer',
                                                        Crt_StripeID__c = 'Stripe ID',
                                                        vlocity_cmt__SubscriptionNumber__c = 'S-002',
                                                        Crt_Integration_Status__c = 'Active',
            											vlocity_cmt__Status__c = 'Active',                                  
                                                        Crt_Brim_Cutoff__c = datetime.now().addDays(25));
        Database.insert(subscriptionRecord, dml);
        }
    }

    // Helper method to update records while bypassing duplicate detection
    private static void updateRecordWithDuplicateBypass(SObject record) {
        Database.DMLOptions dml = new Database.DMLOptions();
        dml.DuplicateRuleHeader.allowSave = true;
        dml.DuplicateRuleHeader.runAsCurrentUser = true;
        Database.update(record, dml);
    }

    @isTest
    static void accountAfterInsertTest() {
          Test.startTest();
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
            Account legalAddressAcc = [select id,BillingStreet,Crt_SF1_GUID__c from Account where Crt_Sector__c = '1' AND Recordtypeid =: LEGALENTITY_RECORDTYPEID AND Crt_Integration_Status__c =: Crt_Helper_Account.CONST_ACTIVE LIMIT 1];
           
          
            legalAddressAcc.BillingStreet = 'Street Updated3';
            updateRecordWithDuplicateBypass(legalAddressAcc);

            Assert.isNotNull(legalAddressAcc.Crt_SF1_GUID__c, 'GUID should be populated');
        }        
                    Test.stopTest();

    } 

    @isTest
    static void publishInvalidPlatformEventTest() {
                    Test.startTest();
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
            Account legalAddressAcc = [select id,BillingStreet,Crt_SF1_GUID__c from Account where Recordtypeid =: LEGALENTITY_RECORDTYPEID AND Crt_Integration_Status__c =: Crt_Helper_Account.CONST_ACTIVE LIMIT 1];
            

            legalAddressAcc.BillingStreet = 'Street Updated3';
            updateRecordWithDuplicateBypass(legalAddressAcc);
            Test.getEventBus().fail();


            Assert.isNotNull(legalAddressAcc.Crt_SF1_GUID__c, 'GUID should be populated');
        }      
                    Test.stopTest();  
    } 

    @isTest
    static void publishInvalidPlatformEventTestWithException(){
                Test.StartTest();
        Crt_LEPFEvent_FailureSuccessCallback cls = new Crt_LEPFEvent_FailureSuccessCallback(null);
  
        cls.onFailure(null);
              Test.stopTest();
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];

        System.assertEquals(1, logs.size(), 'One log record should be inserted');
    }

    //SF1-535 method to test FLOW [AUTO][Account] Account Fields Mapper website url update
    @isTest
    static void websiteUrlFormatingTestForFlow() {
                    Test.startTest();
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
            Account accOA = [select id,website,Crt_Account_Level__c from Account where Recordtypeid =: DIRECTOPSACC_RECORDTYPEID LIMIT 1];
            

            accOA.website = 'http://www.google.com';
            update accOA;

  
            Account updatedOA = [select id, website from Account where Recordtypeid =: DIRECTOPSACC_RECORDTYPEID LIMIT 1];
            Assert.isNotNull(accOA.website, 'Website Updated with valid url');
            System.assertEquals('https://www.google.com', updatedOA.website , 'The Website formated correctly.');
            
        }        
                    Test.stopTest();
    }

    //SF1-496 method to test Country Risk Assessment on insert
    @isTest
    static void accountBeforeInsertTest() {
                    Test.startTest();
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {

            Account legalAddressAcc = [select id,Crt_Country_Risk_Assessment__c from Account where Recordtypeid =: LEGALENTITY_RECORDTYPEID AND Name = 'Legal Entity Acc Name' LIMIT 1];

            Assert.areEqual('Medium',legalAddressAcc.Crt_Country_Risk_Assessment__c, 'Country Risk Assessment is updated');
            
        }        
                    Test.stopTest();
    } 

  //SF1-496 method to test Country Risk Assessment on update
     @isTest
    static void accountBeforeUpdateTest() {
                 Test.startTest();
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
   
            Account legalAddressAcc = [select id,Crt_Country_Risk_Assessment__c,Crt_Country__c,BillingCountry from Account where Recordtypeid =: LEGALENTITY_RECORDTYPEID AND Crt_Integration_Status__c =: Crt_Helper_Account.CONST_ACTIVE LIMIT 1];
            
            legalAddressAcc.BillingCountry = 'Cuba';
            legalAddressAcc.Crt_Region__c = 'AMERICAS';
            legalAddressAcc.Crt_Country__c = 'CU';
            update legalAddressAcc;

            Account noGoResultObj = [select id,Crt_Country_Risk_Assessment__c,BillingCountry,Crt_Country__c from Account where id =: legalAddressAcc.Id LIMIT 1];
           
    
            Assert.areEqual('No Go',noGoResultObj.Crt_Country_Risk_Assessment__c, 'Country Risk Assessment is updated');
            
        }        
                Test.stopTest();
    } 

  //SF1-496 method to test Country Risk Assessment on update
   @isTest
    static void accountBeforeUpdateForNoGoTest() {
          Test.startTest();
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
          
            Account legalAddressAcc = [select id,Crt_Country_Risk_Assessment__c,Crt_Country__c,BillingCountry from Account where Recordtypeid =: LEGALENTITY_RECORDTYPEID AND  Name = 'Legal Entity Acc Name2' LIMIT 1];
            
            legalAddressAcc.BillingCountry = 'India';
            legalAddressAcc.BillingState = 'Andaman and Nicobar Islands';
            legalAddressAcc.Crt_Region__c = 'APAC';
            legalAddressAcc.Crt_Country__c = 'IN';
            update legalAddressAcc;

            Account noGoResultObj = [select id,Crt_Country_Risk_Assessment__c,BillingCountry,Crt_Country__c from Account where id =: legalAddressAcc.Id LIMIT 1];
           
         
            Assert.areEqual('Medium',noGoResultObj.Crt_Country_Risk_Assessment__c, 'Country Risk Assessment is updated');
            
        }     
           Test.stopTest();
    } 
    
    //SF1-1038 method to test credit segment based on OA client segment of OA
    @isTest
    static void updateCreditSegmentOnClientSegChangeTest() {
                     Test.startTest();
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
              Account legalEntityAcc = [Select id, Name from  Account Where Crt_Client_Name__c='Legal Entity Account1' limit 1];
              Account directAcc = [Select id, Name,Crt_Client_Segment__c from  Account Where Crt_Client_Name__c='DirectOpAccount' limit 1];
               

               Crt_Account_Relationship__c accRelObj = new Crt_Account_Relationship__c(
                        Crt_Relation_Type__c = 'Managed by',
                        Crt_From_Account__c = directAcc.Id,
                        Crt_To_Account__c = legalEntityAcc.Id,
                        Crt_Start_Date__c = Date.today().addDays(3),
                        Crt_End_Date__c = Date.today().addDays(5)
                    );
                    
                    Insert accRelObj;
                    directAcc.Crt_Client_Segment__c='CGrowth XL';
                    updateRecordWithDuplicateBypass(directAcc);
   
          Crt_Account_Relationship__c result1 = [Select Id, Crt_To_Account__r.Crt_Credit_Segmentation__c,Crt_Relation_Status__c From Crt_Account_Relationship__c Where Id =:accRelObj.Id]; 
         System.Assert.areEqual('CS6',  result1.Crt_To_Account__r.Crt_Credit_Segmentation__c );
        }        
                  Test.stopTest();
    } 
    
    //SF1-989 method to test credit segment based on Custom credit segmentation
    @isTest
    static void updateCreditSegmentOnCustomCreditSegmentationChangeTest() {
                     Test.startTest();
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
              Account legalEntityAcc = [Select id, Name,Crt_Custom_Credit_Segmentation__c from  Account Where Crt_Client_Name__c='Legal Entity Account1' limit 1];
              Account directAcc = [Select id, Name,Crt_Client_Segment__c from  Account Where Crt_Client_Name__c='DirectOpAccount' limit 1];
               

               Crt_Account_Relationship__c accRelObj = new Crt_Account_Relationship__c(
                        Crt_Relation_Type__c = 'Managed by',
                        Crt_From_Account__c = directAcc.Id,
                        Crt_To_Account__c = legalEntityAcc.Id,
                        Crt_Start_Date__c = Date.today().addDays(3),
                        Crt_End_Date__c = Date.today().addDays(5)
                    );
                    
                    Insert accRelObj;
                    directAcc.Crt_Client_Segment__c='CGrowth XL';
                    updateRecordWithDuplicateBypass(directAcc);
            		legalEntityAcc.Crt_Custom_Credit_Segmentation__c='CS1';
            		updateRecordWithDuplicateBypass(legalEntityAcc);

          Crt_Account_Relationship__c result1 = [Select Id, Crt_To_Account__r.Crt_Credit_Segmentation__c,Crt_Relation_Status__c From Crt_Account_Relationship__c Where Id =:accRelObj.Id]; 
         System.Assert.areEqual('CS1',  result1.Crt_To_Account__r.Crt_Credit_Segmentation__c );
        }      
                     Test.stopTest();  
    } 
    
    //SF1-989 method to test credit segment based on OMR Change
    @isTest
    static void updateCreditSegmentOnOmrChangeTest() {
            Test.startTest();
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
              Account legalEntityAcc = [Select id, Name,Crt_Observed_Monthly_Revenue__c from  Account Where Crt_Client_Name__c='Legal Entity Account1' limit 1];
              Account directAcc = [Select id, Name,Crt_Client_Segment__c from  Account Where Crt_Client_Name__c='DirectOpAccount' limit 1];
               
         
               Crt_Account_Relationship__c accRelObj = new Crt_Account_Relationship__c(
                        Crt_Relation_Type__c = 'Managed by',
                        Crt_From_Account__c = directAcc.Id,
                        Crt_To_Account__c = legalEntityAcc.Id,
                        Crt_Start_Date__c = Date.today().addDays(3),
                        Crt_End_Date__c = Date.today().addDays(5)
                    );
                    
                    Insert accRelObj;
                    directAcc.Crt_Client_Segment__c='CGrowth XL';
                    updateRecordWithDuplicateBypass(directAcc);
            		legalEntityAcc.Crt_Observed_Monthly_Revenue__c=200;
            		updateRecordWithDuplicateBypass(legalEntityAcc);
          
          Crt_Account_Relationship__c result1 = [Select Id, Crt_To_Account__r.Crt_Credit_Segmentation__c,Crt_Relation_Status__c From Crt_Account_Relationship__c Where Id =:accRelObj.Id]; 
         System.Assert.areEqual('CS6',  result1.Crt_To_Account__r.Crt_Credit_Segmentation__c );
        }        
           Test.stopTest();
    }

@isTest
    static void DOATEST() {
          Test.startTest();
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
             Account DOAAcc = [Select id, Name,Crt_Client_Name__c from  Account Where Crt_Client_Name__c ='TestAccount' limit 1];
           
               DOAAcc.Crt_Client_Name__c = 'test DOA Update';
			 Update DOAAcc; 	 
			 	
          
        }        
           Test.stopTest();
    }
}