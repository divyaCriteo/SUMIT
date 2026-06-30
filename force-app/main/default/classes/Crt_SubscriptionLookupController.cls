/**
* @File Name        : Crt_SubscriptionLookupController.cls
* @Description      : Class to get Active Subscriptions for SF1-25217
* @Author           : Mallesh Gavara (LTIM) 
* @Last Modified By : Mallesh Gavara (LTIM)
* @Last Modified On : Jan 23, 2025
* @Modification Log : Feb 20, 2026 Updated as part of SF1-25559
*==============================================================================
* Ver | Date           | Author              | Modification
*==============================================================================
* 
**/
public without sharing class Crt_SubscriptionLookupController {

    @AuraEnabled(cacheable=true)
    public static List<vlocity_cmt__Subscription__c> searchSubscriptions(String searchKey) {
        if (String.isBlank(searchKey)) {
            return new List<vlocity_cmt__Subscription__c>();
        }

        return [
            SELECT Id, Name,vlocity_cmt__AccountId__c 
            FROM vlocity_cmt__Subscription__c
            WHERE  vlocity_cmt__Status__c = 'Active' 
            AND Name LIKE :('%' + searchKey + '%')
            ORDER BY Name
            LIMIT 50
        ];
    }
}