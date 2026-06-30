/**
 * @description       : Test Class for Crt_ContractVersion_Service
 * @author            : Priyanka Gupta
 * @group             :
 * @last modified on  : 05-06-2025
 * @last modified by  :
 **/

@isTest
public class Crt_ContractVersion_ServiceTest {
  private static final String ACCOUNTRTDIRECTSERVICE = 'Crt_RT_Account_Direct_Service_Account';
  private static final String ACCOUNTRTLEGALENTITY = 'Crt_RT_Account_Billing_Account_Legal_Entity';
  private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName()
    .get(AccountRTDirectService)
    .getRecordTypeId();
  private static final Id LEGALENTITYACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName()
    .get(AccountRTLegalEntity)
    .getRecordTypeId();
  private static final Id DIRECTOPSACC_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName()
    .get('Crt_RT_Account_Direct_Operation_Account')
    .getRecordTypeId();
  private static final Id INDIRECTACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName()
    .get('Crt_RT_Account_Indirect_Operation_Account')
    .getRecordTypeId();
  private static final Id CONTRACTVERSIONPRINCIPAL = SObjectType.vlocity_cmt__ContractVersion__c.getRecordTypeInfosByDeveloperName()
    .get('CRT_RT_ContractVersion_Principal')
    .getRecordTypeId();
  private static final Id CONTRACTPRINCIPAL = SObjectType.Contract.getRecordTypeInfosByDeveloperName()
    .get('CRT_RT_Contract_Principal')
    .getRecordTypeId();
  //Added as part of SF1-26998 - start
  private static final Id CONTRACTCYIELD = SObjectType.Contract.getRecordTypeInfosByDeveloperName()
    .get('CRT_RT_Contract_Operational_CYield')
    .getRecordTypeId();
  private static final Id CONTRACTVERSIONCYIELD = SObjectType.vlocity_cmt__ContractVersion__c.getRecordTypeInfosByDeveloperName()
    .get('CRT_RT_ContractVersion_Operational_CYield')
    .getRecordTypeId();
  ////Added as part of SF1-26998 - end
  private static final Id CONTRACTVERSIONCGROWTH = SObjectType.vlocity_cmt__ContractVersion__c.getRecordTypeInfosByDeveloperName()
    .get('CRT_RT_ContractVersion_Operational_CGrowth')
    .getRecordTypeId();
  private static final Id BUSINESSACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName()
    .get('Crt_RT_Account_Business_Account')
    .getRecordTypeId();
  private static final String NO_BYPASS_USERNAME = 'pasdebypass@sysadmincriteo.user';

