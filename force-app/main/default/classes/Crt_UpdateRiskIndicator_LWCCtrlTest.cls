/**
 * @description       : Test Class for Crt_UpdateRiskIndicator_LWCCtrl
 * @author            : LTIMindtree
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
 * Modifications Log
 * Ver   Date         Author       Modification
 * 1.0  
 * 
**/
@isTest
public class Crt_UpdateRiskIndicator_LWCCtrlTest {
	private static final Id LEGALENTITY_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Crt_Helper_Account.RECTYPE_ACCLEGALENTITY).getRecordTypeId(); 
    private static final String NO_BYPASS_USERNAME = 'pasdebypass@sysadmincriteo.user';
    private static final String TEST_DUNS_NUMBER = '281729397';
    
    @TestSetup
    static void makeData() {
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(NO_BYPASS_USERNAME);
        userWithByPassToInsert.Crt_Bypass_Validation_Rules__c = TRUE;
        insert userWithByPassToInsert;

        System.runAs(userWithByPassToInsert) {
            Account legalEntityAcc = new Account(
                RecordTypeId = LEGALENTITY_RECORDTYPEID,
                Name = 'Legal Entity Acc Name',
                Crt_DUNS_Number__c = TEST_DUNS_NUMBER,
                Crt_Client_Name__c='Legal Entity Account2',
                Crt_Platform__c = 'CGrowth',
                Website = 'www.test.com',
                Crt_Region__c = 'AMERICAS',
                Crt_Country__c = 'CU',
                BillingStreet = 'street',
                BillingPostalCode = '500049',
                BillingState = '',
                BillingCity = 'Hyderabad',
                BillingCountry = 'Cuba',
                Crt_Integration_Status__c = Crt_Helper_Account.CONST_ACTIVE,
                ShippingStreet = 'street',
                ShippingCity = 'Hyderabad',
                ShippingPostalCode = '500049',
                ShippingCountryCode = 'IN',
                ShippingStateCode = 'AN',
                Crt_Last_Modified_Date_for_BRIM__c=System.Now()
            );
            insert legalEntityAcc;
        }
    }
    
    @IsTest
    static void testUpdateDBRiskData_Success() {
        Account testAcc = [SELECT Id, Crt_DUNS_Number__c FROM Account LIMIT 1];
		testAcc.Crt_DB_Enriched__c = false;
    	update testAcc; 
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Crt_DNB_Risk_Enrichment_WSTest.MockHttpResponseGenerator());
        Crt_UpdateRiskIndicator_LWCCtrl.WRP_ResponseData response = Crt_UpdateRiskIndicator_LWCCtrl.updateDBRiskData(testAcc.Id);
		Test.stopTest();

        System.assertEquals('OK', response.status);
        System.assertEquals('Risk indicators have been successfully updated.', response.message);

        Account updatedAcc = [SELECT Crt_Credit_Limit_Recommend_Max_Value__c FROM Account WHERE Id = :testAcc.Id];
        System.assertEquals(45000, updatedAcc.Crt_Credit_Limit_Recommend_Max_Value__c);
    }

    @IsTest
    static void testUpdateDBRiskData_Error() {
        Account testAcc = [SELECT Id, Crt_DUNS_Number__c FROM Account LIMIT 1];

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Crt_DNB_Risk_Enrichment_WSTest.MockHttpErrorResponse());
        Crt_UpdateRiskIndicator_LWCCtrl.WRP_ResponseData response = Crt_UpdateRiskIndicator_LWCCtrl.updateDBRiskData(testAcc.Id);

        Test.stopTest();

        System.assertEquals('KO', response.status);
        System.assertEquals('No record found in D&B database. Please make sure the DUNS number is valid.', response.message);
        
        Account updatedAcc = [SELECT Crt_Credit_Limit_Recommend_Max_Value__c FROM Account WHERE Id = :testAcc.Id];
        System.assertEquals(null, updatedAcc.Crt_Credit_Limit_Recommend_Max_Value__c);
    }
}