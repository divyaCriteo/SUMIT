/**
 * @description       : This class is used to test and cover Crt_AccountRelationship_Service
 * @author            : Sumit Otari(Salesforce)
 * @group             : 
 * @last modified on  : 27-05-2025
 * @last modified by  :Sumit Otari(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   27-05-2025   Sumit Otari(Salesforce)   Initial Version                         
 * 1.0   16-07-2025   Kalyani Vairagade(LTIM)   Initial Version
**/
@isTest
public class Crt_AccountRelationship_ServiceTest {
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
                                            Crt_Qualification_Status__c = null,
                                            Crt_Account_Level__c = 'L1');
        Insert directAccountL1;
        
         Account legalEntityAcc = new Account(RecordTypeId = legalEntityRecordTypeId,
                                                    Crt_Client_Name__c='Legal Entity Account1',
                                                    Crt_Platform__c = 'CGrowth',
                                                    Website = 'www.test.com',
                                                    Crt_Sector__c = '1',
                                                    Crt_Region__c = 'EMEA',
                                            		Crt_Country__c = 'UA',
                                                    Crt_Integration_Status__c = Crt_Helper_Account.CONST_ACTIVE,
                                                    BillingStreet = 'street',
                                                    BillingPostalCode = '500049',
                                                    BillingCity = 'Hyderabad',
                                                    BillingCountry = 'Ukraine',
                                                    Crt_SameAsBillingAddress__c = true,
                                                    Name = 'Legal Entity Acc Name',
                                                    Crt_Last_Modified_Date_for_BRIM__c=System.Now()
                                              
                                                    );
        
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
              Test.stopTest();
               // Crt_Account_Relationship__c relResult = [Select id, Crt_Relation_Type__c ,Crt_From_Account__c,Crt_To_Account__c,Crt_Start_Date__c,Crt_End_Date__c,Crt_Relation_Status__c From Crt_Account_Relationship__c Where id = : accRelObj.Id];
                
    
                List<Crt_Account_Team_Membership__c> result2 = [Select Id, Crt_IsActive__c,Crt_Start_Date__c,Crt_End_Date__c,Crt_Account__c,Crt_Managed_Agency_Reseller__c From  Crt_Account_Team_Membership__c  Where  Crt_Account__c  =: directAcc.Id AND Crt_Managed_Agency_Reseller__c != null];
                System.debug('custaccTeamObj 2-->'+result2 );
                Assert.areEqual(false,result2[0].Crt_IsActive__c,'Custom Account team status is false');

        }



       
    }

    @isTest
    static void insertCustAccTeambyRelationShipTest(){
        Test.StartTest();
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
            Test.stoptest();
            List<Crt_Account_Team_Membership__c> result2 = [Select Id, Crt_IsActive__c,Crt_Start_Date__c,Crt_End_Date__c,Crt_Account__c,Crt_Managed_Agency_Reseller__c From  Crt_Account_Team_Membership__c  Where  Crt_Account__c  =: directAcc.Id AND Crt_Managed_Agency_Reseller__c != null];
            System.debug('custaccTeamObj 2-->'+result2 );
            Assert.areEqual(true,result2[0].Crt_IsActive__c,'Custom Account team status is true');
    

        }


       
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
            Test.stopTest();
            List<Crt_Account_Team_Membership__c> result2 = [Select Id,Crt_Team_Role__c, Crt_IsActive__c,Crt_Start_Date__c,Crt_End_Date__c,Crt_Account__c,Crt_Managed_Agency_Reseller__c From  Crt_Account_Team_Membership__c  Where  Crt_Account__c  =: directAcc.Id AND Crt_Managed_Agency_Reseller__c != Null];
            
            Assert.areEqual(false,result2[0].Crt_IsActive__c,'Custom Account team status is false');
            

        }
       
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
        Crt_Account_Relationship__c result1 = [Select Id, Crt_To_Account__r.Crt_Credit_Segmentation__c,Crt_Relation_Status__c From Crt_Account_Relationship__c Where Id =:accRelObj.Id]; 
        System.Assert.areEqual('CS6',  result1.Crt_To_Account__r.Crt_Credit_Segmentation__c );
       


        Crt_Account_Relationship__c accRelObj2 = new Crt_Account_Relationship__c(
            Crt_Relation_Type__c = 'Managed by',
            Crt_From_Account__c = inDirectAcc.Id,
            Crt_To_Account__c = legalEntityAcc.Id,
            Crt_Start_Date__c = Date.today().addDays(5),
            Crt_End_Date__c = Date.today().addDays(20)
        );

        
        Insert accRelObj2;
        Crt_Account_Relationship__c result2 = [Select Id, Crt_To_Account__r.Crt_Credit_Segmentation__c From Crt_Account_Relationship__c Where Id =:accRelObj2.Id]; 
        System.Assert.areEqual('CS6',  result1.Crt_To_Account__r.Crt_Credit_Segmentation__c );
       
       
        delete accRelObj2;
        Crt_Account_Relationship__c result3 = [Select Id, Crt_To_Account__r.Crt_Credit_Segmentation__c From Crt_Account_Relationship__c Where Id =:accRelObj.Id]; 
        System.Assert.areEqual('CS6',  result1.Crt_To_Account__r.Crt_Credit_Segmentation__c );
        Test.stoptest();

    }
    
    // method added to test revenue channel updates based on sub type
     @isTest
    static void calculateRevenueChannelOnAccountTest(){

            Account indirectAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='TestAccountL1' limit 1];
            Account directAcc = [Select id, Name,Crt_Custom_Parent_Account__c from  Account Where Crt_Client_Name__c='DirectAccountL1' limit 1];
           
            
            Crt_Account_Relationship__c accRelObj = new Crt_Account_Relationship__c(
                Crt_Relation_Type__c = 'Managed by',
                Crt_From_Account__c = directAcc.Id,
                Crt_To_Account__c = indirectAcc.Id,
                Crt_Start_Date__c = Date.today().addDays(-1),
                Crt_End_Date__c = Date.today().addDays(10)
            );
    
        Test.starttest();
            Insert accRelObj;
    
             List<Crt_Account_Relationship__c> result2 = [Select Id,Crt_From_Account__r.Crt_Revenue_Channel__c from Crt_Account_Relationship__c where Crt_To_Account__c =: indirectAcc.Id and Crt_From_Account__c =: directAcc.Id];
            Assert.areEqual('HoldCo',result2[0].Crt_From_Account__r.Crt_Revenue_Channel__c,'Custom Account team status is true');
    	Test.stoptest();

    }

    // Method added to test invocation of Eclerx service on account relationship insert
    @IsTest
    static void testInvokeEclerx(){
        Test.startTest();
        Account operationsAccount = [Select Id, Crt_Qualification_Status__c from Account where Crt_Client_Name__c = 'DirectAccountL1' limit 1];
        Account leAccount = [Select Id from Account where Crt_Client_Name__c = 'Legal Entity Account1' limit 1];
        Account serviceAccount = Crt_Test_Factory_Account.generate_ServiceAccount(operationsAccount.Id);
        serviceAccount.Name = 'Test_SA_for_Account_KYC';
        insert serviceAccount;
        Crt_Account_Relationship__c accRel = new Crt_Account_Relationship__c(
            Crt_From_Account__c = operationsAccount.Id,
            Crt_To_Account__c = leAccount.Id,
            Crt_Relation_Type__c = 'Billed to',
            Crt_Start_Date__c = Date.today().addDays(-1),
            Crt_End_Date__c = Date.today().addDays(10)
        );
        
        insert accRel;
        Assert.isNotNull(accRel.Id, 'Account relationship should be inserted successfully');
        Test.stopTest();
    }
}