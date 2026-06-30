/**
* @File Name : Crt_OrderCreateJourneyController.cls
* @Description :
* @Author :  Subhashish (LTIM)
* @Last Modified By :
* @Last Modified On : August 31, 2025
* @Modification Log :
*==============================================================================
* Ver | Date             |     Author            |          Modification
*==============================================================================
* 1.0 | August 31, 2025 | Subhashish Sahu(LTIM)  | Initial Version
**/

public without sharing class Crt_OrderCreateJourneyController {

	@AuraEnabled
	public static List<OpportunityLineItem> getOpportunityLineItems(Id OppId){
		List<OpportunityLineItem> oppLines = [SELECT Id,name,Crt_RetailerName__c,Crt_Estimated_Amount_Formula__c,ServiceDate, CRT_End_Date__c,CRT_billing_unit__c,CRT_Budget_Type__c,Product2Id,PricebookEntryId,UnitPrice,Quantity FROM OpportunityLineItem where OpportunityId =: OppId];
		return oppLines;
	}
}