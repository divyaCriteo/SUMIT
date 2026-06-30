/**
 * @description       : 
 * @author            : mcave
 * @group             : 
 * @last modified on  : 07-04-2025
 * @last modified by  : mcave
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.1   29-09-2025   Kalyani Vairagade (LTIM)          SF1-23838 : added contract term and Contract Term Catalog
 * 1.2   07/11/2025   Bartosz Jagiello                  SF1-24634 : Order Flow - Order reference new management
 * 1.3   16-02-2026   Kalyani Vairagade (LTIM)          SF1-22907 : added mockRows in test method to cover decision matrix method
**/
@isTest
public class Crt_Helper_DocflowMappingTest {

    private static final String CONTRACT_OBJECT_NAME = 'CONTRACT_OBJECT_NAME';
    private static final String CONTRACT_VERSION_OBJECT_NAME = 'CONTRACT_VERSION_OBJECT_NAME';
    private static final String CONTRACT_VERSION_OBJECT_NAME1 = 'CONTRACT_VERSION_OBJECT_NAME1';

    @TestSetup
    static void makeData(){
        Id directAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
        Account accountToInsert = Crt_Test_Factory_Account.generate_DirectOperationAccount();
        insert accountToInsert;
        
        
        
        PriceBook2 pricebk = new PriceBook2(
            Name = 'CGrowth',
            Description = 'This pricebook is dedicated to all CGrowth products & related fees',
            IsActive = true
        );
        insert pricebk;
        
        Product2 product = new Product2(
            Name = 'cGrid-X',
            ProductCode = 'DSP',
            Family = 'cGrid',
            Description = 'Organic data',
            vlocity_cmt__Type__c = 'Service',
            vlocity_cmt__SubType__c = 'Amount',
            Crt_SendtoBRIM__c = 'No'
        );
        insert product;

        Product2 productCMS = new Product2(
            Name = 'cGrid-X',
            ProductCode = 'CMS',
            Family = 'cGrid',
            Description = 'Organic data',
            vlocity_cmt__Type__c = 'Service',
            vlocity_cmt__SubType__c = 'Amount',
            Crt_SendtoBRIM__c = 'No'
        );
        insert productCMS;

        Product2 productMAXOTHF = new Product2(
            Name = 'cGrid-X',
            ProductCode = 'MAXOTHF',
            Family = 'cGrid',
            Description = 'Organic data',
            vlocity_cmt__Type__c = 'Service',
            vlocity_cmt__SubType__c = 'Amount',
            Crt_SendtoBRIM__c = 'No'
        );
        insert productMAXOTHF;
        
        /* Create Standard Pricebook Entry*/
        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id = product.Id,
            UnitPrice = 1000,
            IsActive = true
        );
        insert pbe;
        
        /* Create Custom Pricebook Entry*/
        PricebookEntry pbe1 = new PricebookEntry(
            Pricebook2Id = pricebk.Id,
            Product2Id = product.Id,
            UnitPrice = 1020,
            IsActive = true
        );
        insert pbe1;
        
        Id cGrowthOpp = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CGrowth_Opportunity').getRecordTypeId();
        Opportunity opp = new Opportunity(
            Name = 'TestOpp',
            CloseDate = System.today().addDays(30),
            RecordTypeId = cGrowthOpp,
            Crt_Opportunity_Name_Suffix__c = 'Loreal',
            AccountId = accountToInsert.id,
            StageName = 'Prospect Identified',
            Crt_Deal_Closed_Date__c = System.today() + 10
        );
        insert opp;

        OpportunityLineItem opline = new OpportunityLineItem(
            OpportunityId = opp.id,
            PricebookEntryId = pbe1.id,
            ServiceDate = System.today().addDays(30),
            CRT_End_Date__c = System.today().addDays(60),
            Quantity = 1,
            TotalPrice = 0
        );
        
        Insert opline;

        Quote quoteRec = new Quote(
            Crt_IsStandard__c = 'Standard',
            Crt_EcommerceSales__c = 10,
            Crt_AdditionalConisderations__c = 'test',
            Crt_ImplementationTimeline__c = 'Test Implimentation',
            Crt_AnyLimitationsSellTo__c = 'Test Limitations',
            name = 'testQuote',
            OpportunityId = opp.Id,
            Pricebook2Id = pricebk.Id
        );
        insert quoteRec;
        
        QuoteLineitem qli = new QuoteLineitem(
            QuoteId = quoteRec.Id,
            Product2Id = product.Id,
            Crt_OpportunityId__c = opp.Id,
            Crt_IsFeeStandard__c = 'Standard',
            Crt_FeeType__c = 'Tiered',
            Quantity = 1,
            UnitPrice = 0,
            PricebookEntryId = pbe1.Id
        );
        insert qli;

