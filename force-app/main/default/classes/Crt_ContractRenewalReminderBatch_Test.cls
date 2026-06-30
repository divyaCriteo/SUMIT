/**
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
* Class Name      : Crt_ContractRenewalReminderBatch_Test
* Author          : Jyotishna Choudhury
* Created Date    : Mar 19, 2026
* Last Modified By: Jyotishna Choudhury
* Last Modified On: Mar 19, 2026
* Description     : Test class for Crt_ContractRenewalReminderBatch
*  
* Change History  :
*  Date          │   Author            │   Change
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*  Mar 19, 2026  │ Jyotishna Choudhury │ Initial version
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*/
@isTest
public class Crt_ContractRenewalReminderBatch_Test {
    
    @testSetup
    static void setupData() {
        
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        
        User manager = new User(
            Alias = 'mgr',
            Email = 'mgr@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Manager',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'Asia/Kolkata',
            ProfileId = adminProfile.Id,
            Username = 'mgr' + System.currentTimeMillis() + '@test.com'
        );
        insert manager;
        
        User salesUser = new User(
            Alias = 'sales',
            Email = 'sales@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Sales',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'Asia/Kolkata',
            ProfileId = p.Id,
            Username = 'sales' + System.currentTimeMillis() + '@test.com',
            ManagerId = manager.Id,
            Crt_STO_Level2_Desc__c = 'AMERICAS',
            Crt_Job_Function_Group__c ='Sales User',
            Crt_Job_Function__c = 'Sales'
        );
        insert salesUser;
        
        System.runAs(manager){
            Crt_Test_Data_Factory.ProductWrapper objPWrap= new Crt_Test_Data_Factory.ProductWrapper();
            objPWrap.productName = 'CYield - Onsite';
            objPWrap.productCode = 'BRL4';
            objPWrap.description =  'Test';
            objPWrap.productFamily = 'CYIELD';
            objPWrap.productType = 'Product';
            objPWrap.subtype = 'Amount';
            objPWrap.sendToBrim = 'No';
            
            Product2 objProduct = Crt_Test_Data_Factory.generateProduct(objPWrap);
            insert objProduct;
            
            Pricebook2 pb = Crt_Test_Data_Factory.generateCustomPriceBook('CMax', 'Test Cmax pricebook');
            insert pb;
            
            PricebookEntry objPricebookEntry = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id,Test.getStandardPricebookId());
            PricebookEntry objPricebookEntryCust = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id,pb.Id);
            insert new List<PricebookEntry>{objPricebookEntry,objPricebookEntryCust};
                
                Account oa = Crt_Test_Data_Factory.generateDirectOperationAccount('CYield','','www.google.com'); 
            oa.Name = 'Operational Account';
            insert oa;
            
            Id cyieldRtId = [
                SELECT Id FROM RecordType
                WHERE SObjectType = 'Contract'
                AND DeveloperName = 'CRT_RT_Contract_Operational_CYield'
                LIMIT 1
            ].Id;
            
            Contract contract = Crt_Test_Data_Factory.generateContract(oa.Id,'Operational');
            contract.Status = 'Draft';
            contract.OwnerId = salesUser.Id;
            contract.RecordTypeId = cyieldRtId;
            contract.StartDate = Date.today();
            contract.EndDate = Date.today().addDays(30);
            contract.Crt_Termination_Process__c = 'Natural expiration';
            contract.Crt_Renewal_Reminder_Sent__c = false;
            insert contract;
            
            Id coreRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Core').getRecordTypeId();
            
            Crt_Account_Team_Membership__c custAccTeamObj = New  Crt_Account_Team_Membership__c(
                recordTypeID = coreRT,
                Crt_Account__c = oa.Id,
                Crt_Platfrom__c = 'CYield',
                Crt_User__c = salesUser.Id,
                Crt_Team_Role__c = 'Sales',
                Crt_Start_Date__c = Date.today()
            );
            
            Insert custAccTeamObj;
            
            Group g = new Group(
                Name = 'DealDesk_AMERICAS',
                DeveloperName = 'DealDesk_AMERICAS',
                Type = 'Regular'
            );
            insert g;
            
            GroupMember gm = new GroupMember(
                GroupId = g.Id,
                UserOrGroupId = salesUser.Id
            );
            insert gm;
        } 
        
    }
    
    @isTest
    static void testBatchExecution() {
        
        Test.startTest();
        
        
        Crt_ContractRenewalReminderBatch batch = new Crt_ContractRenewalReminderBatch();
        Database.executeBatch(batch, 1);
        
        Test.stopTest();
        Contract updatedContract = [
            SELECT Crt_Renewal_Reminder_Sent__c
            FROM Contract
            LIMIT 1
        ];
        
        System.assertEquals(true, updatedContract.Crt_Renewal_Reminder_Sent__c,'Contract should be marked as reminder sent');
    }
    
    @isTest
    static void testSchedulerExecution() {
        
        Test.startTest();
        
        String cronExp = '0 0 0 1 1 ? 2099';
        
        System.schedule(
            'Test CYIELD Renewal Reminder Job',
            cronExp,
            new Crt_ContractRenewalReminderScheduler()
        );
        
        Test.stopTest(); // This will execute scheduler + batch
    }
        
}