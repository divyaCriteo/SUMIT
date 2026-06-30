public with sharing class Crt_SubscriptionCRController {
    @AuraEnabled(cacheable=true)
    public static List<Crt_Subscription_Contact_Relationship__c> getBySubscription(Id subscriptionId, Integer limitSize) {
        if (subscriptionId == null) return new List<Crt_Subscription_Contact_Relationship__c>();

        Integer effectiveLimit = (limitSize == null || limitSize <= 0) ? 2000 : limitSize;


        return [
            SELECT
                Id,
                Name,
                Crt_Subscription__c,
                Crt_Source__c,
                Crt_Integration_Status__c,

                Crt_Contact__c,
                Crt_Contact__r.Name,
                Crt_Contact__r.Email,

                Crt_Contact__r.CRT_Contact_Type__c,
                Crt_Contact__r.vlocity_cmt__Status__c,
                Crt_Contact__r.Crt_Email_Status__c,


                Crt_Subscription__r.Crt_Send_Bill_Option__c


            FROM Crt_Subscription_Contact_Relationship__c
            WHERE Crt_Subscription__c = :subscriptionId
            LIMIT :effectiveLimit
        ];
    }
}