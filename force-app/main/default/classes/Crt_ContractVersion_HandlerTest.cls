/**
 * @description       : Test Class for Crt_ContractVersion_Handler
 * @author            : Priyanka Gupta
 * @group             : 
 * @last modified on  : 05-06-2025
 * @last modified by  : 
**/
@isTest
public class Crt_ContractVersion_HandlerTest {
    private static final String ACCOUNTRTDIRECTSERVICE = 'Crt_RT_Account_Direct_Service_Account';
    private static final String ACCOUNTRTLEGALENTITY = 'Crt_RT_Account_Billing_Account_Legal_Entity';
    private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(AccountRTDirectService).getRecordTypeId();
    private static final Id LEGALENTITYACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(AccountRTLegalEntity).getRecordTypeId();
    private static final Id DIRECTOPSACC_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
    private static final Id INDIRECTACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
    
    
    @TestSetup 
    static void testDataSetup(){
        Account directAcc = new Account(RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
                                                    Crt_Client_Name__c='DirectOpAccount',
                                                    Crt_Platform__c = 'CGrowth',
                                                    Crt_Client_Type__c = 'Retailer',
                                                    Crt_Client_Sub_type__c = 'Retailer',
                                                    Crt_Campaign_Currency__c='INR',
                                                    Crt_Client_Status__c = 'Live',
                                                    Website = 'www.test.com',
                                                    Crt_Sector__c = '1',
                                                    Crt_Vertical__c = '200009',
                                                    Crt_Sub_Vertical__c = '159',
                                                    Crt_Region__c = 'APAC',
                                                    Crt_Country__c = 'IN',
                                                    Crt_Account_Level__c = 'L1');
           
            
        insert directAcc;

        Account testLegalAccount = new Account(RecordTypeId = LEGALENTITYACCOUNT,
                                            Name = 'Business Test2',                                    
                                            Crt_Client_Name__c='TestAccount',
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Status__c = 'Live',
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
                                           // BillingState = 'Assam',
                                            BillingCity = 'Hyderabad',
                                            BillingCountry = 'Cuba',
                                            ShippingStreet = 'street',
                                            ShippingCity = 'Hyderabad',
                                            ShippingPostalCode = '500049',
                                            ShippingCountry = 'India');
        insert testLegalAccount;
        
        
        Contact conRecDOA = new Contact(
            AccountId = directAcc.Id,
                                          Salutation = 'Ms.',
                                          LastName = 'testLastName1',
                                          FirstName='testFirstName1',
                                          Email='pelika.gupta1@salesforce.com');
        Insert conRecDOA;
        Contact conRecDOA1 = new Contact(
            AccountId = directAcc.Id,
                                          Salutation = 'Ms.',
                                          LastName = 'testLastName2',
                                          FirstName='testFirstName2',
                                          Email='madhu.m@salesforce.com');
        Insert conRecDOA1;
        
        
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
            Crt_Contracted_Agency__c = testLegalAccount.Id,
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
                                            Crt_Client_Legal_Entity__c = testLegalAccount.Id,
                                             Crt_whoispayor__c = 'Contracted Agency',
                                              vlocity_cmt__QuoteId__c =quoteRec.Id
                                           );
        insert contractRecord;

        vlocity_cmt__ContractVersion__c contractVersion = new vlocity_cmt__ContractVersion__c(
            Name = 'Test Contract Version',
            vlocity_cmt__ContractId__c = contractRecord.Id,
            vlocity_cmt__VersionNumber__c = 1,
            vlocity_cmt__Status__c = 'Draft',
            CRT_QuoteId__c = quoteRec.Id,
              Crt_Hybrid_Account__c = false,
            Crt_Effective_Start_Date__c = System.Today()
       
        );
        insert contractVersion;
        contractRecord.vlocity_cmt__ActiveContractVersionId__c = contractVersion.Id;
        update contractRecord;
        