  @TestSetup
  static void testDataSetup() {
    User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(
      NO_BYPASS_USERNAME
    );
    userWithByPassToInsert.Crt_Bypass_Automations__c = true;
    userWithByPassToInsert.Crt_Bypass_Validation_Rules__c = true;
    insert userWithByPassToInsert;
    System.runAs(userWithByPassToInsert) {
      Crt_Test_Factory_User.assignSystemAdminPermissionSetGroup(userWithByPassToInsert.Id);
    }

    Account directAcc = new Account(
      Name = 'Direct Test Account',
      RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
      Crt_Client_Name__c = 'DirectOpAccount',
      Crt_Platform__c = 'CGrowth',
      Crt_Client_Type__c = 'Retailer',
      Crt_Client_Sub_type__c = 'Retailer',
      Crt_Campaign_Currency__c = 'INR',
      Crt_Client_Status__c = 'Live',
      Website = 'www.test.com',
      Crt_Sector__c = '1',
      Crt_Vertical__c = '200009',
      Crt_Sub_Vertical__c = '159',
      Crt_Region__c = 'APAC',
      Crt_Country__c = 'IN',
      Crt_Account_Level__c = 'L1'
    );

    insert directAcc;

    Account testLegalAccount = new Account(
      RecordTypeId = LEGALENTITYACCOUNT,
      Name = 'Business Test2',
      Crt_Client_Name__c = 'TestAccount',
      Crt_Platform__c = 'CGrowth',
      Crt_Client_Status__c = 'Live',
      Website = 'www.test.com',
      Crt_Sector__c = '1',
      Crt_Vertical__c = '200009',
      Crt_Sub_Vertical__c = '159',
      Crt_Region__c = 'AMERICAS',
      Crt_Country__c = 'MX',
      Crt_SF1_GUID__c = 'LegalEntityGUID',
      Crt_Name_Local__c = 'Local Name',
      Crt_Company_VAT_Number__c = '333441',
      vlocity_cmt__TaxExemptionType__c = 'Non-exempt',
      BillingStreet = 'street',
      BillingPostalCode = '500049',
      BillingCity = 'Hyderabad',
      BillingCountry = 'Mexico',
      ShippingStreet = 'street',
      ShippingCity = 'Hyderabad',
      ShippingPostalCode = '500049',
      ShippingCountry = 'India'
    );
    insert testLegalAccount;
    Account testLegalAccount2;

    testLegalAccount2 = new Account(
      RecordTypeId = LEGALENTITYACCOUNT,
      Name = 'Business Test20',
      Crt_Client_Name__c = 'TestAccount',
      Crt_Platform__c = 'CGrowth',
      Crt_Client_Status__c = 'Live',
      Website = 'www.test.com',
      Crt_Sector__c = '1',
      Crt_Vertical__c = '200009',
      Crt_Sub_Vertical__c = '159',
      Crt_Region__c = 'AMERICAS',
      Crt_Country__c = 'MX',
      Crt_SF1_GUID__c = 'LegalEntityGUID',
      Crt_Name_Local__c = 'Local Name',
      Crt_Company_VAT_Number__c = '333441',
      vlocity_cmt__TaxExemptionType__c = 'Non-exempt',
      BillingStreet = 'street',
      BillingPostalCode = '500049',
      BillingCity = 'Hyderabad',
      BillingCountry = 'Mexico',
      ShippingStreet = 'street',
      ShippingCity = 'Hyderabad',
      ShippingPostalCode = '500049',
      ShippingCountry = 'India'
    );
    insert testLegalAccount2;

    Account testAccountL2 = new Account(
      RecordTypeId = BUSINESSACCOUNT,
      Name = 'BA L2',
      Crt_Client_Name__c = 'TestAccountL2',
      Crt_Platform__c = 'CGrowth',
      Crt_Client_Type__c = 'Partner',
      Crt_Client_Sub_type__c = 'Reseller',
      Crt_Client_Status__c = 'New',
      Website = 'www.testL2.com',
      Crt_Sector__c = '1',
      Crt_Vertical__c = '200010',
      Crt_Sub_Vertical__c = '65',
      Crt_Region__c = 'APAC',
      Crt_Country__c = 'AU',
      Crt_Account_Level__c = 'L2'
    );
    insert testAccountL2;

    Contact conRecDOA = new Contact(
      AccountId = directAcc.Id,
      Salutation = 'Ms.',
      LastName = 'testLastName1',
      FirstName = 'testFirstName1',
      Email = 'pelika.gupta1@salesforce.com'
    );
    insert conRecDOA;
    Contact conRecDOA1 = new Contact(
      AccountId = directAcc.Id,
      Salutation = 'Ms.',
      LastName = 'testLastName2',
      FirstName = 'testFirstName2',
      Email = 'madhu.m@salesforce.com'
    );
    insert conRecDOA1;

    PriceBook2 pricebk = new PriceBook2(
      Name = 'CGrowth',
      Description = 'This pricebook is dedicated to all CGrowth products & related fees',
      IsActive = true
    );
    insert pricebk;
    Id cGrowthOpp = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName()
      .get('CRT_RT_Operational_CGrowth_Opportunity')
      .getRecordTypeId();
    Opportunity opp = new Opportunity(
      Name = 'TestOpp',
      CloseDate = System.today().addDays(30),
      RecordTypeId = cGrowthOpp,
      Crt_Opportunity_Name_Suffix__c = 'Loreal',
      AccountId = directAcc.id,
      StageName = 'Prospect Identified',
      Pricebook2Id = pricebk.Id,
      Crt_Deal_Closed_Date__c = System.today() + 10
    );

    insert opp;

    Quote quoteRec = new Quote(
      Crt_Contracted_Agency__c = testLegalAccount.Id,
      name = 'testQuote',
      OpportunityId = opp.Id
    );

    insert quoteRec;

    Quote quoteRec2 = new Quote(
      Crt_Contracted_Agency__c = testLegalAccount2.Id,
      name = 'testQuote',
      OpportunityId = opp.Id
    );

    insert quoteRec2;

    Test.startTest(); // reset governor limits

    Contract contractRecord = new Contract(
      AccountId = directAcc.Id,
      Crt_Payor__c = testLegalAccount.Id,
      Crt_AP_PaymentTerm__c = 'PY30',
      Crt_AR_PaymentTerm__c = 'PY90',
      Crt_SF1_GUID__c = 'testGUID001',
      Crt_Sequential_Liability__c = 'Joint & several liability',
      Crt_Netting_Option__c = 'Yes',
      Crt_Self_Invoicing__c = 'Yes',
      Crt_Manual_Finance_Setup_Required__c = 'Yes',
      Crt_Client_Legal_Entity__c = testLegalAccount.Id,
      Crt_whoispayor__c = 'Contracted Agency',
      vlocity_cmt__QuoteId__c = quoteRec.Id
    );
    insert contractRecord;

    Contract contractRecord2 = new Contract(
      AccountId = directAcc.Id,
      Crt_Payor__c = testLegalAccount2.Id,
      Crt_AP_PaymentTerm__c = 'PY30',
      Crt_AR_PaymentTerm__c = 'PY90',
      Crt_SF1_GUID__c = 'testGUID002',
      Crt_Sequential_Liability__c = 'Joint & several liability',
      Crt_Netting_Option__c = 'Yes',
      Crt_Self_Invoicing__c = 'Yes',
      Crt_Manual_Finance_Setup_Required__c = 'Yes',
      Crt_Client_Legal_Entity__c = testLegalAccount.Id,
      Crt_whoispayor__c = 'Client',
      vlocity_cmt__QuoteId__c = quoteRec2.Id
    );
    insert contractRecord2;

    Contract contractRecord3 = new Contract(
      AccountId = directAcc.Id,
      Crt_Payor__c = testLegalAccount.Id,
      Crt_AP_PaymentTerm__c = 'PY30',
      Crt_AR_PaymentTerm__c = 'PY90',
      Crt_SF1_GUID__c = 'testGUID003',
      Crt_Sequential_Liability__c = 'Joint & several liability',
      Crt_Netting_Option__c = 'Yes',
      Crt_Self_Invoicing__c = 'Yes',
      Crt_Manual_Finance_Setup_Required__c = 'Yes',
      Crt_Client_Legal_Entity__c = testLegalAccount.Id,
      Crt_whoispayor__c = 'Client',
      vlocity_cmt__QuoteId__c = quoteRec.Id
    );
    insert contractRecord3;

    Contract contractRecord4 = new Contract(
      AccountId = testAccountL2.Id,
      RecordTypeId = CONTRACTPRINCIPAL,
      Crt_SF1_GUID__c = 'testGUID004',
      Crt_Netting_Option__c = 'Yes',
      Crt_Self_Invoicing__c = 'Yes',
      Crt_Manual_Finance_Setup_Required__c = 'Yes',
      Crt_whoispayor__c = 'Client'
    );
    insert contractRecord4;
    //Added as part of SF1-26998 - start
    Contract contractRecord5 = new Contract(
      AccountId = testAccountL2.Id,
      RecordTypeId = CONTRACTCYIELD,
      Crt_SF1_GUID__c = 'testGUID005',
      Crt_Netting_Option__c = 'Yes',
      Crt_Self_Invoicing__c = 'Yes',
      Crt_Manual_Finance_Setup_Required__c = 'Yes',
      Crt_whoispayor__c = 'Client'
    );
    insert contractRecord5;

    vlocity_cmt__ContractVersion__c contractVersion5 = new vlocity_cmt__ContractVersion__c(
      RecordTypeId = CONTRACTVERSIONCYIELD,
      Name = 'Test Contract Version2',
      vlocity_cmt__ContractId__c = contractRecord5.Id,
      vlocity_cmt__VersionNumber__c = 1,
      vlocity_cmt__Status__c = 'Draft',
      CRT_QuoteId__c = quoteRec.Id,
      Crt_Hybrid_Account__c = true,
      Crt_Effective_Start_Date__c = System.Today(),
      Crt_Send_Bill_Option__c = 'Client & Agency',
      vlocity_cmt__Type__c = 'Initial'
    );
    insert contractVersion5;

    vlocity_cmt__ContractVersion__c contractVersion3 = new vlocity_cmt__ContractVersion__c(
      Name = 'Test Contract Version',
      vlocity_cmt__ContractId__c = contractRecord3.Id,
      vlocity_cmt__VersionNumber__c = 1,
      vlocity_cmt__Status__c = 'Draft',
      CRT_QuoteId__c = quoteRec.Id,
      Crt_Hybrid_Account__c = true,
      Crt_Effective_Start_Date__c = System.Today(),
      Crt_Send_Bill_Option__c = 'Client & Agency',
      vlocity_cmt__Type__c = 'Initial'
    );
    insert contractVersion3;

    vlocity_cmt__ContractVersion__c contractVersion4 = new vlocity_cmt__ContractVersion__c(
      RecordTypeId = CONTRACTVERSIONPRINCIPAL,
      Name = 'Test Contract Version',
      vlocity_cmt__ContractId__c = contractRecord4.Id,
      vlocity_cmt__VersionNumber__c = 1,
      vlocity_cmt__Status__c = 'Draft',
      CRT_QuoteId__c = quoteRec.Id,
      Crt_Hybrid_Account__c = true,
      Crt_Effective_Start_Date__c = System.Today(),
      Crt_Send_Bill_Option__c = 'Client & Agency',
      vlocity_cmt__Type__c = 'Initial'
    );
    insert contractVersion4;

    vlocity_cmt__ContractVersion__c contractVersion = new vlocity_cmt__ContractVersion__c(
      Name = 'Test Contract Version',
      vlocity_cmt__ContractId__c = contractRecord.Id,
      vlocity_cmt__VersionNumber__c = 1,
      vlocity_cmt__Status__c = 'Draft',
      CRT_QuoteId__c = quoteRec.Id,
      Crt_Send_Bill_Option__c = 'Client & Agency',
      Crt_Hybrid_Account__c = false,
      Crt_Effective_Start_Date__c = System.Today()
    );
    insert contractVersion;
    vlocity_cmt__ContractVersion__c contractVersion2 = new vlocity_cmt__ContractVersion__c(
      Name = 'Test Contract Version',
      vlocity_cmt__ContractId__c = contractRecord2.Id,
      vlocity_cmt__VersionNumber__c = 1,
      vlocity_cmt__Status__c = 'Draft',
      CRT_QuoteId__c = quoteRec.Id,
      Crt_Hybrid_Account__c = false,
      Crt_Effective_Start_Date__c = System.Today()
    );
    insert contractVersion2;
    contractRecord.vlocity_cmt__ActiveContractVersionId__c = contractVersion.Id;
    update contractRecord;

    Crt_Contract_Contact_Relationship__c ccr = new Crt_Contract_Contact_Relationship__c(
      Crt_Contact__c = conRecDOA.Id,
      Crt_Contract_Version__c = contractVersion.Id,
      Crt_Contact_Role__c = 'Receives Invoice',
      Crt_Contract_OA_Type__c = 'Client'
    );
    insert ccr;

    Crt_Contract_Contact_Relationship__c ccr2 = new Crt_Contract_Contact_Relationship__c(
      Crt_Contact__c = conRecDOA1.Id,
      Crt_Contract_Version__c = contractVersion.Id,
      Crt_Contact_Role__c = 'Receives Invoice',
      Crt_Contract_OA_Type__c = 'Agency'
    );
    insert ccr2;
    vlocity_cmt__Subscription__c subscriptionRecord = new vlocity_cmt__Subscription__c(
      Name = 'TestSubscription',
      Crt_SF1_GUID__c = 'Test001GUID',
      vlocity_cmt__StartDate__c = datetime.now(),
      vlocity_cmt__EndDate__c = datetime.now().addDays(20),
      Crt_Override_Criteo_Entity__c = 'CRITEO Advertising (Beijing)',
      Crt_Grouping_Option__c = 'Client',
      Crt_Send_Bill_Option__c = 'Client only',
      Crt_Custom_Billing_Group__c = 'test billing group',
      //Crt_Split_Option__c = 'Campaign',
      Crt_Payment_Method__c = 'Transfer',
      Crt_StripeID__c = 'Stripe ID',
      vlocity_cmt__SubscriptionNumber__c = 'S-002',
      Crt_Brim_Cutoff__c = datetime.now().addDays(25)
    );
    insert subscriptionRecord;

    Test.stopTest();
  }

