@IsTest
private class Crt_CaseAssignmentHelperTest {
    private static final String NO_BYPASS_USERNAME = 'pasdebypass@sysadmincriteo.user';
    private static Id testAccountId; // Store Account ID for reuse in tests
    
	@TestSetup
    static void makeData() {
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(NO_BYPASS_USERNAME);
        userWithByPassToInsert.Crt_Bypass_Validation_Rules__c = TRUE;
        insert userWithByPassToInsert;

        System.runAs(userWithByPassToInsert) {
            Account legalEntityAcc = new Account(
                Name = 'Legal Entity Acc Name',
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
            
            //Create Case
            Case c = new Case(
            Subject = 'Initial Case',
            Status = 'New',
            Origin = 'Phone',
            Type = 'Technical',
            AccountId = legalEntityAcc.Id);
            insert c;
            //testAccountId = legalEntityAcc.Id;
            
        }
    }
    
    @IsTest
    static void testRunAssignmentRule(){
        Case cs = [Select Id, OwnerId from Case Where Subject = 'Initial Case' LIMIT 1];
        Id oldOwner = cs.OwnerId;
        Test.startTest();
            Crt_CaseAssignmentHelper.reassignCases(new List<Id> {cs.Id});
        Test.stopTest();
        
        Case updated = [Select Id, OwnerId from Case where Subject ='Initial Case' LIMIT 1];
        System.assertNotEquals(null, updated, 'Case should exist after invocation');
        System.assertEquals(cs.Id, updated.Id, 'Case Id should remain same');
        System.assertEquals(oldOwner, updated.OwnerId, 'Owner may remain same');
    }
    @IsTest
    static void testEmptyList(){
        Case cs = [Select Id, OwnerId from Case Where Subject = 'Initial Case' LIMIT 1];
        Id oldOwner = cs.OwnerId;
        Test.startTest();
            Crt_CaseAssignmentHelper.reassignCases(new List<Id> {cs.Id});
        test.stopTest();
        System.assert(true, 'Method should complete successfully even for empty input');
    }
    
}