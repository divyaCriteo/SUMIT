/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : Crt_ManageGovernedContractController
 * Description     : This class is used for operations done from the LWC CrtManageGovernedContracts.
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Jan 6, 2026  │ Subhashish Sahu(LTIM)   │ SF1-24707
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */

public class Crt_ManageGovernedContractController {

	private static final Id DIRECT_OPERATIONAL_ACCOUNT_RT_ID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
	private static final Id INDIRECT_OPERATIONAL_ACCOUNT_RT_ID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
	private static final String AGENCY = 'Agency';
	private static final String CONTRACTED_AGENCY = 'Contracted Agency';
	private static final String CLIENT = 'Client';
	/*
	This method retrieves the Operational Contracts related to DOA on the child records of Business Account and its child Business Accounts.
	*/
	@AuraEnabled
	public static List<OpContractsWrapper> retrieveContracts(Id principalContractId,Id topLevelBsAccId ) {

		Account level5 = [SELECT Id,
								(SELECT Id, RecordTypeId, Crt_Client_Type__c,
									(SELECT Id, RecordTypeId, Crt_Client_Type__c,
										(SELECT Id, RecordTypeId, Crt_Client_Type__c,
											(SELECT Id, RecordTypeId, Crt_Client_Type__c
											FROM ChildAccounts)
										FROM ChildAccounts)
									FROM ChildAccounts)
								FROM ChildAccounts)
							FROM Account
							WHERE Id = :topLevelBsAccId
						];

		Set<Id> finalDOAChildIds = new Set<Id>();
		Set<Id> finalIDOAChildIds = new Set<Id>();
		for (Account lvl4 : level5.ChildAccounts) {
			if(lvl4.RecordTypeId == DIRECT_OPERATIONAL_ACCOUNT_RT_ID)finalDOAChildIds.add(lvl4.Id);
			if(lvl4.Crt_Client_Type__c == AGENCY || lvl4.RecordTypeId == INDIRECT_OPERATIONAL_ACCOUNT_RT_ID)finalIDOAChildIds.add(lvl4.Id);
			for (Account lvl3 : lvl4.ChildAccounts) {
				if(lvl3.RecordTypeId == DIRECT_OPERATIONAL_ACCOUNT_RT_ID)finalDOAChildIds.add(lvl3.Id);
				if(lvl3.Crt_Client_Type__c == AGENCY || lvl3.RecordTypeId == INDIRECT_OPERATIONAL_ACCOUNT_RT_ID)finalIDOAChildIds.add(lvl3.Id);
				for (Account lvl2 : lvl3.ChildAccounts) {
					if(lvl2.RecordTypeId == DIRECT_OPERATIONAL_ACCOUNT_RT_ID)finalDOAChildIds.add(lvl2.Id);
					if(lvl2.Crt_Client_Type__c == AGENCY || lvl2.RecordTypeId == INDIRECT_OPERATIONAL_ACCOUNT_RT_ID)finalIDOAChildIds.add(lvl2.Id);
					for (Account lvl1 : lvl2.ChildAccounts) {
						if(lvl1.RecordTypeId == DIRECT_OPERATIONAL_ACCOUNT_RT_ID)finalDOAChildIds.add(lvl1.Id);
						if(lvl1.Crt_Client_Type__c == AGENCY || lvl1.RecordTypeId == INDIRECT_OPERATIONAL_ACCOUNT_RT_ID)finalIDOAChildIds.add(lvl1.Id);
					}
				}
			}
		}
		system.debug('**finalDOAChildIds**'+finalDOAChildIds+'**finalIDOAChildIds**'+finalIDOAChildIds);
		if(finalDOAChildIds.isEmpty() && finalIDOAChildIds.isEmpty()){return new List<OpContractsWrapper>();}
		Contract principalContract = [SELECT Id, Crt_whoispayor__c FROM Contract WHERE Id = :principalContractId];
		List<String> allowedPayors = new List<String>();
		If(principalContract.Crt_whoispayor__c == null){
			allowedPayors.add(CLIENT);
			allowedPayors.add(CONTRACTED_AGENCY);
		}else{
			allowedPayors.add(principalContract.Crt_whoispayor__c);
		}

		system.debug('allowedPayors**'+allowedPayors);
		List<Contract> OperationalContracts = new List<Contract>();

		OperationalContracts = [SELECT Id,Name,Crt_IO_Name__c,Crt_whoispayor__c,Crt_Client_Legal_Entity__r.Name,Crt_Contracted_Agency__r.Name,Status,RecordType.name,vlocity_cmt__ParentContractId__c 
			FROM Contract 
			WHERE (AccountId IN :finalDOAChildIds OR vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__c IN :finalIDOAChildIds) 
			AND vlocity_cmt__ParentContractId__c = NULL 
			AND Status IN ('Activated' ,'Draft')
			AND Crt_whoispayor__c IN :allowedPayors
			];
		
		Set<Id> opContractIds = new Set<Id>();
		Map<Id,String> contractLatestCVMap = new Map<Id,String>();
		for(Contract c : OperationalContracts){
			opContractIds.add(c.Id);
		}
		for(vlocity_cmt__ContractVersion__c cv : [
				SELECT Id,Name,vlocity_cmt__VersionNumber__c, vlocity_cmt__Status__c,CreatedDate,vlocity_cmt__ContractId__c 
				FROM vlocity_cmt__ContractVersion__c where vlocity_cmt__ContractId__c = :opContractIds 
				ORDER BY vlocity_cmt__VersionNumber__c desc]
		){
			if(!contractLatestCVMap.containskey(cv.vlocity_cmt__ContractId__c))
				contractLatestCVMap.put(cv.vlocity_cmt__ContractId__c,cv.vlocity_cmt__Status__c);	
		}
		
		List<OpContractsWrapper> contractWrapList = new List<OpContractsWrapper>();
		for(Contract c : OperationalContracts){
			OpContractsWrapper contractWrap = new OpContractsWrapper();
			contractWrap.contractName = c.Name;
			contractWrap.nameIO = c.Crt_IO_Name__c;
			contractWrap.whoIsPayor = c.Crt_whoispayor__c;
			contractWrap.clientLE = c.Crt_Client_Legal_Entity__r.Name;
			contractWrap.agencyLE = c.Crt_Contracted_Agency__r.Name;
			contractWrap.contractStatus = c.Status;
			contractWrap.latestVersionStatus = contractLatestCVMap.containskey(c.Id)?contractLatestCVMap.get(c.Id) : '';
			contractWrap.Id = c.Id;
			contractWrap.parentId = c.vlocity_cmt__ParentContractId__c;
			contractWrap.recordURL = '/'+c.Id;
			contractWrapList.add(contractWrap);
		}
		
		return contractWrapList;
	}
	/*
	This method updates the Operational Contracts with the lookup field of Principal Contract and application status
	*/
	@AuraEnabled
    public static void updateOperationalContracts(List<Id> opContractIds, Id principalContractId) {
		try{
			
			List<Contract> updateOpContracts = new List<Contract>();
			for(Id cId : opContractIds){
				updateOpContracts.add(new Contract(
					Id = cId,
					vlocity_cmt__ParentContractId__c = principalContractId,
					Crt_PrincipalContractApplicationStatus__c = 'To Be Validated'
				));
			}
			
			update updateOpContracts;

		}catch(Exception e){
			throw new AuraHandledException('Error updating contracts: ' + e.getMessage());
		}
	}

	public class OpContractsWrapper {
        @AuraEnabled public String contractName;
        @AuraEnabled public String nameIO;
        @AuraEnabled public String whoIsPayor;
        @AuraEnabled public String clientLE;
		@AuraEnabled public String agencyLE;
		@AuraEnabled public String contractStatus;
		@AuraEnabled public String latestVersionStatus;
		@AuraEnabled public Id Id;
		@AuraEnabled public Id parentId;
		@AuraEnabled public String recordURL;
    }
}