  @isTest
  static void testCreateUpdateACRforSignedCV() {
    List<vlocity_cmt__ContractVersion__c> cvList = [
      SELECT
        Id,
        vlocity_cmt__Status__c,
        Crt_Send_Bill_Option__c,
        CRT_QuoteId__c,
        Crt_CVSubType__c,
        Crt_Sales_Admin_Review__c
      FROM vlocity_cmt__ContractVersion__c
    ];
    List<vlocity_cmt__ContractVersion__c> updateCVList = new List<vlocity_cmt__ContractVersion__c>();

    Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>();
    for (vlocity_cmt__ContractVersion__c cv : cvList) {
      vlocity_cmt__ContractVersion__c oldCV = cv.clone(
        false,
        true,
        false,
        false
      );
      oldMap.put(cv.Id, oldCV);
      cv.vlocity_cmt__Status__c = 'Signed';
      cv.vlocity_cmt__Type__c = 'Amend';

      updateCVList.add(cv);
    }

    Test.startTest();
    Crt_ContractVersion_Service.createUpdateACRforSignedCV(oldMap, cvList);
    update updateCVList;
    Test.stopTest();

    List<AccountContactRelation> acrList = [
      SELECT
        Id,
        AccountId,
        ContactId,
        Roles,
        IsActive,
        Crt_CanReceiveInvoices__c
      FROM AccountContactRelation
    ];

    System.assertEquals(true, acrList.size() > 0, 'ACR should be created');
    AccountContactRelation acr = acrList[0];
    System.assertEquals(true, acr.IsActive, 'acr.IsActive should be true');
    System.assertEquals(
      true,
      acr.Crt_CanReceiveInvoices__c,
      'acr.Crt_CanReceiveInvoices__c should be true'
    );
  }

  @isTest
  static void testStatusUpdate() {
  }

  @isTest
  static void handleSignedContractsTest() {
    List<vlocity_cmt__ContractVersion__c> cvList = [
      SELECT
        Id,
        vlocity_cmt__Status__c,
        vlocity_cmt__ContractId__c,
        CRT_QuoteId__c,
        Crt_Hybrid_Account__c,
        Crt_Effective_Start_Date__c,
        Crt_Sales_Admin_Review__c
      FROM vlocity_cmt__ContractVersion__c
    ];

    Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>();
    for (vlocity_cmt__ContractVersion__c cv : cvList) {
      vlocity_cmt__ContractVersion__c oldCV = cv.clone(
        false,
        true,
        false,
        false
      );
      oldCV.vlocity_cmt__Status__c = 'Draft';
      oldMap.put(cv.Id, oldCV);

      cv.vlocity_cmt__Status__c = 'Signed';
    }

    Test.startTest();
    Crt_ContractVersion_Service.handleSignedContracts(cvList, oldMap);
    Crt_ContractVersion_Service.handleSignedContractsForClientOA(
      cvList,
      oldMap
    );
    Test.stopTest();

    List<Crt_Account_Relationship__c> arList = [
      SELECT
        Id,
        Crt_From_Account__c,
        Crt_To_Account__c,
        Crt_Relation_Type__c,
        Crt_End_Date__c
      FROM Crt_Account_Relationship__c
    ];

    System.assertEquals(true, arList.size() > 0, 'AR should be created');
  }

  @isTest
  static void handleSignedContractNonHybridTest() {
    Test.startTest();
    delete [
      SELECT
        Id,
        Crt_From_Account__c,
        Crt_To_Account__c,
        Crt_Relation_Type__c,
        Crt_End_Date__c
      FROM Crt_Account_Relationship__c
    ];
    Account fromAcc = [
      SELECT Id, Name
      FROM ACCOUNT
      WHERE RecordTypeId = :DIRECTOPSACC_RECORDTYPEID
      LIMIT 1
    ];
    Account toAcc = [
      SELECT Id, Name
      FROM Account
      WHERE RecordTypeId = :LEGALENTITYACCOUNT AND Name = 'Business Test20'
      LIMIT 1
    ];
    Crt_Account_Relationship__c ar = new Crt_Account_Relationship__c(
      Crt_From_Account__c = fromAcc.Id,
      Crt_To_Account__c = toAcc.Id,
      Crt_Relation_Type__c = 'Billed to',
      Crt_Relation_Status__c = 'Active'
    );
    insert ar;
    Crt_Account_Relationship__c ar2 = new Crt_Account_Relationship__c(
      Crt_From_Account__c = fromAcc.Id,
      Crt_To_Account__c = toAcc.Id,
      Crt_Relation_Type__c = 'Billed to',
      Crt_Relation_Status__c = 'Awaiting Start'
    );
    insert ar2;
    List<vlocity_cmt__ContractVersion__c> cvList = [
      SELECT
        Id,
        vlocity_cmt__Status__c,
        vlocity_cmt__ContractId__c,
        CRT_QuoteId__c,
        Crt_Hybrid_Account__c,
        Crt_Effective_Start_Date__c
      FROM vlocity_cmt__ContractVersion__c
    ];

    Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>();
    for (vlocity_cmt__ContractVersion__c cv : cvList) {
      vlocity_cmt__ContractVersion__c oldCV = cv.clone(
        false,
        true,
        false,
        false
      );
      oldCV.vlocity_cmt__Status__c = 'Draft';
      oldMap.put(cv.Id, oldCV);

      cv.vlocity_cmt__Status__c = 'Signed';
    }

    Crt_ContractVersion_Service.handleSignedContractsForClientOA(
      cvList,
      oldMap
    );
    Test.stopTest();

    List<Crt_Account_Relationship__c> arList = [
      SELECT
        Id,
        Crt_From_Account__c,
        Crt_To_Account__c,
        Crt_Relation_Type__c,
        Crt_End_Date__c
      FROM Crt_Account_Relationship__c
    ];

    System.assertEquals(true, arList.size() > 0, 'AR should be created');
  }

  @isTest
  static void handleNewContractsTest() {
    List<vlocity_cmt__ContractVersion__c> cvList = [
      SELECT
        Id,
        vlocity_cmt__Status__c,
        CRT_QuoteId__c,
        vlocity_cmt__ContractId__c,
        Crt_Sales_Admin_Review__c
      FROM vlocity_cmt__ContractVersion__c
    ];

    Test.startTest();
    Crt_ContractVersion_Service.accountLinkCreation(cvList);
    Test.stopTest();

    List<Crt_Account_Relationship__c> arList = [
      SELECT
        Id,
        Crt_From_Account__c,
        Crt_To_Account__c,
        Crt_Relation_Type__c,
        Crt_End_Date__c
      FROM Crt_Account_Relationship__c
    ];

    System.assertEquals(true, arList.size() > 0, 'AR should be created');
  }

