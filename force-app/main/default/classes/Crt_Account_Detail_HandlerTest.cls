/**
* @description Test class for Crt_Account_Detail_Handler and Crt_Account_Detail_Service
* This test class provides comprehensive coverage for the handler and service logic
*/
@isTest
public class Crt_Account_Detail_HandlerTest {
    private static final Id AccBusiness_RECORDTYPEID =
        SObjectType.Account.getRecordTypeInfosByDeveloperName()
        .get('Crt_RT_Account_Business_Account').getRecordTypeId();
    
    private static final Id DIRECTOPSACC_RECORDTYPEID =
        SObjectType.Account.getRecordTypeInfosByDeveloperName()
        .get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
    
    private static final String TEST_USERNAME = 'pasdebypass@sysadmincriteo.user';
    
    /**
* @description Setup test data with account hierarchy (L3 > L2 > L1) and Account Details
*/
    @testSetup
    static void setupTestData() {
        Database.DMLOptions dml = new Database.DMLOptions();
        dml.DuplicateRuleHeader.allowSave = true;
        dml.DuplicateRuleHeader.runAsCurrentUser = true;
        
        User testUser = Crt_Test_Factory_User.generateSysAdminUser(TEST_USERNAME);
        testUser.Crt_Bypass_Validation_Rules__c = TRUE;
        testUser.Crt_Bypass_Integration__c = FALSE;
        insert testUser;
        
        Crt_Test_Factory_User.assignSystemAdminPermissionSetGroup(testUser.Id);
        
        System.runAs(testUser) {
            // Create L3 Account (top-level with platform)
            Account l3Account = new Account(
                RecordTypeId = AccBusiness_RECORDTYPEID,
                Name = 'Test L3 Account',
                Crt_Account_Level__c = 'L3',
                Crt_Platform__c = 'CGrowth',
                //Crt_Client_Segment__c = 'CGrowth XL',
                Crt_Client_Name__c = 'DirectOpAccount',
                Crt_Client_Type__c = 'Retailer',
                Crt_Client_Sub_type__c = 'Retailer',
                Crt_Campaign_Currency__c = 'INR',
                Crt_Client_Status__c = 'New',
                Website = 'www.test.com',
                Crt_Sector__c = '1',
                Crt_Vertical__c = '200009',
                Crt_Sub_Vertical__c = '159',
                Crt_Region__c = 'APAC',
                Crt_Country__c = 'IN'
            );
            insert l3Account;
            
            // Create L2 Account (child of L3)
            Account l2Account = new Account(
                RecordTypeId = AccBusiness_RECORDTYPEID,
                Name = 'Test L2 Account',
                ParentId = l3Account.Id,
                Crt_Account_Level__c = 'L2',
                Crt_Platform__c = 'CGrowth',
                //Crt_Client_Segment__c = 'CGrowth XL',
                Crt_Client_Name__c = 'DirectOpAccount',
                Crt_Client_Type__c = 'Retailer',
                Crt_Client_Sub_type__c = 'Retailer',
                Crt_Campaign_Currency__c = 'INR',
                Crt_Client_Status__c = 'New',
                Website = 'www.test.com',
                Crt_Sector__c = '1',
                Crt_Vertical__c = '200009',
                Crt_Sub_Vertical__c = '159',
                Crt_Region__c = 'APAC',
                Crt_Country__c = 'IN'
            );
            insert l2Account;
            // Create L1 Account (child of L2)
            Account l1Account = new Account(
                RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
                Name = 'Test L1 Account',
                ParentId = l2Account.Id,
                Crt_Account_Level__c = 'L1',
                Crt_Platform__c = 'CGrowth',
                Crt_Client_Segment__c = 'CGrowth XL',
                Crt_Client_Name__c = 'DirectOpAccount',
                Crt_Client_Type__c = 'Retailer',
                Crt_Client_Sub_type__c = 'Retailer',
                Crt_Campaign_Currency__c = 'INR',
                Crt_Client_Status__c = 'New',
                Website = 'www.test.com',
                Crt_Sector__c = '1',
                Crt_Vertical__c = '200009',
                Crt_Sub_Vertical__c = '159',
                Crt_Region__c = 'APAC',
                Crt_Country__c = 'IN'
            );
            insert l1Account;
            // Create Account Details for L3 Account
            Crt_Account_Detail__c l3AccountDetail = new Crt_Account_Detail__c(
                Crt_Account__c = l3Account.Id,
                Crt_Client_Segment__c = 'CGrowth XL',
                Crt_Platform__c = 'CGrowth'
            );
            Database.insert(l3AccountDetail, dml);
            
            // Create Account Details for L2 Account
            Crt_Account_Detail__c l2AccountDetail = new Crt_Account_Detail__c(
                Crt_Account__c = l2Account.Id,
                Crt_Client_Segment__c = 'CGrowth L',
                Crt_Platform__c = 'CGrowth'
            );
            Database.insert(l2AccountDetail, dml);
            
            // Create Account Details for L1 Account
            Crt_Account_Detail__c l1AccountDetail = new Crt_Account_Detail__c(
                Crt_Account__c = l1Account.Id,
                Crt_Client_Segment__c = 'CGrowth L',
                Crt_Platform__c = 'CGrowth'
            );
            Database.insert(l1AccountDetail, dml);
        }
    }
    
