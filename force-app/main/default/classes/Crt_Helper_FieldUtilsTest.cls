//Updated as part of IITINC-6776
@isTest
public without sharing class Crt_Helper_FieldUtilsTest {
    
    @isTest
    static void testFieldValueChanged1() {
        User admin = Crt_Test_Factory_User.generateSysAdminUser('l_homme@qui.tombe.a.pic');
        insert admin;

        // clone, change one field
        User newAdmin = admin.clone(true);
        newAdmin.Alias = 'changed';

        Map<Id, User> oldMap = new Map<Id, User>{admin.Id => admin};
        
        Boolean changed = Crt_Helper_FieldUtils.fieldValueChanged(oldMap , newAdmin, new List<String>{'Alias'});
        Assert.isTrue(changed, 'Alias changed, expected is true');
    }
    
    @isTest
    static void testFieldValueChanged2() {
        // Test setup
        Account oldAccount = new Account(Name = 'Old Name', Website = 'www.example.com');
        Account newAccount = new Account(Name = 'New Name', Website = 'www.example.org');
        List<String> fieldsToCheck = new List<String>{'Name', 'Website'};
        
        // Test method invocation
        Boolean result = Crt_Helper_FieldUtils.fieldValueChanged(oldAccount, newAccount, fieldsToCheck);
        
        // Assert expected result
        System.assertEquals(true, result, 'Expected result to be true because Name and Website were updated.');
    }
    
    @isTest
    static void testFieldValueNotChanged() {
        // Test setup
        Account oldAccount = new Account(Name = 'Old Name', Website = 'www.example.com');
        Account newAccount = new Account(Name = 'Old Name', Website = 'www.example.com');
        List<String> fieldsToCheck = new List<String>{'Name', 'Website'};
        
        // Test method invocation
        Boolean result = Crt_Helper_FieldUtils.fieldValueChanged(oldAccount, newAccount, fieldsToCheck);
        
        // Assert expected result
        System.assertEquals(false, result, 'Expected result to be false because Name and Website were not updated.');
    }

    @isTest
    static void testExtractIdsFromListOfOpportunitiesAccountIdField() {
        
        User sysAdmin1 = Crt_Test_Factory_User.generateSysAdminUser('superusername@doesntexist.bj');
        User sysAdmin2 = Crt_Test_Factory_User.generateSysAdminUser('anothersername@doesntexist.bj');

        insert sysAdmin1;
        insert sysAdmin2;
        
        // Create test data
        Account testAccount1 = new Account(Name = 'Test Account 1', OwnerId = sysAdmin1.Id);
        Account testAccount2 = new Account(Name = 'Test Account 2', OwnerId = sysAdmin2.Id);

        List<Account> accounts = new List<Account>{testAccount1 , testAccount2};

        // Call the method
        Set<Id> resultIds = Crt_Helper_FieldUtils.extractIdsFromListOfSOBjects(accounts, 'OwnerId');

        // Verify the results
        System.assertEquals(2, resultIds.size());
        System.assert(resultIds.contains(sysAdmin1.Id));
        System.assert(resultIds.contains(sysAdmin2.Id));
    }

    @isTest
    static void testExtractIdsFromListOfOpportunitiesEmptyInput() {
        // Call the method with empty input
        Set<Id> resultIds = Crt_Helper_FieldUtils.extractIdsFromListOfSOBjects(new List<Opportunity>(), 'OwnerId');

        // Verify the result is an empty set
        System.assertEquals(0, resultIds.size());
    }

    @isTest
    static void mapListOfSOBjectToExternalIdFieldTest(){
        Account acc1 = new Account(Name = 'numero1');
        Account acc2 = new Account(Name = 'numero2');

        Map<String,Object> result =  Crt_Helper_FieldUtils.mapListOfSOBjectToExternalIdField(new List<Account>{acc1 , acc2}, 'Name');
        Assert.areEqual(acc1, result.get(acc1.Name), 'The name should match');
        Assert.areEqual(acc2, result.get(acc2.Name), 'The name should match');
    }

    @isTest
    static void mapListOfSOBjectToExternalIdFieldTestEmpty(){
        Map<String,Object> result =  Crt_Helper_FieldUtils.mapListOfSOBjectToExternalIdField(new List<Account>(), 'Name');
        Assert.isTrue(result.isEmpty(), 'Empty list should result as an empty map');
    }

    @isTest
    static void extractStringsFromListOfSObjects() {
        // Prepare test data
        List<Contact> contacts = new List<Contact>{
            new Contact(FirstName = 'John', LastName = 'Doe', Email = 'john.doe@example.com'),
            new Contact(FirstName = 'Jane', LastName = 'Smith', Email = 'jane.smith@example.com'),
            new Contact(FirstName = 'Mike', LastName = 'Brown', Email = 'mike.brown@example.com')
        };

        // Call the method
        Set<String> extractedEmails = Crt_Helper_FieldUtils.extractStringsFromListOfSObjects(contacts, 'Email');

        // Verify the results
        System.assertEquals(3, extractedEmails.size(), 'The Set should contain 3 emails.');
        System.assert(extractedEmails.contains('john.doe@example.com'), 'Set should contain John\'s email.');
        System.assert(extractedEmails.contains('jane.smith@example.com'), 'Set should contain Jane\'s email.');
        System.assert(extractedEmails.contains('mike.brown@example.com'), 'Set should contain Mike\'s email.');
    }
    
    @isTest
    static void testLookupFieldQuery(){
        Contact testContact1 = Crt_Test_Data_Factory.generateContact('test1@yopmail.com');
        testContact1.LastName = 'Rec Lookup1';
        testContact1.HasOptedOutOfEmail = true;
        insert testContact1;
        
        Contact testContact2 = Crt_Test_Data_Factory.generateContact('test2@yopmail.com');
        testContact2.LastName = 'Rec Lookup2';
        testContact2.HasOptedOutOfEmail = false;
        insert testContact2;

        List<String> fields = new List<String>{'LastName','Email'};
        
        List<SObject> results = Crt_Helper_FieldUtils.lookupFieldQuery(
            'Test',
            'Contact',
            'FirstName',
            fields,
            null,
            null
        );
        
        System.assertEquals(2, results.size(), 'Should return two contacts with FirstName LIKE Test');
        SObject rec = results[0];
        System.assertEquals('Test', rec.get('FirstName'));

        List<SObject> filteredResults = Crt_Helper_FieldUtils.lookupFieldQuery(
            'Test',
            'Contact',
            'FirstName',
            fields,
            'HasOptedOutOfEmail',
            'true'
        );

        System.assertEquals(1, filteredResults.size(), 'Should return only contacts matching filter');
        System.assertEquals(true, filteredResults[0].get('HasOptedOutOfEmail'));
    }

    @isTest
    static void testLookupFieldQuery_TypeConversion_Coverage() {
        Contact contactA = Crt_Test_Data_Factory.generateContact('conv1@yopmail.com');
        contactA.LastName = 'Conv1';
        contactA.HasOptedOutOfEmail = true;
        contactA.Birthdate = Date.today();

        Contact contactB = Crt_Test_Data_Factory.generateContact('conv2@yopmail.com');
        contactB.LastName = 'Conv2';
        contactB.HasOptedOutOfEmail = false;
        contactB.Birthdate = Date.today().addDays(-1);

        Contact contactC = Crt_Test_Data_Factory.generateContact('conv3@yopmail.com');
        contactC.FirstName = 'XmidY';
        contactC.LastName = 'Conv3';
        contactC.HasOptedOutOfEmail = true;
        contactC.Birthdate = Date.today();
        insert new List<Contact>{contactA, contactB, contactC};

        List<String> fields = new List<String>{'LastName','Email','Birthdate','HasOptedOutOfEmail'};

        List<SObject> resultsBoolean = Crt_Helper_FieldUtils.lookupFieldQuery(
            'Test',
            'Contact',
            'FirstName',
            fields,
            'HasOptedOutOfEmail',
            'true'
        );
        System.assertEquals(1, resultsBoolean.size(), 'Should return only contacts with HasOptedOutOfEmail = true');

        List<SObject> resultsDate = Crt_Helper_FieldUtils.lookupFieldQuery(
            'Test',
            'Contact',
            'FirstName',
            fields,
            'Birthdate',
            String.valueOf(Date.today())
        );
        System.assertEquals(1, resultsDate.size(), 'Should return only contacts with Birthdate = today');

        List<SObject> resultsFallback = Crt_Helper_FieldUtils.lookupFieldQuery(
            'mid',
            'Contact',
            'FirstName',
            fields,
            'HasOptedOutOfEmail',
            'true'
        );
        System.assertEquals(1, resultsFallback.size(), 'Should use contains fallback and include XmidY');
    }
        
}