        QuoteLineitem qliCMS = new QuoteLineitem(
            QuoteId = quoteRec.Id,
            Product2Id = productCMS.Id,
            Crt_OpportunityId__c = opp.Id,
            Crt_IsFeeStandard__c = 'Standard',
            Crt_FeeType__c = 'Tiered',
            Quantity = 1,
            UnitPrice = 0,
            PricebookEntryId = pbe1.Id
        );
        insert qliCMS;
        
        QuoteLineitem qliMAXOTHF = new QuoteLineitem(
            QuoteId = quoteRec.Id,
            Product2Id = productMAXOTHF.Id,
            Crt_OpportunityId__c = opp.Id,
            Crt_IsFeeStandard__c = 'Standard',
            Crt_FeeType__c = 'Tiered',
            Quantity = 1,
            UnitPrice = 0,
            PricebookEntryId = pbe1.Id
        );
        insert qliMAXOTHF;

        Id cGrowthRTIdContract = SObjectType.Contract.getRecordTypeInfosByDeveloperName().get('CRT_RT_Contract_Operational_CGrowth').getRecordTypeId();
        Id cGrowthRTIdCV = SObjectType.vlocity_cmt__ContractVersion__c.getRecordTypeInfosByDeveloperName().get('CRT_RT_ContractVersion_Operational_CGrowth').getRecordTypeId();
        Contract contractToInsert = Crt_Test_Factory_Contract_Contract_Vers.generateContract(accountToInsert.Id, CONTRACT_OBJECT_NAME);
        Contract contractToInsert1 = Crt_Test_Factory_Contract_Contract_Vers.generateContract(accountToInsert.Id, CONTRACT_OBJECT_NAME);
        contractToInsert1.RecordTypeId = cGrowthRTIdContract;
        insert new List<Contract> {contractToInsert,contractToInsert1};

        vlocity_cmt__ContractVersion__c version = Crt_Test_Factory_Contract_Contract_Vers.generateContractVersion(CONTRACT_VERSION_OBJECT_NAME, contractToInsert.Id);
        version.CRT_QuoteId__c = quoteRec.Id;
        version.Crt_OpportunityId__c = opp.id;
        version.Crt_TECH_Reference_Number__c = 'C-1-OPP123';
        vlocity_cmt__ContractVersion__c version1 = Crt_Test_Factory_Contract_Contract_Vers.generateContractVersion(CONTRACT_VERSION_OBJECT_NAME1, contractToInsert.Id);
        version1.CRT_QuoteId__c = quoteRec.Id;
        version1.Crt_OpportunityId__c = opp.id;
        version1.RecordTypeId = cGrowthRTIdCV;
        version1.Crt_TECH_Reference_Number__c = 'C-1-OPP1234';
        insert new List<vlocity_cmt__ContractVersion__c> {version,version1};
        //update version;

        Contact contactRec = new Contact(
            LastName = 'TestConDocFlow',
            Email = 'testdocflow@gmail.com',
            Phone = '889976545678'
        );
        insert contactRec;
        
        Contact contactRec1 = new Contact(
            LastName = 'TestConDocFlow1',
            Email = 'testdocflow1@gmail.com',
            Phone = '889976545677'
        );
        insert contactRec1;

        Crt_Contract_Contact_Relationship__c ccr = new Crt_Contract_Contact_Relationship__c();
        ccr.Crt_Contact_Role__c = 'Commercial';
        ccr.Crt_Contract_OA_Type__c = 'Client';
        ccr.Crt_Contact__c = contactRec.Id;
        ccr.Crt_Contract_Version__c = version.Id;
        insert ccr;

        Crt_Contract_Contact_Relationship__c ccrAgency = new Crt_Contract_Contact_Relationship__c();
        ccrAgency.Crt_Contact_Role__c = 'Commercial';
        ccrAgency.Crt_Contract_OA_Type__c = 'Agency';
        ccrAgency.Crt_Contact__c = contactRec1.Id;
        ccrAgency.Crt_Contract_Version__c = version.Id;
        insert ccrAgency;

        
        
        vlocity_cmt__ContractType__c objContractType =Crt_Test_Data_Factory.generateContractType();
        insert objContractType;
        
