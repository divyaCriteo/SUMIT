/**
* @File Name        : Crt_SubscriptionLookupControllerTest.cls
* @Description      : Class to get Active Subscriptions for SF1-25217
* @Author           : Mallesh Gavara (LTIM) 
* @Last Modified By : Mallesh Gavara (LTIM)
* @Last Modified On : Jan 23, 2025
* @Modification Log : Feb 20, 2026 as part of SF1-25559
*==============================================================================
* Ver | Date           | Author              | Modification
*==============================================================================
* 
**/
@IsTest
public class Crt_SubscriptionLookupControllerTest {
  private static final String ACCOUNTRTDIRECTSERVICE = 'Crt_RT_Account_Direct_Service_Account';
  private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTSERVICE).getRecordTypeId();
  private static final Id DIRECTOPSACC_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();

    @testSetup
    static void setupTestData() {
             Account operationalAccount = new Account(RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
                                            Name = 'Operational Account',                                    
                                            Crt_Client_Name__c='TestAccount',
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Type__c = 'Advertiser',
                                            Crt_Client_Sub_type__c = 'Brand',
                                            Crt_Client_Status__c = 'Live',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN');
            insert operationalAccount;
            Account serviceAccount = new Account(RecordTypeId = DIRECTSERVICEACCOUNT,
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
                                            ParentId = operationalAccount.Id);
             insert serviceAccount;
            vlocity_cmt__Subscription__c subscriptionRecord = new vlocity_cmt__Subscription__c(Name = 'TestSubscription',
                                                        Crt_SF1_GUID__c = 'Test001GUID',
                                                        vlocity_cmt__StartDate__c = datetime.now(),
                                                        vlocity_cmt__EndDate__c = datetime.now().addDays(20),
                                                        vlocity_cmt__AccountId__c = operationalAccount.Id,
                                                        Crt_Service_Account__c = serviceAccount.Id,                                
                                                        Crt_Override_Criteo_Entity__c = 'CRITEO Advertising (Beijing)',
                                                        Crt_Grouping_Option__c = 'Client',
                                                        Crt_Send_Bill_Option__c = 'Client & Agency',
                                                        Crt_Custom_Billing_Group__c = 'test billing group',
                                                        Crt_Split_Option__c = 'By Campaign',
                                                        Crt_Payment_Method__c = 'Transfer',
                                                        Crt_StripeID__c = 'Stripe ID',
                                                        vlocity_cmt__SubscriptionNumber__c = 'S-002',
                                                        Crt_Integration_Status__c = 'Active',
                                                        vlocity_cmt__Status__c = 'Active',                                  
                                                        Crt_Brim_Cutoff__c = datetime.now().addDays(25));
        insert subscriptionRecord;  
    }

    @IsTest
    static void testSearchSubscriptions_WithValidSearchKey() {
        Test.startTest();

        List<vlocity_cmt__Subscription__c> results =
            Crt_SubscriptionLookupController.searchSubscriptions('Test');

        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assert(results.size() > 0, 'At least one Subscription should be returned');

        for (vlocity_cmt__Subscription__c sub : results) {
            System.assert(
                sub.Name.contains('Test'),
                'Returned subscription name should match search key'
            );
        }
    }

    @IsTest
    static void testSearchSubscriptions_WithNoMatch() {
        Test.startTest();

        List<vlocity_cmt__Subscription__c> results =
            Crt_SubscriptionLookupController.searchSubscriptions('NoMatchValue');

        Test.stopTest();

        System.assertEquals(
            0,
            results.size(),
            'No subscriptions should be returned for non-matching search key'
        );
    }

    @IsTest
    static void testSearchSubscriptions_WithBlankSearchKey() {
        Test.startTest();

        List<vlocity_cmt__Subscription__c> results =
            Crt_SubscriptionLookupController.searchSubscriptions('');

        Test.stopTest();

        System.assertEquals(
            0,
            results.size(),
            'Blank search key should return an empty list'
        );
    }
}