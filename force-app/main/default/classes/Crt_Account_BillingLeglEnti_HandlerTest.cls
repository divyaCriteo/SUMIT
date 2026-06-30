/**
 * @description       : 
 * @author            : mcave
 * @group             : 
 * @last modified on  : 10-13-2025
 * @last modified by  : LTI
**/
@isTest
public class Crt_Account_BillingLeglEnti_HandlerTest {
    private static final Id LEGAL_ENTITY_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Crt_Helper_Account.RECTYPE_ACCLEGALENTITY).getRecordTypeId(); 
    private static final String NO_BYPASS_USERNAME = 'pasdebypass@sysadmincriteo.user';
    private static final String TEST_DUNS_NUMBER = '281729397';
    private static Id testAccountId; // Store Account ID for reuse in tests
    
     // Sets up test data for Accounts
    
    // Sets up test data for Accounts
    @TestSetup
    static void makeData() {
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(NO_BYPASS_USERNAME);
        userWithByPassToInsert.Crt_Bypass_Validation_Rules__c = TRUE;
        insert userWithByPassToInsert;

        System.runAs(userWithByPassToInsert) {
            Account legalEntityAcc = new Account(
                RecordTypeId = LEGAL_ENTITY_RECORDTYPEID,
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
            testAccountId = legalEntityAcc.Id;
        }
    }
    private static Id getTestAccountId() {
        return testAccountId;
    }
    
    @isTest
    static void testAfterUpdate() {        
       // System.runAs(userWithByPassToInsert) {
          //  Account acc = createTestAccounts();
            Account a =[Select Id, Crt_DUNS_Number__c from Account Limit 1];
            // Change some data for update operation
            Test.startTest();
            a.Crt_DUNS_Number__c = '987654321';
            update a;
            Test.stopTest();
            
            Account resultObj = [
                SELECT Id, Crt_DUNS_Number__c 
                FROM Account 
                WHERE Id = :a.Id 
                LIMIT 1
            ];
            Assert.areEqual('987654321', resultObj.Crt_DUNS_Number__c, 'Duns number is updated');
        }
    //}
    
    @isTest
    static void testAfterDelete() {
            Account acc =[Select Id, Crt_DUNS_Number__c from Account where Name ='Legal Entity Acc Name' Limit 1];
            // Fetch Cases and Entitlements
            List<Case> cases = [SELECT Id FROM Case WHERE AccountId = :acc.Id];
            List<Entitlement> entitlements = [SELECT Id FROM Entitlement WHERE AccountId = :acc.Id];
            Test.startTest();
        if(!entitlements.isEmpty()){
            Database.DeleteResult[] entResults = Database.delete(entitlements, false);
            for(Database.DeleteResult dr : entResults){
                System.assert(dr.isSuccess(), 'Entitlement delete failed: '+ (dr.getErrors().isEmpty() ? '' : dr.getErrors()[0].getMessage()));
            }
            Database.emptyRecycleBin(entitlements);
        }
            
        
        if (!cases.isEmpty()) {
            Database.DeleteResult[] caseResult = Database.delete(cases, false);
            for(Database.DeleteResult dr : caseResult){
                System.assert(dr.isSuccess(), 'Case delete failed: '+ (dr.getErrors().isEmpty() ? '' : dr.getErrors()[0].getMessage()));
            }
            Database.emptyRecycleBin(cases);
        }
            
        Database.DeleteResult[] accResults = Database.delete(new List<SObject>{acc}, false)	;
        for(Database.DeleteResult dr : accResults){
            System.assert(dr.isSuccess(), 'Account delete failed: ' + (dr.getErrors().isEmpty() ? '' : dr.getErrors()[0].getMessage()));
        }
        Test.stopTest();
            Account[] accs = [SELECT Id FROM Account WHERE Id = :acc.Id];
            System.assertEquals(0, accs.size(), 'Account should be deleted');
        }
}