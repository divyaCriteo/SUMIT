/**
 * @description       : Create New Contact if No Contact signer matched in Configure Contract on Contract version record and fetch the Existing Contact signer,SF1-22920
 * @author            : Ranjith Kumar M(LTIM)
 * @group             : 
 * @last modified on  : 09-1-2025
 * @last modified by  : Ranjith Kumar M(LTIM)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   09-1-2025   Ranjith Kumar M(LTIM)             Initial Version 
**/
public without sharing class Crt_ContactController {
	public static final string COMPONENT_NAME_FOR_LOGGING = 'Crt_ContactController';
    
    /* description 	: Fetch the contacts based on Contract version Id
     * Author 		: Ranjith LTIM
     * Userstory	: SF1-22920
     * */
    @AuraEnabled(cacheable=true)
    public static List<Contact> searchContacts(String contractVersionId, string cpid, String keyword) {
		String contextId;
		try{
            system.debug('contractVersionId=='+contractVersionId);
            system.debug('cpid=='+cpid);
            system.debug('keyword=='+keyword);
			// If contractVersionId is blank, return active contacts matching keyword
			List<Contact> contacts = new List<Contact>();
			String consearchKey = '%' + keyword + '%';
            Id oppId = null;
			
			if (String.isBlank(contractVersionId)) {
				
				// Fetch the Quote record using cpid
				Quote quoteRecord = [
					SELECT AccountId, Crt_Contracted_Agency__c, OpportunityId
					FROM Quote
					WHERE Id = :cpid
					LIMIT 1
				];
				
				Set<Id> accountIds = new Set<Id>();
				if (quoteRecord.AccountId != null) {
					accountIds.add(quoteRecord.AccountId);
				}
				if (quoteRecord.Crt_Contracted_Agency__c != null) {
					accountIds.add(quoteRecord.Crt_Contracted_Agency__c);
				}
				if (quoteRecord.OpportunityId != null) {
					oppId = quoteRecord.OpportunityId;
				}
				
				if (!accountIds.isEmpty()) {
                    system.debug('Account IDs:'+accountIds);
                    system.debug('oppId IDs:'+oppId);
					Set<Id> relatedContactIds = new Set<Id>();
					relatedContactIds = getRelatedContactIds(accountIds, oppId);
					
					contacts = [
						SELECT Id, Name, Email, Phone
						FROM Contact
						WHERE (AccountId IN :accountIds OR Id IN :relatedContactIds)
						AND vlocity_cmt__Status__c = 'Active'
						AND Name LIKE :consearchKey
					];
                    System.debug('Contacts size:'+contacts.size());
				}
				contextId = cpid;
				return contacts;
			}
			contextId = contractVersionId;
			
			// Fetch contract version and related account info
			vlocity_cmt__ContractVersion__c contractVersion = [
				SELECT Id,
				vlocity_cmt__ContractId__c,
				vlocity_cmt__ContractId__r.Crt_Contracted_Agency__c,
				vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c,
				vlocity_cmt__ContractId__r.AccountId,
				CRT_QuoteId__c,
                CRT_QuoteId__r.OpportunityId,
				CRT_QuoteId__r.Crt_Contracted_Agency__c
				FROM vlocity_cmt__ContractVersion__c
				WHERE Id = :contractVersionId
				LIMIT 1
			];
			
			Set<Id> accountIds = new Set<Id>();
			oppId = contractVersion.CRT_QuoteId__r.OpportunityId; //OpportunityId
			Id AgencyLegalEntityId = contractVersion.vlocity_cmt__ContractId__r.Crt_Contracted_Agency__c; //agency legal
			system.debug('AgencyLegalEntityId:'+AgencyLegalEntityId);
            Id clientLegalEntityId = contractVersion.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c; //client legal
			system.debug('clientLegalEntityId:'+clientLegalEntityId);
            Id accountId = contractVersion.vlocity_cmt__ContractId__r.AccountId; //direct OA
			system.debug('accountId:'+accountId);
            Id contractedAgencyId = contractVersion.CRT_QuoteId__r.Crt_Contracted_Agency__c; //contarcted agency from CP
			system.debug('contractedAgencyId:'+contractedAgencyId);         
			if (contractedAgencyId != null) {
				accountIds.add(contractedAgencyId);
				if (AgencyLegalEntityId != null) accountIds.add(AgencyLegalEntityId);
				if (clientLegalEntityId != null) accountIds.add(clientLegalEntityId);
				if (accountId != null) accountIds.add(accountId);
			} else {
				if (clientLegalEntityId != null) accountIds.add(clientLegalEntityId);
				if (accountId != null) accountIds.add(accountId);
			}
            system.debug('accountIds:'+accountIds);
            Set<Id> relatedContactIds = new Set<Id>();
			relatedContactIds = getRelatedContactIds(accountIds, oppId);
			system.debug('relatedContactIds:'+relatedContactIds.size());
			String searchKey = '%' + keyword + '%';
			return [
				SELECT Id, Name, Email, Phone
				FROM Contact
				WHERE (AccountId IN :accountIds OR Id IN :relatedContactIds)
				AND vlocity_cmt__Status__c = 'Active'
						AND Name LIKE :searchKey
					];
		}catch(Exception ex){
			Crt_Helper_LogManager.pushDebug(ex.getMessage(), COMPONENT_NAME_FOR_LOGGING, contextId);
            return null;
		}
    }
	
	/* description 	: Fetch the ContactId for related Accounts as well
     * Author 		: RAJNI LTIM
     * Incident	: IITINC-6265
     * */
	public static Set<Id> getRelatedContactIds(Set<Id> accountIds, Id opportunityId) {
		// Always return a non-null set
		Set<Id> relatedContactIds = new Set<Id>();

		if (accountIds == null || accountIds.isEmpty()) {
			return accountIds;
		}

		// Query AccountContactRelation
		for (AccountContactRelation acr : [SELECT ContactId, Contact.AccountId FROM AccountContactRelation WHERE AccountId IN :accountIds AND Contact.AccountId != null]) {
			relatedContactIds.add(acr.ContactId);
		}

		// Query OpportunityContactRole
		for (OpportunityContactRole ocr : [SELECT ContactId, Contact.AccountId FROM OpportunityContactRole WHERE OpportunityId = :opportunityId AND Contact.AccountId != null]) {
			relatedContactIds.add(ocr.ContactId);
		}
        system.debug('relatedContactIds=='+relatedContactIds);
		return relatedContactIds;
	}
    
    /* description 	: Fetch the Accounts based on Contract version Id
     * Author 		: Ranjith LTIM
     * Userstory	: SF1-22920
     * */
    @AuraEnabled(cacheable=true)
    public static AccountSearchResult searchAccounts(String contractVersionId,string cpid, String keyword) {
        
        AccountSearchResult result = new AccountSearchResult();
        result.accounts = new List<Account>();
        result.allowedAccountIds = new List<Id>();
        
        List<Id> accountIds = new List<Id>();
        String searchKey = '%' + keyword + '%';
        
        if (String.isBlank(contractVersionId)) {
            // Fetch the Quote record using cpid
            Quote quoteRecord = [
                SELECT AccountId, Crt_Contracted_Agency__c
                FROM Quote
                WHERE Id = :cpid
                LIMIT 1
            ];
            
            if (quoteRecord.AccountId != null) {
                accountIds.add(quoteRecord.AccountId);
            }
            if (quoteRecord.Crt_Contracted_Agency__c != null) {
                accountIds.add(quoteRecord.Crt_Contracted_Agency__c);
            }
            
            result.allowedAccountIds = accountIds;
            
            // Fetch active contacts matching keyword
            result.accounts = [
                SELECT Id, Name, Type,Crt_Client_Status__c
                FROM Account
                WHERE Name LIKE :searchKey
                AND Type NOT IN ('Direct Service Account', 'Indirect Service Account')
                LIMIT 20
            ];
            return result;
        }
        //query ContractVersion
        List<vlocity_cmt__ContractVersion__c> contractVersions = [
            SELECT Id,
                vlocity_cmt__ContractId__r.Crt_Contracted_Agency__c,
                vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c,
                vlocity_cmt__ContractId__r.AccountId,
             	CRT_QuoteId__r.Crt_Contracted_Agency__c
            FROM vlocity_cmt__ContractVersion__c
            WHERE Id = :contractVersionId
            LIMIT 1
        ];
        vlocity_cmt__ContractVersion__c contractVersion = contractVersions[0];
        
        Id AgencylegalEntity = contractVersion.vlocity_cmt__ContractId__r.Crt_Contracted_Agency__c; //agency legal
        Id clientLegalEntity = contractVersion.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c; //client legal
        Id clientOA = contractVersion.vlocity_cmt__ContractId__r.AccountId; //direct OA
        Id contractedAgencyOA = contractVersion.CRT_QuoteId__r.Crt_Contracted_Agency__c; //contarcted agency from CP
        
        // Add relevant account IDs based on availability
        if (contractedAgencyOA == null) {
            if (clientOA != null) accountIds.add(clientOA);
            if (clientLegalEntity != null) accountIds.add(clientLegalEntity);
        } else {
            if (contractedAgencyOA != null) accountIds.add(contractedAgencyOA);
            if (clientOA != null) accountIds.add(clientOA);
            if (clientLegalEntity != null) accountIds.add(clientLegalEntity);
            if (AgencylegalEntity != null) accountIds.add(AgencylegalEntity);
        }
    
        result.allowedAccountIds = accountIds;
        
        // Fetch active contacts matching keyword
         result.accounts = [
             SELECT Id, Name, Type, Crt_Client_Status__c
             FROM Account
             WHERE ID IN :accountIds 
             AND Name LIKE :searchKey
             AND Type NOT IN ('Direct Service Account', 'Indirect Service Account')
             LIMIT 20
         ];
        
        return result;
    }
    
    /* description 	: get the existing contact signer Id
     * Author 		: Ranjith LTIM
     * Userstory	: SF1-22920
     * */
    @AuraEnabled(cacheable=true)
    public static Contact getExistingContactSigner(Id contractVersionId) {
        vlocity_cmt__ContractVersion__c contract = [SELECT Crt_Contact_Signer__c, Crt_Contact_Signer__r.Name, Crt_Contact_Signer__r.Email, Crt_Contact_Signer__r.Phone 
                                        FROM vlocity_cmt__ContractVersion__c 
                                        WHERE Id = :contractVersionId 
                                        LIMIT 1];
        return contract.Crt_Contact_Signer__r;
    }
    
    public class AccountSearchResult {
        @AuraEnabled public List<Account> accounts;
        @AuraEnabled public List<Id> allowedAccountIds;
    }
}