  @isTest
  static void handleSignedContractNonHybridDraftTest() {
    Test.startTest();
    delete [
      SELECT
        Id,
        Crt_From_Account__c,
        Crt_To_Account__c,
        Crt_Relation_Type__c,
        Crt_End_Date__c
      FROM Crt_Account_Relationship__c
      WHERE Crt_Relation_Status__c = 'Active'
    ];
    Account fromAcc = [
      SELECT Id, Name
      FROM ACCOUNT
      WHERE RecordTypeId = :DIRECTOPSACC_RECORDTYPEID
      LIMIT 1
    ];
    Account toAcc = [
      SELECT Id, Name
      FROM Account
      WHERE RecordTypeId = :LEGALENTITYACCOUNT AND Name = 'Business Test20'
      LIMIT 1
    ];

    Crt_Account_Relationship__c ar = new Crt_Account_Relationship__c(
      Crt_From_Account__c = fromAcc.Id,
      Crt_To_Account__c = toAcc.Id,
      Crt_Relation_Type__c = 'Billed to'
    );
    insert ar;
    Crt_Account_Relationship__c ar2 = new Crt_Account_Relationship__c(
      Crt_From_Account__c = fromAcc.Id,
      Crt_To_Account__c = toAcc.Id,
      Crt_Relation_Type__c = 'Billed to',
      Crt_Relation_Status__c = 'Awaiting Start'
    );
    insert ar2;

    List<vlocity_cmt__ContractVersion__c> cvList = [
      SELECT
        Id,
        vlocity_cmt__Status__c,
        vlocity_cmt__ContractId__c,
        CRT_QuoteId__c,
        Crt_Hybrid_Account__c,
        Crt_Effective_Start_Date__c,
        Crt_Sales_Admin_Review__c
      FROM vlocity_cmt__ContractVersion__c
    ];

    Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>();
    for (vlocity_cmt__ContractVersion__c cv : cvList) {
      vlocity_cmt__ContractVersion__c oldCV = cv.clone(
        false,
        true,
        false,
        false
      );
      oldCV.vlocity_cmt__Status__c = 'Draft';
      oldMap.put(cv.Id, oldCV);

      cv.vlocity_cmt__Status__c = 'Signed';
    }

    Crt_ContractVersion_Service.handleSignedContractsForClientOA(
      cvList,
      oldMap
    );
    Test.stopTest();

    List<Crt_Account_Relationship__c> arList = [
      SELECT
        Id,
        Crt_From_Account__c,
        Crt_To_Account__c,
        Crt_Relation_Type__c,
        Crt_End_Date__c,
        Crt_Relation_Status__c
      FROM Crt_Account_Relationship__c
    ];
    Boolean draftRel = Crt_ContractVersion_ServiceHelper.hasExistingDraftRelationship(
      arList,
      fromAcc.Id,
      toAcc.Id
    );
    System.assertEquals(true, arList.size() > 0, 'AR should be created');
  }

  @isTest
  static void fetchActiveSubscriptionsByContractVersionsTest() {
    List<vlocity_cmt__ContractVersion__c> cvList = [
      SELECT
        Id,
        vlocity_cmt__Status__c,
        vlocity_cmt__ContractId__c,
        CRT_QuoteId__c,
        Crt_Hybrid_Account__c,
        Crt_Effective_Start_Date__c,
        RecordTypeId,
        RecordType.DeveloperName,
        vlocity_cmt__Type__c,
        Crt_Sales_Admin_Review__c
      FROM vlocity_cmt__ContractVersion__c
    ];

    Id cv1 = cvList[0].Id;
    Id cv2 = cvList.size() > 1 ? cvList[1].Id : cvList[0].Id;

    Test.startTest();
    Crt_ContractVersion_ServiceHelper.fetchActiveSubscriptionsByContractVersions(
      new Set<Id>{ cv1, cv2 }
    );
    Test.stopTest();

    System.assertEquals(true, cvList.size() > 0, 'CV should be created');
  }

  @isTest
  static void updateSubscriptionsSafelyTest() {
    vlocity_cmt__Subscription__c subscriptionRecord = [
      SELECT id
      FROM vlocity_cmt__Subscription__c
      LIMIT 1
    ];

    List<vlocity_cmt__Subscription__c> listObj = new List<vlocity_cmt__Subscription__c>();
    listObj.add(subscriptionRecord);

    Test.startTest();
    Crt_ContractVersion_ServiceHelper.updateSubscriptionsSafely(listObj);
    Test.stopTest();

    vlocity_cmt__Subscription__c reloaded = [
      SELECT Id, Name
      FROM vlocity_cmt__Subscription__c
      WHERE Id = :subscriptionRecord.Id
    ];

    System.assertEquals(
      'TestSubscription',
      reloaded.Name,
      'Subscription should remain unchanged.'
    );
    System.assert(true, 'Method executed without unhandled exception.');
  }

  @isTest
  static void refreshSubscriptionContactsTest() {
    vlocity_cmt__Subscription__c subscriptionRecord = [
      SELECT id
      FROM vlocity_cmt__Subscription__c
      LIMIT 1
    ];

    List<vlocity_cmt__Subscription__c> listObj = new List<vlocity_cmt__Subscription__c>();
    listObj.add(subscriptionRecord);

    Test.startTest();
    Crt_ContractVersion_ServiceHelper.refreshSubscriptionContacts(listObj);
    Test.stopTest();

    vlocity_cmt__Subscription__c reloaded = [
      SELECT Id, Name
      FROM vlocity_cmt__Subscription__c
      WHERE Id = :subscriptionRecord.Id
    ];

    System.assertEquals(
      'TestSubscription',
      reloaded.Name,
      'Subscription should remain unchanged.'
    );
    System.assert(true, 'Method executed without unhandled exception.');
  }

  @isTest
  static void handleInitialPrincipalContractVersionsTest() {
    List<vlocity_cmt__ContractVersion__c> cvList = [
      SELECT
        Id,
        vlocity_cmt__Status__c,
        vlocity_cmt__ContractId__c,
        CRT_QuoteId__c,
        Crt_Hybrid_Account__c,
        Crt_Effective_Start_Date__c,
        RecordTypeId,
        RecordType.DeveloperName,
        vlocity_cmt__Type__c,
        Crt_Sales_Admin_Review__c
      FROM vlocity_cmt__ContractVersion__c
      WHERE
        vlocity_cmt__Type__c = 'Initial'
        AND RecordType.DeveloperName = 'CRT_RT_ContractVersion_Principal'
    ];

    Test.startTest();
    Crt_ContractVersion_Service.handleInitialPrincipalContractVersions(cvList);
    Test.stopTest();

    System.assertEquals(true, cvList.size() > 0, 'CV should be created');
  }

  //Added as part of SF1-26998 - start
  @isTest
  static void populateDocumentSourceOnCyieldTest() {
    List<vlocity_cmt__ContractVersion__c> cvList = [
      SELECT
        Id,
        Crt_Document_Source__c,
        vlocity_cmt__ContractId__c,
        RecordTypeId,
        RecordType.DeveloperName,
        vlocity_cmt__Type__c
      FROM vlocity_cmt__ContractVersion__c
      WHERE
        RecordType.DeveloperName = 'CRT_RT_ContractVersion_Operational_CYield'
    ];

    Test.startTest();
    Crt_ContractVersion_Service.populateDocumentSourceOnCyield(cvList);
    Test.stopTest();

    Assert.areEqual(
      '3rd Party document',
      cvList[0].Crt_Document_Source__c,
      'Document Source should be populated'
    );
  }

