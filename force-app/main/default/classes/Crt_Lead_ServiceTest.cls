@IsTest
private class Crt_Lead_ServiceTest {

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
        
        // Insert test Lead
        Id commercialLeadRecordId = SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('CRT_RT_Lead_Commercial').getRecordTypeId();
        Lead objLead = Crt_Test_Data_Factory.generateLead(commercialLeadRecordId, 'unittestlead@gmail.com'); 
        insert objLead;
    }

    @isTest
    static void testLeadDisqualificationSync() {
        User testUser = [SELECT Id, Email, Crt_Criteo_ID__c FROM User WHERE Username = 'unittestuser@criteo.com' LIMIT 1];
        System.runAs(testUser) {
            // Query the test lead
            Test.startTest();
            Lead testLead = [SELECT Id, Status, Crt_Lead_Sub_Status__c, Crt_ReEngagement__c, Crt_SourceMigrationID__c, Crt_Product_Interest__c FROM Lead WHERE email = 'unittestlead@gmail.com' LIMIT 1];
            testLead.status = 'Disqualified';
            testLead.Crt_Lead_Sub_Status__c = 'Bad fit';
            testLead.Crt_ReEngagement__c = 'Marketing re-engagement';
            testLead.Crt_SourceMigrationID__c = 'SF1234';
            testLead.Crt_MigrationPhase__c = 'Lead transfer SF0-SF1';
            testLead.Crt_Product_Interest__c = 'Retail Media';
            update testLead;
            Test.stopTest();
            List<Crt_Downstream_Request__c> downstreamRequests = [
                SELECT Id, Crt_Type__c, Crt_Lead__c, Crt_Object__c, Crt_Operation__c, Crt_Status__c
                FROM Crt_Downstream_Request__c 
                WHERE Crt_Lead__c = :testLead.Id
            ];
            System.assert(downstreamRequests.size() > 0, 'At least one downstream request should be created for disqualified lead');
        }
    }
}