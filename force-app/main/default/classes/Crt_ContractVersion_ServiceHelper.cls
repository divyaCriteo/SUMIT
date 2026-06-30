/**
 * @description Helper class for managing Criteo Contract Version operations including
 * relationship management, subscription updates, and account contact relations.
 */
public inherited sharing class Crt_ContractVersion_ServiceHelper {
    public static final string CLASS_NAME = 'Crt_ContractVersion_Service';
    public static final String RECEIVES_INVOICE = 'Receives Invoice';
    public static final String BILL_CONTACT_ROLE = 'Bill Contact';
    public static final String STATUS_SIGNED = 'Signed';
    public static final String STATUS_ACTIVE = 'Active';
    public static final String INITIAL_CONTRACT = 'Initial Contract';
    public static final String STATUS_INACTIVE = 'Inactive';
    public static final String CV_TYPE_INITIAL = 'Initial';
    public static final String TYPE_AGENCY = 'Agency';
    public static final String TYPE_CLIENT = 'Client';
    public static final String SEND_BILL_CLIENT_ONLY = 'Client only';
    public static final String SEND_BILL_AGENCY_ONLY = 'Agency Only';
    public static final String SEND_BILL_CLIENT_AND_AGENCY = 'Client & Agency';
    public static final String CONTRACTED_AGENCY = 'Contracted Agency';
    public static final String SUB_INT_STATUS_ACTIVE = 'Active';
    public static final String CONTRACTUAL = 'Contractual';
    public static final String BILLED = 'Billed to';
    public static final String ACTIVE = 'Active';
    public static final String AWAITING_START = 'Awaiting Start';
    public static final String CRT_TERM_TYPE_CRITEO_BILLING_ENTITY = 'Criteo Billing Entity';
    public static final String CRT_TERM_FAMILY_PAYMENT_BILLING_CONDITIONS = 'Payment and Billing Conditions';
    public static final String CONTRACT_DURATION_MONTHS = 'Contract Duration (months)';
    public static final String THIRD_PARTY_DOCUMENT = '3rd Party document';
    public static final String CRT_RT_CV_PRINCIPAL = 'CRT_RT_ContractVersion_Principal';
    public static final String CRT_RT_CV_OPERATIONAL_CYIELD = 'CRT_RT_ContractVersion_Operational_CYield';
    public static final String ACCOUNTRECORDTYPE_BILLING_LEGAL_ENTITY = 'Crt_RT_Account_Billing_Account_Legal_Entity';
    public static final String TERMINATED = 'Terminated';
    public static final String CONTRACTRECORDTYPE_CONTRACT_PRINCIPAL = 'CRT_RT_Contract_Principal';
    public static final String CONTRACTRECORDTYPE_CONTRACT_CYIELD = 'CRT_RT_Contract_Operational_CYield';
    public static final String CRT_RT_CV_OPERATIONAL_CGROWTH = 'CRT_RT_ContractVersion_Operational_CGrowth';
    public static final String SALES_ADMIN_REVIEW_POST_SIGNATURE_PENDING = 'Post-Signature Pending';
    /**
     * @description Creates a new legal entity account relationship with billed relation type.
     * @param fromId The source account ID
     * @param toId The target account ID
     * @param startDate The relationship start date
     * @return A new Crt_Account_Relationship__c record
     */
    public static Crt_Account_Relationship__c createNewRelationshipLegalEntity(
        Id fromId,
        Id toId,
        Date startDate
    ) {
        return new Crt_Account_Relationship__c(
            Crt_From_Account__c = fromId,
        Crt_To_Account__c = toId,
        Crt_Relation_Type__c = BILLED,
        Crt_Start_Date__c = startDate
        );
    }
    
    /**
     * @description Filters contract versions that have significant status or date changes.
     * @param newList The new list of contract versions
     * @param oldMap The old map of contract versions
     * @return Filtered list of contract versions requiring processing
     */
    public static List<vlocity_cmt__ContractVersion__c> filterContractVersions(
        List<vlocity_cmt__ContractVersion__c> newList,
        Map<Id, vlocity_cmt__ContractVersion__c> oldMap
    ) {
        List<vlocity_cmt__ContractVersion__c> result = new List<vlocity_cmt__ContractVersion__c>();
        
        for (vlocity_cmt__ContractVersion__c version : newList) {
            vlocity_cmt__ContractVersion__c oldVersion = oldMap.get(version.Id);
            
            String newStatus = version.vlocity_cmt__Status__c;
            String oldStatus = oldVersion != null
                ? oldVersion.vlocity_cmt__Status__c
                : null;
            
            Boolean statusChangedToSigned =
                oldStatus != STATUS_SIGNED &&
                newStatus == STATUS_SIGNED;
            Boolean statusChangedToActive =
                oldStatus != STATUS_ACTIVE &&
                newStatus == STATUS_ACTIVE;
            Boolean isSignedOrActive =
                newStatus == STATUS_SIGNED ||
                newStatus == STATUS_ACTIVE;
            Boolean startChanged =
                oldVersion != null &&
                oldVersion.Crt_Effective_Start_Date__c !=
                version.Crt_Effective_Start_Date__c;
            
            if (
                statusChangedToSigned ||
                statusChangedToActive ||
                (isSignedOrActive && startChanged)
            ) {
                result.add(version);
            }
        }
        
        return result;
    }
    
    /**
     * @description Processes signed contracts to manage account relationships and update contract dates.
     * @param versions List of contract versions that have been signed or activated
     * @param contractMap Map of contracts related to these versions
     */
    public static void processSignedContracts(
        List<vlocity_cmt__ContractVersion__c> versions,
        Map<Id, Contract> contractMap
    ) {
        Set<Id> clientIds = new Set<Id>();
        Set<Id> agencyIds = new Set<Id>();
        
        for (Contract c : contractMap.values()) {
            clientIds.add(c.AccountId);
            agencyIds.add(c.vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__c);
        }
        
        List<Crt_Account_Relationship__c> existing = fetchAccountRelationships(
            clientIds,
            agencyIds
        );
        
        List<Crt_Account_Relationship__c> toInsert = new List<Crt_Account_Relationship__c>();
        Map<Id, Crt_Account_Relationship__c> toUpdateMap = new Map<Id, Crt_Account_Relationship__c>();
        Map<Id, Contract> contractsToUpdateMap = new Map<Id, Contract>();
        
        for (vlocity_cmt__ContractVersion__c version : versions) {
            Contract contract = contractMap.get(version.vlocity_cmt__ContractId__c);
            if (contract == null) {
                continue;
            }

            if (version.vlocity_cmt__Status__c == STATUS_SIGNED) {
                contract.vlocity_cmt__LocaleCode__c = version.Crt_Language__c;
                contractsToUpdateMap.put(contract.Id, contract);
            }
            
            handleContractStartDate(version, contract, contractsToUpdateMap);
            handleSignedRelationship(
                version,
                contract,
                existing,
                toInsert,
                toUpdateMap
            );
        }
        
        performDml(toInsert, toUpdateMap, contractsToUpdateMap.values());
    }
    
    @TestVisible
    private static void handleContractStartDate(
        vlocity_cmt__ContractVersion__c version,
        Contract contract,
        Map<Id, Contract> contractsToUpdateMap
    ) {
        Boolean isSignedOrActive =
            version.vlocity_cmt__Status__c == STATUS_SIGNED ||
            version.vlocity_cmt__Status__c == STATUS_ACTIVE;
        
        if (!isSignedOrActive) {
            return;
        }
        
        if (
            contract.StartDate != null &&
            version.Crt_Effective_Start_Date__c >= contract.StartDate
        ) {
            return;
        }
        
        if (
            version.Crt_CVSubType__c == INITIAL_CONTRACT &&
            version.vlocity_cmt__Type__c == CV_TYPE_INITIAL
        ) {
            return;
        }
        
        contract.StartDate = version.Crt_Effective_Start_Date__c;
        contractsToUpdateMap.put(contract.Id, contract);
    }
    
    /**
     * @description Handles relationship creation for signed contracts.
     * @param version The contract version
     * @param contract The related contract
     * @param existing List of existing account relationships
     * @param toInsert List to accumulate relationships for insertion
     * @param toUpdateMap Map to accumulate relationships for update
     */
    @TestVisible
    private static void handleSignedRelationship(
        vlocity_cmt__ContractVersion__c version,
        Contract contract,
        List<Crt_Account_Relationship__c> existing,
        List<Crt_Account_Relationship__c> toInsert,
        Map<Id, Crt_Account_Relationship__c> toUpdateMap
    ) {
        if (version.vlocity_cmt__Status__c != STATUS_SIGNED) {
            return;
        }
        
        if (contract.Crt_whoispayor__c != CONTRACTED_AGENCY) {
            return;
        }
        
        Id clientId = contract.AccountId;
        Id agencyId = contract.vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__c;
        
        if (hasSameContractualAgency(existing, clientId, agencyId)) {
            return;
        }
        
        if (!version.Crt_Hybrid_Account__c) {
            Crt_Account_Relationship__c rel = fetchExistingClientRelation(
                existing,
            clientId
                );
            
            if (rel != null) {
                rel.Crt_End_Date__c = version.Crt_Effective_Start_Date__c;
            }

             if (rel != null && rel.Id != null) {
                toUpdateMap.put(rel.Id, rel);
            }
        }
        
        toInsert.add(
            createNewRelationship(
            clientId,
        agencyId,
        version.Crt_Effective_Start_Date__c
            )
            );
    }
    
    @TestVisible
    private static void performDml(
        List<Crt_Account_Relationship__c> toInsert,
        Map<Id, Crt_Account_Relationship__c> toUpdateMap,
        List<Contract> contractsToUpdate
    ) {
        if (!toInsert.isEmpty()) {
            Database.insert(toInsert, true, AccessLevel.SYSTEM_MODE);
        }
        
        if (!toUpdateMap.isEmpty()) {
            Database.update(toUpdateMap.values(), true, AccessLevel.SYSTEM_MODE);
        }
        
        if (!contractsToUpdate.isEmpty()) {
            Database.update(contractsToUpdate, true, AccessLevel.SYSTEM_MODE);
        }
    }
    
    /**
     * @description Cleans up contract contact relationships when billing options change.
     * @param cvIdToNewBillingOption Map of contract version IDs to new billing options
     */
    public static void cleanupContractContactRelationships(
        Map<Id, String> cvIdToNewBillingOption
    ) {
        if (cvIdToNewBillingOption.isEmpty()) {
            return;
        }
        
        List<Crt_Contract_Contact_Relationship__c> ccrsToDelete = new List<Crt_Contract_Contact_Relationship__c>();
        
        List<Crt_Contract_Contact_Relationship__c> existingCCRs = [
      SELECT Id, Crt_Contract_Version__c, Crt_Contract_OA_Type__c
      FROM Crt_Contract_Contact_Relationship__c
      WHERE Crt_Contract_Version__c IN :cvIdToNewBillingOption.keySet()
      WITH SECURITY_ENFORCED
    ];
        
        for (Crt_Contract_Contact_Relationship__c ccr : existingCCRs) {
            String newOption = cvIdToNewBillingOption.get(
                ccr.Crt_Contract_Version__c
            );
            
            if (isRelationshipNoLongerValid(newOption, ccr.Crt_Contract_OA_Type__c)) {
                ccrsToDelete.add(ccr);
            }
        }
        
        if (!ccrsToDelete.isEmpty()) {
            try {
                Database.delete(ccrsToDelete, true, AccessLevel.SYSTEM_MODE);
            } catch (Exception ex) {
                Crt_Helper_LogManager.pushError(
                    ex,
                    CLASS_NAME,
                    'cleanupContractContactRelationships'
                );
            }
        }
    }
    
    /**
     * @description Determines if a contract contact relationship is no longer valid based on billing option and OA type.
     * @param newOption The new billing option
     * @param currentCcrType The current contract OA type of the relationship
     * @return True if the relationship is no longer valid and should be removed
     */
    public static Boolean isRelationshipNoLongerValid(
        String newOption,
    	String currentCcrType
    ) {
        return String.isBlank(newOption) ||
            (newOption == SEND_BILL_CLIENT_ONLY &&
            currentCcrType == TYPE_AGENCY) ||
            (newOption == SEND_BILL_AGENCY_ONLY &&
            currentCcrType == TYPE_CLIENT);
    }
    
    /**
     * @description Synchronizes subscription billing options when contract version billing changes.
     * @param cvIdToNewBill Map of contract version IDs to new billing options
     */
    public static void syncSubscriptionsOnBillOptionChange(
        Map<Id, String> cvIdToNewBill
    ) {
        List<vlocity_cmt__Subscription__c> subs = fetchActiveSubscriptionsByContractVersions(
            cvIdToNewBill.keySet()
            );
        if (subs.isEmpty()) {
            return;
        }
        
        List<vlocity_cmt__Subscription__c> subsToUpdate = new List<vlocity_cmt__Subscription__c>();
        for (vlocity_cmt__Subscription__c s : subs) {
            String newBill = cvIdToNewBill.get(s.Crt_Contract_Version__c);
            if (newBill != null && newBill != s.Crt_Send_Bill_Option__c) {
                s.Crt_Send_Bill_Option__c = newBill;
                subsToUpdate.add(s);
            }
        }
        
        if (!subsToUpdate.isEmpty()) {
            updateSubscriptionsSafely(subsToUpdate);
        } else {
            refreshSubscriptionContacts(subs);
        }
    }
    
    /**
     * @description Fetches contracts related to contract versions with necessary fields.
     * @param versions List of contract versions
     * @return Map of contract IDs to contract records
     */
    public static Map<Id, Contract> fetchContracts(
        List<vlocity_cmt__ContractVersion__c> versions
    ) {
        Set<Id> contractIds = new Set<Id>();
        for (vlocity_cmt__ContractVersion__c v : versions) {
            contractIds.add(v.vlocity_cmt__ContractId__c);
        }
        return new Map<Id, Contract>(
            [
                SELECT
                    Id,
                    AccountId,
                    vlocity_cmt__QuoteId__c,
                    Crt_Contracted_Agency__c,
                    vlocity_cmt__QuoteId__r.Crt_Contracted_Agency__c,
                    Crt_Client_Legal_Entity__c,
                    Crt_whoispayor__c,
                    StartDate
                FROM Contract
                WHERE Id IN :contractIds
                WITH SECURITY_ENFORCED
            ]
        );
    }
    
    /**
     * @description Fetches account relationships for specified accounts.
     * @param fromIds Set of source account IDs
     * @param toIds Set of target account IDs
     * @return List of matching account relationships
     */
    public static List<Crt_Account_Relationship__c> fetchAccountRelationships(
        Set<Id> fromIds,
        Set<Id> toIds
    ) {
        return [
            SELECT
                Id,
                Crt_From_Account__c,
                Crt_To_Account__c,
                Crt_Relation_Type__c,
                Crt_End_Date__c,
                Crt_Relation_Status__c
            FROM Crt_Account_Relationship__c
            WHERE Crt_From_Account__c IN :fromIds OR Crt_To_Account__c IN :toIds
            WITH SECURITY_ENFORCED
        ];
    }
    
    /**
     * @description Indexes account relationships by a composite key of from account, to account, and relation type.
     * @param relationships List of account relationships
     * @return Indexed map of relationships
     */
    public static Map<String, Crt_Account_Relationship__c> indexRelationshipsByFromToType(
        List<Crt_Account_Relationship__c> relationships
    ) {
        Map<String, Crt_Account_Relationship__c> idx = new Map<String, Crt_Account_Relationship__c>();
        for (Crt_Account_Relationship__c rel : relationships) {
            String key =
                String.valueOf(rel.Crt_From_Account__c) +
                '|' +
                String.valueOf(rel.Crt_To_Account__c) +
                '|' +
                String.valueOf(rel.Crt_Relation_Type__c);
            if (!idx.containsKey(key)) {
                idx.put(key, rel);
            }
        }
        return idx;
    }
    
    /**
     * @description Indexes active billed relationships by source account ID.
     * @param relationships List of account relationships
     * @return Indexed map of active billed relationships
     */
    public static Map<Id, Crt_Account_Relationship__c> indexActiveBilledByFrom(
        List<Crt_Account_Relationship__c> relationships
    ) {
        Map<Id, Crt_Account_Relationship__c> idx = new Map<Id, Crt_Account_Relationship__c>();
        for (Crt_Account_Relationship__c rel : relationships) {
            if (
                rel.Crt_Relation_Type__c == BILLED &&
                rel.Crt_Relation_Status__c == ACTIVE &&
                rel.Crt_From_Account__c != null
            ) {
                if (!idx.containsKey(rel.Crt_From_Account__c)) {
                    idx.put(rel.Crt_From_Account__c, rel);
                }
            }
        }
        return idx;
    }
    
    /**
     * @description Checks if a contractual relationship already exists between two accounts.
     * @param relationships List of account relationships
     * @param fromId Source account ID
     * @param toId Target account ID
     * @return True if contractual relationship exists
     */
    public static Boolean hasSameContractualAgency(
        List<Crt_Account_Relationship__c> relationships,
        Id fromId,
        Id toId
    ) {
        Map<String, Crt_Account_Relationship__c> idx = indexRelationshipsByFromToType(
            relationships
        );
        String key =
            String.valueOf(fromId) +
            '|' +
            String.valueOf(toId) +
            '|' +
            String.valueOf(CONTRACTUAL);
        return idx.containsKey(key);
    }
    
    /**
     * @description Fetches existing contractual relationship for a client account.
     * @param relationships List of account relationships
     * @param fromId Source account ID
     * @return The existing relationship or null
     */
    public static Crt_Account_Relationship__c fetchExistingClientRelation(
        List<Crt_Account_Relationship__c> relationships,
        Id fromId
    ) {
        for (Crt_Account_Relationship__c rel : relationships) {
            if (
                rel.Crt_Relation_Type__c == CONTRACTUAL &&
                rel.Crt_From_Account__c == fromId
            ) {
                return rel;
            }
        }
        return null;
    }
    
    /**
     * @description Creates a new contractual account relationship.
     * @param fromId Source account ID
     * @param toId Target account ID
     * @param startDate Relationship start date
     * @return New account relationship record
     */
    public static Crt_Account_Relationship__c createNewRelationship(
        Id fromId,
        Id toId,
        Date startDate
    ) {
        return new Crt_Account_Relationship__c(
            Crt_From_Account__c = fromId,
        Crt_To_Account__c = toId,
        Crt_Relation_Type__c = CONTRACTUAL,
        Crt_Start_Date__c = startDate
            );
    }
    
    /**
     * @description Builds mappings of contract contact relationships to accounts and contacts.
     * @param signedContractVersionIds Set of signed contract version IDs
     * @param ccrIdVsAccountId Map to populate with CCR ID to account ID mappings
     * @param ccrIdVsContactId Map to populate with CCR ID to contact ID mappings
     */
    public static void buildAccountAndContactMappings(
        Set<id> signedContractVersionIds,
        Map<Id, Id> ccrIdVsAccountId,
        Map<Id, Id> ccrIdVsContactId
    ) {
        for (Crt_Contract_Contact_Relationship__c ccrRec : [
      SELECT
        id,
        Crt_Contact__c,
        Crt_Contact__r.AccountId,
        Crt_Contract_OA_Type__c,
        Crt_Contract_Version__r.CRT_QuoteId__c,
        Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c,
        Crt_Contract_Version__r.CRT_QuoteId__r.AccountId,
        Crt_Contract_Version__r.Crt_Send_Bill_Option__c
      FROM Crt_Contract_Contact_Relationship__c
      WHERE
        Crt_Contract_Version__c IN :signedContractVersionIds
        AND Crt_Contact_Role__c INCLUDES (:RECEIVES_INVOICE)
      WITH SECURITY_ENFORCED
    ]) {
            String sendBillOption = ccrRec.Crt_Contract_Version__r
                ?.Crt_Send_Bill_Option__c;
            Id accIdTemp = null;
            
            if (
                sendBillOption == SEND_BILL_CLIENT_ONLY &&
                ccrRec.Crt_Contract_OA_Type__c == TYPE_CLIENT
            ) {
                accIdTemp = ccrRec.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId;
            } else if (
            sendBillOption == SEND_BILL_AGENCY_ONLY &&
                ccrRec.Crt_Contract_OA_Type__c == TYPE_AGENCY
            ) {
                accIdTemp = ccrRec.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c;
            } else if (
            sendBillOption == SEND_BILL_CLIENT_AND_AGENCY &&
                ccrRec.Crt_Contract_OA_Type__c == TYPE_CLIENT
            ) {
                accIdTemp = ccrRec.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId;
            } else if (
            sendBillOption == SEND_BILL_CLIENT_AND_AGENCY &&
                ccrRec.Crt_Contract_OA_Type__c == TYPE_AGENCY
            ) {
                accIdTemp = ccrRec.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c;
            }
            
            if (accIdTemp != null) {
                ccrIdVsAccountId.put(ccrRec.Id, accIdTemp);
                ccrIdVsContactId.put(ccrRec.Id, ccrRec.Crt_Contact__c);
            }
        }
    }
    
    /**
     * @description Retrieves existing account contact relations for the given accounts and contacts.
     * @param ccrIdVsAccountId Map of account IDs
     * @param ccrIdVsContactId Map of contact IDs
     * @return Map of existing account contact relations keyed by account-contact
     */
    public static Map<String, AccountContactRelation> getExistingACRs(
        Map<Id, Id> ccrIdVsAccountId,
        Map<Id, Id> ccrIdVsContactId
    ) {
        Map<String, AccountContactRelation> existingACRMap = new Map<String, AccountContactRelation>();
        
        for (AccountContactRelation acrRec : [
      SELECT Id, AccountId, ContactId, Contact.AccountId, Roles
      FROM AccountContactRelation
      WHERE
        AccountId IN :ccrIdVsAccountId.values()
        AND ContactId IN :ccrIdVsContactId.values()
      WITH SECURITY_ENFORCED
    ]) {
            String key = acrRec.AccountId + '-' + acrRec.ContactId;
            existingACRMap.put(key, acrRec);
        }
        
        return existingACRMap;
    }
    
    /**
     * @description Builds account contact relation records for insertion or update.
     * @param ccrIdVsAccountId Map of account IDs
     * @param ccrIdVsContactId Map of contact IDs
     * @param existingACRMap Map of existing account contact relations
     * @return List of account contact relations to upsert
     */
    public static List<AccountContactRelation> buildACRRecords(
        Map<Id, Id> ccrIdVsAccountId,
        Map<Id, Id> ccrIdVsContactId,
        Map<String, AccountContactRelation> existingACRMap
    ) {
        List<AccountContactRelation> acrToUpsert = new List<AccountContactRelation>();
        
        for (Id ccrRecId : ccrIdVsAccountId.keySet()) {
            if (
                ccrIdVsAccountId.get(ccrRecId) != null &&
                ccrIdVsContactId.get(ccrRecId) != null
            ) {
                String tempKey =
                    ccrIdVsAccountId.get(ccrRecId) +
                    '-' +
                    ccrIdVsContactId.get(ccrRecId);
                Id acrId = existingACRMap.get(tempKey) != null
                    ? existingACRMap.get(tempKey).Id
                    : null;
                
                AccountContactRelation acr = new AccountContactRelation(
                    AccountId = ccrIdVsAccountId.get(ccrRecId),
                ContactId = ccrIdVsContactId.get(ccrRecId),
                Crt_CanReceiveInvoices__c = true,
                IsActive = true,
                Id = acrId
                    );
                
                String existingRoles = existingACRMap.containsKey(tempKey)
                    ? existingACRMap.get(tempKey).Roles
                    : null;
                
                if (String.isBlank(existingRoles)) {
                    acr.Roles = BILL_CONTACT_ROLE;
                } else if (!existingRoles.split(';').contains(BILL_CONTACT_ROLE)) {
                    acr.Roles = existingRoles + ';' + BILL_CONTACT_ROLE;
                }
                acrToUpsert.add(acr);
            }
        }
        return acrToUpsert;
    }
    
    /**
     * @description Upserts account contact relations safely.
     * @param acrToUpsert List of account contact relations to upsert
     */
    public static void upsertACRs(List<AccountContactRelation> acrToUpsert) {
        try {
            if (!acrToUpsert.isEmpty()) {
                Database.upsert(acrToUpsert, true, AccessLevel.SYSTEM_MODE);
            }
        } catch (Exception ex) {
            Crt_Helper_LogManager.pushError(ex, CLASS_NAME, null);
        }
    }
    
    /**
     * @description Filters contract versions that transitioned to signed status.
     * @param newList New list of contract versions
     * @param oldMap Old map of contract versions
     * @return List of newly signed contract versions
     */
    public static List<vlocity_cmt__ContractVersion__c> filterSignedCVs(
        List<vlocity_cmt__ContractVersion__c> newList,
        Map<Id, vlocity_cmt__ContractVersion__c> oldMap
    ) {
        List<vlocity_cmt__ContractVersion__c> result = new List<vlocity_cmt__ContractVersion__c>();
        
        for (vlocity_cmt__ContractVersion__c v : newList) {
            vlocity_cmt__ContractVersion__c oldRec = oldMap.get(v.Id);
            if (
                oldRec != null &&
                oldRec.vlocity_cmt__Status__c != STATUS_SIGNED &&
                v.vlocity_cmt__Status__c == STATUS_SIGNED
            ) {
                result.add(v);
            }
        }
        
        return result;
    }
    
    /**
     * @description Processes client operational account relationships for contract versions.
     * @param versions List of contract versions
     * @param contractMap Map of related contracts
     */
    public static void processClientOARelationships(
        List<vlocity_cmt__ContractVersion__c> versions,
        Map<Id, Contract> contractMap
    ) {
        Set<Id> fromIds = new Set<Id>();
        Set<Id> toIds = new Set<Id>();
        for (Contract c : contractMap.values()) {
            if (c == null) {
                continue;
            }
            if (c.AccountId != null) {
                fromIds.add(c.AccountId);
            }
            Id toCandidate = resolveEntityId(c);
            if (toCandidate != null) {
                toIds.add(toCandidate);
            }
        }
        
        List<Crt_Account_Relationship__c> existing = fetchAccountRelationships(
            fromIds,
            toIds
        );
        
        List<Crt_Account_Relationship__c> toInsert = new List<Crt_Account_Relationship__c>();
        Map<Id, Crt_Account_Relationship__c> toUpdateMap = new Map<Id, Crt_Account_Relationship__c>();
        
        for (vlocity_cmt__ContractVersion__c v : versions) {
            Contract c = contractMap.get(v.vlocity_cmt__ContractId__c);
            if (c == null) {
                continue;
            }
            Id fromId = c.AccountId;
            Id toId = resolveEntityId(c);
            
            if (fromId == null || toId == null) {
                continue;
            }
            processSingleClientOA(v, c, existing, toInsert, toUpdateMap);
        }
        
        if (!toInsert.isEmpty()) {
            Database.insert(toInsert, true, AccessLevel.SYSTEM_MODE);
        }
        
        if (!toUpdateMap.isEmpty()) {
            Database.update(toUpdateMap.values(), true, AccessLevel.SYSTEM_MODE);
        }
    }
    
    /**
     * @description Processes a single client operational account relationship.
     * @param v Contract version
     * @param c Contract
     * @param existing List of existing relationships
     * @param toInsert List to accumulate relationships for insertion
     * @param toUpdateMap Map to accumulate relationships for update
     */
    @TestVisible
    private static void processSingleClientOA(
        vlocity_cmt__ContractVersion__c v,
        Contract c,
        List<Crt_Account_Relationship__c> existing,
        List<Crt_Account_Relationship__c> toInsert,
        Map<Id, Crt_Account_Relationship__c> toUpdateMap
    ) {
        Id fromId = c.AccountId;
        Id toId = resolveEntityId(c);
        
        if (fromId == null || toId == null) {
            return;
        }
        
        if (!hasExistingRelationship(existing, fromId, toId)) {
            handleNewRelationship(v, existing, fromId, toId, toInsert, toUpdateMap);
            return;
        }
        
        if (hasExistingActiveRelationship(existing, fromId, toId)) {
            return;
        }
        
        if (hasExistingDraftRelationship(existing, fromId, toId)) {
            updateDraftRelationship(v, existing, fromId, toId, toUpdateMap);
            updateOtherActiveRelationship(v, existing, fromId, toUpdateMap);
            return;
        }
        
        handleNewRelationship(v, existing, fromId, toId, toInsert, toUpdateMap);
    }
    
    /**
     * @description Resolves the entity ID from a contract based on payor type.
     * @param c The contract
     * @return The resolved entity ID (client legal entity or contracted agency)
     */
    public static Id resolveEntityId(Contract c) {
        if (c == null) {
            return null;
        }
        if (c.Crt_whoispayor__c == TYPE_CLIENT) {
            return c.Crt_Client_Legal_Entity__c;
        }
        
        return c.Crt_Contracted_Agency__c;
    }
    
    /**
     * @description Updates a draft account relationship with new start date.
     * @param v Contract version
     * @param existing List of existing relationships
     * @param fromId Source account ID
     * @param toId Target account ID
     * @param toUpdateMap Map to accumulate relationships for update
     */
    @TestVisible
    private static void updateDraftRelationship(
        vlocity_cmt__ContractVersion__c v,
        List<Crt_Account_Relationship__c> existing,
        Id fromId,
        Id toId,
        Map<Id, Crt_Account_Relationship__c> toUpdateMap
    ) {
        Crt_Account_Relationship__c rel = fetchExistingLegalEntityRelation(
            existing,
        fromId,
        toId
            );
        
        if (rel != null) {
            rel.Crt_Start_Date__c = v.Crt_Effective_Start_Date__c;
        }

        if (rel != null && rel.Id != null) {
            toUpdateMap.put(rel.Id, rel);
        }
    }
    
    /**
     * @description Updates other active account relationships with end date.
     * @param v Contract version
     * @param existing List of existing relationships
     * @param fromId Source account ID
     * @param toUpdateMap Map to accumulate relationships for update
     */
    @TestVisible
    private static void updateOtherActiveRelationship(
        vlocity_cmt__ContractVersion__c v,
        List<Crt_Account_Relationship__c> existing,
        Id fromId,
        Map<Id, Crt_Account_Relationship__c> toUpdateMap
    ) {
        if (!hasOtherActiveRelationship(existing, fromId)) {
            return;
        }
        
        Crt_Account_Relationship__c rel = fetchOtherRelationship(existing, fromId);
        if (rel != null) {
            System.debug('=== updateOtherActiveRelationship ===');
    System.debug('REL ID: ' + rel.Id);
    //System.debug('REL START: ' + rel.Crt_Start_Date__c);
    System.debug('NEW END: ' + v.Crt_Effective_Start_Date__c);
            rel.Crt_End_Date__c = v.Crt_Effective_Start_Date__c;
            if (rel.Id != null) {
                toUpdateMap.put(rel.Id, rel);
            }
        }
    }
    
    /**
     * @description Handles creation of new account relationships.
     * @param v Contract version
     * @param existing List of existing relationships
     * @param fromId Source account ID
     * @param toId Target account ID
     * @param toInsert List to accumulate relationships for insertion
     * @param toUpdateMap Map to accumulate relationships for update
     */
    @TestVisible
    private static void handleNewRelationship(
        vlocity_cmt__ContractVersion__c v,
        List<Crt_Account_Relationship__c> existing,
        Id fromId,
        Id toId,
        List<Crt_Account_Relationship__c> toInsert,
        Map<Id, Crt_Account_Relationship__c> toUpdateMap
    ) {
        if (
            !v.Crt_Hybrid_Account__c && hasOtherActiveRelationship(existing, fromId)
        ) {
            Crt_Account_Relationship__c rel = fetchOtherRelationship(
                existing,
                fromId
            );
            if (rel != null) {
                System.debug('=== handleNewRelationship ===');
    System.debug('REL ID: ' + rel.Id);
    //System.debug('REL START: ' + rel.Crt_Start_Date__c);
    System.debug('NEW END: ' + v.Crt_Effective_Start_Date__c);
                rel.Crt_Relation_Status__c = TERMINATED;
                rel.Crt_End_Date__c = v.Crt_Effective_Start_Date__c;
                rel.Crt_Start_Date__c = null;
            }

            if (rel != null &&rel.Id != null) {
                toUpdateMap.put(rel.Id, rel);
            }
        }
        
        toInsert.add(
            createNewRelationshipLegalEntity(
                fromId,
                toId,
                v.Crt_Effective_Start_Date__c
            )
        );
    }
    
    /**
     * @description Checks if an active billed relationship exists between two accounts.
     * @param relationships List of account relationships
     * @param fromId Source account ID
     * @param toId Target account ID
     * @return True if active relationship exists
     */
    public static Boolean hasExistingActiveRelationship(
        List<Crt_Account_Relationship__c> relationships,
        Id fromId,
        Id toId
    ) {
        Map<String, Crt_Account_Relationship__c> idx = indexRelationshipsByFromToType(
            relationships
        );
        String key =
            String.valueOf(fromId) +
            '|' +
            String.valueOf(toId) +
            '|' +
            String.valueOf(BILLED);
        Crt_Account_Relationship__c rel = idx.get(key);
        return rel != null && rel.Crt_Relation_Status__c == ACTIVE;
    }
    
    @TestVisible
    private static Boolean hasExistingDraftRelationship(
        List<Crt_Account_Relationship__c> relationships,
        Id fromId,
        Id toId
    ) {
        for (Crt_Account_Relationship__c rel : relationships) {
            if (
                rel.Crt_Relation_Type__c == BILLED &&
                rel.Crt_From_Account__c == fromId &&
                rel.Crt_To_Account__c == toId &&
                rel.Crt_Relation_Status__c == AWAITING_START
            ) {
                return true;
            }
        }
        return false;
    }
    
    @TestVisible
    private static Boolean hasExistingRelationship(
        List<Crt_Account_Relationship__c> relationships,
        Id fromId,
        Id toId
    ) {
        for (Crt_Account_Relationship__c rel : relationships) {
            if (
                rel.Crt_Relation_Type__c == BILLED &&
                rel.Crt_From_Account__c == fromId &&
                rel.Crt_To_Account__c == toId
            ) {
                return true;
            }
        }
        return false;
    }
    
    @TestVisible
    private static Boolean hasOtherActiveRelationship(
        List<Crt_Account_Relationship__c> relationships,
        Id fromId
    ) {
        Map<Id, Crt_Account_Relationship__c> idx = indexActiveBilledByFrom(
            relationships
        );
        return idx.containsKey(fromId);
    }
    
    @TestVisible
    private static Crt_Account_Relationship__c fetchExistingLegalEntityRelation(
        List<Crt_Account_Relationship__c> relationships,
		Id fromId,
		Id toId
    ) {
        for (Crt_Account_Relationship__c rel : relationships) {
            if (
                rel.Crt_Relation_Type__c == BILLED &&
                rel.Crt_From_Account__c == fromId &&
                rel.Crt_To_Account__c == toId
            ) {
                return rel;
            }
        }
        return null;
    }
    
    @TestVisible
    private static Crt_Account_Relationship__c fetchOtherRelationship(
        List<Crt_Account_Relationship__c> relationships,
        Id fromId
    ) {
        Map<Id, Crt_Account_Relationship__c> idx = indexActiveBilledByFrom(
            relationships
        );
        return idx.get(fromId);
    }
    
    /**
     * @description Collects contract version IDs with changed send bill option values.
     * @param newList New list of contract versions
     * @param oldMap Old map of contract versions
     * @return Map of contract version IDs to new bill options
     */
    public static Map<Id, String> collectChangedSendBillValues(
        List<vlocity_cmt__ContractVersion__c> newList,
        Map<Id, vlocity_cmt__ContractVersion__c> oldMap
    ) {
        Map<Id, String> cvIdToNewBill = new Map<Id, String>();
        for (vlocity_cmt__ContractVersion__c cv : newList) {
            vlocity_cmt__ContractVersion__c oldCv = oldMap != null
                ? oldMap.get(cv.Id)
                : null;
            if (oldCv == null) {
                continue;
            }
            if (cv.Crt_Send_Bill_Option__c != oldCv.Crt_Send_Bill_Option__c) {
                cvIdToNewBill.put(cv.Id, cv.Crt_Send_Bill_Option__c);
            }
        }
        return cvIdToNewBill;
    }
    
    @TestVisible
    private static List<vlocity_cmt__Subscription__c> fetchActiveSubscriptionsByContractVersions(
        Set<Id> contractVersionIds
    ) {
        if (contractVersionIds == null || contractVersionIds.isEmpty()) {
            return new List<vlocity_cmt__Subscription__c>();
        }
        return [
            SELECT
                Id,
                Name,
                Crt_Send_Bill_Option__c,
                Crt_Integration_Status__c,
                vlocity_cmt__Status__c,
                Crt_Contract_Version__c,
                Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c,
                Crt_Contracted_Agency__c
            FROM vlocity_cmt__Subscription__c
            WHERE
                Crt_Contract_Version__c IN :contractVersionIds
                AND Crt_Integration_Status__c = :SUB_INT_STATUS_ACTIVE
                AND vlocity_cmt__Status__c NOT IN :getInvalidSubscriptionStatuses()
            WITH SECURITY_ENFORCED
        ];
    }
    
    @TestVisible
    private static void updateSubscriptionsSafely(
        List<vlocity_cmt__Subscription__c> subsToUpdate
    ) {
        if (subsToUpdate == null || subsToUpdate.isEmpty()) {
            return;
        }
        try {
            Database.update(subsToUpdate, true, AccessLevel.SYSTEM_MODE);
        } catch (Exception ex) {
            Crt_Helper_LogManager.pushError(ex, CLASS_NAME, null);
        }
    }
    
    @TestVisible
    private static void refreshSubscriptionContacts(
        List<vlocity_cmt__Subscription__c> subs
    ) {
        if (subs == null || subs.isEmpty()) {
            return;
        }
        try {
            Crt_Subscription_Service.processSCRForSubscriptions(subs);
        } catch (Exception ex) {
            Crt_Helper_LogManager.pushError(ex, CLASS_NAME, null);
        }
    }
    
    @TestVisible
    private static List<String> getInvalidSubscriptionStatuses() {
        return new List<String>{
            Label.Crt_Subscription_Status_Terminated,
            Label.Crt_Subscription_Status_Cancelled
        };
    }
}