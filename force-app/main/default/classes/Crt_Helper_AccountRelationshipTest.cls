/**
 * @description       : This class is used to test and cover Crt_Helper_AccountRelationship
 * @author            : Sumit Otari(Salesforce)
 * @group             : 
 * @last modified on  : 09-01-2025
 * @last modified by  : Sumit Otari(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   09-01-2025   Sumit Otari(Salesforce)            Initial Version
 **/ 
@isTest
public class Crt_Helper_AccountRelationshipTest {
	@TestSetup
    static void makeData(){
        Id indirectAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
        Id directAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
        Id legalEntityRecordTypeId = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Billing_Account_Legal_Entity').getRecordTypeId();
         Account testAccountL1 = new Account(RecordTypeId = indirectAccount,
                                            
                                            Crt_Client_Name__c='TestAccountL1',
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
                                            Crt_Account_Level__c = 'L1');
        Insert testAccountL1;


       
        Account directAccountL1 = new Account(RecordTypeId = directAccount,
                                            
                                            
                                            Crt_Client_Name__c='DirectAccountL1',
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
                                            Crt_Account_Level__c = 'L1');
        Insert directAccountL1;
        
         Account legalEntityAcc = new Account(RecordTypeId = legalEntityRecordTypeId,
                                            Name = 'Business Test2',
                                            Crt_Client_Name__c='Legal Entity Account1',                                   
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Status__c = 'New',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'EMEA',
                                            Crt_Country__c = 'UA',
                                            Crt_SF1_GUID__c = 'LegalEntityGUID',
                                            Crt_Name_Local__c = 'Local Name',
                                            Crt_Company_VAT_Number__c = '333441',
                                            vlocity_cmt__TaxExemptionType__c = 'Non-exempt',
                                            BillingStreet = 'street',
                                            BillingPostalCode = '500049',
                                            BillingCity = 'Hyderabad',
                                            BillingCountry = 'Ukraine',
                                            Crt_SameAsBillingAddress__c = true);
        
        insert legalEntityAcc;

    }


