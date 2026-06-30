// Updated as part of SF1-30138 to avoid 101-SOQL Query
@isTest
public with sharing class Crt_Helper_UserTest {

    @isTest
    static void testGetUserInfo(){
        String username = 'testing-user-does-not-exist@ahhhapopoehhghegia.com';
        User aUser = Crt_Test_Factory_User.generateSysAdminUser(username);
        insert aUser;
        system.runAs(aUser) {
        Test.startTest();
        User retrievedUser = Crt_Helper_User.getCurrentUser();
        Assert.areEqual(username, retrievedUser.Username, 'The values should match');
        Test.stopTest();
        }
    }       

    @isTest
    static void testcurrentUserInfo(){
        String username = 'testing-user-not-exist@ahhhapopoehhghegia.com';
        User aUser = Crt_Test_Factory_User.generateSysAdminUser(username);
        insert aUser;
        System.runAs(aUser) {
            Test.startTest();
            User currentUser = Crt_Helper_User.getCurrentUser();
            Assert.areEqual(username, currentUser.Username, 'The values should match');
            Test.stopTest();
        }
    }

}