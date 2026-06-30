public with sharing class Poc_ClientPlatformAccountController {
    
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
            vlocity_cmt__ContractId__r.Account.Crt_Platform__c,
            Crt_OpportunityId__r.Crt_Co_Marketing__c

            FROM vlocity_cmt__ContractVersion__c
            WHERE Id = :contractVersionId 
            LIMIT 1
        ];
        system.debug('contractVersionId'+contractVersionId);
        Id quoteAccountId;
        String accountName;
        String platform;
        Boolean isPrivateMarket;

        String orderCountry; 
        String orderCurrency;
        String platformCurrency;
        Boolean oppCoMarketing;
        String platformCountry;
        String suffix;
        String clientName;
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
                    'Crt_Managed_Agency__c, Crt_Managed_Agency__r.Name, ' +
                    'Crt_Co_Marketing__c ,Crt_Platform_Country__c  ' +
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
        else if(platform == 'CGrowth'){
            system.debug('Platform is CGrowth');
        Order[] orders = [SELECT Id, Crt_Platform_Country__c, Crt_Platform_Currency__c,Account.Crt_Country__c,Crt_Account_Name_Suffix__c,Account.Crt_Client_Name__c FROM Order
        WHERE Crt_Contract_Version__c = :contractVersionId LIMIT 1];
        vlocity_cmt__ContractTerm__c[] contractTerms = [Select Id,Crt_Contract_Term_Value__c from vlocity_cmt__ContractTerm__c where vlocity_cmt__ContractVersionId__c=:contractVersionId AND Crt_Contract_Term_Catalog__r.Crt_Term_Type__c='Billing Currency' limit 1];
        oppCoMarketing = version.Crt_OpportunityId__r.Crt_Co_Marketing__c;
       
        orderCountry = orders.size()> 0 ? orders[0].Crt_Platform_Country__c: '';
        orderCurrency = orders.size()> 0 ? orders[0].Crt_Platform_Currency__c: '';
        platformCurrency = contractTerms.size() > 0 ? contractTerms[0].Crt_Contract_Term_Value__c : '';
        platformCountry = orders.size()> 0 ? orders[0].Account.Crt_Country__c : '';
        suffix = version.Crt_OpportunityId__r.Crt_Co_Marketing__c == true ? 'Comarketing' : platformCurrency;
        clientName = orders.size() > 0 ? orders[0].Account.Crt_Client_Name__c : '';
        query +=
        ' AND Crt_Platform_Account_Type__c = \'Commerce Growth\' ' +
        ' AND Crt_Co_Marketing__c = :oppCoMarketing ' +
        ' AND Crt_Campaign_Currency__c = :orderCurrency ' +
        ' AND Crt_Platform_Country__c INCLUDES (:orderCountry) ';
        }

        serviceAccounts = Database.query(query);
        system.debug('serviceAccounts11'+serviceAccounts.size());
        system.debug('serviceAccounts'+serviceAccounts);
        ServiceAccountWrapper result = new ServiceAccountWrapper();
        result.accountName = accountName;
        result.serviceAccounts = serviceAccounts;
        result.operationAccountCountry = platformCountry;
        result.platformCurrency = platformCurrency;
        result.suffix = suffix;
        result.operationAccountClientName = clientName;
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

        @AuraEnabled public String platformCurrency;
        @AuraEnabled public String operationAccountCountry;
        @AuraEnabled public String suffix;
        @AuraEnabled public String operationAccountClientName;
    }
    
    
}