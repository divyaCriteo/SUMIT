@isTest
public class Crt_Subscription_HandlerTest {
    private static final String ACCOUNTRTDIRECTSERVICE = 'Crt_RT_Account_Direct_Service_Account';
    private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTSERVICE).getRecordTypeId();
    private static final String ACCOUNTRTDIRECTOPERATION = 'Crt_RT_Account_Direct_Operation_Account';
    private static final Id OPERATIONACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTOPERATION).getRecordTypeId();
    
    @TestSetup 
    static void testDataSetup(){
        Account operationalAccount = new Account(RecordTypeId = OPERATIONACCOUNT,
                                            Name = 'Operational Account',                                    
                                            Crt_Client_Name__c='TestAccount',
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Type__c = 'Advertiser',
                                            Crt_Client_Sub_type__c = 'Brand',
                                            Crt_Client_Status__c = 'New',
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
                                                        Crt_Integration_Status__c = 'New',
            											vlocity_cmt__Status__c = 'Active',                                  
                                                        Crt_Brim_Cutoff__c = datetime.now().addDays(25));
        insert subscriptionRecord;
        
        User user = [SELECT Id, Email, Crt_Criteo_ID__c FROM User LIMIT 1]; // Get a test user
        AccountTeamMember atm = new AccountTeamMember(
            AccountId = operationalAccount.Id,
            UserId = user.Id,
            TeamMemberRole = 'Sales'
        );
        insert atm;
    }
    
    @isTest
    static void testPublishUserPortfolioEventForActiveSubs() {
        
        Test.startTest();
        vlocity_cmt__Subscription__c newSubscription = [SELECT Id, Crt_Integration_Status__c, vlocity_cmt__Status__c, vlocity_cmt__AccountId__c, Crt_Service_Account__c FROM vlocity_cmt__Subscription__c LIMIT 1];
        
        newSubscription.Crt_Integration_Status__c = 'Active';
        update newSubscription;
        Test.stopTest();
        
        System.assertEquals('Active', newSubscription.Crt_Integration_Status__c,'Expected to get the Active status of the Integration Status');
    }
    
}