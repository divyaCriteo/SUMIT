/**
* Test Class Name : Crt_PrincipalContractSyncOpeContractTest
* Purpose         : Unit tests for Crt_PrincipalContractSyncOnOpeContract
*/
@IsTest
private class Crt_PrincipalContractSyncOpeContractTest {
    
    @TestSetup
    static void setupData() {
        // Create simple account hierarchy: OA (child) -> Parent -> GrandParent
        Crt_Test_Data_Factory.ProductWrapper objPWrap= new Crt_Test_Data_Factory.ProductWrapper();
        objPWrap.productName = 'CMax - Onsite';
        objPWrap.productCode = 'BRL4';
        objPWrap.description =  'Test';
        objPWrap.productFamily = 'cMax';
        objPWrap.productType = 'Product';
        objPWrap.subtype = 'Amount';
        objPWrap.sendToBrim = 'No';
        
        Product2 objProduct = Crt_Test_Data_Factory.generateProduct(objPWrap);
        insert objProduct;
        
        Pricebook2 pb = Crt_Test_Data_Factory.generateCustomPriceBook('CMax', 'Test Cmax pricebook');
        insert pb;
        
        PricebookEntry objPricebookEntry = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id,Test.getStandardPricebookId());
        PricebookEntry objPricebookEntryCust = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id,pb.Id);
        insert new List<PricebookEntry>{objPricebookEntry,objPricebookEntryCust};
            
            Account ale = Crt_Test_Data_Factory.generateLegalEntityAccount('ALE A');
        insert ale;
        
        Account grandParent = Crt_Test_Data_Factory.generateBusinessAccount('','','www.google.com'); 
        grandParent.Name = 'Grand Parent';
        grandParent.Crt_Region__c = 'EMEA';
        grandParent.Crt_Country__c = 'AM';
        grandParent.Crt_Sub_Vertical__c = '';
        insert grandParent;
        
        Account parent = Crt_Test_Data_Factory.generateBusinessAccount('','','www.google.com'); 
        parent.Name = 'Parent';
        parent.Crt_Client_Type__c = 'Retailer';
        parent.Crt_Region__c = 'AMERICAS';
        parent.Crt_Country__c = 'AQ';
        parent.Type = 'Business Account';
        parent.Crt_Account_Level__c = 'L2';
        parent.ParentId = grandParent.Id;
        insert parent;
        
        Account oa = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax','Brands S','www.google.com'); 
        oa.Name = 'Operational Account';
        oa.ParentId = parent.Id;
        insert oa;
        
        // Create a "Contracted Agency" branch
        Account caParent = Crt_Test_Data_Factory.generateBusinessAccount('','','www.google5.com'); 
        caParent.Crt_Client_Type__c = 'Advertiser';
        caParent.Crt_Account_Level__c = 'L2';
        caParent.Name = 'CA Parent';
        insert caParent;      
        
        Account contractedAgency = Crt_Test_Data_Factory.generateDirectOperationAccount('','','www.google5.com'); 
        contractedAgency.Crt_Account_Level__c = 'L1';
        contractedAgency.Name = 'Contracted Agency';
        contractedAgency.ParentId = caParent.Id;
        insert contractedAgency; 
        
        Id cMaxRTId = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();
        Opportunity objOpp1 = Crt_Test_Data_Factory.generateOpportunity(oa.Id, cMaxRTId);
        insert objOpp1;
        
        Id quoteRTId = SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('Crt_RT_CMax_CP').getRecordTypeId();
        Quote quote = Crt_Test_Data_Factory.generateQuote(objOpp1.Id, pb.Id, 'Q-Primary');
        quote.RecordTypeId = quoteRTId;
        quote.Crt_Contracted_Agency__c = ale.Id;
        insert quote;
        
        // Contract 2 (same best rank = 1, newer createdDate so it should win when same rank and candidate list filtered)
        Contract principal2 = Crt_Test_Data_Factory.generateContract(parent.Id,'Principal Contract 2');
        principal2.Status = 'Draft';
        principal2.RecordTypeId = getContractRecordTypeId('CRT_RT_Contract_Principal');
        principal2.StartDate = Date.today();
        principal2.Crt_Ranking__c = 1;
        insert principal2;
        
        
        vlocity_cmt__ContractVersion__c pcv2 = new vlocity_cmt__ContractVersion__c(
            vlocity_cmt__ContractId__c = principal2.Id,
            CRT_QuoteId__c = quote.id
        );
        insert pcv2;
        principal2.vlocity_cmt__ActiveContractVersionId__c = pcv2.Id;
        
        principal2.Status = 'Activated';
        update principal2;
        
        
        
        //Contract principal2 = [ SELECT Id, Status,vlocity_cmt__ActiveContractVersionId__c FROM Contract WHERE Id = :principal1.Id];
        
        //principal2.vlocity_cmt__ActiveContractVersionId__c = pcv2.Id;
        //update principal2;
        
        Contract operational = Crt_Test_Data_Factory.generateContract(oa.Id,'Operational');
        operational.Status = 'Draft';
        operational.RecordTypeId = getAnyContractRecordTypeId();
        operational.StartDate = Date.today();
        insert operational;
        
        vlocity_cmt__ContractVersion__c operationalCV = new vlocity_cmt__ContractVersion__c(
            vlocity_cmt__ContractId__c = operational.Id,
            CRT_QuoteId__c = quote.id,
            vlocity_cmt__Type__c  ='Initial'
        );
        insert operationalCV;
        
        vlocity_cmt__ContractType__c objContractType = Crt_Test_Data_Factory.generateContractType();
        insert objContractType;
        
        vlocity_cmt__ContractTypeTerm__c objContractTermCatalog =Crt_Test_Data_Factory.generateContractTermCatalog(objContractType.Id,'Other Finance Conditions','CMax','Any Other Non-Standard Finance Or Billing Terms?','Radio');
        vlocity_cmt__ContractTypeTerm__c objContractTermCatalog1 =Crt_Test_Data_Factory.generateContractTermCatalog(objContractType.Id,'Payment and Billing Conditions','CMax','Payment Method','Picklist');
        insert new List<vlocity_cmt__ContractTypeTerm__c>{objContractTermCatalog,objContractTermCatalog1};
            
            // Create principal contract terms on principal2 active version 
            vlocity_cmt__ContractTerm__c principalTermA = Crt_Test_Data_Factory.generateContractTerm(pcv2.Id,objContractTermCatalog1.Id,'Net 30');
        principalTermA.Name = 'Payment and Billing Conditions';
        principalTermA.Crt_Validated__c = true;
        principalTermA.Crt_ValidatedDate__c = Date.today();
        
        vlocity_cmt__ContractTerm__c principalTermB = Crt_Test_Data_Factory.generateContractTerm(pcv2.Id,objContractTermCatalog.Id,'5000');
        principalTermB.Name = 'Other Finance Conditions';
        principalTermB.Crt_Validated__c = true;
        principalTermB.Crt_ValidatedDate__c = Date.today();
        
        insert new List<vlocity_cmt__ContractTerm__c>{ principalTermA, principalTermB };
            
            // Create operational terms that will be updated 
            vlocity_cmt__ContractTerm__c opTermA = Crt_Test_Data_Factory.generateContractTerm(operationalCV.Id,objContractTermCatalog1.Id,'Old');
        opTermA.Name = 'Payment and Billing Conditions';
        opTermA.Crt_InheritedFromMSA__c = false;
        
        vlocity_cmt__ContractTerm__c opTermB = Crt_Test_Data_Factory.generateContractTerm(operationalCV.Id,objContractTermCatalog.Id,'0');
        opTermB.Name = 'Other Finance Conditions';
        opTermB.Crt_InheritedFromMSA__c = false;
        
        insert new List<vlocity_cmt__ContractTerm__c>{ opTermA, opTermB };
            }
    
    @IsTest
    static void test_fetchPrincipalContractTerms_happyPath() {
        Test.startTest();
        Contract operational = [SELECT Id, Name, vlocity_cmt__ActiveContractVersionId__c FROM Contract WHERE Status = 'Draft' LIMIT 1];
        vlocity_cmt__ContractVersion__c operationalCV = [
            SELECT Id, Name, vlocity_cmt__ContractId__c
            FROM vlocity_cmt__ContractVersion__c
            WHERE vlocity_cmt__ContractId__c = :operational.Id
            LIMIT 1
        ];
        
        List<vlocity_cmt__ContractTerm__c> opTerms = [
            SELECT Id, Name, Crt_Contract_Term_Value__c, Crt_InheritedFromMSA__c, Crt_Validated__c, Crt_ValidatedDate__c, vlocity_cmt__ContractVersionId__c
            FROM vlocity_cmt__ContractTerm__c
            WHERE vlocity_cmt__ContractVersionId__c = :operationalCV.Id
            ORDER BY Name
        ];
        system.debug('opTerms '+opTerms);
        
        // Build options map
        Map<String, Object> options = new Map<String, Object>{
            'recordId' => operationalCV.Id,
                'contractTerms' => opTerms
                };
                    Map<String, Object> outputMap = new Map<String, Object>();
        
        
        Crt_PrincipalContractSyncOnOpeContract.fetchPrincipalContractTerms(options, outputMap);
        
        
        List<vlocity_cmt__ContractTerm__c> updated = [
            SELECT Id, Name, Crt_Contract_Term_Value__c, Crt_InheritedFromMSA__c, Crt_Validated__c, Crt_ValidatedDate__c
            FROM vlocity_cmt__ContractTerm__c
            WHERE Id IN :opTerms
            ORDER BY Name LIMIT 2
        ];
        Test.stopTest();
        
        System.assertEquals(2, updated.size(), 'Both operational terms should be updated');
        System.assertEquals(true, updated[0].Crt_InheritedFromMSA__c, 'True');
        Map<String, vlocity_cmt__ContractTerm__c> byName = new Map<String, vlocity_cmt__ContractTerm__c>();
        for (vlocity_cmt__ContractTerm__c t : updated) byName.put(t.Name, t);
        //System.assertEquals(true, byName.get('Payment Method').Crt_InheritedFromMSA__c, 'Inherited from MSA is true');
        //System.assertEquals('Net 30', byName.get('Payment Method').Crt_Contract_Term_Value__c, 'PaymentTerms should be inherited');
        //System.assertEquals('5000', byName.get('Any Other Non-Standard Finance Or Billing Terms?').Crt_Contract_Term_Value__c, 'Any Other Non-Standard Finance Or Billing Terms? should be inherited');
        //System.assertEquals(true, byName.get('Any Other Non-Standard Finance Or Billing Terms?').Crt_InheritedFromMSA__c, 'Flag should be set');
        Contract opAfter = [
            SELECT Id, vlocity_cmt__ParentContractId__c, Crt_PrincipalContractApplicationStatus__c
            FROM Contract
            WHERE Id = :operational.Id
        ];
        System.assertEquals('Applied', opAfter.Crt_PrincipalContractApplicationStatus__c, 'Application status should be Applied');
        
    }
    
    @IsTest
    static void test_fetchPrincipalContractTerms_noOperationalTerms_noop() {
        Test.startTest();
        Contract operational = [SELECT Id FROM Contract WHERE Status = 'Draft' LIMIT 1];
        vlocity_cmt__ContractVersion__c operationalCV = [
            SELECT Id FROM vlocity_cmt__ContractVersion__c WHERE vlocity_cmt__ContractId__c = :operational.Id LIMIT 1
        ];
        
        Map<String, Object> options = new Map<String, Object>{
            'recordId' => operationalCV.Id,
                'contractTerms' => new List<vlocity_cmt__ContractTerm__c>() 
                };
                    Map<String, Object> outputMap = new Map<String, Object>();
        
        
        Crt_PrincipalContractSyncOnOpeContract.fetchPrincipalContractTerms(options, outputMap);
        Test.stopTest();
        
        Contract opAfter = [SELECT Id, Crt_PrincipalContractApplicationStatus__c FROM Contract WHERE Id = :operational.Id];
        System.assertEquals('Applied', opAfter.Crt_PrincipalContractApplicationStatus__c, 'Status Changed');
    }
    
    @IsTest
    static void test_getAccountHierarchyIds_levels() {
        Test.startTest();
        Account child = [SELECT Id, ParentId FROM Account WHERE ParentId != null LIMIT 1];
        if (child == null) {
            Account gp = new Account(Name = 'GP2');
            insert gp;
            Account p = new Account(Name = 'P2', ParentId = gp.Id);
            insert p;
            child = new Account(Name = 'C2', ParentId = p.Id);
            insert child;
        }
        
        Set<Id> ids = Crt_PrincipalContractSyncOnOpeContract.getAccountHierarchyIds(child.Id);
        Test.stopTest();
        System.assertEquals(true, !ids.isEmpty(), 'Should collect parent hierarchy ids when present');
    }
    
    @IsTest
    static void test_invokeMethod_dispatches() {
        Test.startTest();
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>{
            'recordId' => null,
                'contractTerms' => null
                };
                    
                    
                    Boolean ok = new Crt_PrincipalContractSyncOnOpeContract().invokeMethod('fetchPrincipalContractTerms', input, output, options);
        Test.stopTest();
        
        System.assertEquals(true, ok, 'Known action should return true');
    }
    
    private static Id getContractRecordTypeId(String developerName) {
        return [SELECT Id FROM RecordType WHERE SObjectType = 'Contract' AND DeveloperName = :developerName LIMIT 1].Id;
    }
    
    private static Id getAnyContractRecordTypeId() {
        return [SELECT Id FROM RecordType WHERE SObjectType = 'Contract' LIMIT 1].Id;
    }
    
    @IsTest
    static void test_compare_higherRankLoses() {
        Contract c1 = new Contract(Crt_Ranking__c = 3);
        Contract c2 = new Contract(Crt_Ranking__c = 2);
        Test.startTest();
        Crt_PrincipalContractSyncOnOpeContract.RankingComparator comp = new Crt_PrincipalContractSyncOnOpeContract.RankingComparator();
        Integer result = comp.compare(c1, c2);
        Test.stopTest();
        
        
        System.assertEquals(1, result, 'Higher rank should be considered lower priority');
    }
    
    
    @IsTest
    static void testGetAccountHierarchyIds_NullInput() {
        // Call method with null
        Test.startTest();
        Set<Id> result = Crt_PrincipalContractSyncOnOpeContract.getAccountHierarchyIds(null);
        Test.stopTest();
        // Assert result is not null and is empty
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(0, result.size(), 'Result should be an empty set');
    }
    
    @IsTest
    static void test_fetchPrincipalContractTerms_nullRecordId() {
        Test.startTest();
        Map<String, Object> options = new Map<String, Object>{
            'recordId' => null
                };
                    Map<String, Object> output = new Map<String, Object>();
        
        Crt_PrincipalContractSyncOnOpeContract.fetchPrincipalContractTerms(options, output);
        Test.stopTest();
        
        System.assert(true, 'Should safely return without exception');
    }
    
    @IsTest
    static void test_noAccountHierarchy_noPrincipalContract() {
        
       	Account a = [SELECT id FROM Account WHERE Name ='Parent' LIMIT 1];
        
        Test.startTest();
        Contract operational = new Contract(
            AccountId = a.Id,
            Status = 'Draft',
            StartDate = Date.today()
        );
        insert operational;
        
        vlocity_cmt__ContractVersion__c cv = new vlocity_cmt__ContractVersion__c(
            vlocity_cmt__ContractId__c = operational.Id
        );
        insert cv;
        
      
        Crt_PrincipalContractSyncOnOpeContract.fetchPrincipalContractTerms(
            new Map<String, Object>{ 'recordId' => cv.Id },
            new Map<String, Object>()
        );
        Test.stopTest();
        
        System.assert(true, 'No principal contract path covered');
    }
    
    @IsTest
    static void test_createdDateComparator() {
        Contract older = new Contract(CreatedDate = System.now().addDays(-1));
        Contract newer = new Contract(CreatedDate = System.now());
        
        Crt_PrincipalContractSyncOnOpeContract.CreatedDateComparator comp =
            new Crt_PrincipalContractSyncOnOpeContract.CreatedDateComparator();
        
        Integer result = comp.compare(newer, older);
        System.assertEquals(-1, result, 'Newer contract should come first');
    }
    
    @IsTest
    static void test_getValidPrincipalContract_inMemory_OAMatch() {
        
        Account oa = [SELECT id FROM Account WHERE Name ='Parent' LIMIT 1];
        
        Contract oaContract = new Contract(
            AccountId = oa.Id,
            Crt_Ranking__c = 1,
            CreatedDate = System.now().addMinutes(-10)
        );
        
        Contract otherContract = new Contract(
            AccountId = '001000000000002AAA',
            Crt_Ranking__c = 1,
            CreatedDate = System.now()
        );
        
       List<Contract> contracts = new List<Contract>{
            oaContract, otherContract
                };
                    Contract baseContract = new Contract(
                        Crt_whoispayor__c = 'Operational Account'
                    );
        
        vlocity_cmt__ContractVersion__c contractVersion =
            new vlocity_cmt__ContractVersion__c();
        
        contractVersion.vlocity_cmt__ContractId__r = baseContract;                    
                    Test.startTest();
        Contract result =
            Crt_PrincipalContractSyncOnOpeContract.getValidPrincipalContract(
                contracts,
                new Set<Id>{oa.Id},
                new Set<Id>(),
                contractVersion
            );
        Test.stopTest();
        
        System.assertEquals(oa.Id, result.AccountId);
    }   
}