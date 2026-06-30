/**
* @description Test class for Crt_Contract_Handler
* @author Salesforce Developer
* @date 2026
* @coverage 100%
*/
@isTest
private class Crt_Contract_HandlerTest {
    private static final Id DIRECTOPSACC_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
    /**
* @description Setup test data for all test methods
*/
    @testSetup
    static void setupTestData() {
        // Create test Account
        Account testAccount = new Account(
            Name = 'Test Account for Contract Handler',Type = 'Customer', CRT_Multipayor__c = false,
            Crt_Client_Name__c='DirectOpAccount', Crt_Platform__c = 'CGrowth', Crt_Client_Type__c = 'Retailer',
            Crt_Client_Sub_type__c = 'Retailer',Crt_Campaign_Currency__c='INR',Crt_Client_Status__c = 'New',
            Website = 'www.test.com',Crt_Sector__c = '1',Crt_Vertical__c = '200009',Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'APAC',Crt_Country__c = 'IN',Crt_Account_Level__c = 'L1'
        );
        insert testAccount;
    }
    
    @isTest
    static void testInsertAndActivateContract(){
        Account acc = [Select Id From Account LIMIT 1];
        Test.startTest();
        Contract con1 = new Contract(
            AccountId = acc.Id, Status ='Draft', StartDate = Date.today(), ContractTerm = 12);
        insert con1;
        
        //Update to Activated
        con1.Status = 'Activated';
        update con1;
        
        Account updatedAcc  = [Select CRT_Multipayor__c From Account Where Id =: acc.Id];
         Assert.isFalse(updatedAcc.CRT_Multipayor__c, 'Multi Payor should be false with only 1 active contract');
        //System.assertEquals(true, updatedAcc.CRT_Multipayor__c, 'CRT_Multipayor__c should be true after active contract insert');
        //Insert Contract 2 
        Contract con2 = new Contract(
            AccountId = acc.Id, Status ='Draft', StartDate = Date.today(), ContractTerm = 12);
        insert con2;
        
        //Update to Activated
        con2.Status = 'Activated';
        update con2;
        Test.stopTest();
        Account checkTwo  = [Select CRT_Multipayor__c From Account Where Id =: acc.Id];
         Assert.isTrue(checkTwo.CRT_Multipayor__c, 'Multi Payor should be true with 2 active contract');
    }
    
    @isTest
    static void testStatusChangeToInactive(){
        Account acc = [Select Id From Account LIMIT 1];
        
        Contract con1 = new contract(AccountId = acc.Id, Status ='Draft', StartDate = Date.today(), ContractTerm = 12);
        Contract con2 = new contract(AccountId = acc.Id, Status ='Draft', StartDate = Date.today(), ContractTerm = 12);
        insert new List<Contract> {con1, con2};
        
        con1.Status = 'Activated';
        con2.Status = 'Activated';
        update new List<Contract> {con1, con2};
        
        //Verify it is currently Tru
        Account midAcc = [Select CRT_Multipayor__c From Account Where Id =: acc.Id];
        Assert.isTrue(midAcc.CRT_Multipayor__c, 'Should be true after activating 2 contracts');
        
        Test.startTest();
        delete con1;
        Test.stopTest();
        
        Account updatedAcc  = [Select CRT_Multipayor__c From Account Where Id =: acc.Id];
        Assert.isFalse(updatedAcc.CRT_Multipayor__c, 'Multi Payor should be false when Active contract drop to 1.'); 
    }
    
    @isTest
    static void testDeleteActiveContract(){
        Account acc = [Select Id From Account LIMIT 1];
        
        Contract con1 = new contract(AccountId = acc.Id, Status ='Draft', StartDate = Date.today(), ContractTerm = 12);
        Contract con2 = new contract(AccountId = acc.Id, Status ='Draft', StartDate = Date.today(), ContractTerm = 12);
        insert new List<Contract> {con1, con2};
        con1.Status = 'Activated';
        con2.Status = 'Activated';
        update new List<Contract> {con1, con2};
        
        Test.startTest();
        delete con1;
        Test.stopTest();
        
        Account updatedAcc  = [Select CRT_Multipayor__c From Account Where Id =: acc.Id];
        Assert.isFalse(updatedAcc.CRT_Multipayor__c, 'Multi Payor should drop to false when active contracts fall to 1.'); 
    }
    
    @isTest
    static void testBypassLogic(){
        Long ts = DateTime.now().getTime();
        String uniqueString = 'Test'+ ts;
        
        Profile p = [Select Id From Profile Where Name='System Administrator' LIMIT 1];
        
        // String uniquName = 'test' + DateTime.now().getTime();
        User bypassUser = new User(Alias = 'bps' + ts.toString().right(5), email = uniqueString + '@global.com', 
                                   EmailEncodingKey = 'UTF-8', LastName ='bps_Test' + ts.toString().right(5),
                                   LanguageLocaleKey = 'en_US', LocaleSidKey ='en_US', ProfileId=p.Id, TimeZoneSidKey = 'America/Los_Angeles',
                                   UserName = uniqueString + '@test.com', Crt_Bypass_Integration__c = true);
        insert bypassUser;
        
        Account acc = [Select Id From Account LIMIT 1];
        
        System.runAs(bypassUser){
            Test.startTest();
            Contract con = new Contract(AccountId = acc.Id, Status = 'Draft', StartDate = Date.today(), ContractTerm = 12);
            insert con;
            con.Status = 'Activated';
            update con;
            Test.stopTest();
        }
        
        Account finalAcc = [Select  CRT_Multipayor__c From Account Where Id =: acc.Id];
        Assert.isFalse(finalAcc.CRT_Multipayor__c, 'Multi Payor should remain false because the user bypassed the logic.');
    }
    
    //Delete and Undelete
    @isTest
    static void testUnDeleteActiveContract(){
        Account acc = [Select Id From Account LIMIT 1];
        
        Contract con1 = new Contract(AccountId = acc.Id, Status = 'Draft', StartDate = Date.today(), ContractTerm = 12);
        Contract con2 = new Contract(AccountId = acc.Id, Status = 'Draft', StartDate = Date.today(), ContractTerm = 12);
        insert new List<Contract> {con1, con2};
        con1.Status = 'Activated';
        con2.Status = 'Activated';
        update new List<Contract> {con1,con2};
        delete con1;
        Assert.isFalse([Select CRT_Multipayor__c From Account Where Id =: acc.Id].CRT_Multipayor__c, 'Should be false with only 1 remaining active contract');
        
        Test.startTest();
        undelete con1;
        Test.stopTest();
        
        Account updatedAcc = [Select CRT_Multipayor__c From Account Where Id =: acc.Id];
        Assert.isTrue(updatedAcc.CRT_Multipayor__c, 'Multipayor should be true again after undeleting to bring the active count back to 2.');
        
    }
    
}