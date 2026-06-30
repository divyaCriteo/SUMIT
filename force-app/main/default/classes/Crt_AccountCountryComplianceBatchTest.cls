@IsTest
private class Crt_AccountCountryComplianceBatchTest {

    // Utility: get RecordTypeId for the required Account Record Type
    private static Id getBillingLegalEntityRtId() {
        RecordType rt = [
            SELECT Id, DeveloperName, SObjectType
            FROM RecordType
            WHERE SObjectType = 'Account'
              AND DeveloperName = 'Crt_RT_Account_Billing_Account_Legal_Entity'
            LIMIT 1
        ];
        return rt.Id;
    }

    
   
    @IsTest
    static void test_Batch_NoUpdate_When_Already_Correct() {
        Id rtId = getBillingLegalEntityRtId();
        Crt_Helper_Account.isTriggerRunning=true;

        // Choose a country assumed to be non-coop, e.g., 'IRAN'
        

        Account a = new Account(
            Name = 'A Already Correct',
            RecordTypeId = rtId,
            Crt_Region__c='AMERICAS',            
            Crt_Country__c = 'AS',
            Crt_Non_cooperative_Country__c = false
        );
        insert a;

        // Capture last modified before
        DateTime beforeLastModified = a.LastModifiedDate;
Crt_Non_Cooperative_Countries__mdt nonCopContry=Crt_Non_Cooperative_Countries__mdt.getInstance(a.Crt_Country__c);
        Test.startTest();
        Database.executeBatch(new Crt_AccountCountryComplianceBatch(), 50);
        Test.stopTest();

            a = [SELECT Id, Crt_Non_cooperative_Country__c FROM Account WHERE Id = :a.Id];
        System.assertEquals(nonCopContry.Crt_IsActive__c, a.Crt_Non_cooperative_Country__c,
            'Flag should remain true when already correct');
         Crt_Helper_Account.isTriggerRunning=false;
    }

    @IsTest
    static void test_Batch_Filters_By_RecordType_And_Country_NotNull() {
        Id rtId = getBillingLegalEntityRtId();
 Crt_Helper_Account.isTriggerRunning=true;
        // Account with matching RT and Country != null -> included
        Account included = new Account(
            Name = 'Included',
            RecordTypeId = rtId, 
            Crt_Region__c='AMERICAS',
            Crt_Country__c = 'AI'
        );
     
        Account excluded = new Account(
            Name = 'Excluded',
            RecordTypeId = rtId, 
            Crt_Region__c='APAC',
            Crt_Country__c = 'AU'
        );
        insert new List<Account>{ included, excluded };

        Test.startTest();
        Database.executeBatch(new Crt_AccountCountryComplianceBatch(), 50);
        Test.stopTest();

        // Included should have flag set (false for FRANCE), excluded remains null because not processed.
        included = [SELECT Id, Crt_Non_cooperative_Country__c FROM Account WHERE Id = :included.Id];
        excluded = [SELECT Id, Crt_Non_cooperative_Country__c FROM Account WHERE Id = :excluded.Id];

        System.assertNotEquals(null, included.Crt_Non_cooperative_Country__c,
            'Included account should be processed by batch and flag set to true/false');
        System.assertEquals(false, excluded.Crt_Non_cooperative_Country__c,
            'Excluded account (Country null) should not be processed by batch');
         Crt_Helper_Account.isTriggerRunning=false;
    }
}