        vlocity_cmt__ContractTypeTerm__c objContractTermCatalog =Crt_Test_Data_Factory.generateContractTermCatalog(objContractType.Id,'Other Finance Conditions','CMax','Any Other Non-Standard Finance Or Billing Terms?','Radio');
        vlocity_cmt__ContractTypeTerm__c objContractTermCatalog1 =Crt_Test_Data_Factory.generateContractTermCatalog(objContractType.Id,'Payment and Billing Conditions','CMax','Payment Method','Picklist');
        insert new List<vlocity_cmt__ContractTypeTerm__c>{objContractTermCatalog,objContractTermCatalog1};
        
        vlocity_cmt__ContractTerm__c contractTerm = Crt_Test_Data_Factory.generateContractTerm(version.id,objContractTermCatalog.id,'No');
        vlocity_cmt__ContractTerm__c contractTerm1 = Crt_Test_Data_Factory.generateContractTerm(version.id,objContractTermCatalog1.id,'Transfer');
        insert new List<vlocity_cmt__ContractTerm__c>{contractTerm,contractTerm1};

        Order orderRec1 = Crt_Test_Data_Factory.generateOrder(accountToInsert.id, pricebk.Id);
        orderRec1.OpportunityId = opp.id;
        orderRec1.Crt_Contract_Version__c = version1.id;
        orderRec1.ContractId = contractToInsert1.id;
        orderRec1.Crt_Platform__c = 'CGrowth';
        insert orderRec1;

        OrderItem objOrderItem1 = Crt_Test_Data_Factory.generateOrderItem(orderRec1.id,pbe1.id);
        insert objOrderItem1;
            
    }

    @isTest
    private static void basicMapping(){
        List<vlocity_cmt__ContractVersion__c> contractVersionList = new List<vlocity_cmt__ContractVersion__c>([
            SELECT
                Id, Crt_TECH_Reference_Number__c
            FROM
                vlocity_cmt__ContractVersion__c
            WHERE
                Crt_TECH_Reference_Number__c = 'C-1-OPP1234' LIMIT 1
        ]);
        
         Map<String, Object> inputMap = new Map<String, Object>{
            'Language' => 'English',
            'Source' => 'DSP',
            'TranslateFieldName' => 'ProductLabel'
        };

        Map<String, Object> outputMap = new Map<String, Object>{
            'TranslatedValue' => 'cGrid-X'
        };

        CalculationMatrixRow calMatrixRow = new CalculationMatrixRow();
        calMatrixRow.InputData = JSON.serialize(inputMap);
        calMatrixRow.OutputData = JSON.serialize(outputMap);

        Crt_Helper_DocflowMapping.mockRows = new List<CalculationMatrixRow>{ calMatrixRow };

        // Perform mapping
        Map<String, Object> result = Crt_Helper_DocflowMapping.mapContractVersionToDocflowTemplate(contractVersionList[0].Id);

        Map<String, Object> mapIO = (Map<String, Object>) result.get('IO');
        String mappedName = (String)mapIO.get('Name');
        Assert.areEqual(contractVersionList[0].Crt_TECH_Reference_Number__c, mappedName, 'The name attribute should have been mapped with the name of contract version');
    }

    @isTest
    private static void basicMappingCGrowth(){
        List<vlocity_cmt__ContractVersion__c> contractVersionList = new List<vlocity_cmt__ContractVersion__c>([
            SELECT
                Id, Crt_TECH_Reference_Number__c
            FROM
                vlocity_cmt__ContractVersion__c
            WHERE
                Crt_TECH_Reference_Number__c = 'C-1-OPP123' LIMIT 1
        ]);
        
         Map<String, Object> inputMap = new Map<String, Object>{
            'Language' => 'English',
            'Source' => 'DSP',
            'TranslateFieldName' => 'ProductLabel'
        };

        Map<String, Object> outputMap = new Map<String, Object>{
            'TranslatedValue' => 'cGrid-X'
        };

        CalculationMatrixRow calMatrixRow = new CalculationMatrixRow();
        calMatrixRow.InputData = JSON.serialize(inputMap);
        calMatrixRow.OutputData = JSON.serialize(outputMap);

        Crt_Helper_DocflowMapping.mockRows = new List<CalculationMatrixRow>{ calMatrixRow };

        // Perform mapping
        Map<String, Object> result = Crt_Helper_DocflowMapping.mapContractVersionToDocflowTemplate(contractVersionList[0].Id);

        Map<String, Object> mapIO = (Map<String, Object>) result.get('IO');
        String mappedName = (String)mapIO.get('Name');
        Assert.areEqual(contractVersionList[0].Crt_TECH_Reference_Number__c, mappedName, 'The name attribute should have been mapped with the name of contract version');
    }
}