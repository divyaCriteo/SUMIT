@isTest
public class Crt_applyCountryFromPardotTest {
	@TestSetup 
    static void testDataSetup(){
        // Get System Admin profile
        Profile objProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        
        // Insert test User
        User objUser = Crt_Test_Data_Factory.generateUser('unittestuser@criteo.com', objProfile.Id);
        objUser.IsActive = true;
        insert objUser;
        
        // Insert test Contact
        Contact objContact = Crt_Test_Data_Factory.generateContact('unittestcontact@gmail.com');
        insert objContact;
        
        
    }
    @isTest
    static void testLeadDisqualificationSync() {
        User testUser = [SELECT Id, Email, Crt_Criteo_ID__c FROM User WHERE Username = 'unittestuser@criteo.com' LIMIT 1];
        System.runAs(testUser) {
        // Insert test Lead
        Id commercialLeadRecordId = SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('CRT_RT_Lead_Commercial').getRecordTypeId();
        Lead objLead = Crt_Test_Data_Factory.generateLead(commercialLeadRecordId, 'unittestlead@gmail.com'); 
       	Test.startTest();
            insert objLead;
        Test.stopTest();
            Lead testLead = [SELECT Crt_Lead_Country__c FROM Lead WHERE Id =: objLead.Id and email = 'unittestlead@gmail.com' LIMIT 1];
            System.assertEquals('IN', testLead.Crt_Lead_Country__c);
        }
    }
}