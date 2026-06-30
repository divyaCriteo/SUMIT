@IsTest
private class Crt_GenericRelatedListControllerTest {

    private static final String ACCOUNT_NAME = 'SYLVAIN THE ACCOUNT TO TEST';

    /**
     * Helper method to create test Accounts and Contacts
     */
    @TestSetup
    static void makeData(){
        Account legalEntity = Crt_Test_Factory_Account.generate_LegalEntityAccount();
        legalEntity.Crt_Region__c = 'EMEA';
        legalEntity.Crt_Country__c = 'FR';
        legalEntity.Name = ACCOUNT_NAME;
        insert legalEntity;
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < 2; i++) {
            contacts.add(new Contact(
                FirstName = 'ContactFirst' + i,
                LastName = 'ContactLast' + i,
                AccountId = legalEntity.Id,
                Email = i + 'test' + i + '@example' + i + '.com' // make the max not to trigger duplicate rules :-)
            ));
        }
        insert contacts;
    }
    @IsTest
    static void test_ERROR_Exception() {
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        String soql = 'SELECT Id FROM A_non_Existing_Object__c LIMIT 1';
        try{
            Crt_GenericRelatedListController.GenericRelatedListResult result = Crt_GenericRelatedListController.query(testAccount.Id, soql, true, null, null, false);
        }catch(Exception e){
            Assert.isTrue(true); // succeed
            return;
        }
        Assert.isTrue(false , 'this SOQL query should raise an Exception'); // Failed
    }


    /**
     * Test method for generic query with non-sortable grid
     */
    @IsTest
    static void testQueryWithoutSorting() {

        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        String soql = 'SELECT Id, Name, CreatedBy.Name FROM Contact WHERE AccountId = :recordId';

        Test.startTest();
        Crt_GenericRelatedListController.GenericRelatedListResult result = Crt_GenericRelatedListController.query(testAccount.Id, soql, true, null, null, false);
        Test.stopTest();

        // Assertions
        Assert.areEqual(2, result.listOfRows.size(), 'Expected 2 contacts for this account');

        // Check that Name_URL column exists
        Map<String, Object> firstRow = result.listOfRows[0];
        System.assert(firstRow.containsKey(Crt_GenericRelatedListController.RECORD_URL_COLUMN_SUFFIX), 'The URL column should exist');
        System.assert(firstRow.get(Crt_GenericRelatedListController.RECORD_URL_COLUMN_SUFFIX).toString().startsWith('/'), 'URL should start with /');
    }

    /**
     * Test method for sortable grid
     */
    @IsTest
    static void testQueryWithSorting() {

        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        String soql = 'SELECT Id, Name FROM Contact WHERE AccountId = :recordId ORDER BY ' +
                      Crt_GenericRelatedListController.ORDER_BY_COLUMN_PLACEHOLDER + ' ' +
                      Crt_GenericRelatedListController.ORDER_BY_DIRECTION_PLACEHOLDER;

        Test.startTest();
        Crt_GenericRelatedListController.GenericRelatedListResult result =
            Crt_GenericRelatedListController.query(testAccount.Id, soql, true, 'Name', 'ASC', false);
        Test.stopTest();

        // Assertions
        System.assertNotEquals(0, result.listOfRows.size(), 'Expected rows returned');
        System.assert(result.columns[0].sortable, 'Columns should be sortable');
    }

    /**
     * Test handling of empty result
     */
    @IsTest
    static void testQueryEmptyResult() {
        
        Account uselessAccountJustToHaveAnID = [SELECT Id FROM Account LIMIT 1];
        String soql = 'SELECT Id, Name FROM Contact WHERE Name = \'NonExistingContact\'';
        Test.startTest();
        Crt_GenericRelatedListController.GenericRelatedListResult result = Crt_GenericRelatedListController.query(uselessAccountJustToHaveAnID.Id, soql, true, null, null, false);
        Test.stopTest();

        Assert.isNotNull(result, 'Expecting the result to be not null');
        Assert.isTrue(Crt_Helper_CommonUtils.isEmptyList(result.listOfRows), 'Expecting rows to be empty');
        Assert.isTrue(Crt_Helper_CommonUtils.isEmptyList(result.columns), 'Expecting columns to be empty');
    }

    
    @IsTest
    static void testReverseComputeColumnNameToFieldName_URL() {
        String columnName = 'Account' + Crt_GenericRelatedListController.SEPARATOR_REPLACEMENT_IN_COLUMN_NAMES + Crt_GenericRelatedListController.RECORD_URL_COLUMN_SUFFIX;
        String fieldName = Crt_GenericRelatedListController.reverseComputeColumnNameToFieldName(columnName);
        System.assertEquals('Account.Name', fieldName);
    }

    @IsTest
    static void testReverseComputeColumnNameToFieldName_RandomField() {
        String columnName = 'Account' + Crt_GenericRelatedListController.SEPARATOR_REPLACEMENT_IN_COLUMN_NAMES + 'Super_Field__c';
        String fieldName = Crt_GenericRelatedListController.reverseComputeColumnNameToFieldName(columnName);
        System.assertEquals('Account.Super_Field__c', fieldName);
    }

    /**
     * Test utility: getColumnTypeFromFieldType
     */
    @IsTest
    static void testGetColumnTypeFromFieldType() {
        System.assertEquals('text', Crt_GenericRelatedListController.getColumnTypeFromFieldType('string'));
        System.assertEquals('number', Crt_GenericRelatedListController.getColumnTypeFromFieldType('double'));
        System.assertEquals('boolean', Crt_GenericRelatedListController.getColumnTypeFromFieldType('boolean'));
        System.assertEquals('date-local', Crt_GenericRelatedListController.getColumnTypeFromFieldType('date'));
        System.assertEquals('text', Crt_GenericRelatedListController.getColumnTypeFromFieldType(null));
    }
}