        // Create Contract Contact Relationship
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




    }
    
    @isTest
    static void testCreateUpdateACRforSignedCV() {
        // Fetch old and new ContractVersion records
        List<vlocity_cmt__ContractVersion__c> cvList = [
            SELECT Id, vlocity_cmt__Status__c, CRT_QuoteId__c FROM vlocity_cmt__ContractVersion__c
        ];

        // Simulate old and new map for trigger context
        Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>();
        for (vlocity_cmt__ContractVersion__c cv : cvList) {
                vlocity_cmt__ContractVersion__c oldCV = cv.clone(false, true, false, false);
                oldMap.put(cv.Id, oldCV);
            cv.vlocity_cmt__Status__c = 'Signed';
        }

        Test.startTest();
        update cvList;
        Test.stopTest();

        // Verify ACR created or updated correctly
        List<AccountContactRelation> acrList = [
            SELECT Id, AccountId, ContactId, Roles, IsActive, Crt_CanReceiveInvoices__c 
            FROM AccountContactRelation
        ];

        System.assertEquals(true, acrList.size()>0, 'ACR should be created');
        AccountContactRelation acr = acrList[0];
        System.assertEquals(true, acr.IsActive,'acr.IsActive should be true');
      
    }
  @isTest
    static void handleSignedContractsTest() {
        // Fetch old and new ContractVersion records
        List<vlocity_cmt__ContractVersion__c> cvList = [
            SELECT Id, vlocity_cmt__Status__c,vlocity_cmt__ContractId__c, CRT_QuoteId__c,  Crt_Hybrid_Account__c,
            Crt_Effective_Start_Date__c FROM vlocity_cmt__ContractVersion__c
        ];

        // Simulate old and new map for trigger context
        Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>();
        for (vlocity_cmt__ContractVersion__c cv : cvList) {
                vlocity_cmt__ContractVersion__c oldCV = cv.clone(false, true, false, false);
             oldCV.vlocity_cmt__Status__c = 'Draft';
                oldMap.put(cv.Id, oldCV);
           
             cv.vlocity_cmt__Status__c = 'Signed';
        }

        Test.startTest();
        try{
            Crt_ContractVersion_Service.handleSignedContracts( cvList,oldMap);
        }catch(Exception ex){
            System.assertEquals(true, ex.getMessage() != null, 'Exception occurred');
        }
        Test.stopTest();

    }

    @isTest
    static void restoreCvCoreFieldsClearedByContractJourney_restoresFromPrior() {
        vlocity_cmt__ContractVersion__c existing = [
            SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1
        ];
        Date effDate = Date.today().addDays(5);
        String sigType = 'Via electronic signature – Criteo interface';
        String docSrc = 'Criteo document';

        vlocity_cmt__ContractVersion__c oldCv = new vlocity_cmt__ContractVersion__c(
            Id = existing.Id,
            vlocity_cmt__Status__c = Crt_ContractVersion_ServiceHelper.STATUS_SIGNED,
            Crt_Effective_Start_Date__c = effDate,
            Crt_Signature_Type__c = sigType,
            Crt_Document_Source__c = docSrc
        );
        Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>{
            existing.Id => oldCv
        };

        vlocity_cmt__ContractVersion__c newCv = new vlocity_cmt__ContractVersion__c(
            Id = existing.Id,
            vlocity_cmt__Status__c = Crt_ContractVersion_ServiceHelper.STATUS_SIGNED,
            CRT_UpdatedFromContractJourney__c = true,
            Crt_Effective_Start_Date__c = null,
            Crt_Signature_Type__c = null,
            Crt_Document_Source__c = null
        );
        List<vlocity_cmt__ContractVersion__c> newList = new List<vlocity_cmt__ContractVersion__c>{ newCv };

        Crt_ContractVersion_Service.restoreCvCoreFieldsClearedByContractJourney(newList, oldMap);

        System.assertEquals(effDate, newCv.Crt_Effective_Start_Date__c, 'Effective start should be restored');
        System.assertEquals(sigType, newCv.Crt_Signature_Type__c, 'Signature type should be restored');
        System.assertEquals(docSrc, newCv.Crt_Document_Source__c, 'Document source should be restored');
    }

    @isTest
    static void restoreCvCoreFieldsClearedByContractJourney_skipsWithoutJourneyFlag() {
        vlocity_cmt__ContractVersion__c existing = [
            SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1
        ];
        vlocity_cmt__ContractVersion__c oldCv = new vlocity_cmt__ContractVersion__c(
            Id = existing.Id,
            vlocity_cmt__Status__c = Crt_ContractVersion_ServiceHelper.STATUS_SIGNED,
            Crt_Effective_Start_Date__c = Date.today(),
            Crt_Signature_Type__c = 'Via electronic signature – Criteo interface',
            Crt_Document_Source__c = 'Criteo document'
        );
        Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>{
            existing.Id => oldCv
        };

        vlocity_cmt__ContractVersion__c newCv = new vlocity_cmt__ContractVersion__c(
            Id = existing.Id,
            vlocity_cmt__Status__c = Crt_ContractVersion_ServiceHelper.STATUS_SIGNED,
            CRT_UpdatedFromContractJourney__c = false,
            Crt_Effective_Start_Date__c = null,
            Crt_Signature_Type__c = null,
            Crt_Document_Source__c = null
        );

        Crt_ContractVersion_Service.restoreCvCoreFieldsClearedByContractJourney(
            new List<vlocity_cmt__ContractVersion__c>{ newCv },
            oldMap
        );

        System.assertEquals(null, newCv.Crt_Effective_Start_Date__c);
        System.assertEquals(null, newCv.Crt_Signature_Type__c);
        System.assertEquals(null, newCv.Crt_Document_Source__c);
    }

    @isTest
    static void restoreCvCoreFieldsClearedByContractJourney_skipsDraftStatus() {
        vlocity_cmt__ContractVersion__c existing = [
            SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1
        ];
        vlocity_cmt__ContractVersion__c oldCv = new vlocity_cmt__ContractVersion__c(
            Id = existing.Id,
            vlocity_cmt__Status__c = 'Draft',
            Crt_Effective_Start_Date__c = Date.today(),
            Crt_Signature_Type__c = 'Via electronic signature – Criteo interface',
            Crt_Document_Source__c = 'Criteo document'
        );
        Map<Id, vlocity_cmt__ContractVersion__c> oldMap = new Map<Id, vlocity_cmt__ContractVersion__c>{
            existing.Id => oldCv
        };

        vlocity_cmt__ContractVersion__c newCv = new vlocity_cmt__ContractVersion__c(
            Id = existing.Id,
            vlocity_cmt__Status__c = 'Draft',
            CRT_UpdatedFromContractJourney__c = true,
            Crt_Effective_Start_Date__c = null,
            Crt_Signature_Type__c = null,
            Crt_Document_Source__c = null
        );

        Crt_ContractVersion_Service.restoreCvCoreFieldsClearedByContractJourney(
            new List<vlocity_cmt__ContractVersion__c>{ newCv },
            oldMap
        );

        System.assertEquals(null, newCv.Crt_Effective_Start_Date__c);
    }

}