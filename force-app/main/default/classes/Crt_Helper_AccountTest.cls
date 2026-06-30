/**
 * @description       :  This class is used to test and cover  Crt_Helper_AccountTest class
 * @author            : Dinesh Kumar Voonna(Salesforce)
 * @group             : 
 * @last modified on  : 30-01-2025
 * @last modified by  : Dinesh Kumar Voonna(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   30-01-2025   Dinesh Kumar Voonna(Salesforce)   Initial Version
 * 1.1   01-08-2025   Subhashish Sahu(LTIM)             SF1-22959 - Added Subscription in updateCreditSegmentOnClientSegChangeTest for covering preparePayloadForOperationalAccount
**/
@isTest
public class Crt_Helper_AccountTest {
	private static final Id LEGALENTITY_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Crt_Helper_Account.RECTYPE_ACCLEGALENTITY).getRecordTypeId(); 
    private static final Id BILLINGADDRESS_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Crt_Helper_Account.RECTYPE_BILLINGACCADD).getRecordTypeId();
    private static final Id DIRECTOPSACC_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
    private static final String NO_BYPASS_USERNAME = 'pasdebypass@sysadmincriteo.user';
    private static final String NO_BYPASS_AUTOMATIONS_USERNAME = 'pasdebypassautomations@sysadmincriteo.user';


    @TestSetup
    static void makeData(){
        User userWithByPassAutomationsToInsert = Crt_Test_Factory_User.generateSysAdminUser(NO_BYPASS_AUTOMATIONS_USERNAME);
        userWithByPassAutomationsToInsert.Crt_Bypass_Automations__c = TRUE;
        userWithByPassAutomationsToInsert.Crt_Bypass_Validation_Rules__c = TRUE;
        insert userWithByPassAutomationsToInsert;
        
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(NO_BYPASS_USERNAME);
        userWithByPassToInsert.Crt_Bypass_Validation_Rules__c = TRUE;
        insert userWithByPassToInsert;
        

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
            insert accountList;
            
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
            insert billingAddressAcc;
            System.debug('billingAddressAcc: ' + billingAddressAcc);
        }
    }

    @isTest
    static void accountAfterInsertTest() {
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_AUTOMATIONS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
            Account legalAddressAcc = [select id,BillingStreet,Crt_SF1_GUID__c from Account where Crt_Sector__c = '1' AND Recordtypeid =: LEGALENTITY_RECORDTYPEID AND Crt_Integration_Status__c =: Crt_Helper_Account.CONST_ACTIVE LIMIT 1];
           
            Test.startTest();
            legalAddressAcc.BillingStreet = 'Street Updated3';
            update legalAddressAcc;
            Test.stopTest();

            Assert.isNotNull(legalAddressAcc.Crt_SF1_GUID__c, 'GUID should be populated');
        }        
    } 

    @isTest
    static void publishInvalidPlatformEventTest() {
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_AUTOMATIONS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
            Account legalAddressAcc = [select id,BillingStreet,Crt_SF1_GUID__c from Account where Recordtypeid =: LEGALENTITY_RECORDTYPEID AND Crt_Integration_Status__c =: Crt_Helper_Account.CONST_ACTIVE LIMIT 1];
            
            Test.startTest();
            legalAddressAcc.BillingStreet = 'Street Updated3';
            update legalAddressAcc;
            Test.getEventBus().fail();
            Test.stopTest();

            Assert.isNotNull(legalAddressAcc.Crt_SF1_GUID__c, 'GUID should be populated');
        }        
    } 

    @isTest
    static void publishInvalidPlatformEventTestWithException(){
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
            Crt_LEPFEvent_FailureSuccessCallback cls = new Crt_LEPFEvent_FailureSuccessCallback(null);
            Test.StartTest();
            cls.onFailure(null);
            Test.stopTest();
            List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
            System.assertEquals(1, logs.size(), 'One log record should be inserted');
        }
    }

    //SF1-535 method to test FLOW [AUTO][Account] Account Fields Mapper website url update
    @isTest
    static void websiteUrlFormatingTestForFlow() {
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
            Account accOA = [select id,website,Crt_Account_Level__c from Account where Recordtypeid =: DIRECTOPSACC_RECORDTYPEID LIMIT 1];
            
            Test.startTest();
            accOA.website = 'http://www.google.com';
            update accOA;
            Test.stopTest();
  
            Account updatedOA = [select id, website from Account where Recordtypeid =: DIRECTOPSACC_RECORDTYPEID LIMIT 1];
            Assert.isNotNull(accOA.website, 'Website Updated with valid url');
            System.assertEquals('https://www.google.com', updatedOA.website , 'The Website formated correctly.');
            
        }        
    }

    //SF1-496 method to test Country Risk Assessment on insert
    @isTest
    static void accountBeforeInsertTest() {
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
            Test.startTest();
            Account legalAddressAcc = [select id,Crt_Country_Risk_Assessment__c from Account where Recordtypeid =: LEGALENTITY_RECORDTYPEID AND Name = 'Legal Entity Acc Name' LIMIT 1];
            Test.stopTest();
            Assert.areEqual('Medium',legalAddressAcc.Crt_Country_Risk_Assessment__c, 'Country Risk Assessment is updated');
            
        }        
    } 

  //SF1-496 method to test Country Risk Assessment on update
     @isTest
    static void accountBeforeUpdateTest() {
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
            Test.startTest();
            Account legalAddressAcc = [select id,Crt_Country_Risk_Assessment__c,Crt_Country__c,BillingCountry from Account where Recordtypeid =: LEGALENTITY_RECORDTYPEID AND Crt_Integration_Status__c =: Crt_Helper_Account.CONST_ACTIVE LIMIT 1];
            
            legalAddressAcc.BillingCountry = 'Cuba';
            legalAddressAcc.Crt_Region__c = 'AMERICAS';
            legalAddressAcc.Crt_Country__c = 'CU';
            update legalAddressAcc;

            Account noGoResultObj = [select id,Crt_Country_Risk_Assessment__c,BillingCountry,Crt_Country__c from Account where id =: legalAddressAcc.Id LIMIT 1];
           
            Test.stopTest();
            Assert.areEqual('No Go',noGoResultObj.Crt_Country_Risk_Assessment__c, 'Country Risk Assessment is updated');
            
        }        
    } 

  //SF1-496 method to test Country Risk Assessment on update
   @isTest
    static void accountBeforeUpdateForNoGoTest() {
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
            Test.startTest();
            Account legalAddressAcc = [select id,Crt_Country_Risk_Assessment__c,Crt_Country__c,BillingCountry from Account where Recordtypeid =: LEGALENTITY_RECORDTYPEID AND  Name = 'Legal Entity Acc Name2' LIMIT 1];
            
            legalAddressAcc.BillingCountry = 'India';
            legalAddressAcc.BillingState = 'Andaman and Nicobar Islands';
            legalAddressAcc.Crt_Region__c = 'APAC';
            legalAddressAcc.Crt_Country__c = 'IN';
            update legalAddressAcc;

            Account noGoResultObj = [select id,Crt_Country_Risk_Assessment__c,BillingCountry,Crt_Country__c from Account where id =: legalAddressAcc.Id LIMIT 1];
           
            Test.stopTest();
            Assert.areEqual('Medium',noGoResultObj.Crt_Country_Risk_Assessment__c, 'Country Risk Assessment is updated');
            
        }     
    } 
    
    //SF1-1038 method to test credit segment based on OA client segment of OA
    @isTest
    static void updateCreditSegmentOnClientSegChangeTest() {
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
       // System.runAs(noByPass) {
              Account legalEntityAcc = [Select id, Name from  Account Where Crt_Client_Name__c='Legal Entity Account1' limit 1];
              Account directAcc = [Select id, Name,Crt_Client_Segment__c from  Account Where Crt_Client_Name__c='DirectOpAccount' limit 1];
              vlocity_cmt__Subscription__c Subs = new vlocity_cmt__Subscription__c();
             		Subs.vlocity_cmt__AccountId__c =   directAcc.Id;
				  	Subs.Crt_Integration_Status__c = 'Active';
					Subs.vlocity_cmt__Status__c = 'Active';
					Subs.vlocity_cmt__SubscriptionNumber__c = '12345';
					insert Subs;
             Test.startTest();
               Crt_Account_Relationship__c accRelObj = new Crt_Account_Relationship__c(
                        Crt_Relation_Type__c = 'Managed by',
                        Crt_From_Account__c = directAcc.Id,
                        Crt_To_Account__c = legalEntityAcc.Id,
                        Crt_Start_Date__c = Date.today().addDays(3),
                        Crt_End_Date__c = Date.today().addDays(5)
                    );
                    
                    Insert accRelObj;
                    directAcc.Crt_Client_Segment__c='CGrowth XL';
                    update directAcc;
             Test.stopTest();
          Crt_Account_Relationship__c result1 = [Select Id, Crt_To_Account__r.Crt_Credit_Segmentation__c,Crt_Relation_Status__c From Crt_Account_Relationship__c Where Id =:accRelObj.Id]; 
         System.Assert.areEqual('CS6',  result1.Crt_To_Account__r.Crt_Credit_Segmentation__c );
       // }        
    } 
    
    }