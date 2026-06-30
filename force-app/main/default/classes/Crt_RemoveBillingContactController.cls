public with sharing class Crt_RemoveBillingContactController {

    private static final String BILL_CONTACT_ROLE = 'Bill Contact';

    public class RemoveContextDTO {
        @AuraEnabled public Id scrId;
        @AuraEnabled public Id subscriptionId;
        @AuraEnabled public Id contactId;
        @AuraEnabled public String contactName;
        @AuraEnabled public String contactEmail;
        @AuraEnabled public String contactType;
        @AuraEnabled public String sourceLabel;
        @AuraEnabled public Id targetAccountId;
    }

    public class ImpactedSubscriptionDTO {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public String whoReceivesBill;
        @AuraEnabled public String clientLe;
        @AuraEnabled public String agencyLe;
        @AuraEnabled public String status;
        @AuraEnabled public String whoIsPayor;
    }

    @AuraEnabled(cacheable=false)
    public static RemoveContextDTO getRemoveContext(Id scrId) {
        Crt_Subscription_Contact_Relationship__c scr = fetchScr(scrId);

        RemoveContextDTO dto = new RemoveContextDTO();
        dto.scrId = scr.Id;
        dto.subscriptionId = scr.Crt_Subscription__c;
        dto.contactId = scr.Crt_Contact__c;
        dto.contactName = scr.Crt_Contact__r.Name;
        dto.contactEmail = scr.Crt_Contact__r.Email;
        dto.contactType = scr.Crt_Contact__r.CRT_Contact_Type__c;
        dto.sourceLabel = scr.Crt_Source__c;
        dto.targetAccountId = resolveTargetAccount(scr);

        return dto;
    }

    @AuraEnabled(cacheable=false)
    public static List<ImpactedSubscriptionDTO> getImpactedSubscriptions(Id scrId) {
        Crt_Subscription_Contact_Relationship__c scr = fetchScr(scrId);

        if (String.isBlank(scr.Crt_Source__c) || scr.Crt_Source__c == 'Subscription') {return new List<ImpactedSubscriptionDTO>();}

        Set<String> tokens = new Set<String>();
            for (String p : String.valueOf(scr.Crt_Source__c).split(';'))
                {
                    if (p == null) continue;
                    String t = p.trim();
                    if (t != '') tokens.add(t);
                }
        tokens.remove('Subscription');
        if (tokens.isEmpty()) {return new List<ImpactedSubscriptionDTO>();}

        Id triggeringSubId = scr.Crt_Subscription__c;

        Date cutoff = Date.today().addMonths(-6);
        Map<String, Schema.SObjectField> subFields = Schema.SObjectType.vlocity_cmt__Subscription__c.fields.getMap();
        String dateField = pickFirstExistingField(subFields, new List<String>{
            'vlocity_cmt__CancelledDate__c',
            'vlocity_cmt__CancellationDate__c',
            'vlocity_cmt__TerminationDate__c',
            'vlocity_cmt__EndDate__c',
            'EndDate__c'
        });

        String dateClause = '';
        if (!String.isBlank(dateField)) {
            dateClause = ' AND (' + dateField + ' = NULL OR ' + dateField + ' >= :cutoff)';
        }

        Map<Id, vlocity_cmt__Subscription__c> candidatesById = new Map<Id, vlocity_cmt__Subscription__c>();

        for (String token : tokens) {
            Set<String> allowedBillOptions = getAllowedBillOptions(token);
            if (allowedBillOptions.isEmpty()) continue;

            Id targetAccountId = resolveTargetAccountForToken(scr, token);
            if (targetAccountId == null) continue;

            String whereAccount;
            if (token == 'Agency LE') {
                whereAccount = 'Crt_Contracted_Agency__c = :targetAccountId';
            } else if (token == 'Client LE') {
                whereAccount = 'Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c = :targetAccountId';
            } else if (token == 'Indirect OA') {
                whereAccount = 'Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c = :targetAccountId';
            } else {
                whereAccount = 'Crt_Contract_Version__r.CRT_QuoteId__r.Opportunity.AccountId = :targetAccountId';
            }

            String soql =
                'SELECT Id, Name, Crt_Send_Bill_Option__c, vlocity_cmt__Status__c, Crt_whoispayor__c, ' +
                'vlocity_cmt__BillingAccountId__r.Name, Crt_Contracted_Agency__r.Name ' +
                'FROM vlocity_cmt__Subscription__c ' +
                'WHERE ' + whereAccount + ' ' +
                'AND Crt_Send_Bill_Option__c IN :allowedBillOptions ' +
                'AND vlocity_cmt__BillingAccountId__c != NULL ' +
                dateClause +
                ' ORDER BY Name';

            for (vlocity_cmt__Subscription__c s : Database.query(soql)) {candidatesById.put(s.Id, s);}
        }

        if (candidatesById.isEmpty()) {
            return new List<ImpactedSubscriptionDTO>();
        }

        List<vlocity_cmt__Subscription__c> finalSubs = candidatesById.values();
        finalSubs.sort();

        List<ImpactedSubscriptionDTO> outList = new List<ImpactedSubscriptionDTO>();
        for (vlocity_cmt__Subscription__c s : finalSubs) {
            ImpactedSubscriptionDTO dto = new ImpactedSubscriptionDTO();
            dto.id = s.Id;
            dto.name = s.Name;
            dto.whoReceivesBill = String.valueOf(s.Crt_Send_Bill_Option__c);
            dto.status = String.valueOf(s.vlocity_cmt__Status__c);
            dto.clientLe = (s.vlocity_cmt__BillingAccountId__r != null) ? String.valueOf(s.vlocity_cmt__BillingAccountId__r.Name) : '';
            dto.agencyLe = (s.Crt_Contracted_Agency__r != null) ? String.valueOf(s.Crt_Contracted_Agency__r.Name) : '';
            dto.whoIsPayor = String.valueOf(s.Crt_whoispayor__c);
            outList.add(dto);
        }
        return outList;
    }

    @AuraEnabled
    public static void remove(Id scrId) {
        try {
            Crt_Subscription_Contact_Relationship__c scr = fetchScr(scrId);

            String src = scr.Crt_Source__c;

            if (src == 'Subscription') {
                delete scr;
                return;
            }

            Set<String> tokens = parseTokens(src);

            if (tokens.contains('Subscription')) {
                scr.Crt_Source__c = removeToken(src, 'Subscription');
                update scr;
                tokens.remove('Subscription');
            }

            if (tokens.isEmpty()) {return;}

            for (String token : tokens) {
                Id targetAccountId = resolveTargetAccountForToken(scr, token);
                if (targetAccountId != null) {
                    removeBillContactRoleFromAcr(targetAccountId, scr.Crt_Contact__c);
                }
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    private static void removeBillContactRoleFromAcr(Id accountId, Id contactId) {
        List<AccountContactRelation> acrList = [
            SELECT Id, Roles, EndDate 
            FROM AccountContactRelation 
            WHERE AccountId = :accountId AND ContactId = :contactId 
            LIMIT 1
        ];
        if (acrList.isEmpty()) return;

        AccountContactRelation acr = acrList[0];
        Set<String> roles = parseTokens(acr.Roles);
             try {
            // Check if there is only one role and it's BILL_CONTACT_ROLE
            if (roles.size() == 1 && roles.contains(BILL_CONTACT_ROLE)) {
                acr.EndDate = Date.today();
                update acr;
            }
            else
            {
               roles.remove(BILL_CONTACT_ROLE);
                if (roles.isEmpty()) {
                     acr.EndDate = Date.today();
                     acr.Roles = String.join(new List<String>(roles), ';');
                     update acr;
                }else{
                    acr.Roles = String.join(new List<String>(roles), ';');
                    update acr;
                }
            }
        } catch (AuraHandledException e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    private static Set<String> parseTokens(String src) {
        Set<String> tokens = new Set<String>();
        if (String.isBlank(src)) return tokens;
        for (String p : src.split(';')) {
            if (p == null) continue;
            String t = p.trim();
            if (t != '') tokens.add(t);
        }
        return tokens;
    }

    private static Crt_Subscription_Contact_Relationship__c fetchScr(Id scrId) {
        return [
            SELECT Id,
                Crt_Source__c,
                Crt_Subscription__c,
                Crt_Contact__c,
                Crt_Contact__r.Name,
                Crt_Contact__r.Email,
                Crt_Contact__r.CRT_Contact_Type__c,
                Crt_Subscription__r.Crt_Service_Account__c,
                Crt_Subscription__r.Crt_Contracted_Agency__c,
                Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c,
                Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c,
                Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Opportunity.AccountId
            FROM Crt_Subscription_Contact_Relationship__c
            WHERE Id = :scrId
            LIMIT 1
        ];
    }

    private static Boolean hasSource(String sources, String value) {
        if (String.isBlank(sources) || String.isBlank(value)) {return false;}
        String hay = ';' + sources + ';';
        String needle = ';' + value + ';';
        return hay.contains(needle);
    }

    private static String removeToken(String src, String token) {
        if (String.isBlank(src) || String.isBlank(token)) return src;
        List<String> parts = new List<String>();
        for (String p : src.split(';')) {
            if (p == null) continue;
            String t = p.trim();
            if (t == '' || t == token) continue;
            parts.add(t);
        }
        return String.join(parts, ';');
    }

    private static Id resolveTargetAccount(Crt_Subscription_Contact_Relationship__c scr) {
        String src = scr.Crt_Source__c;
        if (hasSource(src, 'Direct OA')) {return scr.Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Opportunity.AccountId;}
        if (hasSource(src, 'Agency LE')) {return scr.Crt_Subscription__r.Crt_Contracted_Agency__c;}
        if (hasSource(src, 'Client LE')) {return scr.Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c;}
        if (hasSource(src, 'Indirect OA')) {return scr.Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c;}
        if (hasSource(src, 'Subscription')) {return scr.Crt_Subscription__c;}
        return null;
    }

    private static Set<String> getAllowedBillOptions(String primaryToken) {
        Set<String> outSet = new Set<String>();
        if (primaryToken == 'Direct OA' 
         || primaryToken == 'Client LE'){
                outSet.add('Client only');
                outSet.add('Client & Agency');
        } 
        else if (primaryToken == 'Agency LE' 
              || primaryToken == 'Indirect OA'){
              outSet.add('Agency only');
              outSet.add('Client & Agency');
        }
        return outSet;
    }

    private static String pickFirstExistingField(Map<String, Schema.SObjectField> fieldsMap, List<String> candidates) {
        for (String f : candidates) {
            if (fieldsMap.containsKey(f)) return f;
        }
        return null;
    }

    private static Id resolveTargetAccountForToken(Crt_Subscription_Contact_Relationship__c scr, String token) {
        if (token == 'Direct OA') {
            return scr.Crt_Subscription__r?.Crt_Contract_Version__r?.CRT_QuoteId__r?.Opportunity?.AccountId;
        }
        if (token == 'Agency LE') {
            return scr.Crt_Subscription__r?.Crt_Contracted_Agency__c;
        }
        if (token == 'Client LE') {
            return scr.Crt_Subscription__r?.Crt_Contract_Version__r?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__c;
        }
        if (token == 'Indirect OA') {
            return scr.Crt_Subscription__r?.Crt_Contract_Version__r?.CRT_QuoteId__r?.Crt_Contracted_Agency__c;
        }
        if (token == 'Subscription') {
            return scr.Crt_Subscription__c;
        }
        return null;
    }
}