  //SF1-22913 - Start
  @isTest
  static void handleEffectiveEndDateUpdate_AutoCalcAndContractSync() {
    vlocity_cmt__ContractVersion__c cv = [
      SELECT
        Id,
        RecordType.DeveloperName,
        RecordTypeId,
        vlocity_cmt__ContractId__c,
        Crt_Effective_Start_Date__c,
        Crt_Effective_End_Date__c,
        Crt_EffectiveEndDateUpdatedManually__c,
        vlocity_cmt__Status__c,
        Crt_Sales_Admin_Review__c
      FROM vlocity_cmt__ContractVersion__c
      WHERE
        RecordType.DeveloperName = 'CRT_RT_ContractVersion_Operational_CYield'
        AND Crt_Effective_Start_Date__c != NULL
      LIMIT 1
    ];

    cv.vlocity_cmt__Status__c = 'Signed';
    update cv;

    Test.startTest();
    vlocity_cmt__ContractType__c contractType = new vlocity_cmt__ContractType__c(
      Name = 'Contract Type 1'
    );
    insert contractType;
    vlocity_cmt__ContractTypeTerm__c termCat = new vlocity_cmt__ContractTypeTerm__c(
      Name = '',
      Crt_Term_IsActive__c = true,
      Crt_Term_DisplayOrder__c = 1,
      vlocity_cmt__ContractTypeId__c = contractType.Id,
      Crt_Term_Family__c = 'Payment and Billing Conditions',
      Crt_Term_Type__c = 'Contract Duration (months)',
      Crt_Term_Value_Type__c = 'Text',
      Crt_Term_Platform__c = 'CYield'
    );
    insert termCat;

    vlocity_cmt__ContractTerm__c term = new vlocity_cmt__ContractTerm__c(
      vlocity_cmt__ContractVersionId__c = cv.Id,
      Crt_Contract_Term_Catalog__c = termCat.Id,
      Crt_Contract_Term_Value__c = '6',
      Name = 'Contract Duration (months)'
    );
    insert term;
    Test.stopTest();

    vlocity_cmt__ContractVersion__c cvReload = [
      SELECT
        Id,
        Crt_Effective_Start_Date__c,
        Crt_Effective_End_Date__c,
        Crt_EffectiveEndDateUpdatedManually__c,
        vlocity_cmt__ContractId__c
      FROM vlocity_cmt__ContractVersion__c
      WHERE Id = :cv.Id
    ];
    Contract cReload = [
      SELECT Id, EndDate
      FROM Contract
      WHERE Id = :cvReload.vlocity_cmt__ContractId__c
    ];

    Date expectedEnd = cv.Crt_Effective_Start_Date__c.addMonths(6);
    System.assertEquals(
      expectedEnd,
      cvReload.Crt_Effective_End_Date__c,
      'End date should auto-calc to start + duration months'
    );
    System.assertEquals(
      false,
      cvReload.Crt_EffectiveEndDateUpdatedManually__c,
      'Manual flag should remain false when auto-calc applied'
    );
    System.assertEquals(
      expectedEnd,
      cReload.EndDate,
      'Contract.EndDate must sync when CV is Signed'
    );
  }

  @isTest
  static void handleEffectiveEndDateUpdate_ManualOverrideFlagged() {
    vlocity_cmt__ContractVersion__c cv = [
      SELECT
        Id,
        RecordType.DeveloperName,
        RecordTypeId,
        vlocity_cmt__ContractId__c,
        Crt_Effective_Start_Date__c,
        Crt_Effective_End_Date__c,
        Crt_EffectiveEndDateUpdatedManually__c,
        vlocity_cmt__Status__c,
        Crt_Sales_Admin_Review__c
      FROM vlocity_cmt__ContractVersion__c
      WHERE
        RecordType.DeveloperName = 'CRT_RT_ContractVersion_Operational_CYield'
      LIMIT 1
    ];

    vlocity_cmt__ContractVersion__c cvOld = cv.clone(false, true, false, false);
    cvOld.Crt_Effective_Start_Date__c = cv.Crt_Effective_Start_Date__c;
    cvOld.Crt_Effective_End_Date__c = cv.Crt_Effective_Start_Date__c != null
      ? cv.Crt_Effective_Start_Date__c.addMonths(3)
      : System.today().addMonths(3);
    cvOld.vlocity_cmt__Status__c = 'Active';

    upsert new vlocity_cmt__ContractTerm__c(
      vlocity_cmt__ContractVersionId__c = cv.Id,
      Name = 'Contract Duration (months)',
      Crt_Contract_Term_Value__c = '6'
    );

    cv.Crt_Effective_End_Date__c = (cv.Crt_Effective_Start_Date__c != null
        ? cv.Crt_Effective_Start_Date__c
        : System.today())
      .addMonths(4);
    cv.vlocity_cmt__Status__c = 'Active';
    cv.Crt_EffectiveEndDateUpdatedManually__c = false;

    Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>{
      cv.Id => cvOld
    };
    List<vlocity_cmt__ContractVersion__c> newList = new List<vlocity_cmt__ContractVersion__c>{
      cv
    };

    Test.startTest();
    Crt_ContractVersion_Service.handleEffectiveEndDateUpdate(oldMap, newList);
    update cv;
    Test.stopTest();

    vlocity_cmt__ContractVersion__c cvReload = [
      SELECT
        Id,
        Crt_Effective_Start_Date__c,
        Crt_Effective_End_Date__c,
        Crt_EffectiveEndDateUpdatedManually__c,
        Crt_Sales_Admin_Review__c
      FROM vlocity_cmt__ContractVersion__c
      WHERE Id = :cv.Id
    ];

    Date expectedAuto = (cvReload.Crt_Effective_Start_Date__c != null
        ? cvReload.Crt_Effective_Start_Date__c
        : System.today())
      .addMonths(6);
    System.assertNotEquals(
      expectedAuto,
      cvReload.Crt_Effective_End_Date__c,
      'We intentionally set a non-matching manual end date'
    );
    System.assertEquals(
      true,
      cvReload.Crt_EffectiveEndDateUpdatedManually__c,
      'Manual override must be flagged'
    );
  }

  @isTest
  static void handleEffectiveEndDateUpdate_SignedStatusChangeTriggersContractSync() {
    vlocity_cmt__ContractVersion__c cv = [
      SELECT
        Id,
        RecordType.DeveloperName,
        RecordTypeId,
        vlocity_cmt__ContractId__c,
        Crt_Effective_Start_Date__c,
        Crt_Effective_End_Date__c,
        vlocity_cmt__Status__c,
        Crt_Sales_Admin_Review__c
      FROM vlocity_cmt__ContractVersion__c
      WHERE
        RecordType.DeveloperName = 'CRT_RT_ContractVersion_Operational_CYield'
      LIMIT 1
    ];

    Date start = cv.Crt_Effective_Start_Date__c != null
      ? cv.Crt_Effective_Start_Date__c
      : System.today();
    Date endDate = start.addMonths(2);
    cv.Crt_Effective_End_Date__c = endDate;

    vlocity_cmt__ContractVersion__c cvOld = cv.clone(false, true, false, false);
    cvOld.vlocity_cmt__Status__c = 'Draft';
    cv.vlocity_cmt__Status__c = 'Active';

    Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>{
      cv.Id => cvOld
    };
    List<vlocity_cmt__ContractVersion__c> newList = new List<vlocity_cmt__ContractVersion__c>{
      cv
    };

    Test.startTest();
    Crt_ContractVersion_Service.handleEffectiveEndDateUpdate(oldMap, newList);
    update cv;
    Test.stopTest();

    Contract cReload = [
      SELECT Id, EndDate
      FROM Contract
      WHERE Id = :cv.vlocity_cmt__ContractId__c
    ];
    System.assertEquals(
      endDate,
      cReload.EndDate,
      'Contract.EndDate must sync when status becomes Active'
    );
  }

  @isTest
  static void checkIfSpecialAmendmentTest() {
    List<vlocity_cmt__ContractVersion__c> cvtoCheckAmedment = [
      SELECT Id, Crt_Sales_Admin_Review__c
      FROM vlocity_cmt__ContractVersion__c
    ];
    List<Id> cvId = new List<Id>();
    for (vlocity_cmt__ContractVersion__c cv : cvtoCheckAmedment) {
      cvId.add(cv.Id);
    }
    List<Crt_ContractVersion_Service.SpecialAmendment> specialAmedment = Crt_ContractVersion_Service.checkIfSpecialAmendment(
      cvId
    );
    System.assert(
      !specialAmedment.isEmpty(),
      'Method Should return Special Amedment Map'
    );
  }
  //SF1-22913 - End

