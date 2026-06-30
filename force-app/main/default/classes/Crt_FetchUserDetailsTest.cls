/**
* @description       : Test class for Crt_fetchUserDetails class
* @author            : Priyanka Gupta(LTI)
* @group             : 
* Test Class         : Crt_FetchUserDetailsTest
* @last modified on  : 20-06-2025
* @last modified by  :
* Modifications Log
* Ver   Date         Author                            Modification
**/
@isTest
private class Crt_FetchUserDetailsTest {
    
    @testSetup
    static void setupTestData() {
        // Create users with different job functions
        List<User> testUsers = new List<User>();
        
        testUsers.add(new User(
            FirstName = 'Test',
            LastName = 'User' + 'Sales',
            Alias = 'tusr' ,
            Email = 'testuser_' +  '@example.com',
            Username = 'testuser_'  + '@example.com.' + System.currentTimeMillis(),
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Criteo Sales' LIMIT 1].Id,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            Crt_Job_Function__c = 'Sales',
            Crt_Job_Function_Group__c = 'Sales User'
        ));
        
        
        insert testUsers;
        
    }
    @isTest
    static void testGetSalesUsers() {
        // Prepare input and output maps
        Map<String, Object> inputMap = new Map<String, Object>();
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> optionsMap = new Map<String, Object>();
        
        Map<String, Object> args =new Map<String,Object>();
		args.put('input', inputMap); 
        args.put('output', outputMap); 
        args.put('options', optionsMap); 
        
        Test.startTest();
            Crt_FetchUserDetails fetchUser = new Crt_FetchUserDetails();
            fetchUser.call('getSalesUsers',args);
        Test.stopTest();
        System.assert(outputMap.containsKey('SalesUsers'), 'Output should contain SalesUsers key'); 
    }
}