/**
* @description       : Test Class for DocusignDocFlow
* @author            : Divyanshi Sharma(Salesforce)
* @group             : 
* @last modified on  : 25-05-2025
**/

@isTest
public class Crt_DocusignDocFlowTest {
    private static final Id LEGALENTITYACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Billing_Account_Legal_Entity').getRecordTypeId();
    private static final Id cGrowthOpp = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CGrowth_Opportunity').getRecordTypeId();        
    private static final Id directAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();        
    
    @testSetup
    static void setUpData() {
        //Insert Direct Account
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
        Account testLegalAccount = new Account(RecordTypeId = LEGALENTITYACCOUNT,
                                               Crt_Client_Name__c = 'Legal Entity Account1',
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
                                               Crt_Last_Modified_Date_for_BRIM__c = System.Now()
                                              );
        insert testLegalAccount;
        
        PriceBook2 pricebk = new PriceBook2(Name = 'CGrowth',
                                            Description = 'This pricebook is dedicated to all CGrowth products & related fees',
                                            IsActive = true
                                           );
        insert pricebk;
        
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
        
        Opportunity opp1 = new Opportunity(
            Name ='TestOpp',
            CloseDate = System.today().addDays(30),
            RecordTypeId = cGrowthOpp,
            Crt_Opportunity_Name_Suffix__c  = 'Loreal',
            AccountId = directAccountL1.id,
            StageName = 'Deal Closed',
            Crt_Deal_Closed_Date__c = System.today()+10
        );
        insert opp1;
        
        Quote quoteRec = new Quote(
            Crt_Contracted_Agency__c = testLegalAccount.Id,
            name = 'testQuote',
            OpportunityId =opp.Id );
        
        Insert quoteRec;
        
        //Insert Contract
        Contract con = new Contract(Name = 'TestContract', 
                                    AccountId = directAccountL1.Id);
        insert con;
        
        //Insert Contract Version
        vlocity_cmt__ContractVersion__c contractVersion = new vlocity_cmt__ContractVersion__c(
            Name = 'Test Contract Version',
            vlocity_cmt__ContractId__c = con.Id,
            Crt_Has_File__c = true,
            CRT_QuoteId__c = quoteRec.Id,
            vlocity_cmt__VersionNumber__c = 2
        );
        insert contractVersion;
        
        //Insert Order
        Date todayDate = Date.today();
        Order  orderRec = new Order (AccountId  = directAccountL1.Id,
                                     Status ='Draft',
                                     EffectiveDate = todayDate,
                                     Pricebook2Id=pricebk.Id,
                                     Crt_Client_Signature_Status__c = 'Signed',
                                     Crt_Order_Document_Type__c =  'Criteo Document',
                                     Crt_IsOrderModified__c = false,
                                     Crt_Client_Signature_Date__c = todayDate,
                                     OpportunityId = opp1.id
                                    );
        Insert orderRec;
        
        Order  orderRec1 = new Order (AccountId  = directAccountL1.Id,
                                      Status ='Draft',
                                      EffectiveDate = todayDate,
                                      Pricebook2Id=pricebk.Id,
                                      Crt_Client_Signature_Status__c = 'Awaiting Signature',
                                      Crt_Client_Signature_Date__c = todayDate
                                     );
        Insert orderRec1;
        
        //Insert evelope status 
        dfsle__EnvelopeStatus__c envelopStatus = new dfsle__EnvelopeStatus__c();
        envelopStatus.dfsle__Status__c = 'New';
        envelopStatus.dfsle__DocuSignId__c = '0001';
        insert envelopStatus;
        
        //Insert docusign envelope 
        dfsle__Envelope__c docusignEnvelope = new dfsle__Envelope__c();
        docusignEnvelope.dfsle__SourceId__c = contractVersion.Id;
        docusignEnvelope.dfsle__EmailSubject__c = 'Documents for your DocuSign Signature';
        docusignEnvelope.dfsle__DocuSignId__c = '0001';
        insert docusignEnvelope;
    }
    