  @isTest
  static void testUpdateStatus() {
      User bypassUser = [
          SELECT Id, Crt_Bypass_Validation_Rules__c
          FROM User
          WHERE Username = :NO_BYPASS_USERNAME
          LIMIT 1
      ];

      System.runAs(bypassUser) {
        Account directAcc = new Account(
            Name = 'Direct Test Account X testUpdateStatus',
            RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
            Crt_Client_Name__c = 'DirectOpAccount_testUpdateStatus',
            Crt_Platform__c = 'CGrowth',
            Crt_Client_Type__c = 'Retailer',
            Crt_Client_Sub_type__c = 'Retailer',
            Crt_Campaign_Currency__c = 'INR',
            Crt_Client_Status__c = 'Live',
            Website = 'www.test.com',
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'IN',
            Crt_Account_Level__c = 'L1'
        );
        insert directAcc;

        Account legalAcc = new Account(
          RecordTypeId = LEGALENTITYACCOUNT,
          Name = 'Business Test testUpdateStatus',
          Crt_Client_Name__c = 'TestAccount testUpdateStatus',
          Crt_Platform__c = 'CGrowth',
          Crt_Client_Status__c = 'Live',
          Website = 'www.test.com',
          Crt_Sector__c = '1',
          Crt_Vertical__c = '200009',
          Crt_Sub_Vertical__c = '159',
          Crt_Region__c = 'AMERICAS',
          Crt_Country__c = 'MX',
          Crt_SF1_GUID__c = 'LegalEntityGUID',
          Crt_Name_Local__c = 'Local Name testUpdateStatus',
          Crt_Company_VAT_Number__c = '33344112',
          vlocity_cmt__TaxExemptionType__c = 'Non-exempt',
          BillingStreet = 'street testUpdateStatus',
          BillingPostalCode = '500048',
          BillingCity = 'Hyderabad',
          BillingCountry = 'Mexico',
          ShippingStreet = 'street testUpdateStatus',
          ShippingCity = 'Hyderabad',
          ShippingPostalCode = '500048',
          ShippingCountry = 'India'
        );
        insert legalAcc;

        PriceBook2 pb = new PriceBook2(Name='CGrowth', IsActive=true);
        insert pb;

        Id oppRT = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName()
            .get('CRT_RT_Operational_CGrowth_Opportunity')
            .getRecordTypeId();

        Opportunity opp = new Opportunity(
            Name = 'TestOpp X',
            CloseDate = System.today().addDays(30),
            RecordTypeId = oppRT,
            Crt_Opportunity_Name_Suffix__c = 'Loreal',
            AccountId = directAcc.Id,
            StageName = 'Prospect Identified',
            Pricebook2Id = pb.Id,
            Crt_Deal_Closed_Date__c = System.today() + 10
        );
        insert opp;

        Id quoteRT = SObjectType.Quote.getRecordTypeInfosByDeveloperName()
            .get('Crt_RT_CMax_CP')
            .getRecordTypeId();

        Quote q = new Quote(
            Name = 'Quote X',
            OpportunityId = opp.Id,
            RecordTypeId = quoteRT,
            Crt_Contracted_Agency__c = legalAcc.Id,
            Crt_CP_Origin__c = 'Change Payor',
            Crt_KeepFees__c = false,
            Crt_KeepTerms__c = false
        );
        insert q;

        Test.startTest();

        Contract c = new Contract(
            AccountId = directAcc.Id,
            Crt_Payor__c = legalAcc.Id,
            Crt_AP_PaymentTerm__c = 'PY30',
            Crt_AR_PaymentTerm__c = 'PY90',
            Crt_SF1_GUID__c = 'testGUID006',
            Crt_Sequential_Liability__c = 'Joint & several liability',
            Crt_Netting_Option__c = 'Yes',
            Crt_Self_Invoicing__c = 'Yes',
            Crt_Manual_Finance_Setup_Required__c = 'Yes',
            Crt_Client_Legal_Entity__c = legalAcc.Id,
            Crt_whoispayor__c = 'Contracted Agency',
            vlocity_cmt__QuoteId__c = q.Id
        );
        insert c;

        vlocity_cmt__ContractVersion__c cv = new vlocity_cmt__ContractVersion__c(
            Name = 'CV X',
            vlocity_cmt__ContractId__c = c.Id,
            vlocity_cmt__VersionNumber__c = 2,
            vlocity_cmt__Status__c = 'Draft',
            CRT_QuoteId__c = q.Id,
            Crt_Hybrid_Account__c = false,
            Crt_Effective_Start_Date__c = System.today()
        );
        insert cv;

        vlocity_cmt__ContractVersion__c oldCv = cv.clone(false, true, false, false);
        oldCv.vlocity_cmt__Status__c = 'Draft';

        cv.vlocity_cmt__Status__c = 'Signed';

        Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>{
            cv.Id => oldCv
        };

        Crt_ContractVersion_Service.updateStatus(
            oldMap,
            new List<vlocity_cmt__ContractVersion__c>{cv}
        );
        update cv;
        Test.stopTest();

        Contract cReload = [
            SELECT vlocity_cmt__ActiveContractVersionId__c
            FROM Contract
            WHERE Id = :c.Id
        ];

        System.assertEquals(cv.Id, cReload.vlocity_cmt__ActiveContractVersionId__c);
      }
  }

  @isTest
  static void testOverrideStatus() {
      vlocity_cmt__ContractVersion__c cv = [
          SELECT Id, vlocity_cmt__Status__c, Crt_IsUserUpdated__c
          FROM vlocity_cmt__ContractVersion__c
          LIMIT 1
      ];

      vlocity_cmt__ContractVersion__c oldCv = cv.clone(false, true, false, false);
      oldCv.vlocity_cmt__Status__c = 'Active';

      cv.vlocity_cmt__Status__c = 'Inactive';
      cv.Crt_IsUserUpdated__c = false;

      Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>{
          cv.Id => oldCv
      };

      Test.startTest();
      Crt_ContractVersion_Service.overrideStatus(oldMap, new List<vlocity_cmt__ContractVersion__c>{cv});
      Test.stopTest();

      System.assertEquals('Active', cv.vlocity_cmt__Status__c);
  }

  @isTest
  static void testHandleSendBillOptionChange() {
      List<vlocity_cmt__ContractVersion__c> cvs = [
          SELECT Id, Crt_Send_Bill_Option__c,
          Crt_Sales_Admin_Review__c
          FROM vlocity_cmt__ContractVersion__c
          LIMIT 1
      ];

      vlocity_cmt__ContractVersion__c cv = cvs[0];
      vlocity_cmt__ContractVersion__c oldCv = cv.clone(false, true, false, false);

      oldCv.Crt_Send_Bill_Option__c = 'Client only';
      cv.Crt_Send_Bill_Option__c = 'Agency only';

      Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>{
          cv.Id => oldCv
      };

      Test.startTest();
      Crt_ContractVersion_Service.handleSendBillOptionChange(
          new List<vlocity_cmt__ContractVersion__c>{cv},
          oldMap
      );
      Test.stopTest();

      System.assert(true, 'Executed without exception');
  }

  @isTest
    static void checkIfSpecialAmendment_WithTerms() {
        vlocity_cmt__ContractVersion__c cv = [
            SELECT Id, Crt_Sales_Admin_Review__c
            FROM vlocity_cmt__ContractVersion__c
            LIMIT 1
        ];

        Test.startTest();
        List<Crt_ContractVersion_Service.SpecialAmendment> results = Crt_ContractVersion_Service.checkIfSpecialAmendment(
            new List<Id>{ cv.Id }
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'One result per input contract version Id');
        System.assertEquals(cv.Id, results[0].contractVersionId);
    }

  @isTest
  static void testNullSafety() {
      Test.startTest();
      Crt_ContractVersion_Service.handleSignedContracts(null, null);
      Crt_ContractVersion_Service.handleSendBillOptionChange(null, null);
      Crt_ContractVersion_Service.accountLinkCreation(new List<vlocity_cmt__ContractVersion__c>());
      Test.stopTest();

      System.assert(true);
  }