    @IsTest
    static void insertAccountRelationshipTest(){
        Test.startTest();
        Account indirectAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='TestAccountL1' limit 1];
        Account directAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='DirectAccountL1' limit 1];

        Crt_Account_Relationship__c accRelObj = new Crt_Account_Relationship__c(
            Crt_Relation_Type__c = 'Managed by',
            Crt_From_Account__c = directAcc.Id,
            Crt_To_Account__c = indirectAcc.Id,
            Crt_Start_Date__c = Date.today().addDays(-10),
            Crt_End_Date__c = Date.today().addDays(-5)
        );

        Insert accRelObj;
        Crt_Account_Relationship__c result1 = [Select Id, Crt_Relation_Status__c From Crt_Account_Relationship__c Where Id =:accRelObj.Id]; 
        System.debug('result1--->'+result1);
        System.Assert.areEqual('Terminated',  result1.Crt_Relation_Status__c );
       


        Crt_Account_Relationship__c accRelObj2 = new Crt_Account_Relationship__c(
            Crt_Relation_Type__c = 'Managed by',
            Crt_From_Account__c = directAcc.Id,
            Crt_To_Account__c = indirectAcc.Id,
            Crt_Start_Date__c = Date.today().addDays(5),
            Crt_End_Date__c = Date.today().addDays(20)
        );

        Insert accRelObj2;
        Crt_Account_Relationship__c result2 = [Select Id, Crt_Relation_Status__c From Crt_Account_Relationship__c Where Id =:accRelObj2.Id]; 
        System.debug('result2--->'+result2);
        Test.stopTest();
       

    }

    @IsTest
    static void updateAccountRelationshipTest(){
        Test.startTest();
        Account indirectAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='TestAccountL1' limit 1];
        Account directAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='DirectAccountL1' limit 1];

        Crt_Account_Relationship__c accRelObj = new Crt_Account_Relationship__c(
            Crt_Relation_Type__c = 'Managed by',
            Crt_From_Account__c = directAcc.Id,
            Crt_To_Account__c = indirectAcc.Id,
            Crt_Start_Date__c = Date.today().addDays(-10),
            Crt_End_Date__c = Date.today().addDays(10)
        );

        Insert accRelObj;

        accRelObj.Crt_End_Date__c = Date.today().addDays(-5);
        update accRelObj;

        Crt_Account_Relationship__c result1 = [Select Id, Crt_Relation_Status__c From Crt_Account_Relationship__c Where Id =:accRelObj.Id]; 
        System.debug('result1--->'+result1);
        System.Assert.areEqual('Terminated',  result1.Crt_Relation_Status__c );

        accRelObj.Crt_End_Date__c = Date.today().addDays(5);
        update accRelObj;

        Crt_Account_Relationship__c result2 = [Select Id, Crt_Relation_Status__c From Crt_Account_Relationship__c Where Id =:accRelObj.Id]; 
        System.debug('result2--->'+result2);
        System.Assert.areEqual('Active',  result2.Crt_Relation_Status__c );
        Test.stopTest();

    }

    @IsTest
    static void copyCustATMtoFormAccountTest(){
        Test.startTest();
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Agency Manager';
        insert userWithByPassToInsert;
        
        PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];

        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        System.runAs(userWithByPassToInsert){
            Account indirectAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='TestAccountL1' limit 1];
            Account directAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='DirectAccountL1' limit 1];
    
            Id coreRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Core').getRecordTypeId();
            Crt_Account_Team_Membership__c custAccTeamObj2 = New  Crt_Account_Team_Membership__c(
                        recordTypeID = coreRT,
                        Crt_Account__c = indirectAcc.Id,
                        Crt_Platfrom__c = 'N/A',
                        Crt_User__c = userWithByPassToInsert.Id,
                        Crt_Team_Role__c = 'Agency Manager',
                        Crt_Start_Date__c = Date.today().addDays(-1)
                );
    
                Insert custAccTeamObj2;
    
    
            Crt_Account_Relationship__c accRelObj = new Crt_Account_Relationship__c(
                Crt_Relation_Type__c = 'Managed by',
                Crt_From_Account__c = directAcc.Id,
                Crt_To_Account__c = indirectAcc.Id,
                Crt_Start_Date__c = Date.today().addDays(-10),
                Crt_End_Date__c = Date.today().addDays(10)
            );
    
            Insert accRelObj;
    
            Crt_Account_Team_Membership__c custaccTeamObj = [Select Id, Crt_IsActive__c,Crt_End_Date__c From  Crt_Account_Team_Membership__c  Where  Crt_Account__c =: directAcc.Id limit 1];
            System.debug('custaccTeamObj 2-->'+custaccTeamObj );
            System.assert.areNotEqual(null,custaccTeamObj);

        }
        Test.stopTest();
        
        
    }

    @IsTest
    static void updateEndDateOnCustAccTeamTest(){
        Test.startTest();
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Agency Manager';
        insert userWithByPassToInsert;
        
        PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];

        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        System.runAs(userWithByPassToInsert){
            Account indirectAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='TestAccountL1' limit 1];
            Account directAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='DirectAccountL1' limit 1];
    
            Id coreRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Core').getRecordTypeId();
            Crt_Account_Team_Membership__c custAccTeamObj2 = New  Crt_Account_Team_Membership__c(
                        recordTypeID = coreRT,
                        Crt_Account__c = indirectAcc.Id,
                        Crt_Platfrom__c = 'N/A',
                        Crt_User__c = userWithByPassToInsert.Id,
                        Crt_Team_Role__c = 'Agency Manager',
                        Crt_Start_Date__c = Date.today().addDays(-1)
                );
    
                Insert custAccTeamObj2;
    
                Crt_Account_Relationship__c accRelObj = new Crt_Account_Relationship__c(
                    Crt_Relation_Type__c = 'Managed by',
                    Crt_From_Account__c = directAcc.Id,
                    Crt_To_Account__c = indirectAcc.Id,
                    Crt_Start_Date__c = Date.today().addDays(-10),
                    Crt_End_Date__c = Date.today().addDays(10)
                );
        
                Insert accRelObj;
    
                accRelObj.Crt_End_Date__c = Date.today().addDays(-1);
                Update accRelObj;
    
                Crt_Account_Relationship__c relResult = [Select id, Crt_Relation_Type__c ,Crt_From_Account__c,Crt_To_Account__c,Crt_Start_Date__c,Crt_End_Date__c,Crt_Relation_Status__c From Crt_Account_Relationship__c Where id = : accRelObj.Id];
                
    
                List<Crt_Account_Team_Membership__c> result2 = [Select Id, Crt_IsActive__c,Crt_Start_Date__c,Crt_End_Date__c,Crt_Account__c,Crt_Managed_Agency_Reseller__c From  Crt_Account_Team_Membership__c  Where  Crt_Account__c  =: directAcc.Id AND Crt_Managed_Agency_Reseller__c != null];
                System.debug('custaccTeamObj 2-->'+result2 );
                Assert.areEqual(false,result2[0].Crt_IsActive__c,'Custom Account team status is false');

        }
       Test.stopTest();


       
    }

    @isTest
    static void insertCustAccTeambyRelationShipTest(){
        Test.startTest();   
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Agency Manager';
        insert userWithByPassToInsert;
        
        PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];

        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        System.runAs(userWithByPassToInsert){
            Account indirectAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='TestAccountL1' limit 1];
            Account directAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='DirectAccountL1' limit 1];
           
            Id coreRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Core').getRecordTypeId();
            
            Crt_Account_Relationship__c accRelObj = new Crt_Account_Relationship__c(
                Crt_Relation_Type__c = 'Managed by',
                Crt_From_Account__c = directAcc.Id,
                Crt_To_Account__c = indirectAcc.Id,
                Crt_Start_Date__c = Date.today().addDays(-10),
                Crt_End_Date__c = Date.today().addDays(10)
            );
    
            Insert accRelObj;
    
            Crt_Account_Team_Membership__c custAccTeamObj2 = New  Crt_Account_Team_Membership__c(
                recordTypeID = coreRT,
                Crt_Account__c = indirectAcc.Id,
                Crt_Platfrom__c = 'N/A',
                Crt_User__c = UserInfo.getUserId(),
                Crt_Team_Role__c = 'Agency Manager',
                Crt_Start_Date__c = Date.today().addDays(-1)
            );
    
            Insert custAccTeamObj2;
    
            
            custAccTeamObj2.Crt_IsActive__c = true;
            Update accRelObj;
    
            List<Crt_Account_Team_Membership__c> result2 = [Select Id, Crt_IsActive__c,Crt_Start_Date__c,Crt_End_Date__c,Crt_Account__c,Crt_Managed_Agency_Reseller__c From  Crt_Account_Team_Membership__c  Where  Crt_Account__c  =: directAcc.Id AND Crt_Managed_Agency_Reseller__c != null];
            System.debug('custaccTeamObj 2-->'+result2 );
            Assert.areEqual(true,result2[0].Crt_IsActive__c,'Custom Account team status is true');
    

        }
            Test.stopTest();

       
    }


    @isTest
    static void updateCustAccTeambyRelationShipTest(){
        Test.startTest();
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Agency Manager';
        insert userWithByPassToInsert;
        
        PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];

        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        System.runAs(userWithByPassToInsert){
            Account indirectAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='TestAccountL1' limit 1];
            Account directAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='DirectAccountL1' limit 1];
        
            Id coreRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Core').getRecordTypeId();
            
            Crt_Account_Relationship__c accRelObj = new Crt_Account_Relationship__c(
                Crt_Relation_Type__c = 'Managed by',
                Crt_From_Account__c = directAcc.Id,
                Crt_To_Account__c = indirectAcc.Id,
                Crt_Start_Date__c = Date.today().addDays(-10),
                Crt_End_Date__c = Date.today().addDays(10)
            );

            Insert accRelObj;

            Crt_Account_Team_Membership__c custAccTeamObj2 = New  Crt_Account_Team_Membership__c(
                recordTypeID = coreRT,
                Crt_Account__c = indirectAcc.Id,
                Crt_Platfrom__c = 'N/A',
                Crt_User__c = UserInfo.getUserId(),
                Crt_Team_Role__c = 'Agency Manager',
                Crt_Start_Date__c = Date.today().addDays(-10)
            );

            Insert custAccTeamObj2;

            Crt_Account_Team_Membership__c result = [Select Id,Crt_Team_Role__c, Crt_IsActive__c,Crt_Start_Date__c,Crt_End_Date__c,Crt_Account__c,Crt_Managed_Agency_Reseller__c From  Crt_Account_Team_Membership__c  Where  Id =: custAccTeamObj2.Id Limit 1];
            System.debug('custaccTeamObj 2-->'+result );

            result.Crt_End_Date__c = Date.today();
            Update result;
            List<Crt_Account_Team_Membership__c> result2 = [Select Id,Crt_Team_Role__c, Crt_IsActive__c,Crt_Start_Date__c,Crt_End_Date__c,Crt_Account__c,Crt_Managed_Agency_Reseller__c From  Crt_Account_Team_Membership__c  Where  Crt_Account__c  =: directAcc.Id AND Crt_Managed_Agency_Reseller__c != Null];
            
            Assert.areEqual(false,result2[0].Crt_IsActive__c,'Custom Account team status is false');


        }
                    Test.stopTest();
       
    }
    
    @IsTest
    static void updateLegalEntityCreditSegmentTest(){
        Test.startTest();
        Account legalEntityAcc = [Select id, Name from  Account Where Crt_Client_Name__c='Legal Entity Account1' limit 1];
        Account directAcc = [Select id, Name from  Account Where Crt_Client_Name__c='DirectAccountL1' limit 1];
        Account inDirectAcc = [Select id, Name from  Account Where Crt_Client_Name__c='TestAccountL1' limit 1];
         directAcc.Crt_Client_Segment__c='CGrowth XL';
         update directAcc;
        Crt_Account_Relationship__c accRelObj = new Crt_Account_Relationship__c(
            Crt_Relation_Type__c = 'Managed by',
            Crt_From_Account__c = directAcc.Id,
            Crt_To_Account__c = legalEntityAcc.Id,
            Crt_Start_Date__c = Date.today().addDays(3),
            Crt_End_Date__c = Date.today().addDays(5)
        );

        Insert accRelObj;
        Crt_Account_Relationship__c accRelObj2 = new Crt_Account_Relationship__c(
            Crt_Relation_Type__c = 'Managed by',
            Crt_From_Account__c = inDirectAcc.Id,
            Crt_To_Account__c = legalEntityAcc.Id,
            Crt_Start_Date__c = Date.today().addDays(5),
            Crt_End_Date__c = Date.today().addDays(20)
        );

        Insert accRelObj2;
        
        Crt_Account_Relationship__c result1 = [Select Id, Crt_To_Account__r.Crt_Credit_Segmentation__c,Crt_Relation_Status__c From Crt_Account_Relationship__c Where Id =:accRelObj.Id]; 
        System.Assert.areEqual('CS6',  result1.Crt_To_Account__r.Crt_Credit_Segmentation__c );
       


        
        Crt_Account_Relationship__c result2 = [Select Id, Crt_To_Account__r.Crt_Credit_Segmentation__c From Crt_Account_Relationship__c Where Id =:accRelObj2.Id]; 
        System.Assert.areEqual('CS6',  result1.Crt_To_Account__r.Crt_Credit_Segmentation__c );
       
       
        delete accRelObj2;
        Crt_Account_Relationship__c result3 = [Select Id, Crt_To_Account__r.Crt_Credit_Segmentation__c From Crt_Account_Relationship__c Where Id =:accRelObj.Id]; 
        System.Assert.areEqual('CS6',  result1.Crt_To_Account__r.Crt_Credit_Segmentation__c );
        Test.stopTest();
    }
}