    @isTest
    static void testContractVersionSent() {
        vlocity_cmt__ContractVersion__c cv = [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];
        
        Crt_DocusignDocFlow.CvInputs input = new Crt_DocusignDocFlow.CvInputs();
        input.sourceId = cv.Id;
        input.docSignStatus = 'Sent';
        
        Test.startTest();
        Crt_DocusignDocFlow.getContractVersionBySourceId(new List<Crt_DocusignDocFlow.CvInputs>{ input });
        Test.stopTest();
        
        cv = [SELECT vlocity_cmt__Status__c FROM vlocity_cmt__ContractVersion__c WHERE Id=:cv.Id];
        System.assertEquals('Awaiting Signature', cv.vlocity_cmt__Status__c);
    }
    
    @isTest
    static void testContractVersionCompleted() {
        
        vlocity_cmt__ContractVersion__c cv =
            [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];
        
        //Create a ContentVersion (this auto-creates ContentDocument)
        ContentVersion cvFile = new ContentVersion(
            Title = 'Test Signed Document',
            PathOnClient = 'TestSigned.pdf',
            VersionData = Blob.valueOf('Test Data'),
            IsMajorVersion = true
        );
        insert cvFile;
        
        //Get ContentDocumentId
        cvFile = [
            SELECT Id, ContentDocumentId
            FROM ContentVersion
            WHERE Id = :cvFile.Id
        ];
        
        //Link document to Contract Version
        ContentDocumentLink link = new ContentDocumentLink(
            LinkedEntityId = cv.Id,
            ContentDocumentId = cvFile.ContentDocumentId,
            ShareType = 'V'
        );
        insert link;
        
        //Execute DocuSign flow (Completed)
        Crt_DocusignDocFlow.CvInputs input =
            new Crt_DocusignDocFlow.CvInputs();
        
        input.sourceId = cv.Id;
        input.docSignStatus = 'Completed';
        
        Test.startTest();
        Crt_DocusignDocFlow.getContractVersionBySourceId(
            new List<Crt_DocusignDocFlow.CvInputs>{ input }
        );
        Test.stopTest();
        
        //Verify Contract Version status
        cv = [
            SELECT vlocity_cmt__Status__c,
            Crt_Has_Signed_Document__c
            FROM vlocity_cmt__ContractVersion__c
            WHERE Id = :cv.Id
        ];
        
        System.assertEquals('Signed', cv.vlocity_cmt__Status__c);
        
        //Verify ContentVersion updated
        ContentVersion updatedVersion = [
            SELECT Crt_Document_Status__c
            FROM ContentVersion
            WHERE Id = :cvFile.Id
        ];
        
        System.assertEquals(
            'Signed',
            updatedVersion.Crt_Document_Status__c,
            'ContentVersion should be marked Signed'
        );
        
        //Verify recalculation happened
        System.assertEquals(
            true,
            cv.Crt_Has_Signed_Document__c,
            'Contract Version should reflect signed document'
        );
    }

    @isTest
    static void testOrderSent() {
        Order ord = [SELECT Id FROM Order LIMIT 1];
        
        Crt_DocusignDocFlow.CvInputs input = new Crt_DocusignDocFlow.CvInputs();
        input.sourceId = ord.Id;
        input.docSignStatus = 'Sent';
        
        Test.startTest();
        Crt_DocusignDocFlow.getContractVersionBySourceId(new List<Crt_DocusignDocFlow.CvInputs>{ input });
        Test.stopTest();
        
        ord = [SELECT Crt_Client_Signature_Status__c FROM Order WHERE Id=:ord.Id];
        System.assertEquals('Not Sent for Signature', ord.Crt_Client_Signature_Status__c);
    }
    

    @isTest
    static void testOrderCompleted() {
        Order ord = [
            SELECT Id, OpportunityId 
            FROM Order 
            WHERE OpportunityId != null 
            LIMIT 1
        ];
        
        Crt_DocusignDocFlow.CvInputs input = new Crt_DocusignDocFlow.CvInputs();
        input.sourceId = ord.Id;
        input.docSignStatus = 'Completed';
        
        Test.startTest();
        Crt_DocusignDocFlow.getContractVersionBySourceId(
            new List<Crt_DocusignDocFlow.CvInputs>{ input }
        );
        Test.stopTest();
        
        ord = [
            SELECT Crt_Client_Signature_Status__c, OpportunityId 
            FROM Order 
            WHERE Id = :ord.Id
        ];
        
        Opportunity opp = [
            SELECT StageName 
            FROM Opportunity 
            WHERE Id = :ord.OpportunityId
        ];
        
        System.assertEquals('Deal Closed', opp.StageName);
    }

}