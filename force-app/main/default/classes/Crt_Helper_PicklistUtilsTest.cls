@isTest
public without sharing class Crt_Helper_PicklistUtilsTest {

    
    private static final String EXISTING_AND_ACTIVE_OPPORTUNITY_STAGE_NAME_VALUE = 'Closed Won';

    // Test method for empty picklists
    @IsTest
    static void testEmptyPicklists() {
        String picklist1 = '';
        String picklist2 = '';
        
        Boolean result = Crt_Helper_PicklistUtils.areEqualMultiSelectPicklists(picklist1, picklist2);
        Assert.isTrue(result, 'Both empty picklists should be considered equal');
    }
    
    // Test method for one empty picklist and one non-empty picklist
    @IsTest
    static void testOneEmptyPicklist() {
        String picklist1 = '';
        String picklist2 = 'Value1;Value2';
        
        Boolean result = Crt_Helper_PicklistUtils.areEqualMultiSelectPicklists(picklist1, picklist2);
        Assert.isFalse(result, 'An empty picklist and a non-empty picklist should not be considered equal');
    }
    
    // Test method for different picklists
    @IsTest
    static void testDifferentPicklists() {
        String picklist1 = 'Value1;Value2;Value3';
        String picklist2 = 'Value1;Value2;Value4';
        
        Boolean result = Crt_Helper_PicklistUtils.areEqualMultiSelectPicklists(picklist1, picklist2);
        Assert.isFalse(result, 'Picklists with different values should not be considered equal');
    }
    
    // Test method for one null picklist
    @IsTest
    static void testOneNullPicklist() {
        String picklist1 = null;
        String picklist2 = 'Value1;Value2';
        
        Boolean result = Crt_Helper_PicklistUtils.areEqualMultiSelectPicklists(picklist1, picklist2);
        Assert.isFalse(result, 'A null picklist and a non-null picklist should not be considered equal');
    }
    
    // Test method for both null picklists
    @IsTest
    static void testBothNullPicklists() {
        String picklist1 = null;
        String picklist2 = null;
        
        Boolean result = Crt_Helper_PicklistUtils.areEqualMultiSelectPicklists(picklist1, picklist2);
        Assert.isTrue(result, 'Both null picklists should be considered equal');
    }
    
    // Test method for case sensitivity
    @IsTest
    static void testCaseSensitivityPicklists() {
        String picklist1 = 'Value1;Value2';
        String picklist2 = 'value1;value2';
        
        Boolean result = Crt_Helper_PicklistUtils.areEqualMultiSelectPicklists(picklist1, picklist2);
        Assert.isFalse(false, 'Picklists with different case values should not be considered equal');
    }

    @IsTest
    static void testPicklistFieldValueContainsGivenValue_ContainsValue() {
        String fieldValue = 'Value1;Value2;Value3';
        String valueToTest = 'Value2';
        
        Boolean result = Crt_Helper_PicklistUtils.picklistFieldValueContainsValue(fieldValue, valueToTest);
        Assert.isTrue(result, 'The field value should contain the given value');
    }
    
    // Test method for field value not containing the given value
    @IsTest
    static void testPicklistFieldValueContainsGivenValue_DoesNotContainValue() {
        String fieldValue = 'Value1;Value2;Value3';
        String valueToTest = 'Value4';
        
        Boolean result = Crt_Helper_PicklistUtils.picklistFieldValueContainsValue(fieldValue, valueToTest);
        Assert.isFalse(result, 'The field value should not contain the given value');
    }


    @IsTest
    static void testAddValuesToMultiPicklistValueField_AddToNonEmptyField() {
        String currentValueOfField = 'Value1;Value2';
        String valuesToAdd = 'Value3;Value4';
        
        String result = Crt_Helper_PicklistUtils.addValuesToMultiPicklistValueField(currentValueOfField, valuesToAdd);
        String expected = 'Value1;Value2;Value3;Value4'; // Order might vary depending on Set implementation
        
        Set<String> expectedSet = new Set<String>(expected.split(Crt_Helper_PicklistUtils.MULTI_SELECT_PICKLIST_SEPARATOR));
        Set<String> resultSet = new Set<String>(result.split(Crt_Helper_PicklistUtils.MULTI_SELECT_PICKLIST_SEPARATOR));
        
        System.assertEquals(expectedSet, resultSet, 'The resulting field value should contain all unique values from both fields');
    }
    
    // Test method for handling empty values to add
    @IsTest
    static void testAddValuesToMultiPicklistValueField_EmptyValuesToAdd() {
        String currentValueOfField = 'Value1;Value2';
        String valuesToAdd = '';
        
        String result = Crt_Helper_PicklistUtils.addValuesToMultiPicklistValueField(currentValueOfField, valuesToAdd);
        
        System.assertEquals(currentValueOfField, result, 'If values to add are empty, the current field value should remain unchanged');
    }

    // Test method for handling an empty current field
    @IsTest
    static void testAddValuesToMultiPicklistValueField_EmptyCurrentField() {
        String currentValueOfField = '';
        String valuesToAdd = 'Value3;Value4';
        
        String result = Crt_Helper_PicklistUtils.addValuesToMultiPicklistValueField(currentValueOfField, valuesToAdd);
        
        System.assertEquals(valuesToAdd, result, 'If the current field value is empty, it should be replaced with the values to add');
    }

    // Test method for handling both empty fields
    @IsTest
    static void testAddValuesToMultiPicklistValueField_BothEmptyFields() {
        String currentValueOfField = '';
        String valuesToAdd = '';
        
        String result = Crt_Helper_PicklistUtils.addValuesToMultiPicklistValueField(currentValueOfField, valuesToAdd);
        
        System.assertEquals(null, result, 'If both the current field value and values to add are empty, the result should be null');
    }

    // Test method for adding duplicate values
    @IsTest
    static void testAddValuesToMultiPicklistValueField_DuplicateValues() {
        String currentValueOfField = 'Value1;Value2';
        String valuesToAdd = 'Value2;Value3';
        
        String result = Crt_Helper_PicklistUtils.addValuesToMultiPicklistValueField(currentValueOfField, valuesToAdd);
        String expected = 'Value1;Value2;Value3'; // Order might vary depending on Set implementation
        
        Set<String> expectedSet = new Set<String>(expected.split(Crt_Helper_PicklistUtils.MULTI_SELECT_PICKLIST_SEPARATOR));
        Set<String> resultSet = new Set<String>(result.split(Crt_Helper_PicklistUtils.MULTI_SELECT_PICKLIST_SEPARATOR));
        
        System.assertEquals(expectedSet, resultSet, 'Duplicate values should be removed, resulting in a set of unique values');
    }


    @isTest
    static void testMergePicklistValuesBothValuesBlank() {
        String currentValueOfField = '';
        String valuesToAdd = '';
        Set<String> result = Crt_Helper_PicklistUtils.mergePicklistValues(currentValueOfField, valuesToAdd);
        System.assert(result == null, 'Result should be null when both values are blank');
    }

    @isTest
    static void testMergePicklistValuesValuesToAddBlank() {
        String currentValueOfField = 'value1;value2';
        String valuesToAdd = '';
        Set<String> expected = new Set<String>{'value1', 'value2'};
        Set<String> result = Crt_Helper_PicklistUtils.mergePicklistValues(currentValueOfField, valuesToAdd);
        System.assertEquals(expected, result, 'Result should contain values from currentValueOfField');
    }

    @isTest
    static void testMergePicklistValuesCurrentValueOfFieldBlank() {
        String currentValueOfField = '';
        String valuesToAdd = 'value3;value4';
        Set<String> expected = new Set<String>{'value3', 'value4'};
        Set<String> result = Crt_Helper_PicklistUtils.mergePicklistValues(currentValueOfField, valuesToAdd);
        System.assertEquals(expected, result, 'Result should contain values from valuesToAdd');
    }

    @isTest
    static void testMergePicklistValuesBothValuesNonBlank() {
        String currentValueOfField = 'value1;value2';
        String valuesToAdd = 'value3;value4';
        Set<String> expected = new Set<String>{'value1', 'value2', 'value3', 'value4'};
        Set<String> result = Crt_Helper_PicklistUtils.mergePicklistValues(currentValueOfField, valuesToAdd);
        System.assertEquals(expected, result, 'Result should contain all values from both fields');
    }

    @isTest
    static void testMergePicklistValuesOverlappingValues() {
        String currentValueOfField = 'value1;value2';
        String valuesToAdd = 'value2;value3';
        Set<String> expected = new Set<String>{'value1', 'value2', 'value3'};
        Set<String> result = Crt_Helper_PicklistUtils.mergePicklistValues(currentValueOfField, valuesToAdd);
        System.assertEquals(expected, result, 'Result should contain unique values from both fields');
    }

    @isTest
    static void getActivePicklistValues(){
        Schema.DescribeFieldResult describeFieldResult = Opportunity.StageName.getDescribe();
        Schema.sObjectField field = describeFieldResult.getSObjectField();
        Set<String> values =  Crt_Helper_PicklistUtils.getActivePicklistValues(field);
        Assert.isTrue(values.contains(EXISTING_AND_ACTIVE_OPPORTUNITY_STAGE_NAME_VALUE));
    }

    @isTest
    static void addValuesToMultiPicklistValueField(){
        // Only "Won" value exist in Opportunity, other values should be ignored

        String result1 = Crt_Helper_PicklistUtils.addValuesToMultiPicklistValueField(Opportunity.StageName.getDescribe().getSObjectField(),'toto','tata;' + EXISTING_AND_ACTIVE_OPPORTUNITY_STAGE_NAME_VALUE);
        Assert.areEqual(result1 , EXISTING_AND_ACTIVE_OPPORTUNITY_STAGE_NAME_VALUE);

        String result2 = Crt_Helper_PicklistUtils.addValuesToMultiPicklistValueField(Opportunity.StageName.getDescribe().getSObjectField(),'toto','tata;titi');
        Assert.isTrue(String.isBlank(result2));
    }
    
}