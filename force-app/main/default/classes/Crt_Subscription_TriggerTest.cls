@isTest
public class Crt_Subscription_TriggerTest {
    
    @isTest
    static void subscriptionInsertTest() {
        Id directAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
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
        
        vlocity_cmt__Subscription__c  subrec = new vlocity_cmt__Subscription__c (
        	name = 'testName',
        	vlocity_cmt__SubscriptionNumber__c = 'abc');
        
        Insert subrec;
        
        List<vlocity_cmt__Subscription__c> subList = [Select id from vlocity_cmt__Subscription__c ];
        System.assertEquals(true,subList.size() > 0,'Subscription created'); 
        
    }

}