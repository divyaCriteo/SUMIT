/**
 * @description       : Test class for class - Crt_CombinedApprovalService.
                        *
                        * Implements user requirements: SF1-22901
                        *                   
 * @author            : LTIM (Gaurav Khandekar(GK))
 * @group             : QTC 
 * Coverage           : 100%
 * @Created on        : 17/Oct/2025
 * @last modified by  : 
 * @last modified on  : 
 * @last modified by  : 
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   17-10-2025   Gaurav                            Initial Version
**/
@isTest
public class Crt_CombinedApprovalServiceTest {

    private static final String ACCOUNTRTDIRECTOPERATION = 'Crt_RT_Account_Direct_Operation_Account';
    private static final Id OPERATIONACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTOPERATION).getRecordTypeId();
    private static final String NONSTANDARD_CONTRACTTERM = 'Non Standard';
    
    // Helper method to create test data
    @testSetup()
    private static void createTestData() {
        Account objAccountRecord = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax','Brands M','www.google.com');
        insert objAccountRecord;

        PriceBook2 objPriceBookRecord = Crt_Test_Data_Factory.generateCustomPriceBook('CMax','This pricebook is dedicated to all CMax products & related fees');
        insert objPriceBookRecord;
        system.debug(objPriceBookRecord.Name);
        
        Contract objContractRecord = Crt_Test_Data_Factory.generateContract(objAccountRecord.Id,'Test Contract');
        insert objContractRecord;

        vlocity_cmt__ContractVersion__c objContractVersionRecord = Crt_Test_Data_Factory.generateContractVersion('Test Contract Version',objContractRecord.Id);
        insert objContractVersionRecord;
        
        objContractRecord.vlocity_cmt__ActiveContractVersionId__c = objContractVersionRecord.Id;
        update objContractRecord;

        vlocity_cmt__ContractType__c objContractType = Crt_Test_Data_Factory.generateContractType();
        insert objContractType;

        vlocity_cmt__ContractTypeTerm__c objContractTermCatalog =Crt_Test_Data_Factory.generateContractTermCatalog(objContractType.Id,'Other Finance Conditions','CMax','Any Other Non-Standard Finance Or Billing Terms?','Radio');
        vlocity_cmt__ContractTypeTerm__c objContractTermCatalog1 =Crt_Test_Data_Factory.generateContractTermCatalog(objContractType.Id,'Payment and Billing Conditions','CMax','Payment Method','Picklist');
        insert new List<vlocity_cmt__ContractTypeTerm__c>{objContractTermCatalog,objContractTermCatalog1};

        // Create ContractTerm records associated with the ContractVersion
        vlocity_cmt__ContractTerm__c contractTerm = Crt_Test_Data_Factory.generateContractTerm(objContractVersionRecord.Id,objContractTermCatalog.id,'No');
        contractTerm.Crt_Approval1__c = 'Legal';
        contractTerm.Crt_Approval2__c = 'OTC';
        contractTerm.Crt_IsStandard_term__c = NONSTANDARD_CONTRACTTERM;

        vlocity_cmt__ContractTerm__c contractTerm1 = Crt_Test_Data_Factory.generateContractTerm(objContractVersionRecord.id,objContractTermCatalog1.id,'Transfer');
        contractTerm1.Crt_Approval1__c = 'CR';
        contractTerm1.Crt_Approval2__c = 'Legal';
        contractTerm1.Crt_IsStandard_term__c = NONSTANDARD_CONTRACTTERM;
        insert new List<vlocity_cmt__ContractTerm__c>{contractTerm,contractTerm1};
    }

    @isTest
    static void testCalculateFromFlow() {
        // Create test data
        Account testOperationalAccount = [Select id from Account where RecordTypeId =: OPERATIONACCOUNT Limit 1];
        // Retrieve the ContractVersion record for testing
        vlocity_cmt__ContractVersion__c cv = [SELECT Id, Crt_CombinedApproval__c FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        // Check initial value of Crt_CombinedApproval__c
        System.assertEquals(null, cv.Crt_CombinedApproval__c, 'Crt_CombinedApproval__c should be null before calculation.');

        // Invoke the calculateFromFlow method using the ContractVersion ID
        Test.startTest();
        Crt_CombinedApprovalService.calculateFromFlow(new List<Id>{cv.Id});
        Test.stopTest();

        // Re-retrieve the ContractVersion record after the method has been invoked
        cv = [SELECT Id, Crt_CombinedApproval__c FROM vlocity_cmt__ContractVersion__c WHERE Id = :cv.Id LIMIT 1];

        // Assert the combined approval field is populated correctly
        System.assertEquals('CR+LEGAL+OTC', cv.Crt_CombinedApproval__c, 'The combined approval should be correctly updated.');
    }
}