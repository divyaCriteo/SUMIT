/**
 * @description       : This class is used to test and cover Crt_UpdateManagingAgencyRelationship class 
 * @author            : Dipayan Chowdhury(LTIM)
 * @group             : 
 * @last modified on  : 08-08-2025
 * @last modified by  : 
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   08-08-2025   Dipayan Chowdhury(LTIM)		   Initial Version
**/
@isTest
public class Crt_UpdateManagingAgency_Test {
    private static final String NO_BYPASS_USERNAME = 'pasdebypass@sysadmincriteo.user';
    private static final String ACCOUNTRTDIRECTSERVICE = 'Crt_RT_Account_Direct_Service_Account';
    private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTSERVICE).getRecordTypeId();
    private static final String ACCOUNTRTDIRECTOPERATION = 'Crt_RT_Account_Direct_Operation_Account';
    private static final Id OPERATIONACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTOPERATION).getRecordTypeId();

    
    private static Account testAccountL1;
    private static Account testAccountL2;
    private static Account directAccountL1;
    private static Account directAccountL2;
    private static Account testServiceAccount;
    private static Account testServiceAccount2;
    private static Account testServiceAccount3;

    @TestSetup
    static void makeData(){
        Id indirectOperationRtId = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
        Id directOperationRtId = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
        Id legalEntityRecordTypeId = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Billing_Account_Legal_Entity').getRecordTypeId();
        Id indirectServiceRtId = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Service_Account').getRecordTypeId();
        Id directServiceRtId = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Service_Account').getRecordTypeId();

        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(NO_BYPASS_USERNAME);
        userWithByPassToInsert.Crt_Bypass_Validation_Rules__c = TRUE;
        insert userWithByPassToInsert;

        System.runAs(userWithByPassToInsert){
            
            testAccountL1 = new Account( 
                RecordTypeId = indirectOperationRtId,
                Crt_Client_Name__c='TestAccountL1 Agency',
                Crt_Platform__c = 'Multiplatform',
                Crt_Client_Type__c = 'Agency',
                Crt_Client_Sub_type__c = 'HoldCo’s',
                Crt_Client_Status__c = 'New',
                Website = 'www.test.com',
                Crt_Sector__c = '1',
                Crt_Vertical__c = '200009',
                Crt_Sub_Vertical__c = '159',
                Crt_Region__c = 'APAC',
                Crt_Country__c = 'IN',
                Crt_Account_Level__c = 'L1'
            );
            insert testAccountL1;
            
            testAccountL2 = new Account(
                RecordTypeId = indirectOperationRtId,
                Crt_Client_Name__c='TestAccountL2 Agency',
                Crt_Platform__c = 'Multiplatform',
                Crt_Client_Type__c = 'Agency',
                Crt_Client_Sub_type__c = 'HoldCo’s',
                Crt_Client_Status__c = 'New',
                Website = 'www.test2.com',
                Crt_Sector__c = '1',
                Crt_Vertical__c = '200009',
                Crt_Sub_Vertical__c = '159',
                Crt_Region__c = 'APAC',
                Crt_Country__c = 'IN',
                Crt_Account_Level__c = 'L1'
            );
            insert testAccountL2;
            
            directAccountL1 = new Account( 
                RecordTypeId = directOperationRtId,
                Crt_Client_Name__c='DirectAccountL1 Agency',
                Crt_Platform__c = 'CGrowth',
                Crt_Client_Type__c = 'Retailer',
                Crt_Client_Sub_type__c = 'Retailer',
                Crt_Client_Status__c = 'New',
                Website = 'www.test.com',
                Crt_Sector__c = '1',
                Crt_Vertical__c = '200009',
                Crt_Sub_Vertical__c = '159',
                Crt_Region__c = 'APAC',
                Crt_Country__c = 'IN',
                Crt_Account_Level__c = 'L1'
            );
            insert directAccountL1;
            
            directAccountL2 = new Account(
                RecordTypeId = directOperationRtId,
                Crt_Client_Name__c='DirectAccountL2 Agency',
                Crt_Platform__c = 'CGrowth',
                Crt_Client_Type__c = 'Retailer',
                Crt_Client_Sub_type__c = 'Retailer',
                Crt_Client_Status__c = 'New',
                Website = 'www.test1.com',
                Crt_Sector__c = '1',
                Crt_Vertical__c = '200009',
                Crt_Sub_Vertical__c = '159',
                Crt_Region__c = 'APAC',
                Crt_Country__c = 'IN',
                Crt_Account_Level__c = 'L1'
            );
            insert directAccountL2;

            
            testServiceAccount = new Account(RecordTypeId = DIRECTSERVICEACCOUNT,
                Name = 'Service Account',
                Crt_Client_Name__c='TestAccount',
                Crt_Client_Type__c = 'Advertiser',
                Crt_Client_Sub_type__c = 'Brand',
                Crt_Client_Status__c = 'New',
                Website = 'www.test.com',
                Crt_Sector__c = '1',
                Crt_Vertical__c = '200009',
                Crt_Sub_Vertical__c = '159',
                Crt_Region__c = 'APAC',
                Crt_Country__c = 'IN',
                Crt_Platform__c = 'Cmax',
                Crt_Platform_ID__c = '378542025156714496',
                Crt_Managed_Agency__c=testAccountL2.Id,
                ParentId = directAccountL1.Id);
            insert testServiceAccount;

            
            testServiceAccount2 = new Account(RecordTypeId = DIRECTSERVICEACCOUNT,
                Name = 'Service Account2',
                Crt_Client_Name__c='TestAccount2',
                Crt_Client_Type__c = 'Advertiser',
                Crt_Client_Sub_type__c = 'Brand',
                Crt_Client_Status__c = 'New',
                Website = 'www.test.com',
                Crt_Sector__c = '1',
                Crt_Vertical__c = '200009',
                Crt_Sub_Vertical__c = '159',
                Crt_Region__c = 'APAC',
                Crt_Country__c = 'IN',
                Crt_Platform__c = 'Cmax',
                Crt_Platform_ID__c = '378542025556714496',
                Crt_Managed_Agency__c=testAccountL2.Id,
                ParentId = directAccountL1.Id);
            insert testServiceAccount2;
            
            
            testServiceAccount3 = new Account(RecordTypeId = DIRECTSERVICEACCOUNT,
                Name = 'Service Account3',
                Crt_Client_Name__c='TestAccount3',
                Crt_Client_Type__c = 'Advertiser',
                Crt_Client_Sub_type__c = 'Brand',
                Crt_Client_Status__c = 'New',
                Website = 'www.test4.com',
                Crt_Sector__c = '1',
                Crt_Vertical__c = '200009',
                Crt_Sub_Vertical__c = '159',
                Crt_Region__c = 'APAC',
                Crt_Country__c = 'IN',
                Crt_Platform__c = 'Cmax',
                Crt_Platform_ID__c = '378542028556714496',
                Crt_Managed_Agency__c=testAccountL1.Id,
                ParentId = directAccountL1.Id);
            insert testServiceAccount3;


            List<Crt_Account_Relationship__c> relationships = new List<Crt_Account_Relationship__c>();

            
            relationships.add(new Crt_Account_Relationship__c(
                Crt_From_Account__c = directAccountL1.Id,
                Crt_To_Account__c = testAccountL2.Id,
                Crt_Relation_Type__c = 'Managed by',
                Crt_Relation_Status__c = 'Active',
                Crt_Start_Date__c = Date.today().addDays(-60)
            ));

            
            relationships.add(new Crt_Account_Relationship__c(
                Crt_From_Account__c = directAccountL1.Id,
                Crt_To_Account__c = testAccountL1.Id,
                Crt_Relation_Type__c = 'Managed by',
                Crt_Relation_Status__c = 'Active',
                Crt_Start_Date__c = Date.today().addDays(-90)
            ));
            insert relationships;
        }
    }

    //---------------------------------------------------------------------------------------------------

    @isTest
    static void testUpdateManagingAgencyDirect() {
                Test.startTest();
        Account opAcc = [SELECT Id, Name FROM ACCOUNT WHERE Crt_Client_Name__c='DirectAccountL1 Agency'];
        Account serAcc1 = [SELECT Id, Name FROM ACCOUNT WHERE Crt_Client_Name__c='TestAccount'];
        Account serAcc2 = [SELECT Id, Name FROM ACCOUNT WHERE Crt_Client_Name__c='TestAccount2'];
        Account serAcc3 = [SELECT Id, Name, Crt_Managed_Agency__c FROM ACCOUNT WHERE Crt_Client_Name__c='TestAccount3'];
        
        
        Crt_Account_Relationship__c relToTerminate = [
            SELECT Id, Crt_From_Account__c, Crt_To_Account__c, Crt_Relation_Status__c
            FROM Crt_Account_Relationship__c
            WHERE Crt_From_Account__c = :opAcc.Id AND Crt_To_Account__c = :serAcc3.Crt_Managed_Agency__c
            AND Crt_Relation_Type__c = 'Managed by' AND Crt_Relation_Status__c = 'Active'
            LIMIT 1
        ];

        Map<String,Object> inputMap = new Map<String,Object>();
        Map<String,Object> outputtMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();

        inputMap.put('accId', opAcc.Id); 
        inputMap.put('selectedAccountIds ', new List<String>{serAcc1.Id, serAcc2.Id});
        inputMap.put('EffectiveStartDate', Date.today()); 
        inputMap.put('AccountType', 'Direct');

        Map<String,Object> args = new Map<String,Object>();
        Crt_UpdateManagingAgencyRelationship testClass=new Crt_UpdateManagingAgencyRelationship();
        args.put('input',inputMap);
        args.put('output',outputtMap);
        args.put('options',options);


        testClass.call(Crt_UpdateManagingAgencyRelationship.METHOD_UPDATE_MANAGING_AGENCY, args);
   

        Crt_Account_Relationship__c updatedRel = [
            SELECT Id, Crt_End_Date__c, Crt_Relation_Status__c
            FROM Crt_Account_Relationship__c
            WHERE Id = :relToTerminate.Id
        ];

        Account verifiedSerAcc1 = [SELECT Id, Crt_Managed_Agency__c FROM Account WHERE Crt_Client_Name__c='TestAccount'];
        Account verifiedSerAcc2 = [SELECT Id, Crt_Managed_Agency__c FROM Account WHERE Crt_Client_Name__c='TestAccount2'];
             Test.stopTest();
        System.assertEquals(null, verifiedSerAcc1.Crt_Managed_Agency__c, 'Service Account 1 should no longer have a managed agency.');
        System.assertEquals(null, verifiedSerAcc2.Crt_Managed_Agency__c, 'Service Account 2 should no longer have a managed agency.');
        
        
        Account verifiedSerAcc3 = [SELECT Id, Crt_Managed_Agency__c FROM Account WHERE Id = :serAcc3.Id];
        
    }
    
    //---------------------------------------------------------------------------------------------------

    @isTest
    static void testUpdateManagingAgency() {
           Test.startTest();
        Account opAcc = [SELECT Id, Name FROM ACCOUNT WHERE Crt_Client_Name__c='DirectAccountL1 Agency'];
        Account serAcc1 = [SELECT Id, Name FROM ACCOUNT WHERE Crt_Client_Name__c='TestAccount'];
        Account serAcc2 = [SELECT Id, Name FROM ACCOUNT WHERE Crt_Client_Name__c='TestAccount2'];
        Account serAcc3 = [SELECT Id, Name, Crt_Managed_Agency__c FROM ACCOUNT WHERE Crt_Client_Name__c='TestAccount3'];
        Account mAcc = [SELECT Id, Name FROM ACCOUNT WHERE Crt_Client_Name__c='TestAccountL1 Agency'];
        Account oldAgency = [SELECT Id, Name FROM ACCOUNT WHERE Crt_Client_Name__c='TestAccountL2 Agency']; 

        
        Crt_Account_Relationship__c relToTerminate = [
            SELECT Id, Crt_From_Account__c, Crt_To_Account__c, Crt_Relation_Status__c
            FROM Crt_Account_Relationship__c
            WHERE Crt_From_Account__c = :opAcc.Id AND Crt_To_Account__c = :mAcc.Id 
            AND Crt_Relation_Type__c = 'Managed by' AND Crt_Relation_Status__c = 'Active'
            LIMIT 1
        ];

        Map<String,Object> inputMap = new Map<String,Object>();
        Map<String,Object> outputtMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();

        inputMap.put('accId', opAcc.Id);
        inputMap.put('selectedAccountIds ', new List<String>{serAcc1.Id, serAcc2.Id});
        inputMap.put('EffectiveStartDate', Date.today());
        inputMap.put('AccountType', 'ManagingAgency');
        inputMap.put('ManagingAgencyId', mAcc.Id);

        Map<String,Object> args = new Map<String,Object>();
        Crt_UpdateManagingAgencyRelationship testClass=new Crt_UpdateManagingAgencyRelationship();
        args.put('input',inputMap);
        args.put('output',outputtMap);
        args.put('options',options);
        

     
        testClass.call(Crt_UpdateManagingAgencyRelationship.METHOD_UPDATE_MANAGING_AGENCY,args);
   

        Account verifiedSerAcc1 = [SELECT Id, Crt_Managed_Agency__c FROM Account WHERE Id = :serAcc1.Id];
        Account verifiedSerAcc2 = [SELECT Id, Crt_Managed_Agency__c FROM Account WHERE Id = :serAcc2.Id];
           
        System.assertEquals(mAcc.Id, verifiedSerAcc1.Crt_Managed_Agency__c, 'Service Account 1 should have the new managing agency.');
        System.assertEquals(mAcc.Id, verifiedSerAcc2.Crt_Managed_Agency__c, 'Service Account 2 should have the new managing agency.');

        
        Crt_Account_Relationship__c updatedRel = [
            SELECT Id, Crt_End_Date__c, Crt_Relation_Status__c
            FROM Crt_Account_Relationship__c
            WHERE Id = :relToTerminate.Id
        ];
        

        
        List<Crt_Account_Relationship__c> newRelations = [
            SELECT Id, Crt_From_Account__c, Crt_To_Account__c, Crt_Relation_Type__c, Crt_Start_Date__c
            FROM Crt_Account_Relationship__c
            WHERE Crt_From_Account__c = :opAcc.Id AND Crt_To_Account__c = :mAcc.Id
            AND Crt_Relation_Type__c = 'Managed by' AND Crt_Start_Date__c = :Date.today()
        ];
          Test.stopTest();
        
    }
    
    @isTest
    static void testUpdateManagingAgencyNewRelationshipCreation() {
        Test.startTest();
        Account opAcc = [SELECT Id, Name FROM ACCOUNT WHERE Crt_Client_Name__c='DirectAccountL1 Agency'];
        Account serAcc1 = [SELECT Id, Name FROM ACCOUNT WHERE Crt_Client_Name__c='TestAccount'];
        Account serAcc2 = [SELECT Id, Name FROM ACCOUNT WHERE Crt_Client_Name__c='TestAccount2'];
        Account mAcc = [SELECT Id, Name FROM ACCOUNT WHERE Crt_Client_Name__c='TestAccountL1 Agency'];

        List<Crt_Account_Relationship__c> existingRels = [
            SELECT Id
            FROM Crt_Account_Relationship__c
            WHERE Crt_To_Account__c = :mAcc.Id
            AND Crt_From_Account__c = :opAcc.Id
            AND Crt_Relation_Type__c = 'Managed by'
            AND Crt_Relation_Status__c != 'Terminated'
        ];
        if (!existingRels.isEmpty()) {
            delete existingRels;
        }

        Map<String,Object> inputMap = new Map<String,Object>();
        Map<String,Object> outputtMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();

        
        inputMap.put('accId', opAcc.Id); 
        inputMap.put('selectedAccountIds ', new List<String>{serAcc1.Id, serAcc2.Id});
        inputMap.put('EffectiveStartDate', System.today());
        inputMap.put('AccountType', 'ManagingAgency');
        inputMap.put('ManagingAgencyId', mAcc.Id); 

        Map<String,Object> args = new Map<String,Object>();
        Crt_UpdateManagingAgencyRelationship testClass=new Crt_UpdateManagingAgencyRelationship();
        args.put('input',inputMap);
        args.put('output',outputtMap);
        args.put('options',options);
        testClass.call(Crt_UpdateManagingAgencyRelationship.METHOD_UPDATE_MANAGING_AGENCY,args);


        List<Crt_Account_Relationship__c> insertedRelations = [
            SELECT Id, Crt_From_Account__c, Crt_To_Account__c, Crt_Relation_Type__c, Crt_Start_Date__c
            FROM Crt_Account_Relationship__c
            WHERE Crt_From_Account__c = :opAcc.Id
            AND Crt_To_Account__c = :mAcc.Id
            AND Crt_Relation_Type__c = 'Managed by'
            AND Crt_Start_Date__c = :System.today()
        ];
        System.assertEquals(1, insertedRelations.size(), 'A new Managed by relationship should have been inserted.');
        System.assertEquals(opAcc.Id, insertedRelations[0].Crt_From_Account__c, 'Crt_From_Account__c should be correct.');
        System.assertEquals(mAcc.Id, insertedRelations[0].Crt_To_Account__c, 'Crt_To_Account__c should be correct.');
        
        
        Account updatedSerAcc1 = [SELECT Id, Crt_Managed_Agency__c FROM Account WHERE Id = :serAcc1.Id];
                Test.stopTest();
        System.assertEquals(mAcc.Id, updatedSerAcc1.Crt_Managed_Agency__c, 'serAcc1 should be updated with new ManagingAgencyId');
    }
    
    @isTest
    static void getManagingAgencyAccountsTest(){
                Test.startTest();
        Account acc=[SELECT id, Name FROM Account WHERE Crt_Client_Name__c='DirectAccountL1 Agency'];

        List<Account> resultAccounts=Crt_UpdateManagingAgencyRelationship.getManagingAgencyAccounts(acc.Id);
        Test.stopTest();
        System.assertEquals(3, resultAccounts.size(), 'The query should return exactly 3 accounts.');
    }
}