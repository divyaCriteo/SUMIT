/**
 * @description       : Test Class for Crt_ConfigureAudience_LWCCtrl 
 * @author            : Dipayan Chowdhury(LTIM)
 * @group             : 
 * @last modified on  : 21-08-2025
 * @last modified by  : Dipayan Chowdhury(LTIM)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   21-08-2025   Dipayan Chowdhury(LTIM)		   Initial Version
**/
@isTest
private class Crt_ConfigureAudience_LWCCtrl_Test {

    @isTest
    static void testGetOLIAudienceTypeValues() {
        Test.startTest();

        Map<String, String> picklistValues = Crt_ConfigureAudience_LWCCtrl.getOLIAudienceTypeValues();

        Test.stopTest();

        
        System.assertNotEquals(null, picklistValues, 'The picklist values map should not be null.');
        
        System.assert(picklistValues.size() > 0, 'The picklist values map should not be empty.');

        
    }

    /**
     * @description Test method to verify the generic getPicklistValues method
     * with valid parameters.
     */
    @isTest
    static void testGetPicklistValues_ValidParameters() {
        Test.startTest();

        Map<String, String> picklistValues = Crt_ConfigureAudience_LWCCtrl.getPicklistValues('Account', 'Industry');

        Test.stopTest();
        System.assertNotEquals(null, picklistValues, 'The picklist values map should not be null for valid parameters.');
        
        System.assert(picklistValues.size() > 0, 'The picklist values map should not be empty for a valid field.');
    }

    /**
     * @description Test method to verify the generic getPicklistValues method
     * with invalid field name parameters.
     */
    @isTest
    static void testGetPicklistValues_InvalidField() {
        Test.startTest();

        Map<String, String> picklistValues = Crt_ConfigureAudience_LWCCtrl.getPicklistValues('OpportunityLineItem', 'NonExistentField__c');

        Test.stopTest();

        System.assertNotEquals(null, picklistValues, 'The picklist values map should not be null for an invalid field.');
        System.assertEquals(0, picklistValues.size(), 'The map should be empty for a non-existent field.');
    }
}