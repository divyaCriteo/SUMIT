/**
 * @description       : This class is used to test and cover Crt_AccountTeammembership_Service class 
 * @author            : Sumit Otari(Salesforce)
 * @group             : 
 * @last modified on  : 27-09-2024
 * @last modified by  : Sumit Otari(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   27-09-2024   Sumit Otari(Salesforce).          Initial Version
**/
@isTest
public class Crt_AccountTeammembership_ServiceTest {
	@TestSetup
    static void makeData(){
        Id businessAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Business_Account').getRecordTypeId();
        Id indirectAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
        Id directAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
        List<Account> accList = new List<Account>();
        Account testAccountL3 = new Account(RecordTypeId = businessAccount,
                                            Name = 'Busiess Test3',                                    
                                            Crt_Client_Name__c='TestAccountL3',
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Type__c = 'Advertiser',
                                            Crt_Client_Sub_type__c = 'Brand',
                                            Crt_Client_Status__c = 'New',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN',
                                            Crt_Account_Level__c = 'L3');
        Insert testAccountL3;
        
        Account testAccountL2 = new Account(RecordTypeId = businessAccount,
                                            Name = 'Busiess Test',                                    
                                            Crt_Client_Name__c='TestAccountL2',
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Type__c = 'Advertiser',
                                            Crt_Client_Sub_type__c = 'Brand',
                                            Crt_Client_Status__c = 'New',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN',
                                            Crt_Account_Level__c = 'L2');
        Insert testAccountL2;
        
        Account testAccountL1 = new Account(RecordTypeId = indirectAccount,
                                            Crt_Custom_Parent_Account__c = testAccountL2.Id,
                                            ParentId = testAccountL2.Id,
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
                                            Crt_Custom_Parent_Account__c = testAccountL2.Id,
                                            ParentId = testAccountL2.Id,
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
       
        Account legalEntityRecord = Crt_Test_Data_Factory.generateLegalEntityAccount('Test legal entity');
        insert legalEntityRecord;
    
    }

    @isTest
    static void calclateIsValidForStatusOnBeforeInsertCurrentTest() {
        Test.startTest();
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Business Development Representative';
        insert userWithByPassToInsert;
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        System.runAs(userWithByPassToInsert){
            Account l3Account = [Select Id,Name from Account where Crt_Client_Name__c='TestAccountL3' limit 1];
            Id shadowRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Shadow').getRecordTypeId();
            Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                                                            recordTypeID = shadowRT,
                                                            Crt_Account__c = l3Account.Id,
                                                            Crt_Platfrom__c = 'N/A',
                                                            Crt_User__c = UserInfo.getUserId(),
                                                            Crt_Team_Role__c = 'Business Development Representative',
                                                            Crt_Start_Date__c = Date.today()
                                                            );
    
            Insert custAccTeamObj;
    
            Crt_Account_Team_Membership__c result = [Select Id,Crt_Start_Date__c,Crt_Team_Role__c,Crt_User__c,Crt_Account__c,Crt_IsValidFor__c From Crt_Account_Team_Membership__c where Id =:custAccTeamObj.Id];
            System.debug('result-->'+result);
            List<AccountTeamMember> accTeamList = [Select Id From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
            System.Assert.areEqual(1,accTeamList.size(),'Standard Account is Created');
        }
        Test.stopTest();
    }

    @isTest
    static void calclateIsValidForWithEndDateTest() {
        Test.startTest();
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Business Development Representative';
        insert userWithByPassToInsert;
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
       
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
        }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        System.runAs(userWithByPassToInsert){
        Account l3Account = [Select Id,Name from Account where Crt_Client_Name__c='TestAccountL3' limit 1];
        Id shadowRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Shadow').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = shadowRT,
                                                        Crt_Account__c = l3Account.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Business Development Representative',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        Insert custAccTeamObj;
        custAccTeamObj.Crt_End_Date__c = Date.today().AddDays(4);
        Update custAccTeamObj;
        Crt_Account_Team_Membership__c result = [Select Id,Crt_Start_Date__c,Crt_Team_Role__c,Crt_User__c,Crt_Account__c,Crt_IsValidFor__c From Crt_Account_Team_Membership__c where Id =:custAccTeamObj.Id];
        System.debug('result-->'+result);
        List<AccountTeamMember> accTeamList = [Select Id From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
        System.Assert.areEqual(1,accTeamList.size(),'Standard Account is Created');
        }
        Test.stopTest();
    }

    @isTest
    static void updateIsActiveFieldTofalseTest() {
        Test.startTest();
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Business Development Representative';
        insert userWithByPassToInsert;
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        System.runAs(userWithByPassToInsert){
        Account l3Account = [Select Id,Name from Account where Crt_Client_Name__c='TestAccountL3' limit 1];
        Id shadowRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Shadow').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = shadowRT,
                                                        Crt_Account__c = l3Account.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Business Development Representative',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        Insert custAccTeamObj;
        custAccTeamObj.Crt_IsActive__c = false;
        Update custAccTeamObj;
        Crt_Account_Team_Membership__c result = [Select Id,Crt_Start_Date__c,Crt_Team_Role__c,Crt_User__c,Crt_Account__c,Crt_IsValidFor__c From Crt_Account_Team_Membership__c where Id =:custAccTeamObj.Id];
        System.debug('result-->'+result);
        List<AccountTeamMember> accTeamList = [Select Id From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
        System.Assert.areEqual(0,accTeamList.size(),'Standard Account is Created');
        }
        Test.stopTest();
    }

    @isTest
    static void updateIsActiveFieldToTrueTest() {
        Test.startTest();
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Business Development Representative';
        insert userWithByPassToInsert;
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        
        System.runAs(userWithByPassToInsert){
        Account l3Account = [Select Id,Name from Account where Crt_Client_Name__c='TestAccountL3' limit 1];
        Id shadowRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Shadow').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = shadowRT,
                                                        Crt_Account__c = l3Account.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Business Development Representative',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        Insert custAccTeamObj;
        custAccTeamObj.Crt_IsActive__c = false;
        Update custAccTeamObj;
        custAccTeamObj.Crt_IsActive__c = true;
        Update custAccTeamObj;
        Crt_Account_Team_Membership__c result = [Select Id,Crt_Start_Date__c,Crt_Team_Role__c,Crt_User__c,Crt_Account__c,Crt_IsValidFor__c From Crt_Account_Team_Membership__c where Id =:custAccTeamObj.Id];
        System.debug('result-->'+result);
        List<AccountTeamMember> accTeamList = [Select Id From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
        System.Assert.areEqual(1,accTeamList.size(),'Standard Account is Created');
        }
        Test.stopTest();
    }
    
    @isTest
    static void deleteCustAccountTeamTest() {
        Test.startTest();
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Business Development Representative';
        insert userWithByPassToInsert;
        
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        
        System.runAs(userWithByPassToInsert){
        Account l3Account = [Select Id,Name from Account where Crt_Client_Name__c='TestAccountL3' limit 1];
        Id shadowRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Shadow').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = shadowRT,
                                                        Crt_Account__c = l3Account.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Business Development Representative',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        Insert custAccTeamObj;
        System.debug('custAccTeamObj-->'+custAccTeamObj);
        Delete custAccTeamObj;
        
        List<AccountTeamMember> accTeamList = [Select Id From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
        System.Assert.areEqual(0,accTeamList.size(),'Standard Account is Created');
        }
        Test.stopTest();
    }

    @isTest
    static void inserCustomAccTeamFutureTest() {
        Test.startTest();
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Business Development Representative';
        insert userWithByPassToInsert;
        
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        
        System.runAs(userWithByPassToInsert){
        Map<String,Date> quarterDateMap = Crt_Util_AccountTeammembership.getCurrentQuarterStartEndDate();
        Account l3Account = [Select Id,Name from Account where Crt_Client_Name__c='TestAccountL3' limit 1];
        Id shadowRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Shadow').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = shadowRT,
                                                        Crt_Account__c = l3Account.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Business Development Representative',
                                                        Crt_Start_Date__c =quarterDateMap.get('quarterEndDate')
                                                        );

        Insert custAccTeamObj;
        
        List<AccountTeamMember> accTeamList = [Select Id From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
        System.debug('accTeamList--->'+accTeamList);
        System.Assert.areEqual(0,accTeamList.size(),'Standard Account is Created');
        }
        Test.stopTest();
    }

    @isTest
    static void inserCustomAccTeamFormerTest() {
        Test.startTest();
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Business Development Representative';
        insert userWithByPassToInsert;
        
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        
        System.runAs(userWithByPassToInsert){
        Map<String,Date> quarterDateMap = Crt_Util_AccountTeammembership.getCurrentQuarterStartEndDate();
        Account l3Account = [Select Id,Name from Account where Crt_Client_Name__c='TestAccountL3' limit 1];
        Id shadowRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Shadow').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = shadowRT,
                                                        Crt_Account__c = l3Account.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Business Development Representative',
                                                        Crt_Start_Date__c =quarterDateMap.get('quarterStartDate'),
                                                        Crt_End_Date__c =quarterDateMap.get('quarterStartDate')
                                                        );

        Insert custAccTeamObj;
        
        List<AccountTeamMember> accTeamList = [Select Id From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
        System.debug('accTeamList--->'+accTeamList);
         System.Assert.areEqual(0,accTeamList.size(),'Standard Account is Created');
       
        }
        Test.stopTest();
    }

    @isTest
    static void updateStdAccountTeamWithHighPrivilageTest() {
        Test.startTest();
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Business Development Representative';
        insert userWithByPassToInsert;
        
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        
        System.runAs(userWithByPassToInsert){
            Account l3Account = [Select Id,Name from Account where Crt_Client_Name__c='TestAccountL3' limit 1];
            Id shadowRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Shadow').getRecordTypeId();
            Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                                                            recordTypeID = shadowRT,
                                                            Crt_Account__c = l3Account.Id,
                                                            Crt_Platfrom__c = 'N/A',
                                                            Crt_User__c = UserInfo.getUserId(),
                                                            Crt_Team_Role__c = 'Business Development Representative',
                                                            Crt_Start_Date__c = Date.today()
                                                            );

            Insert custAccTeamObj;
            List<AccountTeamMember> accTeamList = [Select Id,TeamMemberRole From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
            System.debug('accTeamList-->'+accTeamList[0].TeamMemberRole);
            System.Assert.areEqual('Business Development Representative',accTeamList[0].TeamMemberRole,'Standard Account is Created');
            Crt_Account_Team_Membership__c custAccTeamObj2 = New  Crt_Account_Team_Membership__c(
                                                            recordTypeID = shadowRT,
                                                            Crt_Account__c = l3Account.Id,
                                                            Crt_Platfrom__c = 'N/A',
                                                            Crt_User__c = UserInfo.getUserId(),
                                                            Crt_Team_Role__c = 'Account Strategist',
                                                            Crt_Start_Date__c = Date.today()
                                                            );

            Insert custAccTeamObj2;

            accTeamList = [Select Id,TeamMemberRole From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
            System.debug('accTeamList-->'+accTeamList[0].TeamMemberRole);
            System.Assert.areEqual('Account Strategist',accTeamList[0].TeamMemberRole,'Standard Account team role is');
        }
        Test.stopTest();
    }


    @isTest
    static void updateStdAccountTeamWithCoreTest() {
        Test.startTest();   
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Account Strategist';
        insert userWithByPassToInsert;
		
        PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
      //  userWithByPassToInsert.Crt_Bypass_Automations__c = true;
      //  userWithByPassToInsert.Crt_Bypass_Validation_Rules__c = true;
        // Query the Permission Set License
		
        System.runAs(userWithByPassToInsert){
        Account l3Account = [Select Id,Name from Account where Crt_Client_Name__c='TestAccountL3' limit 1];
        Id shadowRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Shadow').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = shadowRT,
                                                        Crt_Account__c = l3Account.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Reseller Sales',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        Insert custAccTeamObj;
        List<AccountTeamMember> accTeamList = [Select Id,TeamMemberRole From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
        System.debug('accTeamList-->'+accTeamList[0].TeamMemberRole);
        System.Assert.areEqual('Reseller Sales',accTeamList[0].TeamMemberRole,'Standard Account is Created');
        Id coreRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Core').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj2 = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = coreRT,
                                                        Crt_Account__c = l3Account.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Account Strategist',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        Insert custAccTeamObj2;
        
        accTeamList = [Select Id,TeamMemberRole From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
        System.debug('accTeamList-->'+accTeamList[0].TeamMemberRole);
        System.Assert.areEqual('Account Strategist',accTeamList[0].TeamMemberRole,'Standard Account team role is updated');
        }
        Test.stopTest();
    }


    @isTest
    static void updateStdAccountTeamWithExtendedTest() {
        Test.startTest();
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        insert userWithByPassToInsert;
        
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        
        System.runAs(userWithByPassToInsert){
        Account l3Account = [Select Id,Name from Account where Crt_Client_Name__c='TestAccountL3' limit 1];
        Id shadowRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Shadow').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = shadowRT,
                                                        Crt_Account__c = l3Account.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Sales Strategy & Ops',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        Insert custAccTeamObj;
        List<AccountTeamMember> accTeamList = [Select Id,TeamMemberRole From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
        System.debug('accTeamList-->'+accTeamList[0].TeamMemberRole);
        System.Assert.areEqual('Sales Strategy & Ops',accTeamList[0].TeamMemberRole,'Standard Account is Created');
        Id coreRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Extended').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj2 = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = coreRT,
                                                        Crt_Account__c = l3Account.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Solution Architect',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        Insert custAccTeamObj2;
        
        accTeamList = [Select Id,TeamMemberRole From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
        System.debug('accTeamList-->'+accTeamList[0].TeamMemberRole);
        System.Assert.areEqual('Solution Architect',accTeamList[0].TeamMemberRole,'Standard Account team role is updated');
        }
        Test.stopTest();
    }


    @isTest
    static void updateStdAccountTeammultipleRecordOnDeleteTest() {
        Test.startTest();   
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        insert userWithByPassToInsert;
        
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        
        System.runAs(userWithByPassToInsert){
        Account l3Account = [Select Id,Name from Account where Crt_Client_Name__c='TestAccountL3' limit 1];
        Id shadowRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Shadow').getRecordTypeId();
        List<Crt_Account_Team_Membership__c> custAccTeamList = new List<Crt_Account_Team_Membership__c>();
        Crt_Account_Team_Membership__c custAccTeamObj1 = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = shadowRT,
                                                        Crt_Account__c = l3Account.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Campaign Manager',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        custAccTeamList.add(custAccTeamObj1);

        Crt_Account_Team_Membership__c custAccTeamObj2 = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = shadowRT,
                                                        Crt_Account__c = l3Account.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Reseller Account Strategist',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        custAccTeamList.add(custAccTeamObj2);
        Crt_Account_Team_Membership__c custAccTeamObj3 = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = shadowRT,
                                                        Crt_Account__c = l3Account.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Customer Support Manager',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        custAccTeamList.add(custAccTeamObj3);
        Insert custAccTeamList;
        List<AccountTeamMember> accTeamList = [Select Id,TeamMemberRole From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
        System.debug('accTeamList-->'+accTeamList);
        System.Assert.areEqual('Customer Support Manager',accTeamList[0].TeamMemberRole,'Standard Account is Created');
         List<Crt_Account_Team_Membership__c> custAccTeamObj4 = [Select Id,name,Crt_Team_Role__c from Crt_Account_Team_Membership__c where Crt_User__c =:  UserInfo.getUserId()
         AND Crt_Account__c =: l3Account.Id];
        System.debug('custAccTeamObj4-->'+custAccTeamObj4);
        
        accTeamList = [Select Id,TeamMemberRole From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
        System.debug('accTeamList-->'+accTeamList.size());
        System.Assert.areEqual(1,accTeamList.size(),'Standard Account is Created');
        }
        Test.stopTest();
    }



    @isTest
    static void deleteCustAccTeamToupdateStdAccTeamTest() {
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        insert userWithByPassToInsert;
        
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        
        System.runAs(userWithByPassToInsert){
        Account l3Account = [Select Id,Name from Account where Crt_Client_Name__c='TestAccountL3' limit 1];
        Id shadowRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Shadow').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = shadowRT,
                                                        Crt_Account__c = l3Account.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Business Development Representative',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        Insert custAccTeamObj;
        List<AccountTeamMember> accTeamList = [Select Id,TeamMemberRole From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
        System.debug('accTeamList-->'+accTeamList[0].TeamMemberRole);
        System.Assert.areEqual('Business Development Representative',accTeamList[0].TeamMemberRole,'Standard Account is Created');
        Crt_Account_Team_Membership__c custAccTeamObj2 = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = shadowRT,
                                                        Crt_Account__c = l3Account.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Account Strategist',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        Insert custAccTeamObj2;
        
        accTeamList = [Select Id,TeamMemberRole From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
        System.debug('accTeamList-->'+accTeamList[0].TeamMemberRole);
        System.Assert.areEqual('Account Strategist',accTeamList[0].TeamMemberRole,'Standard Account team role is');
        
        Delete custAccTeamObj2;
        accTeamList = [Select Id,TeamMemberRole From AccountTeamMember where AccountId= :l3Account.Id  AND UserId =: UserInfo.getUserId()];
        System.debug('accTeamList-->'+accTeamList[0].TeamMemberRole);
        System.Assert.areEqual('Business Development Representative',accTeamList[0].TeamMemberRole,'Update standard account with existing custom account team role');
        }
    }

    @isTest
    static void insertCustomAccountTeamToPropogateTest() {
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Agency Manager';
        insert userWithByPassToInsert;
        
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        
        System.runAs(userWithByPassToInsert){
            Account accObjl1 = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='TestAccountL1' limit 1];
        
            Id coreRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Core').getRecordTypeId();
            Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                                                                    recordTypeID = coreRT,
                                                                    Crt_Account__c = accObjl1.Id,
                                                                    Crt_User__c = UserInfo.getUserId(),
                                                                    Crt_Team_Role__c = 'Agency Manager',
                                                                    Crt_Platfrom__c = 'N/A',
                                                                    Crt_Start_Date__c = Date.today()
                                                                );

            Insert custAccTeamObj;
            Account accObjL2 = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='TestAccountL2' limit 1];
            List<AccountTeamMember> accTeamList = [Select Id,AccountId From AccountTeamMember where AccountId =:accObjL2.Id AND UserId = :UserInfo.getUserId()];
            System.debug('accTeamObj-->'+accTeamList);
            System.Assert.areEqual(1,accTeamList.size(),'Standard Account is Created On L2');
        }
        
    }

    @isTest
    static void updatePrapogatedStdAccountRoleTest() {
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Business Development Representative';
        insert userWithByPassToInsert;
        
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id); 
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
     	        
        System.runAs(userWithByPassToInsert){
        Account accObjl1 = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='DirectAccountL1' limit 1];
        System.debug('accObjl1-->'+accObjl1);
        Test.startTest();
        Id coreRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Core').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = coreRT,
                                                        Crt_Account__c = accObjl1.Id,
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Business Development Representative',
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        Insert custAccTeamObj;
        Account accObjL2 = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='TestAccountL2' limit 1];
        
        List<AccountTeamMember> accTeamList = [Select Id,TeamMemberRole,AccountId From AccountTeamMember where AccountId =:accObjL2.Id AND UserId = :UserInfo.getUserId()];
        System.debug('accTeamObj-->'+accTeamList);
        System.Assert.areEqual('Business Development Representative',accTeamList[0].TeamMemberRole,'Standard Account is Created On L2');
        
        Id shadowRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Shadow').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj2 = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = shadowRT,
                                                        Crt_Account__c = accObjl1.Id,
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Account Strategist',
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        Insert custAccTeamObj2;
        Test.stopTest();
        accTeamList = [Select Id,AccountId,TeamMemberRole From AccountTeamMember where AccountId =:accObjL2.Id AND UserId = :UserInfo.getUserId()];
        System.debug('accTeamObj-->'+accTeamList);
        System.Assert.areEqual('Business Development Representative',accTeamList[0].TeamMemberRole,'Standard Account is Updated On L2');
        }
        
    }

    @isTest
    static void deletePrapogatedStdAccountRoleTest() {
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Business Development Representative';
        insert userWithByPassToInsert;
        
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        
        System.runAs(userWithByPassToInsert){
        Account accObjl1 = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='DirectAccountL1' limit 1];
        System.debug('accObjl1-->'+accObjl1);
        test.startTest();
        Id coreRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Core').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = coreRT,
                                                        Crt_Account__c = accObjl1.Id,
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Business Development Representative',
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        Insert custAccTeamObj;
        test.stopTest();
        Account accObjL2 = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='TestAccountL2' limit 1];
        List<AccountTeamMember> accTeamList = [Select Id,TeamMemberRole,AccountId From AccountTeamMember where AccountId =:accObjL2.Id AND UserId = :UserInfo.getUserId()];
        System.debug('accTeamObj-->'+accTeamList);
        System.Assert.areEqual(1,accTeamList.size(),'Standard Account on L2 is Created');
        List<Crt_Account_Team_Membership__c> l2CustAccTeam = [Select Id,Name,Crt_IsActive__c,Crt_IsPropagatedFromChild__c From Crt_Account_Team_Membership__c Where Crt_Account__c =:accObjL2.Id ];
        System.debug('l2CustAccTeam-->'+l2CustAccTeam);
        
       
        custAccTeamObj.Crt_IsActive__c = false;
        Update custAccTeamObj;
        
       l2CustAccTeam = [Select Id,Name,Crt_IsActive__c,Crt_IsPropagatedFromChild__c From Crt_Account_Team_Membership__c Where Crt_Account__c =:accObjL2.Id ];
        System.debug('l2CustAccTeam after update-->'+l2CustAccTeam);
        accTeamList = [Select Id,TeamMemberRole,AccountId From AccountTeamMember where AccountId =:accObjL2.Id AND UserId = :UserInfo.getUserId()];
        System.debug('accTeamObj-->'+accTeamList);
        System.Assert.areEqual(0,accTeamList.size(),'Standard Account on L2 is Deleted');
      
        }
        
    }

    @isTest
    static void deletePrapogatedStdAccountRoleOnDeleteTest() {
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Business Development Representative';
        insert userWithByPassToInsert;
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);

        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        
        System.runAs(userWithByPassToInsert){
        Account accObjl1 = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='DirectAccountL1' limit 1];
        System.debug('accObjl1-->'+accObjl1);
        Test.startTest();
        Id coreRT = SObjectType.Crt_Account_Team_Membership__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Core').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj = new Crt_Account_Team_Membership__c(
                                                        recordTypeID = coreRT,
                                                        Crt_Account__c = accObjl1.Id,
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Business Development Representative',
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        Insert custAccTeamObj;
        Account accObjL2 = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='TestAccountL2' limit 1];
        List<AccountTeamMember> accTeamList = [Select Id,TeamMemberRole,AccountId From AccountTeamMember where AccountId =:accObjL2.Id AND UserId = :UserInfo.getUserId()];
        System.debug('accTeamObj-->'+accTeamList);
        System.Assert.areEqual(1,accTeamList.size(),'Standard Account on L2 is Created');
        
        
        Delete custAccTeamObj;
        Test.stopTest();
        accTeamList = [Select Id,TeamMemberRole,AccountId From AccountTeamMember where AccountId =:accObjL2.Id AND UserId = :UserInfo.getUserId()];
        System.debug('accTeamObj-->'+accTeamList);
        System.Assert.areEqual(0,accTeamList.size(),'Standard Account on L2 is Deleted');
        }
        
        
    }

    @isTest
    static void insertCustAccTeambyRelationShipTest(){
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Agency Manager';
        insert userWithByPassToInsert;
        
        PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        
        System.runAs(userWithByPassToInsert){
            Account indirectAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='TestAccountL1' limit 1];
            Account directAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='DirectAccountL1' limit 1];
            Test.startTest();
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
                Crt_User__c = userWithByPassToInsert.Id,
                Crt_Team_Role__c = 'Agency Manager',
                Crt_Start_Date__c = Date.today()
            );
    
            Insert custAccTeamObj2;
    
            custAccTeamObj2.Crt_IsActive__c = true;
            Update accRelObj;
            Test.stopTest();
            List<Crt_Account_Team_Membership__c> result2 = [Select Id, Crt_IsActive__c,Crt_Start_Date__c,Crt_End_Date__c,Crt_Account__c,Crt_Managed_Agency_Reseller__c From  Crt_Account_Team_Membership__c  Where  Crt_Account__c  =: directAcc.Id AND Crt_Managed_Agency_Reseller__c != null];
            System.debug('custaccTeamObj 2-->'+result2 );
            Assert.areEqual(true,result2[0].Crt_IsActive__c,'Custom Account team status is true');
        }
 
    }


    @isTest
    static void updateCustAccTeambyRelationShipTest(){
        
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Crt_Job_Function_Group__c = 'Sales User';
        userWithByPassToInsert.Crt_Job_Function__c = 'Agency Manager';
        insert userWithByPassToInsert;
        
        PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithByPassToInsert.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator'];
        System.debug('psg-->'+psg);
        if (psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
          }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithByPassToInsert.Id);
        
        System.runAs(userWithByPassToInsert){
            Account indirectAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='TestAccountL1' limit 1];
            Account directAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='DirectAccountL1' limit 1];
            Test.startTest();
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
                Crt_User__c = userWithByPassToInsert.Id,
                Crt_Team_Role__c = 'Agency Manager',
                Crt_Start_Date__c = Date.today().addDays(-10)
            );

            Insert custAccTeamObj2;

            Crt_Account_Team_Membership__c result = [Select Id,Crt_Team_Role__c, Crt_IsActive__c,Crt_Start_Date__c,Crt_End_Date__c,Crt_Account__c,Crt_Managed_Agency_Reseller__c From  Crt_Account_Team_Membership__c  Where  Id =: custAccTeamObj2.Id Limit 1];
            System.debug('custaccTeamObj 2-->'+result );
           
                result.Crt_End_Date__c = Date.today();
                Update result;
                Test.stopTest();
                List<Crt_Account_Team_Membership__c> result2 = [Select Id,Crt_Team_Role__c, Crt_IsActive__c,Crt_Start_Date__c,Crt_End_Date__c,Crt_Account__c,Crt_Managed_Agency_Reseller__c From  Crt_Account_Team_Membership__c  Where  Crt_Account__c  =: directAcc.Id AND Crt_Managed_Agency_Reseller__c != Null];
        
                Assert.areEqual(false,result2[0].Crt_IsActive__c,'Custom Account team status is false');
               
            }
        
    }

    @isTest
    static void testErrorLogging(){
        Test.startTest();
        Account l3Account = [Select Id,Name from Account where Crt_Client_Name__c='TestAccountL3' limit 1];
        l3Account.Name = null;
        Crt_AccountTeammembership_Service.handleUpsertWithErrorLogging(new List<SObject>{l3Account}, 'Test1');
        Crt_AccountTeammembership_Service.handleUpdateWithErrorLogging(new List<SObject>{l3Account}, 'Test2');
        Crt_AccountTeammembership_Service.handleDeleteWithErrorLogging(new List<SObject>{l3Account}, 'Test3');
        Crt_Helper_LogManager.flush();
        Test.stopTest();
        // Add assertions here to verify the behavior of the error method
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(3, logs.size(), 'Three log record should be created');
    }
    
    //method added to test updateLegalEntityLastDateforBrim SF1-24363
     @isTest
    static void updateLegalEntityLastDateforBrimTest() {
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        insert userWithByPassToInsert;
        
        System.runAs(userWithByPassToInsert){
        Account legalEntityRec = [Select Id,Name,Crt_Last_Modified_Date_for_BRIM__c  from Account where Name='Test legal entity' limit 1];
        Test.startTest();
        Id extendedRecordType = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Extended').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                                                        recordTypeID = extendedRecordType,
                                                        Crt_Account__c = legalEntityRec.Id,
                                                        Crt_Platfrom__c = 'N/A',
                                                        Crt_User__c = UserInfo.getUserId(),
                                                        Crt_Team_Role__c = 'Cash Collector',
                                                        Crt_Start_Date__c = Date.today()
                                                        );

        Insert custAccTeamObj;
       
        test.stopTest();
        Account accLegalNewRec = [Select id,Crt_Last_Modified_Date_for_BRIM__c from account where id=:legalEntityRec.id];
        System.assertNotEquals(legalEntityRec.Crt_Last_Modified_Date_for_BRIM__c,accLegalNewRec.Crt_Last_Modified_Date_for_BRIM__c,'Last modified date in brim is change');
        }
    }


}