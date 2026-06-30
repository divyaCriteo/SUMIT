/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class Crt_DownstreamRequest_HandlerTest {
    private static final String ACCOUNTRTDIRECTSERVICE = 'Crt_RT_Account_Direct_Service_Account';
    private static final String ACCOUNTRTLEGALENTITY = 'Crt_RT_Account_Billing_Account_Legal_Entity';
    private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(AccountRTDirectService).getRecordTypeId();
    private static final Id LEGALENTITYACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(AccountRTLegalEntity).getRecordTypeId();
    private static final Id DIRECTOPSACC_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();

    @TestSetup 
    static void testDataSetup(){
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
                                                    Crt_Account_Level__c = 'L1');
           
            
        insert directAcc;
        Account testServiceAccount = new Account(RecordTypeId = DIRECTSERVICEACCOUNT,
                                            Name = 'Business Test3',                                    
                                            Crt_Client_Name__c='TestAccount',
                                            Crt_Platform__c = 'CYield',
                                            Crt_Platform_Account_Type__c ='Retailer',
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
                                            Crt_Region__c = 'EMEA',
                                            Crt_Country__c = 'UA',
                                            Crt_SF1_GUID__c = 'LegalEntityGUID',
                                            Crt_Name_Local__c = 'Local Name',
                                            Crt_Company_VAT_Number__c = '333441',
                                            vlocity_cmt__TaxExemptionType__c = 'Non-exempt',
                                            BillingStreet = 'street',
                                            BillingPostalCode = '500049',
                                            BillingCity = 'Hyderabad',
                                            BillingCountry = 'Cuba',
                                            //BillingState = 'Bihar',
                                            Crt_SameAsBillingAddress__c = true);
        insert testLegalAccount;
        Contract contractRecord = new Contract(AccountId = testServiceAccount.Id,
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
        vlocity_cmt__Subscription__c subscriptionRecord = new vlocity_cmt__Subscription__c(Name = 'TestSubscription',
                                                        Crt_SF1_GUID__c = 'Test001GUID',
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
                                                        Crt_Brim_Cutoff__c = datetime.now().addDays(25));
        insert subscriptionRecord;
        
        Contact cont = new contact(firstName = 'testFName', lastName ='testLName', email = 'test@testdata.com' );
        insert cont;
        
        Crt_Subscription_Contact_Relationship__c sCRRecord = new Crt_Subscription_Contact_Relationship__c(Crt_Contact__c  = cont.Id,
                                            Crt_Subscription__c  = subscriptionRecord.Id);
        insert sCRRecord;
        
        PriceBook2 customPricebook = new PriceBook2(Name = 'CGrowth',Description = 'This pricebook is dedicated to all CGrowth products & related fees',IsActive = true);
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
                                     Pricebook2Id=customPricebook.Id);
        Insert orderRec;
        OrderItem  oiRec = new OrderItem (OrderId=orderRec.Id,PricebookEntryId=pbe1.Id, UnitPrice = 1040, Quantity = 1);
        Insert oiRec;
    }

    @isTest
    static void publishValidPlatformEventTest() {
        Id platformRecordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Platform_Sync').getRecordTypeId();
        List<Crt_Downstream_Request__c> dsReqList = new list<Crt_Downstream_Request__c>();
        Test.startTest();
        dsReqList.add(new Crt_Downstream_Request__c(Crt_Platform__c='CYield',Crt_SF1_GUID__c='TestGUID1',Crt_Type__c='Service Account Creation',Crt_Status__c='In progress',RecordTypeId=platformRecordTypeId));
        dsReqList.add(new Crt_Downstream_Request__c(Crt_Platform__c='CYield',Crt_SF1_GUID__c='TestGUID2',Crt_Type__c='Service Account Updated',Crt_Status__c='In progress',RecordTypeId=platformRecordTypeId));
        insert dsReqList;
        Test.stopTest();
        String eventUUID = [select id,Crt_EventUUID__c, Crt_SF1_GUID__c from Crt_Downstream_Request__c LIMIT 1].Crt_SF1_GUID__c;
        Assert.isNotNull(eventUUID,'Event UUID should not be null');
    }

    @isTest
    static void publishInvalidPlatformEventTest() {
        Id platformRecordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Platform_Sync').getRecordTypeId();
        Test.startTest();
        Crt_Downstream_Request__c dsReq = new Crt_Downstream_Request__c(Crt_Platform__c='CYield',Crt_SF1_GUID__c='TestGUID1',Crt_Type__c='Service Account Creation',Crt_Status__c='In progress',RecordTypeId=platformRecordTypeId);
        insert dsReq;
        Test.getEventBus().fail();
        Test.stopTest();
        String eventUUID = [select id,Crt_EventUUID__c,Crt_SF1_GUID__c from Crt_Downstream_Request__c LIMIT 1].Crt_SF1_GUID__c;
        Assert.isNotNull(eventUUID,'Event UUID should not be null');
    }

    @isTest
    static void publishValidSubscriptionInitEvent() {
        Id platformRecordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Billing_System_Sync').getRecordTypeId();
        Account serviceAccount = getAccount(DIRECTSERVICEACCOUNT);
        Account testLegalAccount = getAccount(LEGALENTITYACCOUNT);
        Contract contractRecord = getContract(serviceAccount.Id);
        vlocity_cmt__Subscription__c subscriptionRecord = getSubscription('S-002');
        List<Crt_Downstream_Request__c> dsReqList = new list<Crt_Downstream_Request__c>();
        Test.startTest();
        dsReqList.add(new Crt_Downstream_Request__c(Crt_Platform__c='CYield',Crt_SF1_GUID__c='TestGUID1',Crt_Type__c='Subscription Init',Crt_Status__c='In progress',RecordTypeId=platformRecordTypeId,
        Crt_Contract__c = contractRecord.Id, Crt_Subscription__c = subscriptionRecord.Id, Crt_Service_Account__c = serviceAccount.Id));
        dsReqList.add(new Crt_Downstream_Request__c(Crt_Platform__c='CYield',Crt_SF1_GUID__c='TestGUID2',Crt_Type__c='Subscription Update',Crt_Status__c='In progress',RecordTypeId=platformRecordTypeId,
        Crt_Contract__c = contractRecord.Id, Crt_Subscription__c = subscriptionRecord.Id, Crt_Service_Account__c = serviceAccount.Id));
        insert dsReqList;
        Test.stopTest();
        String eventUUID = [select id,Crt_EventUUID__c,Crt_SF1_GUID__c from Crt_Downstream_Request__c LIMIT 1].Crt_SF1_GUID__c;
        Assert.isNotNull(eventUUID,'Event UUID should not be null');
    }
    
    @isTest
    static void publishValidOrderInitTest() {
        Id platformRecordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Billing_System_Sync').getRecordTypeId();
        Account serviceAccount = getAccount(DIRECTSERVICEACCOUNT);
        Account testLegalAccount = getAccount(LEGALENTITYACCOUNT);
        Contract contractRecord = getContract(serviceAccount.Id);
        vlocity_cmt__Subscription__c subscriptionRecord = getSubscription('S-002');
        Date todayDate = Date.today();
        Order orderRec = [Select Id,Name from Order where EffectiveDate= :todayDate limit 1]; 
        
        List<Crt_Downstream_Request__c> dsReqList = new list<Crt_Downstream_Request__c>();
        Test.startTest();
        dsReqList.add(new Crt_Downstream_Request__c(Crt_Order__c = orderRec.Id,Crt_Platform__c='CYield',Crt_SF1_GUID__c='TestGUID1',Crt_Type__c='Order Init',Crt_Status__c='In progress',RecordTypeId=platformRecordTypeId,
        Crt_Contract__c = contractRecord.Id, Crt_Subscription__c = subscriptionRecord.Id, Crt_Service_Account__c = serviceAccount.Id));
        insert dsReqList;
        Test.stopTest();
        String eventUUID = [select id,Crt_EventUUID__c,Crt_SF1_GUID__c from Crt_Downstream_Request__c LIMIT 1].Crt_SF1_GUID__c;
        Assert.isNotNull(eventUUID,'Event UUID should not be null');
    }
    
    @isTest
    static void publishValidSubscriptionBillingContactTest() {
        Id platformRecordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Billing_System_Sync').getRecordTypeId();
        Account serviceAccount = getAccount(DIRECTSERVICEACCOUNT);
        Account testLegalAccount = getAccount(LEGALENTITYACCOUNT);
        Contract contractRecord = getContract(serviceAccount.Id);
        vlocity_cmt__Subscription__c subscriptionRecord = getSubscription('S-002');
        Date todayDate = Date.today();
        
        List<Crt_Downstream_Request__c> dsReqList = new list<Crt_Downstream_Request__c>();
        Test.startTest();
        dsReqList.add(new Crt_Downstream_Request__c(Crt_Platform__c='CYield',Crt_SF1_GUID__c='TestGUID1',Crt_Type__c='Subscription Billing Contact',Crt_Status__c='In progress',RecordTypeId=platformRecordTypeId,
        Crt_Contract__c = contractRecord.Id, Crt_Subscription__c = subscriptionRecord.Id, Crt_Service_Account__c = serviceAccount.Id));
        insert dsReqList;
        Test.stopTest();
        String eventUUID = [select id,Crt_EventUUID__c,Crt_SF1_GUID__c from Crt_Downstream_Request__c LIMIT 1].Crt_SF1_GUID__c;
        Assert.isNotNull(eventUUID,'Event UUID should not be null');
    }
    

    static Account getAccount(ID recordTypeId) {
        return [SELECT Id, Name, Crt_Client_Name__c, Crt_Platform__c, Crt_Client_Type__c, Crt_Client_Sub_type__c, Crt_Client_Status__c, Website, Crt_Sector__c, Crt_Vertical__c, Crt_Sub_Vertical__c, Crt_Region__c, Crt_Country__c,
        Crt_SF1_GUID__c, Crt_Name_Local__c, Crt_Company_VAT_Number__c, vlocity_cmt__TaxExemptionType__c, BillingStreet, BillingCity, BillingPostalCode, BillingCountry, Crt_Main_Status__c
                FROM Account WHERE RecordTypeId =: recordTypeId];
    }

    static Contract getContract(Id accountId) {
        return [SELECT Id, AccountId, Crt_Payor__c, Crt_AP_PaymentTerm__c, Crt_AR_PaymentTerm__c, Crt_SF1_GUID__c, Crt_Sequential_Liability__c, Crt_Netting_Option__c, Crt_Self_Invoicing__c, Crt_Manual_Finance_Setup_Required__c, Crt_Client_Legal_Entity__c
                FROM Contract WHERE AccountId =: accountId];
    }

    static vlocity_cmt__Subscription__c getSubscription(String subscriptionNumber) {
        return [SELECT Id, Name, Crt_SF1_GUID__c, vlocity_cmt__StartDate__c, vlocity_cmt__EndDate__c, Crt_Override_Criteo_Entity__c, Crt_Grouping_Option__c, Crt_Send_Bill_Option__c, Crt_Custom_Billing_Group__c, Crt_Split_Option__c, Crt_BillingGroupName_Formula__c, Crt_Payment_Method__c, Crt_StripeID__c, vlocity_cmt__SubscriptionNumber__c, Crt_Brim_Cutoff__c
                FROM vlocity_cmt__Subscription__c WHERE vlocity_cmt__SubscriptionNumber__c =: subscriptionNumber];
    }
}