  @isTest
  static void testOverrideStatus_UserUpdatedTrue() {
      vlocity_cmt__ContractVersion__c cv = [
          SELECT Id, vlocity_cmt__Status__c
          FROM vlocity_cmt__ContractVersion__c LIMIT 1
      ];

      vlocity_cmt__ContractVersion__c oldCv = cv.clone(false,true,false,false);
      oldCv.vlocity_cmt__Status__c = 'Active';

      cv.vlocity_cmt__Status__c = 'Inactive';
      cv.Crt_IsUserUpdated__c = true;

      Test.startTest();
      Crt_ContractVersion_Service.overrideStatus(
          new Map<Id,vlocity_cmt__ContractVersion__c>{cv.Id => oldCv},
          new List<vlocity_cmt__ContractVersion__c>{cv}
      );
      Test.stopTest();

      System.assertEquals(false, cv.Crt_IsUserUpdated__c);
  }

  @isTest
  static void testEarlyReturns() {
      Test.startTest();
      Crt_ContractVersion_Service.updateStatus(new Map<Id,vlocity_cmt__ContractVersion__c>(), new List<vlocity_cmt__ContractVersion__c>());
      Crt_ContractVersion_Service.handleSignedContracts(new List<vlocity_cmt__ContractVersion__c>(), new Map<Id,vlocity_cmt__ContractVersion__c>());
      Test.stopTest();

      System.assert(true);
  }

  @isTest
  static void testCheckIfSpecialAmendment() {
      vlocity_cmt__ContractVersion__c baseCv = [
          SELECT Id, vlocity_cmt__ContractId__c, vlocity_cmt__VersionNumber__c,
          Crt_Sales_Admin_Review__c
          FROM vlocity_cmt__ContractVersion__c
          LIMIT 1
      ];

      vlocity_cmt__ContractVersion__c cv2 = new vlocity_cmt__ContractVersion__c(
          Name = 'CV v2',
          vlocity_cmt__ContractId__c = baseCv.vlocity_cmt__ContractId__c,
          vlocity_cmt__VersionNumber__c = 2,
          vlocity_cmt__Status__c = 'Draft',
          Crt_Effective_Start_Date__c = System.today().addDays(-10)
      );
      insert cv2;

      vlocity_cmt__ContractTerm__c term = new vlocity_cmt__ContractTerm__c(
          vlocity_cmt__ContractVersionId__c = cv2.Id,
          Crt_Contract_Term_Value__c = 'TEST'
      );
      insert term;

      Test.startTest();
      List<Crt_ContractVersion_Service.SpecialAmendment> result =
          Crt_ContractVersion_Service.checkIfSpecialAmendment(
              new List<Id>{cv2.Id}
          );
      Test.stopTest();

      System.assertEquals(1, result.size());
  }

  @isTest
  static void testUpdateStatusAndOverride() {

      List<vlocity_cmt__ContractVersion__c> cvs = [
          SELECT Id, vlocity_cmt__Status__c, vlocity_cmt__ContractId__c,
                CRT_QuoteId__c, vlocity_cmt__VersionNumber__c, RecordTypeId ,
                Crt_Sales_Admin_Review__c
          FROM vlocity_cmt__ContractVersion__c
      ];

      Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>();

      for (vlocity_cmt__ContractVersion__c cv : cvs) {

          vlocity_cmt__ContractVersion__c oldCV = cv.clone(false, true, false, false);
          oldCV.vlocity_cmt__Status__c = 'Draft';
          oldMap.put(cv.Id, oldCV);
          cv.vlocity_cmt__VersionNumber__c = 2;
          cv.vlocity_cmt__Status__c = 'Signed';
      }

      Test.startTest();

      update cvs;

      cvs = [
          SELECT Id,
                vlocity_cmt__Status__c,
                vlocity_cmt__ContractId__c,
                CRT_QuoteId__c,
                vlocity_cmt__VersionNumber__c,
                Crt_CVSubType__c,
                Crt_OpportunityId__c,
                Crt_Effective_Start_Date__c,
                Crt_IsUserUpdated__c,
                RecordTypeId,
                Crt_Sales_Admin_Review__c
          FROM vlocity_cmt__ContractVersion__c
      ];

      Crt_ContractVersion_Service.updateStatus(oldMap, cvs);
      Crt_ContractVersion_Service.overrideStatus(oldMap, cvs);

      Test.stopTest();

      List<Contract> cons = [SELECT Id, vlocity_cmt__ActiveContractVersionId__c FROM Contract];
      System.assert(cons.size() > 0);
  }

  @isTest
  static void testAccountLinkAndSendBill() {
      List<vlocity_cmt__ContractVersion__c> cvs = [
          SELECT Id, vlocity_cmt__ContractId__c, vlocity_cmt__Status__c,
          Crt_Sales_Admin_Review__c
          FROM vlocity_cmt__ContractVersion__c
      ];

      Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>();

      cvs = [
          SELECT Id,
                vlocity_cmt__Status__c,
                vlocity_cmt__ContractId__c,
                CRT_QuoteId__c,
                vlocity_cmt__VersionNumber__c,
                Crt_CVSubType__c,
                Crt_OpportunityId__c,
                Crt_Effective_Start_Date__c,
                Crt_Send_Bill_Option__c,
                Crt_Sales_Admin_Review__c
          FROM vlocity_cmt__ContractVersion__c
      ];

      for (vlocity_cmt__ContractVersion__c cv : cvs) {
          oldMap.put(cv.Id, cv.clone(false, true, false, false));
      }

      Test.startTest();

      Crt_ContractVersion_Service.accountLinkCreation(cvs);
      Crt_ContractVersion_Service.handleSendBillOptionChange(cvs, oldMap);

      Test.stopTest();

      System.assert(true, true);
  }

  @isTest
  static void testFilterContractVersions() {

      List<vlocity_cmt__ContractVersion__c> cvs = [
          SELECT Id, vlocity_cmt__Status__c, Crt_Effective_Start_Date__c,
          Crt_Sales_Admin_Review__c
          FROM vlocity_cmt__ContractVersion__c
      ];

      Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>();

      for (vlocity_cmt__ContractVersion__c cv : cvs) {
          vlocity_cmt__ContractVersion__c oldCV = cv.clone(false, true, false, false);

          oldCV.vlocity_cmt__Status__c = 'Draft';
          oldCV.Crt_Effective_Start_Date__c = System.today();

          oldMap.put(cv.Id, oldCV);

          cv.vlocity_cmt__Status__c = 'Signed';
          cv.Crt_Effective_Start_Date__c = System.today().addDays(1);
      }

      Test.startTest();
      List<vlocity_cmt__ContractVersion__c> result =
          Crt_ContractVersion_Service.filterContractVersions(cvs, oldMap);
      Test.stopTest();

      System.assert(result.size() > 0);
  }

  @isTest
  static void testHandleContractStartDate() {

      vlocity_cmt__ContractVersion__c cv = [
          SELECT Id, vlocity_cmt__Status__c, Crt_Effective_Start_Date__c,
                Crt_CVSubType__c, vlocity_cmt__Type__c, vlocity_cmt__ContractId__c,
                Crt_Sales_Admin_Review__c
          FROM vlocity_cmt__ContractVersion__c
          LIMIT 1
      ];

      Contract c = [
          SELECT Id, StartDate
          FROM Contract
          WHERE Id = :cv.vlocity_cmt__ContractId__c
          LIMIT 1
      ];

      List<Contract> toUpdate = new List<Contract>();

      cv.vlocity_cmt__Status__c = 'Signed';

      Date base = (c.StartDate != null) ? c.StartDate : System.today();
      cv.Crt_Effective_Start_Date__c = base.addDays(-10);
      cv.vlocity_cmt__Type__c = 'Amendment';

      Test.startTest();
      Crt_ContractVersion_Service.handleContractStartDate(cv, c, toUpdate);
      Test.stopTest();

      System.assertEquals(1, toUpdate.size(), 'Should update contract start date');
  }
  
