/*
Class Name : Crt_Helper_DownstreamRequestTest
Description : This class is used for code coverage of Crt_Helper_DownstreamRequest
Author : 
Created date : 
* Modifications Log
* Ver   Date         Author              Modification
* 1.1  09/25/2025   Subhashish          SF1-23133 : Removed BillingState from legalEntityAcc Creation
* 1.2  07/11/2025   Bartosz Jagiello    SF1-24634 : Order Flow - Order reference new management
* 1.3  20/11/2025   Kalyani             SF1-25932 : Change Order submission payload Change test
*/
@isTest
private class Crt_Helper_DownstreamRequestTest {
    private static final String ACCOUNTRTDIRECTSERVICE = 'Crt_RT_Account_Direct_Service_Account';
    private static final String ACCOUNTRTLEGALENTITY = 'Crt_RT_Account_Billing_Account_Legal_Entity';
    private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(AccountRTDirectService).getRecordTypeId();
    private static final Id LEGALENTITYACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(AccountRTLegalEntity).getRecordTypeId();
    private static final Id DIRECTOPSACC_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
    
    @TestSetup 
    static void testDataSetup(){
        User bypassUser = Crt_Test_Factory_User.generateSysAdminUser('dsreqhelper@bypass.test.com');
        bypassUser.Crt_Bypass_Automations__c = true;
        bypassUser.Crt_Bypass_Validation_Rules__c = true;
        insert bypassUser;
        System.runAs(bypassUser) {
            Crt_Test_Factory_User.assignSystemAdminPermissionSetGroup(bypassUser.Id);
        }
        
        System.runAs(bypassUser) {
        Account directAcc = new Account(RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
                                        Crt_Client_Name__c='DirectOpAccount',
                                        Crt_Platform__c = 'CGrowth',
                                        Crt_Client_Type__c = 'Retailer',
                                        Crt_Client_Sub_type__c = 'Retailer',
                                        Crt_Campaign_Currency__c='INR',
                                        Crt_Client_Status__c = 'New',
                                        Website = 'www.test.com',
                                        Crt_Sector__c = '1',
                                        Crt_Vertical__c = '200009',
                                        Crt_Sub_Vertical__c = '159',
                                        Crt_Region__c = 'APAC',
                                        Crt_Country__c = 'IN',
                                        Crt_Account_Level__c = 'L1',
                                       	Name = 'Direct Acc Name');
        
        
        insert directAcc;
        
        Account testServiceAccount = new Account(RecordTypeId = DIRECTSERVICEACCOUNT,
                                                 Name = 'Business Test3',                                    
                                                 Crt_Client_Name__c='TestAccount',
                                                 Crt_Platform__c = 'CGrowth',
                                                 Crt_Client_Type__c = 'Advertiser',
                                                 Crt_Client_Sub_type__c = 'Brand',
                                                 Crt_Client_Status__c = 'New',
                                                 Website = 'www.test.com',
                                                 Crt_Sector__c = '1',
                                                 Crt_Vertical__c = '200009',
                                                 Crt_Sub_Vertical__c = '159',
                                                 Crt_Region__c = 'APAC',
                                                 Crt_Country__c = 'IN');
        insert testServiceAccount;
        Account testLegalAccount = new Account(RecordTypeId = LEGALENTITYACCOUNT,
                                               Name = 'Business Test2',                                    
                                               Crt_Client_Name__c='TestAccount',
                                               Crt_Platform__c = 'CGrowth',
                                               Crt_Client_Status__c = 'New',
                                               Website = 'www.test.com',
                                               Crt_Sector__c = '1',
                                               Crt_Vertical__c = '200009',
                                               Crt_Sub_Vertical__c = '159',
                                               Crt_Region__c = 'AMERICAS',
                                               Crt_Country__c = 'CU',
                                               Crt_SF1_GUID__c = 'LegalEntityGUID',
                                               Crt_Name_Local__c = 'Local Name',
                                               Crt_Company_VAT_Number__c = '333441',
                                               vlocity_cmt__TaxExemptionType__c = 'Non-exempt',
                                               BillingStreet = 'street',
                                               BillingPostalCode = '500049',
                                               BillingCity = 'Hyderabad',
                                               BillingCountry = 'Cuba',
                                               Crt_SameAsBillingAddress__c = true);
        insert testLegalAccount;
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
            AccountId = directAcc.id,
            StageName = 'Prospect Identified',
            Pricebook2Id = pricebk.Id,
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
            OpportunityId =opp.Id );
        
        Insert quoteRec;
        
        Contract contractRecord = new Contract(AccountId = directAcc.Id,
                                               Crt_Payor__c = testLegalAccount.Id,
                                               Crt_AP_PaymentTerm__c = 'PY30',
                                               Crt_AR_PaymentTerm__c = 'PY90',
                                               Crt_SF1_GUID__c = 'testGUID001',
                                               Crt_Sequential_Liability__c = 'Joint & several liability',
                                               Crt_Netting_Option__c = 'Yes',
                                               Crt_Self_Invoicing__c = 'Yes',
                                               Crt_Manual_Finance_Setup_Required__c = 'Yes',
                                               Crt_Client_Legal_Entity__c = testLegalAccount.Id);
        insert contractRecord;
        vlocity_cmt__ContractVersion__c contractVersionRecord = new vlocity_cmt__ContractVersion__c();
        contractVersionRecord.vlocity_cmt__ContractId__c = contractRecord.Id;
        contractVersionRecord.CRT_QuoteId__c = quoteRec.Id;
        insert contractVersionRecord;
        contractRecord.vlocity_cmt__ActiveContractVersionId__c = contractVersionRecord.Id;
        update contractRecord;
        vlocity_cmt__Subscription__c subscriptionRecord = new vlocity_cmt__Subscription__c(Name = 'TestSubscription',
                                                                                           Crt_SF1_GUID__c = 'Test001GUID',
                                                                                           vlocity_cmt__StartDate__c = datetime.now(),
                                                                                           vlocity_cmt__EndDate__c = datetime.now().addDays(20),
                                                                                           Crt_Override_Criteo_Entity__c = 'CRITEO Advertising (Beijing)',
                                                                                           Crt_Grouping_Option__c = 'Client',
                                                                                           Crt_Send_Bill_Option__c = 'Client only',
                                                                                           Crt_Custom_Billing_Group__c = 'test billing group',
                                                                                           Crt_Split_Option__c = 'By IO+PO', //SF1-22606
                                                                                           Crt_Payment_Method__c = 'Transfer',
                                                                                           Crt_StripeID__c = 'Stripe ID',
                                                                                           Crt_Service_Account__c = testServiceAccount.Id,
                                                                                           vlocity_cmt__SubscriptionNumber__c = 'S-002',
                                                                                           Crt_Brim_Cutoff__c = datetime.now().addDays(25));
        insert subscriptionRecord;
        
        Contact cont = new contact(firstName = 'testFName', lastName ='testLName', email = 'test@testdata.com' );
        insert cont;
        
        Crt_Subscription_Contact_Relationship__c sCRRecord = new Crt_Subscription_Contact_Relationship__c(Crt_Contact__c  = cont.Id,
                                                                                                          Crt_Subscription__c  = subscriptionRecord.Id);
        insert sCRRecord;
        
        PriceBook2 customPricebook = new PriceBook2(Name = 'CMax',Description = 'This pricebook is dedicated to all CGrowth products & related fees',IsActive = true);
        Insert customPricebook;
        
        Product2 product = new Product2(Name = 'cGrid-X',ProductCode='100',Family='cGrid', Description='Organic data',vlocity_cmt__Type__c ='Service' , vlocity_cmt__SubType__c='Amount',Crt_SendtoBRIM__c='Yes',Crt_Is_Billing_Sync__c = true );
        Insert product;
        
        /* Create Standard Pricebook Entry*/
        PricebookEntry pbe = new PricebookEntry(Pricebook2Id =Test.getStandardPricebookId(),Product2Id = product.Id,UnitPrice = 1000,IsActive = true);
        Insert pbe;
        
        /* Create Custom Pricebook Entry*/
        PricebookEntry pbe1 = new PricebookEntry(Pricebook2Id = customPricebook.Id,Product2Id = product.Id,UnitPrice = 1020,IsActive = true);
        Insert pbe1;
        
        Date todayDate = Date.today();
        Order  orderRec = new Order (AccountId  = directAcc.Id,
                                     Status ='Draft',
                                     EffectiveDate = todayDate,
                                     Crt_Platform_Country__c = directAcc.Crt_Country__c, // SF1-22606
                                     Crt_Platform_TimeZone__c = 'Asia/Kolkata',  // SF1-22606
                                     Pricebook2Id=customPricebook.Id,
                                     Crt_TECH_Reference_Number__c = 'C-1-234575');
        Insert orderRec;
        OrderItem  oiRec = new OrderItem (OrderId=orderRec.Id,PricebookEntryId=pbe1.Id, UnitPrice = 1040, Quantity = 1);
        Insert oiRec;
        
        Id platformRecordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Platform_Sync').getRecordTypeId();
        Id billingRecordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Billing_System_Sync').getRecordTypeId();
        
        List<Crt_Downstream_Request__c> dsReqList = new list<Crt_Downstream_Request__c>();
        dsReqList.add(new Crt_Downstream_Request__c(Crt_Order__c = orderRec.Id,Crt_Platform__c='CYield',Crt_SF1_GUID__c='TestGUID1',Crt_Type__c='Contract Init',Crt_Status__c='In progress',RecordTypeId=BillingRecordTypeId,Crt_Multipayor__c=true,
                                                    Crt_Contract__c = contractRecord.Id, Crt_Subscription__c = subscriptionRecord.Id,Crt_Service_Account__c = testServiceAccount.Id));
        insert dsReqList;
        
        // New Added 
        // Get System Admin profile
        Profile objProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        
        // Insert test User
        User objUser = Crt_Test_Data_Factory.generateUser('unittestuser@criteo.com', objProfile.Id);
        objUser.IsActive = true;
        insert objUser;
        
        // Insert test Contact
        Contact objContact = Crt_Test_Data_Factory.generateContact('unittestcontact@gmail.com');
        insert objContact;
        
        // Insert test Lead
        Id commercialLeadRecordId = SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('CRT_RT_Lead_Commercial').getRecordTypeId();
        Lead objLead = Crt_Test_Data_Factory.generateLead(commercialLeadRecordId, 'unittestlead@gmail.com'); 
        insert objLead;
        // End 
        
        }
    }
    
    @isTest
    public static void testGetDSReqListBasedOnId() {
        User bypassUser = [SELECT Id FROM User WHERE Username = 'dsreqhelper@bypass.test.com' LIMIT 1];
        System.runAs(bypassUser) {
               Test.startTest();   
        List<Crt_Downstream_Request__c> downstreamRequests = [SELECT Id FROM Crt_Downstream_Request__c];
        
  
        List<Id> dsReqIdList = new List<Id>();
        for (Crt_Downstream_Request__c req : downstreamRequests) {
            dsReqIdList.add(req.Id);
        }
        
        List<Crt_Downstream_Request__c> result = Crt_Helper_DownstreamRequest.getDSReqListBasedOnId(dsReqIdList);
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(result, null, 'Expected non-null result');
        System.assertEquals(result.size(), downstreamRequests.size(), 'Expected size of result list to match the inserted data size');
        }
    }
    
    @isTest
    public static void testPreparePayloadForServiceAccount() {
        User bypassUser = [SELECT Id FROM User WHERE Username = 'dsreqhelper@bypass.test.com' LIMIT 1];
        System.runAs(bypassUser) {
                    
        // Test the method
        Test.startTest();
        Id downstreamRequestId = [SELECT Id FROM Crt_Downstream_Request__c Limit 1].Id;
        
        Crt_Downstream_Request__c dsReq = Crt_Helper_DownstreamRequest.getDSReqListBasedOnId(new List<Id>{downstreamRequestId})[0];

        String payload = Crt_Helper_DownstreamRequest.preparePayloadForServiceAccount(dsReq);
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(payload, null, 'Expected non-null payload');
        }
    }
    
    @isTest
    public static void testPreparePayloadForSubscription() {
		User bypassUser = [SELECT Id FROM User WHERE Username = 'dsreqhelper@bypass.test.com' LIMIT 1];
        System.runAs(bypassUser) {
           // Test the method
        Test.startTest();   
        Id downstreamRequestId = [SELECT Id FROM Crt_Downstream_Request__c Limit 1].Id;
        
        Crt_Downstream_Request__c dsReq = Crt_Helper_DownstreamRequest.getDSReqListBasedOnId(new List<Id>{downstreamRequestId})[0];
        
      
        String payload = Crt_Helper_DownstreamRequest.preparePayloadForSubscription(dsReq);
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(payload, null, 'Expected non-null payload');
        }
    }
    
    @isTest
    public static void testPreparePayloadForOrderCreation() {
        // Setup mock data
		User bypassUser = [SELECT Id FROM User WHERE Username = 'dsreqhelper@bypass.test.com' LIMIT 1];
        System.runAs(bypassUser) {   
                    Test.startTest();     
        Id downstreamRequestId = [SELECT Id FROM Crt_Downstream_Request__c Limit 1].Id;
        
        Crt_Downstream_Request__c dsReq = Crt_Helper_DownstreamRequest.getDSReqListBasedOnId(new List<Id>{downstreamRequestId})[0];
        
        Id oId = [Select id from Order Limit 1].Id;
        Crt_Helper_DownstreamRequest.getOrderVsOrderItemsMap(new Set<Id>{oId});
        OrderItem oItem = Crt_Helper_DownstreamRequest.getOrderItemListForOrderId(new Set<Id>{oId})[0];
        // Test the method

        String payload = Crt_Helper_DownstreamRequest.preparePayloadForOrderCreation(dsReq, new List<OrderItem>{oItem});
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(payload, null, 'Expected non-null payload');
        }
    }
    
    @isTest
    public static void testPreparePayloadForBillingContactRelationshipEvent() {
        // Setup mock data
		User bypassUser = [SELECT Id FROM User WHERE Username = 'dsreqhelper@bypass.test.com' LIMIT 1];
        System.runAs(bypassUser) {       
              Test.startTest();    
        Id downstreamRequestId = [SELECT Id FROM Crt_Downstream_Request__c Limit 1].Id;
        
        Crt_Downstream_Request__c dsReq = Crt_Helper_DownstreamRequest.getDSReqListBasedOnId(new List<Id>{downstreamRequestId})[0];
        
        Id subId = [Select id from vlocity_cmt__Subscription__c Limit 1].Id;
        Crt_Helper_DownstreamRequest.getSubscriptionIdVsContactsMap(new Set<Id>{subId});
        Crt_Subscription_Contact_Relationship__c scr = Crt_Helper_DownstreamRequest.getSCRListForSubscriptionId(new Set<Id>{subId})[0];
        
        // Test the method
   
        String payload = Crt_Helper_DownstreamRequest.preparePayloadForBillingContactRelationshipEvent(dsReq, new List<Crt_Subscription_Contact_Relationship__c>{scr});
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(payload, null, 'Expected non-null payload');
        }
    }
    
    @isTest
    public static void testSubscriptionQuery() {
        // Setup mock data
        User bypassUser = [SELECT Id FROM User WHERE Username = 'dsreqhelper@bypass.test.com' LIMIT 1];
        System.runAs(bypassUser) {
        Test.startTest();
        Id downstreamRequestId = [SELECT Id FROM Crt_Downstream_Request__c LIMIT 1].Id;
        
        Crt_Downstream_Request__c dsReq = Crt_Helper_DownstreamRequest.getDSReqListBasedOnId(new List<Id>{downstreamRequestId})[0];
        
        List<Account> serviceAccounts = [SELECT Id, Name FROM Account WHERE RecordTypeId = :DIRECTSERVICEACCOUNT LIMIT 1];
        System.assert(!serviceAccounts.isEmpty(), 'Service account should exist in test data');
        
        Id serviceAccountId = serviceAccounts[0].Id;
        List<vlocity_cmt__Subscription__c> subscriptionList = new List<vlocity_cmt__Subscription__c>();
        // Test the method

        subscriptionList = Crt_Helper_DownstreamRequest.getServiceAccountSubscriptions(new Set<Id>{serviceAccountId});
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(subscriptionList.size(), 0, 'Expected non-null payload');
        }
    }
    
    @isTest
    public static void testRetrieveOrderDateSpan(){
        User bypassUser = [SELECT Id FROM User WHERE Username = 'dsreqhelper@bypass.test.com' LIMIT 1];
        System.runAs(bypassUser) {        
            Test.startTest();
            Account objAccountRecord = [Select id from Account where recordTypeId=:DIRECTOPSACC_RECORDTYPEID limit 1];
            
            PriceBook2 objPriceBookRecord = [Select Id from PriceBook2 where Name ='CMax'];
            
            
            Contract objContract = [Select id,status from contract limit 1];
            Account  testServiceAccount =[Select id from Account where recordTypeId=:DIRECTSERVICEACCOUNT limit 1];
            vlocity_cmt__Subscription__c subscriptionRecord =[Select id from vlocity_cmt__Subscription__c limit 1];
            
            
            Order initialOrder = Crt_Test_Data_Factory.generateOrder(objAccountRecord.Id,objPriceBookRecord.Id);
            initialOrder.Type = 'Initial';
            initialOrder.ContractId = objContract.id;
            initialOrder.Crt_TECH_Reference_Number__c = 'C-1-234571';
            insert initialOrder;
            
            Order childOrder1 = Crt_Test_Data_Factory.generateOrder(objAccountRecord.Id,objPriceBookRecord.Id);
            childOrder1.Type = 'Change order';
            childOrder1.EffectiveDate = Date.newInstance(2025,1,1);
            childOrder1.EndDate = Date.newInstance(2025,4,4);
            childOrder1.EndDate = Date.newInstance(2025,4,4);
            childOrder1.Crt_Replace_Previous_Order__c = 'No';
            childOrder1.vlocity_cmt__ParentOrderId__c = initialOrder.Id;
            childOrder1.ContractId =objContract.id;
            childOrder1.Crt_TECH_Reference_Number__c = 'C-1-234571';
            PricebookEntry pbe1=[Select id from PricebookEntry where PriceBook2.Name='CMax' limit 1];
            
            
            Order childOrder2 = Crt_Test_Data_Factory.generateOrder(objAccountRecord.Id,objPriceBookRecord.Id);
            childOrder2.Type = 'Change order';
            childOrder2.EffectiveDate = Date.newInstance(2025,2,2);
            childOrder2.EndDate = Date.newInstance(2025,5,5);
            childOrder2.Crt_Replace_Previous_Order__c = 'No';
            childOrder2.ContractId =objContract.id;
            childOrder2.vlocity_cmt__ParentOrderId__c = initialOrder.Id;
            childOrder1.Crt_TECH_Reference_Number__c = 'C-1-234571';
            insert new List<Order>{childOrder1,childOrder2};  
                
                OrderItem  oiRec1 = new OrderItem (OrderId=childOrder1.Id,PricebookEntryId=pbe1.Id, UnitPrice = 1040, Quantity = 1);
            OrderItem  oiRec2 = new OrderItem (OrderId=childOrder2.Id,PricebookEntryId=pbe1.Id, UnitPrice = 1040, Quantity = 1);
            insert new List<OrderItem>{oiRec1,oiRec2};  
                
                objContract.status='Activated';
            update objContract;
            Id billingRecordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Billing_System_Sync').getRecordTypeId();
            
            Crt_Downstream_Request__c dsReq = new Crt_Downstream_Request__c(Crt_Order__c = childOrder2.Id,Crt_Platform__c='CMax',Crt_SF1_GUID__c='TestGUID1',Crt_Type__c='Order Init',Crt_Status__c='In progress',RecordTypeId=BillingRecordTypeId,
                                                                            Crt_Contract__c = objContract.Id, Crt_Subscription__c = subscriptionRecord.Id,Crt_Service_Account__c = testServiceAccount.Id);
            insert dsReq;
    
            Crt_Downstream_Request__c dsReq1 = [Select id,Crt_Order__r.Crt_Replace_Previous_Order__c,Crt_Order__r.Crt_TECH_Reference_Number__c,Crt_Order__r.ContractId from Crt_Downstream_Request__c where Crt_Order__c=:childOrder2.id];
            Crt_Helper_DownstreamRequest.Crt_OrderDetailWrapper orderDetails = Crt_Helper_DownstreamRequest.retrieveOrderDateSpan(dsReq1);
            Test.stopTest();
            
            system.assertNotEquals(null,orderDetails,'Not Null');
        }
        
    }    
    
    // SF1-27189
    @IsTest
    static void testPreparePayloadForLeadReEngagement() {
        User testUser = [SELECT Id, Email, Crt_Criteo_ID__c FROM User WHERE Username = 'unittestuser@criteo.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            Lead testLead = [SELECT Id, Status, Crt_Lead_Sub_Status__c, Crt_ReEngagement__c, Crt_SourceMigrationID__c FROM Lead WHERE email = 'unittestlead@gmail.com' LIMIT 1];

            Id marketingRTId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Marketing_Management') != null
                ? Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Marketing_Management').getRecordTypeId()
                : null;
            
            Crt_Downstream_Request__c dsReq = new Crt_Downstream_Request__c(
                RecordTypeId = marketingRTId,
                Crt_Type__c = 'Lead Re-engagement Update',
                Crt_Status__c = 'New',
                Crt_Object__c = 'Lead',
                Crt_Operation__c = 'Update',
                Crt_Lead__c = testLead.Id,
                Crt_SF1_GUID__c = 'DSREQ-GUID-LEAD-RE'
            );
            insert dsReq;
            
            Crt_Downstream_Request__c dsReqFull = [
                SELECT Id, Crt_SF1_GUID__c,
                Crt_Lead__r.Id, Crt_Lead__r.Crt_SF1_GUID__c, Crt_Lead__r.Status, Crt_Lead__r.Crt_Lead_Sub_Status__c,
                Crt_Lead__r.Crt_No_of_Employees__c, Crt_Lead__r.Address, Crt_Lead__r.Street, Crt_Lead__r.Country, Crt_Lead__r.State, Crt_Lead__r.PostalCode, Crt_Lead__r.City,
                Crt_Lead__r.Crt_Advertising_Budget__c, Crt_Lead__r.Crt_AgencyProductInterest__c, Crt_Lead__r.Crt_Back_to_MQL__c, Crt_Lead__r.Company, Crt_Lead__r.Crt_Client_Type__c,
                Crt_Lead__r.Crt_Consent_Grounds__c, Crt_Lead__r.Crt_Consent_Grounds_Date__c, Crt_Lead__r.Crt_device_id__c, Crt_Lead__r.Email, Crt_Lead__r.Crt_Email_Last_Verification_Date__c,
                Crt_Lead__r.Crt_Email_Status__c, Crt_Lead__r.Crt_Invalid_Email_Address_Reason__c, Crt_Lead__r.Crt_Seniority_Level__c, Crt_Lead__r.Title, Crt_Lead__r.Crt_Lead_Country__c,
                Crt_Lead__r.OwnerId, Crt_Lead__r.Owner.Name, Crt_Lead__r.Owner.Email, Crt_Lead__r.RecordTypeId, Crt_Lead__r.Crt_Main_Language__c, Crt_Lead__r.Crt_Marketing_Source__c,
                Crt_Lead__r.MobilePhone, Crt_Lead__r.Crt_MQL__c, Crt_Lead__r.Crt_MQL_Most_Recent_Date__c, Crt_Lead__r.Crt_MQL_Timestamp__c, Crt_Lead__r.Name, Crt_Lead__r.Salutation,
                Crt_Lead__r.FirstName, Crt_Lead__r.LastName, Crt_Lead__r.Crt_Newsletters_aba__c, Crt_Lead__r.HasOptedOutOfEmail, Crt_Lead__r.Crt_Product_Interest__c,
                Crt_Lead__r.Crt_ReEngagement__c, Crt_Lead__r.Crt_ReEngagement_date__c, Crt_Lead__r.Crt_Reason_For_ReEngage__c, Crt_Lead__r.Crt_Region__c, Crt_Lead__r.Crt_Request_Email_Opt_Out__c,
                Crt_Lead__r.Crt_Lead_Source_Detail__c, Crt_Lead__r.Crt_Sector__c, Crt_Lead__r.Crt_Self_Attributed_Source__c, Crt_Lead__r.Crt_Self_Attributed_Source_Normalized__c,
                Crt_Lead__r.LeadSource, Crt_Lead__r.Crt_Sub_Vertical__c, Crt_Lead__r.Crt_Unique_Visitors__c, Crt_Lead__r.Crt_utm_campaign__c, Crt_Lead__r.Crt_utm_content__c,
                Crt_Lead__r.Crt_utm_medium__c, Crt_Lead__r.Crt_utm_Paid_Media_Detail__c, Crt_Lead__r.Crt_utm_source__c, Crt_Lead__r.Crt_Vertical__c,
                Crt_Lead__r.Crt_Webinars_and_Events_aba__c, Crt_Lead__r.Website
                FROM Crt_Downstream_Request__c
                WHERE Id = :dsReq.Id
                LIMIT 1
            ];
            

            String payload = Crt_Helper_DownstreamRequest.preparePayloadForLeadReEngagement(dsReqFull);
            Test.stopTest();
            System.assertNotEquals(null, payload, 'Payload should not be null');
        }
    }
    
    // SF1-27190 
    @IsTest
    static void testPreparePayloadForLeadStatusUpdate() {
        User testUser = [SELECT Id, Email, Crt_Criteo_ID__c FROM User WHERE Username = 'unittestuser@criteo.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            Lead testLead = [SELECT Id, Status, Crt_Lead_Sub_Status__c, Crt_ReEngagement__c, Crt_SourceMigrationID__c FROM Lead WHERE email = 'unittestlead@gmail.com' LIMIT 1];
            testLead.status = 'Disqualified';
            testLead.Crt_Lead_Sub_Status__c = 'Bad fit';
            testLead.Crt_ReEngagement__c = 'Marketing re-engagement';
            testLead.Crt_SourceMigrationID__c = 'SF1234';
            update testLead;
            
            Id marketingRTId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Marketing_Management') != null
                ? Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Marketing_Management').getRecordTypeId()
                : null;
            
            Crt_Downstream_Request__c dsReq = new Crt_Downstream_Request__c(
                RecordTypeId = marketingRTId,
                Crt_Type__c = 'Lead Status Update',
                Crt_Status__c = 'New',
                Crt_Object__c = 'Lead',
                Crt_Operation__c = 'Update',
                Crt_Lead__c = testLead.Id,
                Crt_SF1_GUID__c = 'DSREQ-GUID-LEAD-RE'
            );
            insert dsReq;
            
            Crt_Downstream_Request__c dsReqFull = [
                SELECT Id, Crt_SF1_GUID__c,
                Crt_Lead__r.Id, Crt_Lead__r.Crt_SF1_GUID__c, Crt_Lead__r.Status, Crt_Lead__r.Crt_Lead_Sub_Status__c
                FROM Crt_Downstream_Request__c
                WHERE Id = :dsReq.Id
                LIMIT 1
            ];
            

            String payload = Crt_Helper_DownstreamRequest.preparePayloadForLeadStatusUpdate(dsReqFull);
            Test.stopTest();
            System.assertNotEquals(null, payload, 'Payload should not be null');
        }
    }
    
    // SF1-27191
    @IsTest
    static void testPreparePayloadForLeadProductInterestUpdate() {
        User testUser = [SELECT Id, Email, Crt_Criteo_ID__c FROM User WHERE Username = 'unittestuser@criteo.com' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            Lead testLead = [SELECT Id, Status, Crt_Lead_Sub_Status__c, Crt_ReEngagement__c, Crt_SourceMigrationID__c FROM Lead WHERE email = 'unittestlead@gmail.com' LIMIT 1];
            testLead.status = 'Disqualified';
            testLead.Crt_Lead_Sub_Status__c = 'Bad fit';
            testLead.Crt_ReEngagement__c = 'Marketing re-engagement';
            testLead.Crt_SourceMigrationID__c = 'SF1234';
            update testLead;
            
            Id marketingRTId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Marketing_Management') != null
                ? Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Marketing_Management').getRecordTypeId()
                : null;
            
            Crt_Downstream_Request__c dsReq = new Crt_Downstream_Request__c(
                RecordTypeId = marketingRTId,
                Crt_Type__c = 'Lead Status Update',
                Crt_Status__c = 'New',
                Crt_Object__c = 'Lead',
                Crt_Operation__c = 'Update',
                Crt_Lead__c = testLead.Id,
                Crt_SF1_GUID__c = 'DSREQ-GUID-LEAD-RE'
            );
            insert dsReq;
            
            Crt_Downstream_Request__c dsReqFull = [
                SELECT Id, Crt_SF1_GUID__c,
                Crt_Lead__r.Id, Crt_Lead__r.Crt_SF1_GUID__c, Crt_Lead__r.Status, Crt_Lead__r.Crt_Product_Interest__c
                FROM Crt_Downstream_Request__c
                WHERE Id = :dsReq.Id
                LIMIT 1
            ];
            
            String payload = Crt_Helper_DownstreamRequest.preparePayloadForLeadProductInterestUpdate(dsReqFull);
            Test.stopTest();
            System.assertNotEquals(null, payload, 'Payload should not be null');
        }
    }
    // END
}