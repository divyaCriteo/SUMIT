public with sharing class CRT_ConfigureTerms_Controller {
	@AuraEnabled
	public static List<vlocity_cmt__ContractTerm__c> getActiveContractTerms(
		String contractVersionId
	) {
		return [
			SELECT
				Id,
				Name,
				Crt_Contract_Term_ApiName_Value__c,
				Crt_Contract_Term_Name_Flow__c,
				Crt_Contract_Term_Value__c,
				Crt_ContractTerm_Name_Icons__c,
				Crt_DefaultTermValue__c,
				Crt_Is_ContractVersion_Standard__c,
				Crt_IsStandard_term__c,
				Crt_NonStandardTermValues__c,
				Crt_PilotScope__c,
				Crt_PossibleTermValues__c,
				Crt_Reason_for_deviation__c,
				Crt_Reason_for_deviation_history__c,
				Crt_SourceMigrationID__c,
				vlocity_cmt__EffectiveEndDate__c,
				vlocity_cmt__EffectiveStartDate__c,
				vlocity_cmt__Status__c,
				vlocity_cmt__TermSpecProduct2Id__c,
				Crt_InheritedFromMSA__c,
				Crt_Contract_Term_Catalog__c,
				Crt_Contract_Term_Catalog__r.Name,
				Crt_Contract_Term_Catalog__r.Crt_Term_Card_Name__c,
				Crt_Contract_Term_Catalog__r.Crt_Term_Family__c,
				Crt_Contract_Term_Catalog__r.Crt_Term_IsActive__c,
				Crt_Contract_Term_Catalog__r.Crt_Term_Platform__c,
				Crt_Contract_Term_Catalog__r.Crt_Term_Type__c,
				Crt_Contract_Term_Catalog__r.Crt_Term_Value_Type__c,
				Crt_Contract_Term_Catalog__r.Crt_Term_Card_Name__r.Id,
				Crt_Contract_Term_Catalog__r.Crt_Term_Card_Name__r.Name,
				Crt_Contract_Term_Catalog__r.Crt_Term_Card_Name__r.UniqueName,
				Crt_Contract_Term_Catalog__r.Crt_Term_DisplayOrder__c,
				Crt_Contract_Term_Catalog__r.Crt_InheritedFromCP__c,
				Crt_Contract_Term_Catalog__r.Crt_ReadOnly__c,
				Crt_Contract_Term_Catalog__r.Crt_ShowDetailsOnContractTermValidation__c,
				vlocity_cmt__ContractVersionId__r.RecordType.DeveloperName,
				vlocity_cmt__ContractVersionId__r.Crt_Payor_Country_Group__c,
				vlocity_cmt__ContractVersionId__r.CRT_QuoteId__r.OpportunityId,
				vlocity_cmt__ContractVersionId__r.CRT_QuoteId__r.Opportunity.CurrencyIsoCode,
				vlocity_cmt__ContractVersionId__r.CRT_QuoteId__r.Opportunity.RecordType.DeveloperName,
				vlocity_cmt__ContractVersionId__r.Crt_OA_Country_Group__c,
				vlocity_cmt__ContractVersionId__r.Crt_Payor_SEPA__c,
				vlocity_cmt__ContractVersionId__r.Crt_Send_Bill_Option__c,
				vlocity_cmt__ContractVersionId__r.Crt_Self_Registration__c,
				vlocity_cmt__ContractVersionId__r.vlocity_cmt__ContractId__r.Crt_Payor__r.Crt_Region__c,
				vlocity_cmt__ContractVersionId__r.vlocity_cmt__ContractId__r.Crt_Payor__r.Crt_Credit_Segmentation__c,
				vlocity_cmt__ContractVersionId__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.Crt_Credit_Segmentation__c,
				vlocity_cmt__ContractVersionId__r.vlocity_cmt__ContractId__r.Crt_whoispayor__c
			FROM vlocity_cmt__ContractTerm__c
			WHERE
				vlocity_cmt__ContractVersionId__c = :contractVersionId
				AND Crt_Contract_Term_Catalog__r.Crt_Term_IsActive__c = TRUE
				AND Crt_Contract_Term_Catalog__r.Crt_Term_Card_Name__c != NULL
			ORDER BY Crt_Contract_Term_Catalog__r.Crt_Term_DisplayOrder__c ASC
		];
	}

	@AuraEnabled
	public static vlocity_cmt__ContractVersion__c getContractVersion( String contractVersionId ){
		return [
			SELECT
				Id,
				Crt_Send_Bill_Option__c,
				Crt_Purchase_Order_Required__c,
				Crt_PO_Number__c,
				CRT_QuoteId__r.Crt_Contracted_Agency__c,
				CRT_QuoteId__r.Account.Crt_Platform__c,
				CRT_QuoteId__r.OpportunityId,
				CRT_QuoteId__r.Opportunity.CurrencyIsoCode,
				CRT_QuoteId__r.Opportunity.RecordType.DeveloperName,
				vlocity_cmt__ContractId__r.Crt_Contracted_Agency__r.Crt_Country__c,
				vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.Crt_Country__c,
				vlocity_cmt__ContractId__r.Crt_Payor__r.Crt_Mandatory_PO__c,
				vlocity_cmt__ContractId__r.Crt_Payor__c,
            	vlocity_cmt__Status__c
			FROM vlocity_cmt__ContractVersion__c
			WHERE
				Id = :contractVersionId
			LIMIT 1
		][0];
	}

	@AuraEnabled(cacheable=true)
	public static Map<String, Map<String, String>> getTermTypeValueMap() {
		Schema.DescribeFieldResult depend = vlocity_cmt__ContractTypeTerm__c.Crt_Term_Value__c.getDescribe();
		Schema.sObjectField controlToken = depend.getController();
		if (controlToken == null) {
			return null;
		}

		Schema.DescribeFieldResult control = controlToken.getDescribe();
		List<Schema.PicklistEntry> controlEntries = (control.getType() ==
			Schema.DisplayType.Boolean
			? null
			: control.getPicklistValues());

		String base64map = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
		Map<String, Map<String, String>> dependentPicklistValues = new Map<String, Map<String, String>>();

		for (Schema.PicklistEntry entry : depend.getPicklistValues()) {
			if (!entry.isActive()) {
				continue;
			}

			List<String> base64chars = String.valueOf(
					((Map<String, Object>) JSON.deserializeUntyped(
							JSON.serialize(entry)
						))
						.get('validFor')
				)
				.split('');

			Integer controlSize = (controlEntries != null
				? controlEntries.size()
				: 2);
			for (Integer index = 0; index < controlSize; index++) {
				Object controlValue = (controlEntries == null
					? (Object) (index == 1)
					: (Object) (controlEntries[index].isActive()
							? controlEntries[index].getLabel()
							: null));
				if (controlValue == null) {
					continue;
				}

				Integer bitIndex = index / 6;
				if (bitIndex >= base64chars.size()) {
					continue;
				}
				Integer bitShift = 5 - Math.mod(index, 6);
				if (
					(base64map.indexOf(base64chars[bitIndex]) &
					(1 << bitShift)) == 0
				) {
					continue;
				}

				String controlKey = String.valueOf(controlValue)
					.replace(' ', '');

				if (!dependentPicklistValues.containsKey(controlKey)) {
					dependentPicklistValues.put(
						controlKey,
						new Map<String, String>()
					);
				}

				dependentPicklistValues.get(controlKey)
					.put(entry.getLabel(), entry.getValue());
				dependentPicklistValues.get(controlKey)
					.put(entry.getValue(), entry.getLabel());
			}
		}

		return dependentPicklistValues;
	}

	@AuraEnabled
	public static List<vlocity_cmt__ContractTerm__c> saveTerms(List<vlocity_cmt__ContractTerm__c> toUpdate, vlocity_cmt__ContractVersion__c contractVersionToUpdate, Account payorToUpdate, String contractContactRelationsToDelete) {
		try{
			Set<Id> termIds = new Set<Id>();
			for (vlocity_cmt__ContractTerm__c t : toUpdate) {
				if (t.Id != null){
					termIds.add(t.Id);
				}
			}

			Map<Id, vlocity_cmt__ContractTerm__c> existing = new Map<Id, vlocity_cmt__ContractTerm__c>(
				[
					SELECT Id, Crt_Contract_Term_Value__c, Crt_Validated__c, Crt_ValidatedDate__c
					FROM vlocity_cmt__ContractTerm__c
					WHERE Id IN :termIds
				]
			);

			for (vlocity_cmt__ContractTerm__c rec : toUpdate) {
				if(!existing.containsKey(rec.Id)){
					continue;
				}
				vlocity_cmt__ContractTerm__c oldRec = existing.get(rec.Id);
				if (oldRec != null &&
					rec.Crt_Contract_Term_Value__c != oldRec.Crt_Contract_Term_Value__c)
				{
					rec.Crt_Validated__c = false;
					rec.Crt_ValidatedDate__c = null;
				}
			}
			update toUpdate;
			contractVersionToUpdate.Crt_IsContractTermsPopulated_Tech__c = true;
			update contractVersionToUpdate;
			update payorToUpdate;
			
			if(contractContactRelationsToDelete != null && contractContactRelationsToDelete != ''){
				List<Crt_Contract_Contact_Relationship__c> relationsToDelete = [
					SELECT Id, Crt_Contract_OA_Type__c
					FROM Crt_Contract_Contact_Relationship__c
					WHERE
						Crt_Contract_Version__c = :contractVersionToUpdate.Id
						AND Crt_Contract_OA_Type__c = :contractContactRelationsToDelete
				];
				if(relationsToDelete.size() > 0){
					delete relationsToDelete;
				}
			}


		}catch(Exception e){
			String msg = e.getDmlMessage(0);
			msg = msg.replace('FIELD_CUSTOM_VALIDATION_EXCEPTION, ', '')
					.replace(': []', '').replace('&amp;', '&');
			throw new AuraHandledException(msg);
		}
		return toUpdate;
	}
}