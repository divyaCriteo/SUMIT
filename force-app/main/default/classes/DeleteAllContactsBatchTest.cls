@isTest
private class DeleteAllContactsBatchTest {

    @testSetup
    static void setupTestData() {
        // Create a RecordType for Account (required for the query)
       /* RecordType rt = new RecordType(
            SObjectType = Account.SObjectType,
            DeveloperName = 'Business',
            Name = 'Business',
            IsActive = true
        );
        insert rt;*/
 
        // Create Accounts with Crt_SourceMigrationID__c populated
        //List<Account> accounts = new List<Account>();
         Account legalEntityAcc = new Account(
         // RecordTypeId = DIRECT_OPERATION_ACCOUNT_RECORDTYPEID,
            Crt_Client_Name__c = 'cc namamsjsj',
         //   Crt_Platform__c = platform,
            Crt_Client_Type__c = 'Retailer',
            Crt_Client_Sub_type__c = 'Retailer',
            Crt_Campaign_Currency__c = 'INR',
            Crt_Client_Status__c = 'New',
         //   Crt_Client_Segment__c = clientSegment,
          //  Website = website,
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'IN',
            Crt_Account_Level__c = 'L1',
            Name = 'gtesh acc indirect',
                Crt_SourceMigrationID__c = 'SRC-'
                         
                //RecordTypeId = rt.Id
            );
        
        insert legalEntityAcc;
    }

    static testMethod void testDeleteAllContactsBatch() {
        // Verify setup
        List<Account> preBatchAccounts = [SELECT Id FROM Account WHERE Crt_SourceMigrationID__c != null];
        List<Entitlement> Entitlementss=[SELECT Id FROM Entitlement ];
        List<case> casess=[SELECT Id FROM case ];
        
        System.assertEquals(1, preBatchAccounts.size(), 'Setup should create 5 accounts');
delete Entitlementss;
        delete casess;
        Test.startTest();
        DeleteAllContactsBatch batch = new DeleteAllContactsBatch();
        Database.executeBatch(batch, 2); // Batch size of 2
        Test.stopTest();

        // Verify deletion
        List<Account> postBatchAccounts = [SELECT Id FROM Account WHERE Crt_SourceMigrationID__c != null];
        System.assertEquals(0, postBatchAccounts.size(), 'All matching accounts should be deleted');
    }
}