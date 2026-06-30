/**
* @File Name        : Crt_RecordLookup_LWCCtrlTest.cls
* @Description      : Test class for Crt_RecordLookup_LWCCtrl
* @Author           : Kalyani Vairagade (LTIM) 
* @Last Modified By : Kalyani Vairagade
* @Last Modified On : September 17, 2025
* @Modification Log :
*==============================================================================
* Ver | Date           | Author              | Modification
*==============================================================================
* 1.0 | September 17, 2025 | Kalyani Vairagade | Initial Version
**/
@isTest
public class Crt_RecordLookup_LWCCtrlTest {
    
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
        Id commercialLeadRecordId = SObjectType.Lead.getRecordTypeInfosByDeveloperName()
            .get('CRT_RT_Lead_Commercial').getRecordTypeId();
        
        Lead objLead = Crt_Test_Data_Factory.generateLead(commercialLeadRecordId, 'unittestlead@gmail.com');
        insert objLead;
    }
    
    @IsTest
    static void searchQueryTest() {
        Test.startTest();
        // Search by string "test"
        List<Map<String, String>> results = Crt_RecordLookup_LWCCtrl.searchQuery('test');
        Test.stopTest();
        
        System.assertNotEquals(0, results.size(), 'Expected some search results for "test"');
    }
    
}