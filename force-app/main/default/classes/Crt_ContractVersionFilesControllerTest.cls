@IsTest(SeeAllData=false)
private class Crt_ContractVersionFilesControllerTest {
    
	private static final String ACCOUNTRTDIRECTOPERATION = 'Crt_RT_Account_Direct_Operation_Account';
    private static final Id OPERATIONACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTOPERATION).getRecordTypeId();
    
    @testSetup()
    private static void createTestData() {
        Account objAccountRecord = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax','Brands M','www.google.com');
        insert objAccountRecord;
        
        Contract objContractRecord = Crt_Test_Data_Factory.generateContract(objAccountRecord.Id,'Test Contract');
        insert objContractRecord;
        
        vlocity_cmt__ContractVersion__c objContractVersionRecord = Crt_Test_Data_Factory.generateContractVersion('Test Contract Version',objContractRecord.Id);
        insert objContractVersionRecord;
    }
    
    /**
     * Utility: Creates a ContentVersion and links its ContentDocument to the given parent record.
     * Returns the latest ContentVersion (IsLatest = true).
     */
    private static ContentVersion createFileAndLink(Id parentId, String fileName, String fileExt, Blob data) {
        // Create the initial ContentVersion (this also creates the ContentDocument)
        ContentVersion cv = new ContentVersion(
            Title        = fileName,
            PathOnClient = fileName + '.' + fileExt,
            VersionData  = data
        );
        insert cv;

        // Retrieve the latest version (which now has ContentDocumentId populated)
        ContentVersion latest = [
            SELECT Id, ContentDocumentId, Title, FileType, IsLatest, OwnerId, LastModifiedDate
            FROM ContentVersion
            WHERE Id = :cv.Id
            LIMIT 1
        ];

        // Link the ContentDocument to the parent record
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = latest.ContentDocumentId,
            LinkedEntityId    = parentId,
            ShareType         = 'V',          // View permission
            Visibility        = 'AllUsers'
        );
        insert cdl;

        return latest;
    }
	    
    @IsTest
    static void test_getFilesForContractVersion_nullId_returnsEmpty() {
        Test.startTest();
        List<Crt_ContractVersionFilesController.FileRow> rows =
            Crt_ContractVersionFilesController.getFilesForContractVersion(null);
        Test.stopTest();

        System.assertNotEquals(null, rows, 'Should return a non-null list');
        System.assertEquals(0, rows.size(), 'Expected empty list for null input');
    }

    @IsTest
    static void test_getFilesForContractVersion_noLinks_returnsEmpty() {
        Account testOperationalAccount = [Select id from Account where RecordTypeId =: OPERATIONACCOUNT Limit 1];
        // Retrieve the ContractVersion record for testing
        vlocity_cmt__ContractVersion__c cv = [SELECT Id, Crt_CombinedApproval__c FROM vlocity_cmt__ContractVersion__c LIMIT 1];
        

        Test.startTest();
        List<Crt_ContractVersionFilesController.FileRow> rows =
            Crt_ContractVersionFilesController.getFilesForContractVersion(cv.Id);
        Test.stopTest();

        System.assertEquals(0, rows.size(), 'Expected empty list when no ContentDocumentLinks exist');
    }

    @IsTest
    static void test_getFilesForContractVersion_returnsLinkedFiles() {
        // Retrieve the ContractVersion record for testing
        vlocity_cmt__ContractVersion__c cv = [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];
        

        // Create 2 files and link both to the account
        ContentVersion v1 = createFileAndLink(cv.Id, 'Contract_Snapshot', 'pdf', Blob.valueOf('PDF DATA 1'));
        ContentVersion v2 = createFileAndLink(cv.Id, 'Redlines', 'docx', Blob.valueOf('DOCX DATA 2'));

        // First ensure we’re in test context for setting CreatedDate
        Test.setCreatedDate(v1.Id, System.now().addDays(-1)); // older
        // Update v2 to modify LastModifiedDate
        update new ContentVersion(Id = v2.Id); // touch to ensure it's the latest modified

        Test.startTest();
        List<Crt_ContractVersionFilesController.FileRow> rows =
            Crt_ContractVersionFilesController.getFilesForContractVersion(cv.Id);
        Test.stopTest();

        System.assert(rows.size() == 2, 'Expected 2 files linked');

        // Verify fields are populated
        Set<Id> docIds = new Set<Id>();
        for (Crt_ContractVersionFilesController.FileRow fr : rows) {
            System.assertNotEquals(null, fr.contentDocumentId, 'ContentDocumentId should be populated');
            System.assertNotEquals(null, fr.contentVersionId, 'ContentVersionId should be populated');
            System.assertNotEquals(null, fr.title, 'Title should be populated');
            System.assertNotEquals(null, fr.fileType, 'FileType should be populated');
            System.assertNotEquals(null, fr.lastModifiedDate, 'LastModifiedDate should be populated');
            // Owner relationship may always be present; assert defensively
            System.assertNotEquals(null, fr.ownerName, 'Owner name should be available');
            // Custom status could be null initially (until explicitly set)
            docIds.add(fr.contentDocumentId);
        }

        // Ensure we got the correct documents back (both of them)
        Set<Id> expectedDocIds = new Set<Id>{
            v1.ContentDocumentId,
            v2.ContentDocumentId
        };
        System.assertEquals(expectedDocIds, docIds, 'Returned rows should match linked ContentDocuments');

        // rows[0] should be the most recently modified (v2)
        System.assertEquals(v2.ContentDocumentId, rows[0].contentDocumentId,
            'Expected the most recently modified document first');
    }

    @IsTest
    static void test_updateDocumentStatus_happyPath() {
        // Prepare a file to update its status
        vlocity_cmt__ContractVersion__c cv = [SELECT Id,Crt_Signature_Date__c FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        ContentVersion v = createFileAndLink(cv.Id, 'ToBeUpdated', 'pdf', Blob.valueOf('STATUS DATA'));
        // Sanity: fetch latest CV Id
        Id contentVersionId = v.Id;
        String signatureDate = String.valueof(system.today());
        
        Test.startTest();
        Crt_ContractVersionFilesController.updateDocumentStatus(contentVersionId, 'Signed',cv.Id,signatureDate,true);
        Test.stopTest();

        // Verify the custom field was updated
        ContentVersion after = [
            SELECT Id, Crt_Document_Status__c
            FROM ContentVersion
            WHERE Id = :contentVersionId
            LIMIT 1
        ];
        System.assertEquals('Signed', after.Crt_Document_Status__c, 'Document status should be updated');
    }

    @IsTest
    static void test_updateDocumentStatus_missingId_throws() {
        Boolean threw = false;
        try {
            Test.startTest();
            Crt_ContractVersionFilesController.updateDocumentStatus(null, 'Draft','','',false);
            Test.stopTest();
        } catch (AuraHandledException ahe) {
            threw = true;
        }
        System.assert(threw, 'Expected AuraHandledException for null contentVersionId');
    }

    @IsTest
    static void test_updateDocumentStatus_blankStatus_throws() {
        // Prepare a valid ContentVersion
		vlocity_cmt__ContractVersion__c cv = [SELECT Id,Crt_Signature_Date__c FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        ContentVersion v = createFileAndLink(cv.Id, 'BlankStatus', 'txt', Blob.valueOf('x'));
        Boolean threw = false;
        String signatureDate = String.valueof(system.today());
        
        try {
            Test.startTest();
            Crt_ContractVersionFilesController.updateDocumentStatus(v.Id, '',cv.Id,signatureDate,false); // blank
            Test.stopTest();
        } catch (AuraHandledException ahe) {
            threw = true;
        }
        System.assert(threw, 'Expected AuraHandledException for blank status input');
    }
    
   
    
   @IsTest
    static void test_deleteFileLink_happyPath_deletesOnlyLinkForGivenContractVersion() {
        vlocity_cmt__ContractVersion__c cv1 = [
            SELECT Id
            FROM vlocity_cmt__ContractVersion__c
            LIMIT 1
        ];
    
        Contract c = [SELECT Id FROM Contract LIMIT 1];
        vlocity_cmt__ContractVersion__c cv2 =
            Crt_Test_Data_Factory.generateContractVersion('Test Contract Version 2', c.Id);
        insert cv2;
    
        ContentVersion v = createFileAndLink(cv1.Id, 'DeleteMe', 'pdf', Blob.valueOf('DATA'));
        Id docId = v.ContentDocumentId;
    
        insert new ContentDocumentLink(
            ContentDocumentId = docId,
            LinkedEntityId    = cv2.Id,
            ShareType         = 'V',
            Visibility        = 'AllUsers'
        );
    
        System.assertEquals(
            1,
            [SELECT COUNT() FROM ContentDocumentLink WHERE LinkedEntityId = :cv1.Id AND ContentDocumentId = :docId],
            'Expected link for cv1 before delete'
        );
        System.assertEquals(
            1,
            [SELECT COUNT() FROM ContentDocumentLink WHERE LinkedEntityId = :cv2.Id AND ContentDocumentId = :docId],
            'Expected link for cv2 before delete'
        );
    
        Test.startTest();
        Crt_ContractVersionFilesController.deleteFileLink(cv1.Id, docId);
        Test.stopTest();
    
        System.assertEquals(
            0,
            [SELECT COUNT() FROM ContentDocumentLink WHERE LinkedEntityId = :cv1.Id AND ContentDocumentId = :docId],
            'Expected link for cv1 to be deleted'
        );
        System.assertEquals(
            1,
            [SELECT COUNT() FROM ContentDocumentLink WHERE LinkedEntityId = :cv2.Id AND ContentDocumentId = :docId],
            'Expected link for cv2 to remain'
        );
    
        System.assert(
            [SELECT COUNT() FROM ContentDocumentLink WHERE ContentDocumentId = :docId] >= 1,
            'Document should still be linked somewhere after deleting cv1 link'
        );
    }
 
   
    
}