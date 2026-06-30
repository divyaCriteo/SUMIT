/**
 * @description       : Controller Class for crtConfigureAudience LWC
 * @author            : Dipayan Chowdhury(LTIM)
 * @group             : 
 * Test Class         : Crt_ConfigureAudience_LWCCtrl_Test
 * @last modified on  : 21-08-2025
 * @last modified by  : Dipayan Chowdhury(LTIM)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   21-08-2025   Dipayan Chowdhury(LTIM)   		Initial Version
**/
public with sharing class Crt_ConfigureAudience_LWCCtrl {
	/**
     * @description: This method fetches picklist values from OpportunityLineItem
     * SF1-22994
     */
    public static Map<String, String> getPicklistValues(String objectName, String fieldName) {
		Map<String, String> picklistValues = new Map<String, String>();
        Schema.SObjectField fieldToken = Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap().get(fieldName);

        if (fieldToken != null) {
            Schema.DescribeFieldResult fieldResult = fieldToken.getDescribe();
            if (fieldResult.getType() == Schema.DisplayType.Picklist || fieldResult.getType() == Schema.DisplayType.MultiPicklist) {
                
                for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
                    if (entry.isActive()) { 
                        picklistValues.put(entry.getLabel(), entry.getValue());
                    }
                }
            }
        }
        return picklistValues;
    }

    /**
     * @description: This method returns picklist values to crtConfigureAudience LWC
     * SF1-22994
     */
    @AuraEnabled(cacheable=true)
    public static Map<String, String> getOLIAudienceTypeValues() {
        return getPicklistValues('OpportunityLineItem', 'Crt_Audience_Type__c'); 
    }
}