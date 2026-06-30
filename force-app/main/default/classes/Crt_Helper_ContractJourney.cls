/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : Crt_OSCustomLookupProvider
 * Description     : Helper class for Contract Journey duplicate check from LWC.
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  March 24, 2026  │ Subhashish Sahu(LTM)   │ SF1-23000
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */
public without sharing class Crt_Helper_ContractJourney {
    private static String QUOTE = 'Quote';
    private static String OPPORTUNITY = 'Opportunity';

    public class ContractSearchWrapper {
        @AuraEnabled public Id oaId;
        @AuraEnabled public Id ioaId;
        @AuraEnabled public String whoIsPayor;
        @AuraEnabled public Id payorId;
        @AuraEnabled public Id clientLegalEntityId;
        @AuraEnabled public Id agencyLegalEntityId;
        @AuraEnabled public Id specificBillingAddressId;
        @AuraEnabled public Id contextId;
    }
    
    public static String getObjectNameFromId(Id recordId) {
        return recordId.getSObjectType().getDescribe().getName();
    }

    @AuraEnabled
    public static List<Map<String, Object>> checkIfDuplicateContractsExists(String contractSearchWrpJson) {
        
        
        if (String.isBlank(contractSearchWrpJson)) {
            return new List<Map<String, Object>>();
        }
        
        // Deserialize JSON string to wrapper object
        ContractSearchWrapper contractSearchWrp;
        try {
            contractSearchWrp = (ContractSearchWrapper) JSON.deserialize(contractSearchWrpJson, ContractSearchWrapper.class);
            
        } catch (Exception e) {
            System.debug('ERROR deserializing JSON: ' + e.getMessage()+''+e.getStackTraceString());
            return new List<Map<String, Object>>();
        }
        
        // Validate deserialized wrapper
        if (contractSearchWrp == null) {
            return new List<Map<String, Object>>();
        }
        
        // Extract wrapper properties into local variables for SOQL bind parameters
        String oaId = contractSearchWrp.oaId;
        String ioaId = contractSearchWrp.ioaId;
        String whoIsPayor = contractSearchWrp.whoIsPayor;
        String payorId = contractSearchWrp.payorId;
        String clientLegalEntityId = contractSearchWrp.clientLegalEntityId;
        String agencyLegalEntityId = contractSearchWrp.agencyLegalEntityId;
        String specificBillingAddressId = contractSearchWrp.specificBillingAddressId;
        Id conId = contractSearchWrp.contextId != null ? Id.valueOf(contractSearchWrp.contextId) : null;
        List<Quote> quoteList = null;
        List<Opportunity> opportunityList = null;
        Boolean pmFlag;
        if(conId != null && getObjectNameFromId(conId).equalsIgnoreCase(QUOTE)){
            quoteList = [Select id, OpportunityId, Opportunity.Crt_Private_Market__c from Quote WHERE Id = :conId];
            Quote quoteObj = !quoteList.isEmpty() ? quoteList[0] : null;
        	pmFlag = (quoteObj != null && quoteObj.OpportunityId != null && quoteObj.Opportunity.Crt_Private_Market__c != null) ? quoteObj.Opportunity.Crt_Private_Market__c : false;
        }else if(conId != null && getObjectNameFromId(conId).equalsIgnoreCase(OPPORTUNITY)){
            opportunityList = [Select id, Crt_Private_Market__c from Opportunity WHERE Id = :conId];
            Opportunity oppObj = !opportunityList.isEmpty() ? opportunityList[0] : null;
        	pmFlag = (oppObj != null && oppObj.Crt_Private_Market__c != null) ? oppObj.Crt_Private_Market__c : false;
        }
        
        List<String> conditions = new List<String>();
        conditions.add('Status = :activeStatus');
        conditions.add('vlocity_cmt__ActiveContractVersionId__r.Crt_Private_Market__c = :pmFlag');

        String activeStatus = 'Activated';

        if (oaId != null) {
            conditions.add('vlocity_cmt__QuoteId__r.AccountId = :oaId');
        }
        if (ioaId != null) {
            conditions.add('vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__c = :ioaId');
        }
        if (whoIsPayor != null) {
            conditions.add('Crt_whoispayor__c = :whoIsPayor');
        }
        if (payorId != null) {
            conditions.add('Crt_Payor__c = :payorId');
        }
        if (clientLegalEntityId != null) {
            conditions.add('Crt_Client_Legal_Entity__c = :clientLegalEntityId');
        }
        if (agencyLegalEntityId != null) {
            conditions.add('Crt_Contracted_Agency__c = :agencyLegalEntityId');
        }
        if (specificBillingAddressId != null) {
            conditions.add('Crt_Ship_To_Billing_Address__c = :specificBillingAddressId');
        }

        String query = 'SELECT Id, Name, Status, ContractNumber, Crt_whoispayor__c, Crt_Payor__c, Crt_Client_Legal_Entity__c, Crt_Client_Legal_Entity__r.Name, Crt_Contracted_Agency__c, Crt_Contracted_Agency__r.Name, Crt_Ship_To_Billing_Address__c, vlocity_cmt__QuoteId__r.AccountId, vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__c, vlocity_cmt__ActiveContractVersionId__r.Crt_Private_Market__c, Crt_Client_Legal_Entity__r.BillingStreet, Crt_Client_Legal_Entity__r.BillingCity, Crt_Client_Legal_Entity__r.BillingState, Crt_Client_Legal_Entity__r.BillingPostalCode, Crt_Client_Legal_Entity__r.BillingCountry,'
            + ' Crt_Contracted_Agency__r.BillingStreet, Crt_Contracted_Agency__r.BillingCity, Crt_Contracted_Agency__r.BillingState, Crt_Contracted_Agency__r.BillingPostalCode, Crt_Contracted_Agency__r.BillingCountry'
            + ' FROM Contract'
            + ' WHERE ' + String.join(conditions, ' AND ');

        List<Contract> matchingContracts = Database.query(query);
        System.debug('Found ' + matchingContracts.size() + ' matching contracts');

        List<Map<String, Object>> results = new List<Map<String, Object>>();
        for (Contract c : matchingContracts) {
            Map<String, Object> resultMap = new Map<String, Object>();
            resultMap.put('contractName', c.Name);
            resultMap.put('contractNumber', c.ContractNumber);
            resultMap.put('whoIsPayor', c.Crt_whoispayor__c);
            resultMap.put('clientLegalEntity', c.Crt_Client_Legal_Entity__r?.Name);
            resultMap.put('clientLegalEntityBillingAddress', (c.Crt_Client_Legal_Entity__r?.BillingStreet ?? '') + ' ' + (c.Crt_Client_Legal_Entity__r?.BillingCity ?? '') + ' ' + (c.Crt_Client_Legal_Entity__r?.BillingState ?? '') + ' ' + (c.Crt_Client_Legal_Entity__r?.BillingPostalCode ?? '') + ' ' + (c.Crt_Client_Legal_Entity__r?.BillingCountry ?? ''));
            resultMap.put('agencyLegalEntity', c.Crt_Contracted_Agency__r?.Name);
            resultMap.put('agencyLegalEntityBillingAddress', (c.Crt_Contracted_Agency__r?.BillingStreet ?? '') + ' ' + (c.Crt_Contracted_Agency__r?.BillingCity ?? '') + ' ' + (c.Crt_Contracted_Agency__r?.BillingState ?? '') + ' ' + (c.Crt_Contracted_Agency__r?.BillingPostalCode ?? '') + ' ' + (c.Crt_Contracted_Agency__r?.BillingCountry ?? ''));
            results.add(resultMap);
        }
        
        System.debug('=== checkIfDuplicateContractsExists END ==='+results);
        return results;
    }

    @AuraEnabled
    public static Boolean handleContractJourneyCloseWithDuplicates(Boolean IsChangePayor, Id cpId) {
        try {
            if (cpId == null) {
                throw new IllegalArgumentException('Quote Id cannot be null');
            }
            if (IsChangePayor) {
                // Delete the Quote
                delete new Quote(Id = cpId);
            } else {
                // Update Quote status to Draft if IsChangePayor is false
                Quote quoteToUpdate = new Quote(Id = cpId, Status = 'Draft');
                update quoteToUpdate;
            }
            return true;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}