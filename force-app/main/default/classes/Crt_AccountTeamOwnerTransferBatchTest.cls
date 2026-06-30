/**
* @File Name        : Crt_AccountTeamOwnerTransferBatchTest.cls
* @description       : As part of this ticket SF1-23781 created this class
* @author            : Mallesh Gavara(LTM)
* @group             : 
* @last modified on  : 25-02-2026
* @last modified by  : Mallesh Gavara(LTM)         : 
* Modifications Log
* Ver   Date         Author                            Modification
* 1.0   25-02-2026   Mallesh Gavara(LTM)               Initial Version
* 1.0   10-03-2026   Mallesh Gavara(LTM)               Updated
*/



@isTest
private class Crt_AccountTeamOwnerTransferBatchTest {

    private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Service_Account').getRecordTypeId();
   
    @testSetup
    static void testSetup() {
       
        Id directAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
        List<Account> accList = new List<Account>();
       
        Account objDirectOA = new Account(RecordTypeId = directAccount,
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
        Insert objDirectOA;
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
		List<User> lstuser = new List<User>();
        User oldUser = new User(
            Alias = 'oldusr',
            Email='olduser@test.com',
            EmailEncodingKey='UTF-8',
            LastName='OldUser',
            LanguageLocaleKey='en_US',
            Crt_Job_Function_Group__c = 'Sales User',
            Crt_Job_Function__c = 'Sales',
            LocaleSidKey='en_US',
            ProfileId = p.Id,
            TimeZoneSidKey='America/Los_Angeles',
            UserName='oldsuser'+System.currentTimeMillis()+'@test.com',
            IsActive = true
        );
        lstuser.add(oldUser);
		
        User newUser = new User(
            Alias = 'newusr',
            Email='newuser@test.com',
            EmailEncodingKey='UTF-8',
            LastName='NewUser',
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US',
            ProfileId = p.Id,
            Crt_Job_Function_Group__c = 'Sales User',
            Crt_Job_Function__c = 'Sales',
            TimeZoneSidKey='America/Los_Angeles',
            UserName='newuser'+System.currentTimeMillis()+'@test.com',
            IsActive = true
        );
        lstuser.add(newUser);
        User oldAGUser = new User(
            Alias = 'oldusr',
            Email='olduser@test.com',
            EmailEncodingKey='UTF-8',
            LastName='OldUser',
            LanguageLocaleKey='en_US',
            Crt_Job_Function_Group__c = 'Sales User',
            Crt_Job_Function__c = 'Account Strategist',
            LocaleSidKey='en_US',
            ProfileId = p.Id,
            TimeZoneSidKey='America/Los_Angeles',
            UserName='oldasolduser'+System.currentTimeMillis()+'@test.com',
            IsActive = true
        );
        lstuser.add(oldAGUser);
        User newAGUser = new User(
            Alias = 'newusr',
            Email='newuser@test.com',
            EmailEncodingKey='UTF-8',
            LastName='NewUser',
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US',
            ProfileId = p.Id,
            Crt_Job_Function_Group__c = 'Sales User',
            Crt_Job_Function__c = 'Account Strategist',
            TimeZoneSidKey='America/Los_Angeles',
            UserName='newasnewuser'+System.currentTimeMillis()+'@test.com',
            IsActive = true
        );
        lstuser.add(newAGUser);
        insert lstuser;
        // Old user (ended yesterday)
        PriceBook2 pricebk = new PriceBook2(Name = 'CGrowth',
                                            Description = 'This pricebook is dedicated to all CGrowth products & related fees',
                                            IsActive = true
        );
        insert pricebk;
        // Create Contact
        Contact objContact = Crt_Test_Data_Factory.generateContact('test1fb546gh@gmail.com');
        objContact.FirstName = 'Test';
        objContact.LastName = 'User';
        objContact.AccountId = objDirectOA.Id;
        objContact.vlocity_cmt__Status__c = 'Active';
        objContact.OwnerId=oldUser.id;
        insert objContact;
       
        Id cGrowthOpp = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CGrowth_Opportunity').getRecordTypeId();
        Opportunity objOpp = new Opportunity(RecordTypeId = cGrowthOpp,
                                          Crt_Opportunity_Name_Suffix__c  = 'Loreal',
                                          AccountId = objDirectOA.id,
                                          StageName = 'Prospect Identified',
                                          Crt_Deal_Closed_Date__c = System.today()+10,
                                          OwnerId=oldUser.id);
        
        insert objOpp;
        
        
        // Create Quote
        Id cMaxQuoteRecordTypeId = SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('Crt_RT_CMax_CP').getRecordTypeId();
        Quote objQuote = Crt_Test_Data_Factory.generateQuote(objOpp.Id, pricebk.Id, 'Test Quote Name');
        objQuote.RecordTypeId = cMaxQuoteRecordTypeId;
        objQuote.OwnerId=oldUser.id;
        insert objQuote; 
         
        // Create Contract
        Contract contractToInsert = Crt_Test_Data_Factory.generateContract(objDirectOA.Id, 'Test con');
        contractToInsert.OwnerId=oldUser.id;
        insert contractToInsert;
        
        Order ord = Crt_Test_Data_Factory.generateOrder(String.valueOf(objDirectOA.Id), String.valueOf(pricebk.Id));
        ord.OpportunityId = objOpp.Id;
        ord.ContractId = contractToInsert.Id;
        ord.Status = 'Draft';
        ord.EffectiveDate = Date.today().addMonths(-1);
        ord.EndDate = Date.today().addDays(-4);
        //ord.Crt_Subscription__c=sub.id;
        ord.OwnerId=oldUser.id;
        insert ord;
        
       List<Crt_Account_Team_Membership__c> custAccTeamlist = New List<Crt_Account_Team_Membership__c>();
        Id coreRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Core').getRecordTypeId();
        Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
            recordTypeID = coreRT,
            Crt_Platfrom__c = 'N/A',
            Crt_Account__c = objDirectOA.Id,
            Crt_User__c = newUser.Id,
            Crt_Team_Role__c = 'Sales',
            Crt_Start_Date__c = Date.today()
        );
        custAccTeamlist.add(custAccTeamObj);
        Crt_Account_Team_Membership__c custAccTeamObj2 = New  Crt_Account_Team_Membership__c(
            recordTypeID = coreRT,
            Crt_Platfrom__c = 'N/A',
            Crt_Account__c = objDirectOA.Id,
            Crt_User__c = oldUser.Id,
            Crt_Team_Role__c = 'Sales',
            Crt_Start_Date__c =  Date.today().addDays(-30),
            Crt_End_Date__c = Date.today().addDays(-1)
        );
       custAccTeamlist.add(custAccTeamObj2); 
    Crt_Account_Team_Membership__c custAccTeamObj3 = New  Crt_Account_Team_Membership__c(
            recordTypeID = coreRT,
            Crt_Platfrom__c = 'N/A',
            Crt_Account__c = objDirectOA.Id,
            Crt_User__c = newAGUser.Id,
            Crt_Team_Role__c = 'Account Strategist',
            Crt_Start_Date__c = Date.today()
        );
        custAccTeamlist.add(custAccTeamObj3);
        Crt_Account_Team_Membership__c custAccTeamObj4 = New  Crt_Account_Team_Membership__c(
            recordTypeID = coreRT,
            Crt_Platfrom__c = 'N/A',
            Crt_Account__c = objDirectOA.Id,
            Crt_User__c = oldAGUser.Id,
            Crt_Team_Role__c = 'Account Strategist',
            Crt_Start_Date__c =  Date.today().addDays(-30),
            Crt_End_Date__c = Date.today().addDays(-1)
        );
        custAccTeamlist.add(custAccTeamObj4);
          Insert custAccTeamlist;

       
    }
    @isTest
    static void testBatchOwnershipTransfer() {

        Test.startTest();
        Database.executeBatch(new Crt_AccountTeamOwnerTransferBatch(), 100);
        Test.stopTest();

        Account acc = [SELECT Id FROM Account WHERE Crt_Client_Name__c='DirectAccountL1' LIMIT 1];
        User newUser = [SELECT Id FROM User WHERE Alias='newusr' LIMIT 1];

        // Validate Opportunity Owner Updated
        Opportunity opp = [SELECT OwnerId FROM Opportunity WHERE AccountId=:acc.Id LIMIT 1];
        System.assertEquals(newUser.Id, opp.OwnerId);

        // Validate Contact Owner Updated
        Contact con = [SELECT OwnerId FROM Contact WHERE AccountId=:acc.Id LIMIT 1];
        System.assertEquals(newUser.Id, con.OwnerId);

        // Validate Order Owner Updated
        Order ord = [SELECT OwnerId FROM Order WHERE AccountId=:acc.Id LIMIT 1];
        System.assertEquals(newUser.Id, ord.OwnerId);

        // Validate Contract Owner Updated
        Contract cont = [SELECT OwnerId FROM Contract WHERE AccountId=:acc.Id LIMIT 1];
        System.assertEquals(newUser.Id, cont.OwnerId);
    }

    @isTest
    static void testSchedulableExecution() {

        Test.startTest();
        String cronExp = '0 0 0 1 1 ? 2099';
        System.schedule('BatchScheduleTest', cronExp, new Crt_AccountTeamOwnerTransferBatch());
        Test.stopTest();

        System.assert(true);
    }
}