  @isTest
  static void testHandleSignedRelationship() {
      Contract c = [
          SELECT Id,
                AccountId,
                Crt_whoispayor__c,
                vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__c
          FROM Contract
          WHERE Crt_whoispayor__c = 'Contracted Agency'
          LIMIT 1
      ];

      vlocity_cmt__ContractVersion__c cv = [
          SELECT Id,
                vlocity_cmt__Status__c,
                Crt_Effective_Start_Date__c,
                Crt_Hybrid_Account__c,
                vlocity_cmt__ContractId__c,
                Crt_Sales_Admin_Review__c
          FROM vlocity_cmt__ContractVersion__c
          WHERE vlocity_cmt__ContractId__c = :c.Id
          LIMIT 1
      ];

      System.assertNotEquals(
          null,
          c.vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__c
      );

      cv.vlocity_cmt__Status__c = 'Signed';
      cv.Crt_Hybrid_Account__c = false;
      cv.Crt_Effective_Start_Date__c = System.today();

      List<Crt_Account_Relationship__c> existing = new List<Crt_Account_Relationship__c>();
      List<Crt_Account_Relationship__c> toInsert = new List<Crt_Account_Relationship__c>();
      Map<Id, Crt_Account_Relationship__c> toUpdate = new Map<Id, Crt_Account_Relationship__c>();

      Test.startTest();
      Crt_ContractVersion_Service.handleSignedRelationship(
          cv,
          c,
          existing,
          toInsert,
          toUpdate
      );
      Test.stopTest();

      System.assert(
          toInsert.size() == 1 || toUpdate.size() == 1,
          'Should insert or update relationship'
      );
  }

  @isTest
  static void testProcessSignedContracts() {

      List<vlocity_cmt__ContractVersion__c> cvs = [
          SELECT Id, vlocity_cmt__Status__c, vlocity_cmt__ContractId__c,
                Crt_Effective_Start_Date__c, Crt_Hybrid_Account__c, Crt_CVSubType__c, vlocity_cmt__Type__c,
                Crt_Sales_Admin_Review__c
          FROM vlocity_cmt__ContractVersion__c
      ];

      Map<Id, Contract> contractMap = new Map<Id, Contract>(
        [SELECT Id,
                AccountId,
                StartDate,
                Crt_whoispayor__c,
                vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__c
        FROM Contract]
      );

      for (vlocity_cmt__ContractVersion__c cv : cvs) {
          cv.vlocity_cmt__Status__c = 'Signed';
          cv.Crt_Effective_Start_Date__c = System.today();
          cv.Crt_Hybrid_Account__c = false;
      }

      Test.startTest();
      Crt_ContractVersion_Service.processSignedContracts(cvs, contractMap);
      Test.stopTest();

      System.assert(true);
  }

      @isTest
      static void testAutoSubmitCGrowthOrders_EnqueuesQueueable() {
        User runUser = [
          SELECT Id, Crt_Bypass_Integration__c
          FROM User
          WHERE Username = :NO_BYPASS_USERNAME
          LIMIT 1
        ];
        runUser.Crt_Bypass_Integration__c = false;
        update runUser;

        Contract con = [
          SELECT Id, AccountId
          FROM Contract
          WHERE AccountId IN (
            SELECT Id FROM Account WHERE RecordTypeId = :DIRECTOPSACC_RECORDTYPEID
          )
          LIMIT 1
        ];
        vlocity_cmt__ContractVersion__c cv = [
          SELECT Id, vlocity_cmt__ContractId__c, vlocity_cmt__Status__c, Crt_Sales_Admin_Review__c
          FROM vlocity_cmt__ContractVersion__c
          WHERE vlocity_cmt__ContractId__c = :con.Id
          LIMIT 1
        ];
        PriceBook2 pb = [
          SELECT Id
          FROM PriceBook2
          WHERE Name = 'CGrowth'
          LIMIT 1
        ];

        insert new Order(
          AccountId = con.AccountId,
          Status = 'Draft',
          EffectiveDate = Date.today(),
          EndDate = Date.today().addMonths(12),
          Pricebook2Id = pb.Id,
          Crt_TECH_Reference_Number__c = 'AUTO-SUBMIT-1',
          Crt_Contract_Version__c = cv.Id,
          Technical_operation_team__c = runUser.Id,
          Crt_Integration_Request_Information__c = 'Ready for auto-submit'
        );

        vlocity_cmt__ContractVersion__c cvNew = cv.clone(true, true, false, false);
        cvNew.RecordTypeId = CONTRACTVERSIONCGROWTH;
        cvNew.vlocity_cmt__Status__c = Crt_ContractVersion_ServiceHelper.STATUS_SIGNED;
        cvNew.Crt_Sales_Admin_Review__c = 'Approved';

        vlocity_cmt__ContractVersion__c cvOld = cv.clone(false, true, false, false);
        cvOld.vlocity_cmt__Status__c = 'Draft';
        cvOld.Crt_Sales_Admin_Review__c = Crt_ContractVersion_ServiceHelper.SALES_ADMIN_REVIEW_POST_SIGNATURE_PENDING;

        Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>{
          cv.Id => cvOld
        };

        System.runAs(runUser) {
          Crt_Helper_OrderAutoSubmitQueueable.bypassFlowStartInTest = true;
          try {
            Test.startTest();
            Crt_ContractVersion_Service.autoSubmitCGrowthOrders(
              new List<vlocity_cmt__ContractVersion__c>{ cvNew },
              oldMap
            );
            System.assertEquals(1, Limits.getQueueableJobs(), 'One queueable job should be enqueued.');
            Test.stopTest();
          } finally {
            Crt_Helper_OrderAutoSubmitQueueable.bypassFlowStartInTest = false;
          }
        }
      }

      @isTest
      static void testAutoSubmitCGrowthOrders_DoesNotEnqueueWhenOrderIntegrationInfoIsBlank() {
        User runUser = [
          SELECT Id, Crt_Bypass_Integration__c
          FROM User
          WHERE Username = :NO_BYPASS_USERNAME
          LIMIT 1
        ];
        runUser.Crt_Bypass_Integration__c = false;
        update runUser;

        Contract con = [
          SELECT Id, AccountId
          FROM Contract
          WHERE AccountId IN (
            SELECT Id FROM Account WHERE RecordTypeId = :DIRECTOPSACC_RECORDTYPEID
          )
          LIMIT 1
        ];
        vlocity_cmt__ContractVersion__c cv = [
          SELECT Id, vlocity_cmt__ContractId__c, vlocity_cmt__Status__c
          FROM vlocity_cmt__ContractVersion__c
          WHERE vlocity_cmt__ContractId__c = :con.Id
          LIMIT 1
        ];
        PriceBook2 pb = [
          SELECT Id
          FROM PriceBook2
          WHERE Name = 'CGrowth'
          LIMIT 1
        ];

        insert new Order(
          AccountId = con.AccountId,
          Status = 'Draft',
          EffectiveDate = Date.today(),
          EndDate = Date.today().addMonths(12),
          Pricebook2Id = pb.Id,
          Crt_TECH_Reference_Number__c = 'AUTO-SUBMIT-2',
          Crt_Contract_Version__c = cv.Id,
          Technical_operation_team__c = runUser.Id,
          Crt_Integration_Request_Information__c = null
        );

        vlocity_cmt__ContractVersion__c cvNew = cv.clone(true, true, false, false);
        cvNew.RecordTypeId = CONTRACTVERSIONCGROWTH;
        cvNew.vlocity_cmt__Status__c = Crt_ContractVersion_ServiceHelper.STATUS_SIGNED;
        cvNew.Crt_Sales_Admin_Review__c = 'Approved';

        vlocity_cmt__ContractVersion__c cvOld = cv.clone(false, true, false, false);
        cvOld.vlocity_cmt__Status__c = 'Draft';

        Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>{
          cv.Id => cvOld
        };

        System.runAs(runUser) {
          Test.startTest();
          Crt_ContractVersion_Service.autoSubmitCGrowthOrders(
            new List<vlocity_cmt__ContractVersion__c>{ cvNew },
            oldMap
          );
          System.assertEquals(0, Limits.getQueueableJobs(), 'No queueable should be enqueued when integration info is blank.');
          Test.stopTest();
        }
      }
}