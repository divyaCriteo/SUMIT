@isTest
public with sharing class Crt_ContractSignature_LWCCtrlTest {

    private static final String CONTRACT_OBJECT_NAME = 'CONTRACT_OBJECT_NAME';
    private static final String CONTRACT_VERSION_OBJECT_NAME = 'CONTRACT_VERSION_OBJECT_NAME';

    private static final String TEST_CONTACT_EMAIL = 'kylian.mbappe@jejoueaufoot.com';

    private static final String SYSADMIN_USERNAME = 'jean-pierre.papin@jejoueaufoot.com';

    private static final String CONTENT_VERSION_PATH = 'path_of_content_version.pdf';
    
    @TestSetup
    static void makeData(){

        User aUser = Crt_Test_Factory_User.generateSysAdminUser(SYSADMIN_USERNAME);
        insert aUser;

        Contact contactToInsert = Crt_Test_Factory_Contact.generate_Contact(TEST_CONTACT_EMAIL);
        insert contactToInsert;

        Account accountToInsert = Crt_Test_Factory_Account.generate_DirectOperationAccount();
        insert accountToInsert;
        
        Contract contractToInsert = new Contract(Name = CONTRACT_OBJECT_NAME, AccountId = accountToInsert.Id);
        insert contractToInsert;

        vlocity_cmt__ContractVersion__c version = new vlocity_cmt__ContractVersion__c(
            Name = CONTRACT_VERSION_OBJECT_NAME ,
            vlocity_cmt__ContractId__c = contractToInsert.Id,
            Crt_Contact_Signer__c = contactToInsert.Id,
            Crt_Criteo_Signer__c = aUser.Id
        );
        insert version;
    }

    @isTest
    static void test_generateAndNotifyUI() {
        
        Test.setMock(HttpCalloutMock.class, new Crt_Docflow_ServiceTest.Success());
        
        vlocity_cmt__ContractVersion__c contract = [SELECT Id FROM vlocity_cmt__ContractVersion__c];

        Test.startTest();
        Crt_ContractSignature_LWCCtrl.generateAndNotifyUI(contract.Id);
        Test.stopTest();
    }

    @isTest
    static void test_retrieveEnvelopeCreationURLForReview() {
        
        vlocity_cmt__ContractVersion__c contract = [SELECT Id FROM vlocity_cmt__ContractVersion__c];

        Test.startTest();
        String url = Crt_ContractSignature_LWCCtrl.retrieveEnvelopeCreationURLForReview(contract.Id);
        Assert.isNotNull(url);
        Test.stopTest();
    }
    /**
    * Story: SF1-23030 
    * Author: Dipayan Chowdhury
    * Description: Test method to test Crt_ContractSignature_LWCCtrl.hasAttachedFiles.
    */
     @isTest
    static void test_hasAttachedFiles_noAttachment() {
        Account accountToInsert = [SELECT Id FROM Account LIMIT 1];
        User aUser = [SELECT Id FROM User LIMIT 1];
        Contact contactToInsert = [SELECT Id FROM Contact LIMIT 1];

        Contract newContract = new Contract(Name = 'No Attachment Contract', AccountId = accountToInsert.Id);
        insert newContract;

        vlocity_cmt__ContractVersion__c newVersion = new vlocity_cmt__ContractVersion__c(
            Name = 'No Attachment Version',
            vlocity_cmt__ContractId__c = newContract.Id,
            Crt_Contact_Signer__c = contactToInsert.Id,
            Crt_Criteo_Signer__c = aUser.Id
        );
        insert newVersion;

        Test.startTest();
        Boolean hasFiles = Crt_ContractSignature_LWCCtrl.hasAttachedFiles(newVersion.Id);
        Test.stopTest();

        System.assert(!hasFiles, 'Should return false when no file is attached.');
    }
}