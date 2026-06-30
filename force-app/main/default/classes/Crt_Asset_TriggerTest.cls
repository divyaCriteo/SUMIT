@Istest
public class Crt_Asset_TriggerTest {
     
    @TestSetup
    static void makeData(){ 
        Id directAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();

		Account directAccountL1 = new Account(RecordTypeId = directAccount,
                                            Crt_Client_Name__c='DirectAccountL1',
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Type__c = 'Retailer',
                                            Crt_Client_Sub_type__c = 'Retailer',
                                            Crt_Client_Status__c = 'Live',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN',
                                            Crt_Account_Level__c = 'L1');
        Insert directAccountL1;
		

        Contact conRec = new Contact(
                                          AccountId = directAccountL1.Id,
                                          Salutation = 'Ms.',
                                          LastName = 'testLastName',
                                          FirstName='testFirstName',
                                          Email='pelika.gupta@salesforce.com');
        Insert conRec;

    
        
        Asset asset1 = new Asset(
            	Name = 'TestAsset',
        		CurrencyIsoCode = 'EUR',
            	AccountId = directAccountL1.Id,
            	ContactId =conRec.Id
        		);
        
        Insert asset1;
    }
	
    @isTest
    static void assetCreationTest() {
        List<Asset> assetList = [Select id from Asset];
      System.assertEquals(true,assetList.size() > 0,'Asset is created');
    }
}