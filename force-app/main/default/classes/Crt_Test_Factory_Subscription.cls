@isTest
public  class Crt_Test_Factory_Subscription {
    public static vlocity_cmt__Subscription__c generateSubscription(String subscriptionName , Id operationnalAccountId , Id serviceAccountId){
        vlocity_cmt__Subscription__c subscriptionRecord = new vlocity_cmt__Subscription__c(
                                                        Name = subscriptionName,
                                                        vlocity_cmt__StartDate__c = datetime.now(),
                                                        vlocity_cmt__EndDate__c = datetime.now().addDays(20),
                                                        vlocity_cmt__AccountId__c = operationnalAccountId,
                                                        Crt_Service_Account__c = serviceAccountId,                                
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
        return subscriptionRecord;

    }
}