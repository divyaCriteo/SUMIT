/**
* @File Name : Crt_MoveBillingContactController.cls
* @Description :  Crt_MoveBillingContactController Controller class for CrtMoveBillingContactModal Lwc- SF1-27359
* @Author : Kalyani Vairagade (LTIM) 
* @Last Modified By : Kalyani Vairagade (LTIM) 
* @Last Modified On : March 24, 2026
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
**/

public without sharing class Crt_MoveBillingContactController {

    public class MoveImpactDTO {
        @AuraEnabled public Id scrId;
        @AuraEnabled public Id subscriptionId;
        @AuraEnabled public Id contactId;
        @AuraEnabled public String contactName;
        @AuraEnabled public String contactEmail;
        @AuraEnabled public String contactType;
        @AuraEnabled public String source;
        @AuraEnabled public String target;
        @AuraEnabled public String scrName;
        @AuraEnabled public String title;
        @AuraEnabled public List<ImpactedSubscriptionDTO> removeFrom;
        @AuraEnabled public List<ImpactedSubscriptionDTO> addTo;
    }

    public class ImpactedSubscriptionDTO {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public String whoReceivesBill;
        @AuraEnabled public String clientLe;
        @AuraEnabled public String agencyLe;
        @AuraEnabled public String status;
    }

    /**
    * @description : method to call on click of move to get impacted subscription
    * @param       : scrId - Crt_Subscription_Contact_Relationship__c id and target that we select while click on move
    * @return      : MoveImpactDTO - wrapper of subscription contact relationship info
    */
    @AuraEnabled(cacheable=true)
    public static MoveImpactDTO getMoveImpact(Id scrId, String target) {
        try {
            if (scrId == null) {
                throw new AuraHandledException('scrId is required.');
            }
            if (String.isBlank(target)) {
                throw new AuraHandledException('target is required.');
            }

            Crt_Subscription_Contact_Relationship__c scr = fetchScr(scrId);

            MoveImpactDTO dto = new MoveImpactDTO();
            dto.scrId = scr.Id;
            dto.subscriptionId = scr.Crt_Subscription__c;
            dto.contactId = scr.Crt_Contact__c;
            dto.contactName = scr.Crt_Contact__r != null ? scr.Crt_Contact__r.Name : null;
            dto.contactEmail = scr.Crt_Contact__r != null ? scr.Crt_Contact__r.Email : null;
            dto.contactType = scr.Crt_Contact__r != null ? scr.Crt_Contact__r.CRT_Contact_Type__c : null;
            dto.source = scr.Crt_Source__c;
            dto.target = target;
            dto.scrName = scr.Name;
            dto.title = 'Remove receive invoice role from ' + String.valueOf(scr.Crt_Source__c) + ' to ' + target;
            dto.removeFrom = new List<ImpactedSubscriptionDTO>();
            dto.addTo = new List<ImpactedSubscriptionDTO>();

           /* if (target == 'Subscription') {
                return dto;
            }*/

            Map<Id, ImpactedSubscriptionDTO> removeMap = buildRemoveFromMap(scr, target);
            Map<Id, ImpactedSubscriptionDTO> addMap = buildAddToMap(scr, target);

            dto.removeFrom.addAll(removeMap.values());
            dto.addTo.addAll(addMap.values());

            sortDtos(dto.removeFrom);
            sortDtos(dto.addTo);

            return dto;

        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    private static Map<Id, ImpactedSubscriptionDTO> buildRemoveFromMap(
        Crt_Subscription_Contact_Relationship__c scr,
        String target
    ) {
        Map<Id, ImpactedSubscriptionDTO> outMap = new Map<Id, ImpactedSubscriptionDTO>();

        Set<String> sourceTokens = parseTokens(scr.Crt_Source__c);
        //sourceTokens.remove('Subscription');// added to display popup when click subscription

        
        if (sourceTokens.isEmpty()) {
            return outMap;
        }

       
        for (String token : sourceTokens) {
            Id accountId = resolveTargetAccountForToken(scr, token);
            if (accountId == null) {
                continue;
            }
          
            Set<String> allowedBillOptions = getAllowedBillOptions(token);
            if (allowedBillOptions.isEmpty()) {
                continue;
            }

            List<vlocity_cmt__Subscription__c> subs = querySubscriptions(
                scr.Crt_Subscription__c,
                token,
                accountId,
                allowedBillOptions,
                scr.Crt_Contact__c,
                'removeFromMap'
            );

            for (vlocity_cmt__Subscription__c sub : subs) {
                outMap.put(sub.Id, toDto(sub));
            }
        }

        return outMap;
    }

    private static Map<Id, ImpactedSubscriptionDTO> buildAddToMap(Crt_Subscription_Contact_Relationship__c scr,String target) {
        Map<Id, ImpactedSubscriptionDTO> outMap = new Map<Id, ImpactedSubscriptionDTO>();

        if (String.isBlank(target) || target == 'Subscription') {
            return outMap;
        }

        Id accountId = resolveTargetAccountForToken(scr, target);
        if (accountId == null) {
            return outMap;
        }

        Set<String> allowedBillOptions = getAllowedBillOptions(target);
        if (allowedBillOptions.isEmpty()) {
            return outMap;
        }

        List<vlocity_cmt__Subscription__c> subs = querySubscriptions(
            scr.Crt_Subscription__c,
            target,
            accountId,
            allowedBillOptions,
            scr.Crt_Contact__c,
            'buildToMap'
        );

        for (vlocity_cmt__Subscription__c sub : subs) {
            outMap.put(sub.Id, toDto(sub));
        }
        return outMap;
    }

    private static List<vlocity_cmt__Subscription__c> querySubscriptions(
        Id triggeringSubId,
        String token,
        Id accountId,
        Set<String> allowedBillOptions,
        Id contactId,
        String listType
    ) {
        if (accountId == null || String.isBlank(token) || allowedBillOptions.isEmpty()) {
            return new List<vlocity_cmt__Subscription__c>();
        }

        Date cutoff = Date.today().addMonths(-6);

        String whereAccount;
        if (token == 'Agency LE') {
            whereAccount = 'Crt_Contracted_Agency__c = :accountId';
        } else if (token == 'Client LE') {
            whereAccount = 'Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c = :accountId';
        } else if (token == 'Indirect OA') {
            whereAccount = 'Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c = :accountId';
        } else if (token == 'Direct OA') {
            whereAccount = 'Crt_Contract_Version__r.CRT_QuoteId__r.Opportunity.AccountId = :accountId';
        } else if (token == 'Subscription') {
            whereAccount = 'Id = :accountId';
        } else {
            return new List<vlocity_cmt__Subscription__c>();
        }

        String statusClause =
        ' AND (' +
            'vlocity_cmt__Status__c NOT IN (\'Cancelled\', \'Terminated\') ' +
            'OR (' +
                'vlocity_cmt__Status__c IN (\'Cancelled\', \'Terminated\') ' +
                'AND vlocity_cmt__EndDate__c >= :cutoff' +
            ')' +
        ')';

        String accountForSCR;
        if (token == 'Agency LE') {
            accountForSCR = 'Crt_Subscription__r.Crt_Contracted_Agency__c = :accountId';
        } else if (token == 'Client LE') {
            accountForSCR = 'Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c = :accountId';
        } else if (token == 'Indirect OA') {
            accountForSCR = 'Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c = :accountId';
        } else if (token == 'Direct OA') {
            accountForSCR = 'Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Opportunity.AccountId = :accountId';
        } else if (token == 'Subscription') {
            accountForSCR = '';
        }

       String contactClause = '';

        if (listType == 'removeFromMap') {
            contactClause =
                ' AND Id IN (' +
                'SELECT Crt_Subscription__c ' +
                'FROM Crt_Subscription_Contact_Relationship__c ' +
                'WHERE Crt_Contact__c = :contactId';

            // Add account condition inside subquery
            if (!String.isBlank(accountForSCR)) {
                contactClause += ' AND ' + accountForSCR;
            }

            contactClause += ')'; 
        }

    
        String soql =
            'SELECT Id, Name, Crt_Send_Bill_Option__c, vlocity_cmt__Status__c, ' +
            'vlocity_cmt__BillingAccountId__r.Name, Crt_Contracted_Agency__r.Name ' +
            'FROM vlocity_cmt__Subscription__c ' +
            'WHERE ' + whereAccount +
            ' AND Crt_Send_Bill_Option__c IN :allowedBillOptions' +
            statusClause;

            // Add only if not blank
            if (!String.isBlank(contactClause)) {
                soql += contactClause;
            }
            soql += ' ORDER BY Name';
 
        return Database.query(soql);
    }

    private static ImpactedSubscriptionDTO toDto(vlocity_cmt__Subscription__c sub) {
        ImpactedSubscriptionDTO dto = new ImpactedSubscriptionDTO();
        dto.id = sub.Id;
        dto.name = sub.Name;
        dto.whoReceivesBill = String.valueOf(sub.Crt_Send_Bill_Option__c);
        dto.status = String.valueOf(sub.vlocity_cmt__Status__c);
        dto.clientLe = sub.vlocity_cmt__BillingAccountId__r != null
            ? String.valueOf(sub.vlocity_cmt__BillingAccountId__r.Name)
            : '';
        dto.agencyLe = sub.Crt_Contracted_Agency__r != null
            ? String.valueOf(sub.Crt_Contracted_Agency__r.Name)
            : '';
        return dto;
    }


    private static void sortDtos(List<ImpactedSubscriptionDTO> dtos) {
        if (dtos == null || dtos.isEmpty()) {
            return;
        }

        dtos.sort(new ImpactedSubscriptionDtoSorter());
    }

    public class ImpactedSubscriptionDtoSorter implements Comparator<ImpactedSubscriptionDTO> {
        public Integer compare(ImpactedSubscriptionDTO a, ImpactedSubscriptionDTO b) {

            String aName = (a != null && a.name != null) ? a.name.toLowerCase() : '';
            String bName = (b != null && b.name != null) ? b.name.toLowerCase() : '';

            return aName.compareTo(bName);
        }
    }

    private static Set<String> parseTokens(String src) {
        Set<String> tokens = new Set<String>();
        if (String.isBlank(src)) {
            return tokens;
        }

        for (String part : src.split('[;,|]')) {
            if (part == null) {
                continue;
            }
            String token = part.trim();
            if (token != '') {
                tokens.add(token);
            }
        }

        return tokens;
    }

    private static Set<String> getAllowedBillOptions(String token) {
        Set<String> outSet = new Set<String>();

        if (token == 'Direct OA' || token == 'Client LE') {
            outSet.add('Client only');
            outSet.add('Client & Agency');
        } else if (token == 'Agency LE' || token == 'Indirect OA') {
            outSet.add('Agency only');
            outSet.add('Client & Agency');
        }

        return outSet;
    }


    private static Id resolveTargetAccountForToken(
        Crt_Subscription_Contact_Relationship__c scr,
        String token
    ) {
        if (token == 'Direct OA') {
            return scr.Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Opportunity.AccountId;
        }
        if (token == 'Agency LE') {
            return scr.Crt_Subscription__r.Crt_Contracted_Agency__c;
        }
        if (token == 'Client LE') {
            return scr.Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c;
        }
        if (token == 'Indirect OA') {
            return scr.Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c;
        }
        if (token == 'Subscription') {
            return scr.Crt_Subscription__c;
        }
        return null;
    }

    private static Crt_Subscription_Contact_Relationship__c fetchScr(Id scrId) {
        return [
            SELECT Id,
                Name,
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
                Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Opportunity.AccountId,
                Crt_Subscription__r.Crt_Send_Bill_Option__c
            FROM Crt_Subscription_Contact_Relationship__c
            WHERE Id = :scrId
            LIMIT 1
        ];
    }


     /**
    * @description : method to call on click of confirm move to remove acr and add 
    * @param       : scrId - Crt_Subscription_Contact_Relationship__c id and target that we select while click on move
    * @return      : nothing
    */
    @AuraEnabled
    public static void executeMove(Id scrId, String target) {
        try {
           
            Crt_Subscription_Contact_Relationship__c scr = fetchScr(scrId);
            if (scr != null) {

            Id contactId = scr.Crt_Contact__c;

            // SPECIAL CASE: move to Subscription
            if (target == 'Subscription') {
                List<Crt_Subscription_Contact_Relationship__c> currentScrToUpdate = [
                    SELECT Id, Crt_Source__c
                    FROM Crt_Subscription_Contact_Relationship__c
                    WHERE Id = :scr.Id
                    LIMIT 1
                ];

                if (!currentScrToUpdate.isEmpty()) {
                    // 1. update current SCR first
                    currentScrToUpdate[0].Crt_Source__c = 'Subscription';
                    update currentScrToUpdate[0];
                }

                // 2. then remove old source ACRs
                Set<String> sourceTokens = parseTokens(scr.Crt_Source__c);
                sourceTokens.remove('Subscription');

                for (String token : sourceTokens) {
                    Id oldAccountId = resolveTargetAccountForToken(scr, token);

                    if (oldAccountId != null) {
                         Crt_BillingContactAcrService.removeBillContactRoleFromAcr(oldAccountId, contactId);
                    }
                }

                return;
            }

            Id targetAccountId = resolveTargetAccountForToken(scr, target);

            if (targetAccountId != null) {
              
            // 1. add/update target ACR first
            Crt_BillingContactAcrService.addBillContactRoleToAcr(targetAccountId, contactId);

            // 2. remove old source ACRs
            Set<String> sourceTokens = parseTokens(scr.Crt_Source__c);
            sourceTokens.remove('Subscription');

                for (String token : sourceTokens) {
                    Id oldAccountId = resolveTargetAccountForToken(scr, token);
    
                    // do not remove if source and target resolve to the same account
                    if (oldAccountId != null && oldAccountId != targetAccountId) {
                       Crt_BillingContactAcrService.removeBillContactRoleFromAcr(oldAccountId, contactId);
                    }
                }
            }

            // 3. calculate final Source for current SCR only
           /* Set<String> sources = parseTokens(scr.Crt_Source__c);
            
            Boolean isOnlySubscription =
                sources.size() == 1 && sources.contains('Subscription');

            if (isOnlySubscription) {
                sources.add(target);
                  System.debug('in if sources::'+sources);
            } else {
                String tokenToRemove = getSourceTokenToReplace(target);
                if (!String.isBlank(tokenToRemove)) {
                    sources.remove(tokenToRemove);
                }
                sources.add(target);
            }

            String finalSource = String.join(new List<String>(sources), ';');*/
       
            List<Crt_Subscription_Contact_Relationship__c> currentScrToUpdate = [
                SELECT Id, Crt_Source__c
                FROM Crt_Subscription_Contact_Relationship__c
                WHERE Id = :scr.Id
                LIMIT 1
            ];

                if (!currentScrToUpdate.isEmpty()) {
                    currentScrToUpdate[0].Crt_Source__c = target;
                    update currentScrToUpdate[0];
                }
            }
        } catch (AuraHandledException e) {
            throw e;
        } catch (DmlException e) {
            String msg = 'DML error in executeMove: ' + e.getMessage();

            if (e.getNumDml() > 0) {
                msg += ' | DML type: ' + String.valueOf(e.getDmlType(0));
                msg += ' | DML message: ' + e.getDmlMessage(0);
                msg += ' | Fields: ' + String.valueOf(e.getDmlFields(0));
            }

            throw new AuraHandledException(msg);
        } catch (Exception e) {
            throw new AuraHandledException('Unexpected error in executeMove: ' + e.getMessage());
        }
    }

    private static String getSourceTokenToReplace(String target) {
        if (target == 'Indirect OA') return 'Agency LE';
        if (target == 'Agency LE') return 'Indirect OA';
        if (target == 'Client LE') return 'Direct OA';
        if (target == 'Direct OA') return 'Client LE';
        return null;
    }
    /*private static String dtoIds(List<ImpactedSubscriptionDTO> items) {
        List<String> values = new List<String>();
        if (items == null) return '';
        for (ImpactedSubscriptionDTO item : items) {
            values.add((String)item.id + '|' + item.name);
        }
        return String.join(values, ', ');
    }*/

}