/**
 * @description Apex controller for crtRequestOpportunityLookup LWC.
 *              Searches Opportunities with typeahead for Case Opportunity__c field.
 */
public with sharing class Crt_RequestOpportunityLookup_LWCCtrl {

    private static final Integer SEARCH_LIMIT = 10;

    /**
     * @description Search Opportunities by Name (supports partial match, auto-populate as user types)
     * @param searchString Search term (min 2 chars recommended)
     * @return List of maps with Id, Name, AccountName
     */
    @AuraEnabled(cacheable=true)
    public static List<Map<String, String>> searchOpportunities(String searchString) {
        List<Map<String, String>> results = new List<Map<String, String>>();

        try {
            if (String.isBlank(searchString) || searchString.length() < 2) {
                return results;
            }

            String likeStr = '%' + String.escapeSingleQuotes(searchString.trim()) + '%';

            for (Opportunity opp : [
                SELECT Id, Name, Account.Name
                FROM Opportunity
                WHERE Name LIKE :likeStr
                WITH SECURITY_ENFORCED
                ORDER BY Name
                LIMIT :SEARCH_LIMIT
            ]) {
                results.add(new Map<String, String>{
                    'Id' => opp.Id,
                    'Name' => opp.Name,
                    'AccountName' => opp.Account != null ? opp.Account.Name : ''
                });
            }
        } catch (Exception e) {
            throw new AuraHandledException('Search failed: ' + e.getMessage());
        }

        return results;
    }

    /**
     * @description Get unique retailers from Opportunity Line Items (CRT_Retailer_OA__c) for the given Opportunity.
     *              Used to populate Case.Crt_Retailer__c when the linked Opportunity has multiple line items with different retailers.
     * @param opportunityId Opportunity Id (from Case.Opportunity__c)
     * @param searchString Optional search term to filter retailers by Name (partial match)
     * @return List of maps with Id, Name for each unique retailer
     */
    @AuraEnabled(cacheable=true)
    public static List<Map<String, String>> getRetailersFromOpportunity(Id opportunityId, String searchString) {
        List<Map<String, String>> results = new List<Map<String, String>>();

        try {
            if (opportunityId == null) {
                return results;
            }

            Set<Id> retailerIds = new Set<Id>();
            for (OpportunityLineItem oli : [
                SELECT CRT_Retailer_OA__c
                FROM OpportunityLineItem
                WHERE OpportunityId = :opportunityId
                AND CRT_Retailer_OA__c != null
                WITH SECURITY_ENFORCED
            ]) {
                retailerIds.add(oli.CRT_Retailer_OA__c);
            }

            if (retailerIds.isEmpty()) {
                return results;
            }

            List<Account> retailers;
            if (String.isNotBlank(searchString)) {
                String likeStr = '%' + String.escapeSingleQuotes(searchString.trim()) + '%';
                retailers = [
                    SELECT Id, Name
                    FROM Account
                    WHERE Id IN :retailerIds
                    AND Name LIKE :likeStr
                    WITH SECURITY_ENFORCED
                    ORDER BY Name
                ];
            } else {
                retailers = [
                    SELECT Id, Name
                    FROM Account
                    WHERE Id IN :retailerIds
                    WITH SECURITY_ENFORCED
                    ORDER BY Name
                ];
            }

            for (Account acc : retailers) {
                results.add(new Map<String, String>{
                    'Id' => acc.Id,
                    'Name' => acc.Name
                });
            }
        } catch (Exception e) {
            throw new AuraHandledException('Failed to get retailers: ' + e.getMessage());
        }

        return results;
    }
}