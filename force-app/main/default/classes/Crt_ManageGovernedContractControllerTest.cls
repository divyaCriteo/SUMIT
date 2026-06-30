/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : Crt_ManageGovernedContractControllerTest
 * Description     : This is test class Crt_ManageGovernedContractController
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Jan 6, 2026  │ Subhashish Sahu(LTIM)   │ SF1-24707
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */
@IsTest
private class Crt_ManageGovernedContractControllerTest {

    private static final Id DIRECT_OPERATIONAL_ACCOUNT_RT_ID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
	private static final Id BUSSINESS_ACCOUNT_RT_ID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Business_Account').getRecordTypeId();

    @TestSetup
    static void setupData() {
		Account top = new Account(
            RecordTypeId = BUSSINESS_ACCOUNT_RT_ID,
            Name = 'Top Business',
            Crt_Client_Name__c='BusinessAccount',
            Crt_Platform__c = 'CGrowth',
            Crt_Client_Type__c = 'Retailer',
            Crt_Client_Sub_type__c='Retailer',
            Crt_Campaign_Currency__c='INR',
            Crt_Client_Status__c='New',
            Website='www.test.com',
            Crt_Sector__c='1',
            Crt_Vertical__c='200009',
            Crt_Sub_Vertical__c='159',
            Crt_Region__c='APAC',
            Crt_Country__c='IN',
            Crt_Account_Level__c='L3'
        );
        insert top;

        Account topMinusOneAcc = new Account(
            RecordTypeId = BUSSINESS_ACCOUNT_RT_ID,
            ParentId = top.Id, 	
            Name = 'Business L2',
            Crt_Client_Name__c='BusinessAccount2',
            Crt_Platform__c = 'CGrowth',
            Crt_Client_Type__c = 'Retailer',
            Crt_Client_Sub_type__c='Retailer',
            Crt_Campaign_Currency__c='INR',
            Crt_Client_Status__c='New',
            Website='www.test.com',
            Crt_Sector__c='1',
            Crt_Vertical__c='200009',
            Crt_Sub_Vertical__c='159',
            Crt_Region__c='APAC',
            Crt_Country__c='IN',
            Crt_Account_Level__c='L2'
        );
        insert topMinusOneAcc;

     
        Account lvl4 = new Account(
            RecordTypeId = DIRECT_OPERATIONAL_ACCOUNT_RT_ID,
			ParentId = topMinusOneAcc.Id, 	
            Name = 'Test lvl4',
            Crt_Client_Name__c='DirectOpAccount2',
            Crt_Platform__c = 'CGrowth',
            Crt_Client_Type__c = 'Retailer',
            Crt_Client_Sub_type__c='Retailer',
            Crt_Campaign_Currency__c='INR',
            Crt_Client_Status__c='New',
            Website='www.test555.com',
            Crt_Sector__c='2',
            Crt_Vertical__c='60',
            Crt_Sub_Vertical__c='125',
            Crt_Region__c='APAC',
            Crt_Country__c='IN',
            Crt_Account_Level__c='L1'
        );
		insert lvl4;
        Account lvl4b = new Account(
            RecordTypeId = DIRECT_OPERATIONAL_ACCOUNT_RT_ID,
            ParentId = topMinusOneAcc.Id, 	
            Name = 'Test lvl4bb',
            Crt_Client_Name__c='DirectOpAccount',
            Crt_Platform__c = 'CGrowth',
            Crt_Client_Type__c = 'Retailer',
            Crt_Client_Sub_type__c='Retailer',
            Crt_Campaign_Currency__c='INR',
            Crt_Client_Status__c='New',
            Website='www.test123.com',
            Crt_Sector__c='1',
            Crt_Vertical__c='200009',
            Crt_Sub_Vertical__c='159',
            Crt_Region__c='APAC',
            Crt_Country__c='IN',
            Crt_Account_Level__c='L1'
        );
		insert lvl4b;
        
        List<Contract> cons = new List<Contract>{
            new Contract(
                AccountId = top.Id,
                Status = 'Draft',
                Name = 'Principal Contract',
                Crt_whoispayor__c = 'Client'
            ),
            new Contract(
                AccountId = lvl4.Id,
                Status = 'Draft',
                Name = 'OpC L1',
                Crt_whoispayor__c = 'Client'
            ),
            new Contract(
                AccountId = lvl4b.Id,
                Status = 'Draft',
                Name = 'OpC L4',
                Crt_whoispayor__c = 'Client'
            )
        };
        insert cons;
        
        Account oAcc = [SELECT Id, Name FROM Account WHERE Crt_Client_Name__c = 'DirectOpAccount2' LIMIT 1];
		Contract opCont = [SELECT Id FROM Contract WHERE AccountId = :oAcc.Id LIMIT 1];

		vlocity_cmt__ContractVersion__c cv1 = Crt_Test_Data_Factory.generateContractVersion('CV-1', opCont.Id);
        //cv1.CRT_QuoteId__c = quote.Id;
        cv1.vlocity_cmt__Status__c = 'Active';
        insert cv1;
    }

    @IsTest
    static void testRetrieveContracts_Positive() {
        // Get the top business account created in setup
        Account top = [SELECT Id, Name FROM Account WHERE Name = 'Top Business' LIMIT 1];
        Contract principal = [SELECT Id FROM Contract WHERE AccountId = :top.Id LIMIT 1];

        Test.startTest();
        List<Crt_ManageGovernedContractController.OpContractsWrapper> result =
            Crt_ManageGovernedContractController.retrieveContracts(principal.Id, top.Id);
        Test.stopTest();
    }

    @IsTest
    static void testUpdateOperationalContracts_PositiveAndBulk() {
        Account top = [SELECT Id, Name FROM Account WHERE Name = 'Top Business' LIMIT 1];
        Contract principal = [SELECT Id FROM Contract WHERE AccountId = :top.Id LIMIT 1];
		
		Account oAcc = [SELECT Id, Name FROM Account WHERE Crt_Client_Name__c = 'DirectOpAccount2' LIMIT 1];
		Contract opCont = [SELECT Id FROM Contract WHERE AccountId = :oAcc.Id LIMIT 1];
        List<Id> idsToUpdate = new List<Id>{ opCont.Id};

        Test.startTest();
        Crt_ManageGovernedContractController.updateOperationalContracts(idsToUpdate, principal.Id);
        Test.stopTest();
    }
}