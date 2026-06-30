/**
* @File Name : Crt_Test_Data_Factory.cls
* @Description : This Data factory class for all test classes
* @Author :   Kalyani Vairagade (LTIM)
* @Last Modified By :
* @Last Modified On : July 31, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | July 31, 2025 | Kalyani Vairagade  | Initial Version
* 1.1 | Sep 29, 2025  | Kalyani Vairagade  | added contract term,contract term catalog
**/

@isTest
public class Crt_Test_Data_Factory {
    private static final String PROFILE_NAME_SYS_ADMIN = 'System Administrator';
    private static final Id LEGAL_ENTITY_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Crt_Helper_Account.RECTYPE_ACCLEGALENTITY).getRecordTypeId(); 
    private static final Id BILLING_ADDRESS_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Crt_Helper_Account.RECTYPE_BILLINGACCADD).getRecordTypeId();
    private static final Id DIRECT_OPERATION_ACCOUNT_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
    private static final Id INDIRECT_OPERATION_ACCOUNT_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
    private static final Id BUSINESS_ACCOUNT_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Business_Account').getRecordTypeId();
    public static User generateUser(String userName, Id profileId){
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'test@example.com',
            Username = userName,
            Alias = 'testuser',
            TimeZoneSidKey = 'GMT',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = profileId,
            Crt_Supervisory_Org__c = 'SUP ORG',
            Crt_Supervisory_Org_ID__c = 'SUP ORG ID',
            Crt_Bypass_Automations__c = false,
            Crt_Bypass_Validation_Rules__c = false
        );
        return testUser;
    }
   
    public static Account generateLegalEntityAccount(String name){
        Account legalEntityAcc = new Account(
            RecordTypeId = LEGAL_ENTITY_RECORDTYPEID,
            Crt_Client_Name__c = 'Legal Entity Account1',
            Crt_Platform__c = 'CGrowth',
            Website = 'www.test.com',
             Crt_Sector__c = '1',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'CN',
            BillingStreet = 'street',
            BillingPostalCode = '500049',
            BillingState = 'Hainan',
            BillingCity = 'Hyderabad',
            BillingCountry = 'China',
            Crt_Integration_Status__c = Crt_Helper_Account.CONST_ACTIVE,
            ShippingStreet = 'street',
            ShippingCity = 'Hyderabad',
            ShippingPostalCode = '500049',
            ShippingCountryCode = 'IN',
            ShippingStateCode = 'AN',
            Name = name,
            Crt_Last_Modified_Date_for_BRIM__c=System.Now()
        );
        return legalEntityAcc;
    }

    public static Account generateBillingAddressAccount(){
        Account billingAddressAcc = new Account(
            RecordTypeId = BILLING_ADDRESS_RECORDTYPEID,
            Crt_Client_Name__c = 'Billing Address Account',
            Crt_Platform__c = 'CGrowth',
            Website = 'www.test.com',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'CN',
            BillingStreet = 'street',
            BillingPostalCode = '500049',
            BillingState = 'Hainan',
            BillingCity = 'Hyderabad',
            BillingCountry = 'China',
            ShippingStreet = 'street',
            ShippingPostalCode = '500049',
            ShippingStateCode = 'AN',
            ShippingCity = 'Hyderabad',
            ShippingCountryCode = 'IN',
            Name = 'Billing Account Name'
        );
        return billingAddressAcc;
    }

    public static Account generateDirectOperationAccount(String platform,String clientSegment,String website){
        Account directAcc = new Account(
            RecordTypeId = DIRECT_OPERATION_ACCOUNT_RECORDTYPEID,
            Crt_Client_Name__c = 'cc namamsjsj',
            Crt_Platform__c = platform,
            Crt_Client_Type__c = 'Retailer',
            Crt_Client_Sub_type__c = 'Retailer',
            Crt_Campaign_Currency__c = 'INR',
            Crt_Client_Status__c = 'New',
            Crt_Client_Segment__c = clientSegment,
            Website = website,
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'IN',
            Crt_Account_Level__c = 'L1',
            Name = 'gtesh acc indirect'
        );
        return directAcc;
    }
    
    public static Account generateIndirectOperationalAccount(String clientName,String platform,String website){
         Account testAccountL1 = new Account(RecordTypeId = INDIRECT_OPERATION_ACCOUNT_RECORDTYPEID,
                                            Crt_Client_Name__c=clientName,
                                            Crt_Platform__c = platform,
                                            Crt_Client_Type__c = 'Agency',
                                            Crt_Client_Sub_type__c = 'HoldCo’s',
                                            Crt_Client_Status__c = 'New',
                                            Website = website,
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN',
                                            Crt_Account_Level__c = 'L1');
        return testAccountL1;
    }
    
    public static Account generateBusinessAccount(String clientName, String platform, String Website){
        Account testAccountL1 = new Account(RecordTypeId = BUSINESS_ACCOUNT_RECORDTYPEID,
                                            Crt_Client_Name__c=clientName,
                                            Crt_Platform__c = platform,
                                            Crt_Client_Type__c = 'Agency',
                                            Crt_Client_Status__c = 'New',
                                            Website = website,
                                            Crt_Sector__c = '2',
                                            Crt_Vertical__c = '60',
                                            Crt_Sub_Vertical__c = '126',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN',
                                            Crt_Account_Level__c = 'L3');
        return testAccountL1;
    }
    
     public static Contact generateContact(String email) {
        Contact contactToReturn = new Contact(
            Email = email,
            FirstName = 'Test',
            LastName = 'Contact'
        );
        return contactToReturn;
    }
    
    public static Opportunity generateOpportunity(Id accountId,Id recordTypeId) {
        Opportunity objOpp = new Opportunity(
            Name = 'TestOpp',
            CloseDate = System.today().addDays(30),
            RecordTypeId = recordTypeId,
            Crt_Opportunity_Name_Suffix__c = 'Loreal',
            AccountId = accountId,
            StageName = 'Prospect Identified',
            Crt_Deal_Closed_Date__c = System.today() + 10
        );
       return objOpp;
 }
    
    public static Product2 generateProduct(ProductWrapper objProdWrapper){
          Product2 objProduct = new Product2(
            Name = objProdWrapper.productName,
            ProductCode = objProdWrapper.productCode,
            Family = objProdWrapper.productFamily,
            Description = objProdWrapper.description,
            vlocity_cmt__Type__c = objProdWrapper.productType,
            vlocity_cmt__SubType__c = objProdWrapper.subtype,
            Crt_SendtoBRIM__c = objProdWrapper.sendToBrim
        );
        return objProduct;
    }

    public class ProductWrapper{
        Public String productName = '';
        Public String productCode = '';
        Public String description = '';
        Public String productFamily = '';
        Public String productType = '';
        Public String subtype = '';
        Public String sendToBrim = '';
    }
    
    public static PriceBook2 generateCustomPriceBook(String name,String description){
        PriceBook2 objPriceBook = new PriceBook2(
            Name = name,
            Description =description ,
            IsActive = true
        );
        return objPriceBook;
    }
    
    public static PricebookEntry genaratePricebookEntry(Id product2Id,Id priceBookId) {
         /* Create Standard Pricebook Entry*/
        PricebookEntry objPricebookEntry = new PricebookEntry(
            Pricebook2Id = priceBookId,
            Product2Id = product2Id,
            UnitPrice = 1000,
            IsActive = true
        );
        return objPricebookEntry;
    }
    
    public static OpportunityLineItem generateOpportunityLineItem(Id opportunityId , Id pricebookEntryId,Id objRetailerId){
           OpportunityLineItem oppLineItem = new OpportunityLineItem(
            OpportunityId = opportunityId,
            PricebookEntryId = pricebookEntryId,
            ServiceDate = System.today().addDays(30),
            CRT_End_Date__c = System.today().addDays(60),
            Quantity = 1,
            TotalPrice = 0,
            CRT_Retailer_OA__c = objRetailerId
        );
        
        return oppLineItem;
    }
    
    public static Quote generateQuote(Id opportunityId , Id pricebookId,String quoteName){
      Quote quoteRec = new Quote(
            Crt_IsStandard__c = 'Standard',
            Crt_EcommerceSales__c = 10,
            Crt_AdditionalConisderations__c = 'test',
            Crt_ImplementationTimeline__c = 'Test Implimentation',
            Crt_AnyLimitationsSellTo__c = 'Test Limitations',
            name = quoteName,
            OpportunityId = opportunityId,
            Pricebook2Id = pricebookId
        );
        return quoteRec;
    }
    
    public static QuoteLineitem generateQuoteLineitem(QuoteLineItemWrapper objQLIWrap){    
        QuoteLineitem quoteLineItem = new QuoteLineitem(
            QuoteId = objQLIWrap.quoteId,
            Product2Id = objQLIWrap.productId,
            Crt_OpportunityId__c = objQLIWrap.opportunityId,
            Crt_IsFeeStandard__c = 'Standard',
            Crt_FeeType__c = 'Tiered',
            Quantity = 1,
            UnitPrice = 0,
            PricebookEntryId = objQLIWrap.pricebookEntryId
        );
        return  quoteLineItem;
    }
    
    public class QuoteLineItemWrapper{
        public Id quoteId;
        public Id opportunityId;
        public Id productId;
        public Id pricebookEntryId;
    }
    
     public static Contract generateContract(Id accountId , String contractName){
        Contract contractToReturn = new Contract();
        contractToReturn.Name = contractName;
        contractToReturn.AccountId = accountId;
        return contractToReturn;
    }


    public static vlocity_cmt__ContractVersion__c generateContractVersion(String name , Id contractId){
        vlocity_cmt__ContractVersion__c contractVersion = new vlocity_cmt__ContractVersion__c();
        contractVersion.Name = name;
        contractVersion.vlocity_cmt__ContractId__c = contractId;
        return contractVersion;
    }
    
    public static Crt_Contract_Contact_Relationship__c generateContractContactRelationship(String contractType , Id contractId,Id contractVersionId){
    Crt_Contract_Contact_Relationship__c objContractConRel = new Crt_Contract_Contact_Relationship__c();
        objContractConRel.Crt_Contact_Role__c = 'Commercial';
        objContractConRel.Crt_Contract_OA_Type__c = contractType;
        objContractConRel.Crt_Contact__c = contractId;
        objContractConRel.Crt_Contract_Version__c = contractVersionId;
        return objContractConRel;
    }
    
    public static Order generateOrder(String accountId,String priceBookId){
        Order  orderRec = new Order (AccountId  = accountId,
                                     Status ='Draft',
                                     EffectiveDate = system.today(),
                                     Pricebook2Id=priceBookId);
        return orderRec;
       
    }
    
    public static OrderItem generateOrderItem(String orderId,String priceBookEntryId){
        OrderItem  orderItemRec = new OrderItem (OrderId=orderId,
                                          PricebookEntryId=priceBookEntryId, 
                                          UnitPrice = 1040, 
                                          Quantity = 1);
        return orderItemRec;
       
    }
    
    public static lead generateLead(String recordTypeId, String emailId){
        Lead commercialLead = new Lead(RecordTypeId = recordTypeId,
                                            FirstName='New',
                                       		email =emailId,
                                       		Company = 'TestCompany',
                                       		LastName = 'Test outbound',
                                            Crt_Client_Type__c = 'Retailer',
                                            Crt_Client_Sub_type__c = 'Retailer',
                                       		Crt_Lead_Source_Detail__c  = 'Social Media',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Lead_Country__c  = 'IN',
                                       		Crt_Main_Language__c  = 'English',
                                       		Crt_Region__c  ='APAC',
                                       		CountryCode = 'IN' 
                                            );
        
        return commercialLead;
       
    }
    
    public static vlocity_cmt__ContractType__c generateContractType(){
     vlocity_cmt__ContractType__c objContractType =new vlocity_cmt__ContractType__c();
        return objContractType;
    }
    
     public static vlocity_cmt__ContractTypeTerm__c generateContractTermCatalog(String contractTypeId,String termFamily,String termPlatform,String termType,String termValue){
        vlocity_cmt__ContractTypeTerm__c objContractTermCatalog = new vlocity_cmt__ContractTypeTerm__c();
        objContractTermCatalog.Crt_Term_Family__c=termFamily;
        objContractTermCatalog.Crt_Term_Platform__c=termPlatform;
        objContractTermCatalog.Crt_Term_Type__c=termType;
        objContractTermCatalog.Crt_Term_Value_Type__c =termValue;
        objContractTermCatalog.vlocity_cmt__ContractTypeId__c=contractTypeId;
        return objContractTermCatalog;
     }
    
     public static vlocity_cmt__ContractTerm__c generateContractTerm(String contractVersionId,String contractTermCatalogId,String termValue){
       vlocity_cmt__ContractTerm__c contractTerm = new vlocity_cmt__ContractTerm__c();
        contractTerm.Crt_Contract_Term_Value__c=termValue;
        contractTerm.vlocity_cmt__ContractVersionId__c=contractVersionId;
        contractTerm.Crt_Contract_Term_Catalog__c=contractTermCatalogId;
               
        return contractTerm; 
     }
         
    

}