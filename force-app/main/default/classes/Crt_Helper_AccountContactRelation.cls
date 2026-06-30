public inherited sharing class Crt_Helper_AccountContactRelation {
    private static Map<String, Object> queryBinds;
    private static final string CLIENT_ONLY = 'Client only';
    private static final string AGENCY_ONLY = 'Agency Only';
    private static final string CLIENT_N_AGENCY = 'Client & Agency';
    
    public static list<vlocity_cmt__Subscription__c > getSubscriptionList(Set<String> accIdList, Boolean isIndirectOppAcc) {
        Date cutoff = Date.today().addMonths(-6);
        List<String> sendBillOptionList = new List<String>{CLIENT_ONLY,CLIENT_N_AGENCY};
            List<String> inValidStatusList = new List<String>{Label.Crt_Subscription_Status_Cancelled};
                String queryFields = 'Id,name, Crt_Contract_Version__r.CRT_QuoteId__r.Opportunity.AccountId, vlocity_cmt__Subscription__c.vlocity_cmt__AccountId__c, Crt_Contract_Version__r.CRT_QuoteId__r.AccountId,Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c,Crt_Contract_Version__r.Crt_Send_Bill_Option__c, vlocity_cmt__EndDate__c, Crt_Send_Bill_Option__c, vlocity_cmt__Status__c,vlocity_cmt__BillingAccountId__c, Crt_Contracted_OA_Agency__c,Crt_Contracted_Agency__c, Crt_Service_Account__c, Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c';
        String tempWhereClause = 'Crt_Contract_Version__r.CRT_QuoteId__r.Opportunity.AccountId IN:accIdList';
        if(isIndirectOppAcc){
            sendBillOptionList = new List<String>{AGENCY_ONLY,CLIENT_N_AGENCY};
                tempWhereClause = 'Crt_Contracted_OA_Agency__c IN:accIdList';
        }
        queryBinds = new Map<String,Object>{'accIdList' => accIdList,'inValidStatusList' => inValidStatusList, 'sendBillOptionList' => sendBillOptionList,'cutoff' => cutoff  };
            return (list<vlocity_cmt__Subscription__c >)getSObjectList(queryFields,'vlocity_cmt__Subscription__c',tempWhereClause+' And vlocity_cmt__Status__c NOT IN:inValidStatusList And Crt_Integration_Status__c =\'Active\'  And Crt_Send_Bill_Option__c IN:sendBillOptionList And (vlocity_cmt__EndDate__c >= :cutoff Or vlocity_cmt__EndDate__c = null)');
    }

       public static list<vlocity_cmt__Subscription__c> getSubscriptionListByLegalEntity(Set<String> leIdList, Boolean isAgencyLE) {
        Date cutoff = Date.today().addMonths(-6);
        List<String> inValidStatusList = new List<String>{
            Label.Crt_Subscription_Status_Cancelled
        };
        List<String> sendBillOptionList = isAgencyLE
            ? new List<String>{AGENCY_ONLY, CLIENT_N_AGENCY}
            : new List<String>{CLIENT_ONLY, CLIENT_N_AGENCY};

        String fieldName = isAgencyLE
            ? 'Crt_Contracted_Agency__c'
            : 'Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c';

        String queryFields = isAgencyLE
            ? 'Id, vlocity_cmt__AccountId__c,Crt_Contract_Version__r.CRT_QuoteId__r.AccountId,Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c,Crt_Contract_Version__r.Crt_Send_Bill_Option__c,Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c, vlocity_cmt__BillingAccountId__c, Crt_Contracted_OA_Agency__c, Name, vlocity_cmt__EndDate__c, Crt_Contracted_Agency__c, Crt_Service_Account__c, Crt_Send_Bill_Option__c, vlocity_cmt__Status__c'
            : 'Id, vlocity_cmt__AccountId__c,Crt_Contract_Version__r.CRT_QuoteId__r.AccountId,Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c,Crt_Contract_Version__r.Crt_Send_Bill_Option__c,Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c, vlocity_cmt__BillingAccountId__c, Crt_Contracted_OA_Agency__c, Name, vlocity_cmt__EndDate__c, Crt_Contracted_Agency__c, Crt_Service_Account__c, Crt_Send_Bill_Option__c, vlocity_cmt__Status__c';

        queryBinds = new Map<String,Object>{
            'leIdList' => leIdList,
            'inValidStatusList' => inValidStatusList,
            'sendBillOptionList' => sendBillOptionList,
            'cutoff' => cutoff   
        };

        return (List<vlocity_cmt__Subscription__c>)getSObjectList(
            queryFields,
            'vlocity_cmt__Subscription__c',
            fieldName + ' IN:leIdList' +
            ' AND vlocity_cmt__Status__c NOT IN:inValidStatusList' +
            ' AND Crt_Integration_Status__c = \'Active\'' +
            ' AND Crt_Send_Bill_Option__c IN:sendBillOptionList'+
            ' AND (vlocity_cmt__EndDate__c >= :cutoff Or vlocity_cmt__EndDate__c = null)'
        );
    }
    
    public static list<SObject> getSObjectList(String fields, String objectName, String whereClause) {
        String strFieldsQuery = 'select ' + fields + ' from ' + objectName;
        String strWhereQuery =  whereClause != null ?  ' where '+ whereClause : '';
        String strFinalQuery = strFieldsQuery + strWhereQuery;
        
        return Database.queryWithBinds(strFinalQuery,queryBinds,AccessLevel.SYSTEM_MODE);
    }
    
    public static List<String> getExistingSCRKeys(Set<String> contactSubKeys) {
        List<String> existingSCRKeys = new List<String>();
        
        List<Id> contactIds = new List<Id>();
        List<Id> subscriptionIds = new List<Id>();
        
        // Loop through each contact-subscription pair.
        for (String key : contactSubKeys) {
            List<String> parts = key.split(':');
            if (parts.size() == 2) {
                contactIds.add(parts[0]);  
                subscriptionIds.add(parts[1]);  
            }
        }
        
        // If no valid keys are provided, exit early.
        if (contactIds.isEmpty() || subscriptionIds.isEmpty()) {
            return existingSCRKeys;
        }
        
        // Query for the existing Subscription Contact Relationship records where both ContactId and SubscriptionId match.
        List<Crt_Subscription_Contact_Relationship__c> existingSCRs = [
            SELECT Id, Crt_Contact__c, Crt_Subscription__c,Crt_Source__c
            FROM Crt_Subscription_Contact_Relationship__c
            WHERE Crt_Contact__c IN :contactIds
            AND Crt_Subscription__c IN :subscriptionIds WITH SECURITY_ENFORCED
        ];
        
        // Populate the map with ContactId-SubscriptionId pairs as keys.
        for (Crt_Subscription_Contact_Relationship__c scr : existingSCRs) {
            String key = scr.Crt_Contact__c + ':' + scr.Crt_Subscription__c;
            existingSCRKeys.add(key);
        }
        
        return existingSCRKeys;
    }
    
}