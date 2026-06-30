@IsTest
private class CrtContactLookupControllerTest {

    @TestSetup
    static void setupData() {
        Id businessAccRT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();


        Account acc = new Account(
            Name = 'Lookup Test Account',
            RecordTypeId = businessAccRT,
            Crt_Client_Type__c = 'Advertiser', 
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'IN',
            Crt_Hybrid_Account__c = 'No',
            Crt_Client_Status__c = 'Live'
        );
        insert acc;
        
        List<Contact> contacts = new List<Contact>();
        
        contacts.add(new Contact(
            FirstName = 'Jan',
            LastName = 'Kowalski',
            Email = 'jan.kowalski@example.test',
            vlocity_cmt__Status__c = 'Active',
            CRT_Contact_Type__c = 'Indirect',
            AccountId = acc.Id
        ));

        contacts.add(new Contact(
            FirstName = 'Anna',
            LastName = 'Nowak',
            Email = 'anna.search@test.io',
            vlocity_cmt__Status__c = 'Active',
            CRT_Contact_Type__c = 'Indirect',
            AccountId = acc.Id
        ));

        contacts.add(new Contact(
            FirstName = 'Ignacy',
            LastName = 'Kowalski',
            Email = 'ignacy.hidden@example.test',
            vlocity_cmt__Status__c = 'Active',
            AccountId = acc.Id
        ));

        insert contacts;
    }

    @IsTest
    static void testSearchActiveContactsByName() {
        Test.startTest();
        List<CrtContactLookupController.ContactLookupResult> results = 
            CrtContactLookupController.searchActiveContacts('Kowalski', 10);
        Test.stopTest();

        Assert.areEqual(2, results.size(), 'Should return only 1 active contact for Kowalski');
    }

    @IsTest
    static void testSearchActiveContactsByEmail() {
        Test.startTest();
        List<CrtContactLookupController.ContactLookupResult> results = 
            CrtContactLookupController.searchActiveContacts('search', 10);
        Test.stopTest();

        Assert.areEqual(1, results.size(), 'Should find contact by email fragment');
        Assert.areEqual('Anna Nowak', results[0].name);
    }

    @IsTest
    static void testSearchValidationShortTerm() {
        Test.startTest();
        List<CrtContactLookupController.ContactLookupResult> results = 
            CrtContactLookupController.searchActiveContacts('K', 10);
        Test.stopTest();

        Assert.areEqual(0, results.size(), 'Should return empty list for term shorter than 2 chars');
    }

    @IsTest
    static void testLimitAndDefaultHandling() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        List<Contact> manyContacts = new List<Contact>();
        for(Integer i=0; i<25; i++) {
            manyContacts.add(new Contact(
                LastName = 'LimitTest' + i,
                vlocity_cmt__Status__c = 'Active',
                AccountId = acc.Id
            ));
        }
        insert manyContacts;

        Test.startTest();
        List<CrtContactLookupController.ContactLookupResult> resSmall = CrtContactLookupController.searchActiveContacts('Limit', 5);
        List<CrtContactLookupController.ContactLookupResult> resCapped = CrtContactLookupController.searchActiveContacts('Limit', 50);
        Test.stopTest();

        Assert.areEqual(5, resSmall.size(), 'Should respect the limit size of 5');
        Assert.areEqual(20, resCapped.size(), 'Should cap the results at 20');
    }

    @IsTest
    static void testSearchWithNullAndEmptyTerm() {
        Test.startTest();
        List<CrtContactLookupController.ContactLookupResult> resNull = CrtContactLookupController.searchActiveContacts(null, 10);
        List<CrtContactLookupController.ContactLookupResult> resEmpty = CrtContactLookupController.searchActiveContacts('  ', 10);
        Test.stopTest();

        Assert.areEqual(0, resNull.size());
        Assert.areEqual(0, resEmpty.size());
    }
}