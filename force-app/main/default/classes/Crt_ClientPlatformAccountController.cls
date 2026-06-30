/**
* @description       : SA selection/creation & Managed Agency, SF1-23937
* @author            : Ranjith Kumar M(LTIM)
* @group             : 
* @last modified on  : 09-11-2025
* @last modified by  : Ranjith Kumar M(LTIM)
* Modifications Log
* Ver   Date         Author                            Modification
* 1.0   09-11-2025   Ranjith Kumar M(LTIM)             Initial Version 
* 2.0   10-08-2025   Ranjith Kumar M(LTIM)             added Dynamic query for private market
* 3.0   18-02-2026   Udai KC(LTIM)                     modified Dynamic Query for Excluding Archived Account
* 4.0   27-02-2026   Jyotishna(LTIM)                   modified the query in include SA from Active subscriptions which is linked to CV.
* 5.0   26-03-2026   Udai KC(LTM)                      Fallback to vlocity_cmt__ContractId__r.Account when CRT_QuoteId__c is null.IITNC-7000
**/
public without sharing class Crt_ClientPlatformAccountController {
    
    @AuraEnabled(cacheable=true)
    public static ServiceAccountWrapper getServiceAccounts(string contractVersionId) {
        vlocity_cmt__ContractVersion__c version = [
            SELECT Id, CRT_QuoteId__c,
            CRT_QuoteId__r.Account.Name,
            Crt_Private_Market__c,
            CRT_QuoteId__r.Opportunity.crt_Private_Market__c,
            CRT_QuoteId__r.AccountId,
            CRT_QuoteId__r.Account.Crt_Region__c,
            CRT_QuoteId__r.Account.Crt_Platform__c,
            CRT_QuoteId__r.Account.Crt_Country__c,
            CRT_QuoteId__r.Account.Crt_Campaign_Currency__c,
            CRT_QuoteId__r.Account.Crt_Time_Zone__c,
            vlocity_cmt__ContractId__r.AccountId,
            vlocity_cmt__ContractId__r.Account.Name,
            vlocity_cmt__ContractId__r.Account.Crt_Platform__c
            FROM vlocity_cmt__ContractVersion__c
            WHERE Id = :contractVersionId 
            LIMIT 1
        ];
        system.debug('contractVersionId'+contractVersionId);
        Id quoteAccountId;
        String accountName;
        String platform;
        Boolean isPrivateMarket;
        if (version.CRT_QuoteId__c != null) {
            quoteAccountId = version.CRT_QuoteId__r.AccountId;
            accountName = version.CRT_QuoteId__r.Account.Name;
            platform = version.CRT_QuoteId__r.Account.Crt_Platform__c;
            isPrivateMarket = version.CRT_QuoteId__r.Opportunity.Crt_Private_Market__c;
        } else {
            quoteAccountId = version.vlocity_cmt__ContractId__r.AccountId;
            accountName = version.vlocity_cmt__ContractId__r.Account.Name;
            platform = version.vlocity_cmt__ContractId__r.Account.Crt_Platform__c;
            isPrivateMarket = version.Crt_Private_Market__c;
        }
        
        Set<Id> activeServiceAccountIds = new Set<Id>();
        for (vlocity_cmt__Subscription__c sub : [
        SELECT Crt_Service_Account__c
        FROM vlocity_cmt__Subscription__c
        WHERE Crt_Contract_Version__c  = :version.Id
        AND vlocity_cmt__Status__c = 'Active'
    	]) {
        	activeServiceAccountIds.add(sub.Crt_Service_Account__c);
    	}
        List<Account> serviceAccounts;
        String query = 'SELECT Id, Name, Phone, Crt_Platform__c, Crt_Platform_Account_Type__c, ' +
                    'Crt_Campaign_Currency__c, Crt_Time_Zone__c, Crt_Country__c, ' +
                    'toLabel(Crt_Country__c) Crt_Country_Label__c, ' +
                    'Crt_Client_Type__c, CurrencyIsoCode, Crt_Platform_ID__c, ' +
                    'Crt_Managed_Agency__c, Crt_Managed_Agency__r.Name ' +
                    'FROM Account ' +
                    'WHERE RecordType.DeveloperName = \'Crt_RT_Account_Direct_Service_Account\' ' +
            		'AND Crt_Integration_Status__c != \'Archived\' ' +        
            		'AND (ParentId = :quoteAccountId '; 
        
        if (!activeServiceAccountIds.isEmpty()) {
    		query += ' OR Id IN :activeServiceAccountIds ';
		}
        
        query += ')';

        if (platform == 'CMax' && isPrivateMarket == true) {
            query += 'AND (Crt_Platform_Account_Type__c = \'Brand PM\' OR Crt_Platform_Account_Type__c = \'Seller PM\')';
        }else if(platform == 'CMax' && isPrivateMarket == false){
            query += 'AND (Crt_Platform_Account_Type__c = \'Brand\' OR Crt_Platform_Account_Type__c = \'Seller\')';
        }else if(platform == 'CYield'){
            query += 'AND (Crt_Platform_Account_Type__c = \'Retailer\' OR Crt_Platform_Account_Type__c = \'Seller\')';
        }

        serviceAccounts = Database.query(query);
        system.debug('serviceAccounts11'+serviceAccounts.size());
        system.debug('serviceAccounts'+serviceAccounts);
        ServiceAccountWrapper result = new ServiceAccountWrapper();
        result.accountName = accountName;
        result.serviceAccounts = serviceAccounts;

        return result;
    }
 
	@AuraEnabled(cacheable=true)
    public static List<Contact> searchContacts(String keyword) {
        return [
            SELECT Id, Name, Email, Phone 
            FROM Contact 
            WHERE  vlocity_cmt__Status__c = 'Active' AND Name LIKE :('%' + keyword + '%') LIMIT 20
        ];
    }    

    public class ServiceAccountWrapper {
        @AuraEnabled public String accountName;
        @AuraEnabled public List<Account> serviceAccounts;
        @AuraEnabled public String useCase;
    }
    
    
}