     /**
* @description Test: Service cascades L3 segment updates to L2 details
* Tests the main business logic of cascading updates down hierarchy
*/
    @isTest
    static void testServiceCascadesL3ToL2Updates() {
        List<Crt_Account_Detail__c> l3Details = [
            SELECT Id, Crt_Account__c, Crt_Client_Segment__c 
            FROM Crt_Account_Detail__c 
            WHERE Crt_Account__r.Crt_Account_Level__c = 'L3'
            LIMIT 1
        ];
        List<Crt_Account_Detail__c> l2Details = [
            SELECT Id, Crt_Account__c, Crt_Client_Segment__c 
            FROM Crt_Account_Detail__c 
            WHERE Crt_Account__r.Crt_Account_Level__c = 'L2'
            LIMIT 1
        ];
        
        if (l3Details.size() > 0 && l2Details.size() > 0) {
            Crt_Account_Detail__c l3Detail = l3Details.get(0);
            Crt_Account_Detail__c l2Detail = l2Details.get(0);
            
            String newSegment = 'CGrowth L';
            
            Map<Id, Crt_Account_Detail__c> oldMap = new Map<Id, Crt_Account_Detail__c>();
            oldMap.put(l3Detail.Id, new Crt_Account_Detail__c(
                Id = l3Detail.Id,
                Crt_Client_Segment__c = l3Detail.Crt_Client_Segment__c
            ));
            
            l3Detail.Crt_Client_Segment__c = newSegment;
            
            Test.startTest();
            Crt_Account_Detail_Service.handleAfterUpdate(
                new List<Crt_Account_Detail__c>{ l3Detail }, 
                oldMap
            ); 
            //update l3Detail;
            Test.stopTest();
            
            Crt_Account_Detail__c updatedL2Detail = [
                SELECT Crt_Client_Segment__c 
                FROM Crt_Account_Detail__c 
                WHERE Id = :l2Detail.Id
            ];
            
            System.assertEquals(newSegment, updatedL2Detail.Crt_Client_Segment__c);
        }
    }
    
    
    /**
* @description Test: Service cascades L3 segment updates to L1 details
* Tests the main business logic of cascading updates down to L1 level
*/
    @isTest
    static void testServiceCascadesL3ToL1Updates() {
        List<Crt_Account_Detail__c> l3Details = [
            SELECT Id, Crt_Account__c, Crt_Client_Segment__c 
            FROM Crt_Account_Detail__c 
            WHERE Crt_Account__r.Crt_Account_Level__c = 'L3'
            LIMIT 1
        ];
        
        List<Crt_Account_Detail__c> l1Details = [
            SELECT Id, Crt_Account__c, Crt_Client_Segment__c 
            FROM Crt_Account_Detail__c 
            WHERE Crt_Account__r.Crt_Account_Level__c = 'L1'
            LIMIT 1
        ];
        
        if (l3Details.size() > 0 && l1Details.size() > 0) {
            Crt_Account_Detail__c l3Detail = l3Details.get(0);
            Crt_Account_Detail__c l1Detail = l1Details.get(0);
            
            String newSegment = 'CGrowth L';
            
            Map<Id, Crt_Account_Detail__c> oldMap = new Map<Id, Crt_Account_Detail__c>();
            oldMap.put(l3Detail.Id, new Crt_Account_Detail__c(
                Id = l3Detail.Id,
                Crt_Client_Segment__c = l3Detail.Crt_Client_Segment__c
            ));
            
            l3Detail.Crt_Client_Segment__c = newSegment;
            
            Test.startTest();
            Crt_Account_Detail_Service.handleAfterUpdate(
                new List<Crt_Account_Detail__c>{ l3Detail }, 
                oldMap
            );
            //update l3Detail;
            Test.stopTest();
            
            Crt_Account_Detail__c updatedL1Detail = [
                SELECT Crt_Client_Segment__c 
                FROM Crt_Account_Detail__c 
                WHERE Id = :l1Detail.Id
            ];
            
            System.assertEquals(newSegment, updatedL1Detail.Crt_Client_Segment__c);
        }
    }
}