/**
* @description       : Service Class for AccountContactRelation Trigger
* @author            : Divyanshi Sharma(Salesforce)
* @group             : 
* @created on        : 03-13-2025
* @update on        : 04-25-2025 by Madhu Mundra(Salesforce)
**/

public without sharing class Crt_Service_AccountContactRelation {
    private static final Id DIRECTSERVICEACC_RTID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Service_Account').getRecordTypeId();
    private static final Id INDIRECTSERVICEACC_RTID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Service_Account').getRecordTypeId();
    private static final Id DIRECT_OPERATIONAL_ACCOUNT_RT_ID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
    private static final Id INDIRECT_OPERATIONAL_ACCOUNT_RT_ID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
    private static final Id BILLING_ACCOUNT_LEGAL_ENTITY_RT_ID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Billing_Account_Legal_Entity').getRecordTypeId();
    private static final Id DIRECT_SERVICE_ACCOUNT_RT_ID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Service_Account').getRecordTypeId();

    private static final string CLASS_NAME = 'Crt_Service_AccountContactRelation';
    private static final string SUB_ACCOUNT_ID = 'vlocity_cmt__AccountId__c';
    private static final string SUB_CONTRACTED_AGENCY_ID = 'Crt_Contracted_OA_Agency__c';
    private static final string SUB_CLIENT_LE_ID = 'Crt_Contract_Version__r__vlocity_cmt__ContractId__r__Crt_Client_Legal_Entity__c';
    private static final string SUB_AGENCY_LE_ID = 'Crt_Contracted_Agency__c';
    private static final string BILL_CONTACT_ROLE = 'Bill Contact';
    private static final Map<Id,String> SOURCE_SCR = new Map<Id,String>{
            DIRECT_OPERATIONAL_ACCOUNT_RT_ID =>'Direct OA',
            INDIRECT_OPERATIONAL_ACCOUNT_RT_ID =>'Indirect OA',
            BILLING_ACCOUNT_LEGAL_ENTITY_RT_ID =>'Agency LE'
        };

    private static final Map<String,String> WHO_RECEIVED_A_BILL_MAP_SOURCE = new Map<String,String>{
            'Client Only' => 'Direct OA;Client LE',
            'Client only' => 'Direct OA;Client LE',   
            'Agency Only' => 'Indirect OA;Agency LE',
            'Client & Agency' =>'Indirect OA;Agency LE'
        };
    /**
* @description : Method is called on before Insert of ACR to process for invoice 
* @param : List of AccountContactRelation
* @return : void
*/
    public static void processACRForInvoices(Map<Id, AccountContactRelation> accountContactRelationMap, Map<Id, AccountContactRelation> oldAccountContactRelationMap) {
        Map<Id, Id> mapParentToContactId = new Map<Id, Id>();
        Map<Id, Id> mapParentToContactIdToDelete = new Map<Id, Id>();
        Map<Id, AccountContactRelation> mapACRToProcess = new Map<Id, AccountContactRelation>();
        Map<Id, AccountContactRelation> mapACRToDelete = new Map<Id, AccountContactRelation>();
        
        for(AccountContactRelation acrRecord : [SELECT Id, AccountId, ContactId, Account.RecordTypeId, Account.Crt_Hybrid_Account__c, Account.ParentId, EndDate, Crt_CanReceiveInvoices__c 
                                                FROM AccountContactRelation 
                                                WHERE Id IN: accountContactRelationMap.keySet()
                                                AND Account.Crt_Hybrid_Account__c = 'No' 
                                                AND Account.ParentId != null
                                                AND (Account.RecordTypeId =: DIRECTSERVICEACC_RTID OR Account.RecordTypeId =: INDIRECTSERVICEACC_RTID) WITH SECURITY_ENFORCED]) {
                                                    Boolean canRecieveInvoicesIsTrue = (accountContactRelationMap.get(acrRecord.Id).Crt_CanReceiveInvoices__c == true) ? true : false;                                        
                                                    Boolean oldMapNull = oldAccountContactRelationMap == null;
                                                    Boolean priorCanRecieveInvoiceFalse = (oldMapNull) ||
                                                        (!oldMapNull && oldAccountContactRelationMap.get(acrRecord.Id).Crt_CanReceiveInvoices__c == false);
                                                    
                                                    if((canRecieveInvoicesIsTrue) && (priorCanRecieveInvoiceFalse)) {
                                                        mapParentToContactId.put(acrRecord.Account.ParentId, acrRecord.ContactId);
                                                        mapACRToProcess.put(acrRecord.Id, acrRecord);
                                                    } /*else if(accountContactRelationMap.get(acrRecord.Id).Crt_CanReceiveInvoices__c != true && oldAccountContactRelationMap != null && oldAccountContactRelationMap.get(acrRecord.Id).Crt_CanReceiveInvoices__c == true) {
mapACRToDelete.put(acrRecord.Id, acrRecord);
mapParentToContactIdToDelete.put(acrRecord.Account.ParentId, acrRecord.ContactId);
}*/
                                                }
        
        if(!mapACRToProcess.isEmpty()) {
            createUpdateACRForInvoices(mapACRToProcess, mapParentToContactId);
        }
        /*if(!mapACRToDelete.isEmpty()) {
deleteACRForInvoices(mapACRToDelete, mapParentToContactIdToDelete);
}*/
    }
    
    public static void createUpdateACRForInvoices(Map<Id, AccountContactRelation> mapACRToProcess, Map<Id, Id> mapParentToContactId) {
        List<AccountContactRelation> accountContactRelationToInsert = new List<AccountContactRelation>();
        Map<Id, AccountContactRelation> existingACRMap = new Map<Id, AccountContactRelation>();
        
        for(AccountContactRelation acrRec : [SELECT Id, AccountId, contactId 
                                             FROM AccountContactRelation 
                                             WHERE AccountId IN: mapParentToContactId.keySet() 
                                             AND ContactId IN: mapParentToContactId.values() WITH SECURITY_ENFORCED]) {
                                                 existingACRMap.put(acrRec.AccountId, acrRec);
                                             }
        
        for(AccountContactRelation acrRecord : mapACRToProcess.values()) {
            Boolean existingACRHasParentId = !existingACRMap.isEmpty() && existingACRMap.containsKey(acrRecord.Account.ParentId);
            Boolean existingACR = existingACRHasParentId && mapParentToContactId.get(acrRecord.Account.ParentId) == acrRecord.ContactId;
            Id acrId = existingACR ? existingACRMap.get(acrRecord.Account.ParentId).Id : null;
            accountContactRelationToInsert.add(new AccountContactRelation(AccountId = acrRecord.Account.ParentId, ContactId = acrRecord.ContactId,
                                                                          Crt_CanReceiveInvoices__c = true, Roles = 'Bill Contact', EndDate = acrRecord.EndDate, id = acrId));
        }
        
        if(!accountContactRelationToInsert.isEmpty()) {
            upsert accountContactRelationToInsert;
        }
    }
    //NO DELETE 
    /*public static void deleteACRForInvoices(Map<Id, AccountContactRelation> mapACRToDelete, Map<Id, Id> mapParentToContactId) {
List<AccountContactRelation> acrToDelete = new List<AccountContactRelation>();
//Add another filter role = bill contact
for(AccountContactRelation acrRec : [SELECT Id, AccountId, contactId, IsDirect 
FROM AccountContactRelation 
WHERE AccountId IN: mapParentToContactId.keySet() 
AND ContactId IN: mapParentToContactId.values()
AND IsDirect = false]) {
acrToDelete.add(acrRec);
}
if(!acrToDelete.isEmpty()) {
delete acrToDelete;
}
}*/
    //REMOVE
    /*public static void deleteUpdateACRForInvoices(Map<Id, AccountContactRelation> oldAccountContactRelationMap) {
Map<Id, Id> mapParentToContactId = new Map<Id, Id>();
List<AccountContactRelation> acrToUpdate = new List<AccountContactRelation>();
for(AccountContactRelation acrRecord : [SELECT Id, AccountId, ContactId, Account.RecordTypeId, Account.Crt_Hybrid_Account__c, Account.ParentId, EndDate, Crt_CanReceiveInvoices__c 
FROM AccountContactRelation 
WHERE Id IN: oldAccountContactRelationMap.keySet()
AND Account.Crt_Hybrid_Account__c = 'No' 
AND Account.ParentId != null
AND Crt_CanReceiveInvoices__c = true
AND (Account.RecordTypeId =: DIRECTSERVICEACC_RTID OR Account.RecordTypeId =: INDIRECTSERVICEACC_RTID)]) {
mapParentToContactId.put(acrRecord.Account.ParentId, acrRecord.ContactId);
}
if(!mapParentToContactId.isEmpty()) {
for(AccountContactRelation acrRec : [SELECT Id, AccountId, contactId 
FROM AccountContactRelation 
WHERE AccountId IN: mapParentToContactId.keySet() 
AND ContactId IN: mapParentToContactId.values()]) {
acrRec.EndDate = Date.today();
acrToUpdate.add(acrRec);
}
}//Add filter role bill contact

if(!acrToUpdate.isEmpty()) {
update acrToUpdate;
}  
}  */ 
    private static void getAccountsContactsIds(Map<Id, AccountContactRelation> newACRMap,
                                          Map<Id, AccountContactRelation> oldACRMap,
                                          Set<Id> accountsIds,
                                          Set<Id> contactsIds){
        if(newACRMap != null){
            for(AccountContactRelation acrRecord : newACRMap.values()) {
                 accountsIds.add(acrRecord.AccountId);
                 contactsIds.add(acrRecord.ContactId);
            }                                  
        }                                      
        if(oldACRMap != null){
            for(AccountContactRelation acrRecord : oldACRMap.values()) {
                accountsIds.add(acrRecord.AccountId);
                contactsIds.add(acrRecord.ContactId);
            }
        }
    }
    

    //
    public static void processACRForBillContactRole(Map<Id, AccountContactRelation> newACRMap, Map<Id, AccountContactRelation> oldACRMap) {
        // Collect all relevant AccountIds from ACRs
        Set<String> accountDOAIds = new Set<String>();
        Set<String> accountIOAIds = new Set<String>();
        Set<String> accountLEIds = new Set<String>();
        // Collect unique contact-subscription pairs to check for existing SCRs
        Set<String> contactSubscriptionKeys = new Set<String>();
        List<vlocity_cmt__Subscription__c> doaSubs = new List<vlocity_cmt__Subscription__c>();
        List<vlocity_cmt__Subscription__c> ioaSubs = new List<vlocity_cmt__Subscription__c>();
        List<AccountContactRelation> qualifyingACRs = new List<AccountContactRelation>();
        List<Id> subIdsForLogs = new List<Id>();
        String billContactRole = 'Bill Contact';
        
        Set<Id> allowedRtIds = new Set<Id>{
                DIRECT_OPERATIONAL_ACCOUNT_RT_ID,
                INDIRECT_OPERATIONAL_ACCOUNT_RT_ID,
                BILLING_ACCOUNT_LEGAL_ENTITY_RT_ID,
                DIRECT_SERVICE_ACCOUNT_RT_ID
        };



        Set<Id> contactsId = new Set<Id>();
        set<Id> accountsId = new Set<Id>();
        getAccountsContactsIds(newACRMap, oldACRMap, accountsId, contactsId);
        
		List<Crt_Subscription_Contact_Relationship__c> finalSCRsToDelete = filterToDelete(newACRMap, oldACRMap);
		
        for(AccountContactRelation acrRec : [SELECT Id, AccountId, ContactId, Account.RecordTypeId, Roles, IsActive,Crt_IsActive__c, EndDate
                                             FROM AccountContactRelation 
                                             WHERE (AccountId IN: accountsId AND ContactId IN: contactsId) 
                                             AND Crt_IsActive__c = true
                                             AND Roles INCLUDES (:BILL_CONTACT_ROLE)
                                             AND   (Account.RecordTypeId =: DIRECT_OPERATIONAL_ACCOUNT_RT_ID
                                                 OR Account.RecordTypeId =: INDIRECT_OPERATIONAL_ACCOUNT_RT_ID
                                                 OR Account.RecordTypeId =: BILLING_ACCOUNT_LEGAL_ENTITY_RT_ID
                                                 OR Account.RecordTypeId =: DIRECT_SERVICE_ACCOUNT_RT_ID)
                                             AND (EndDate = NULL OR EndDate >:Date.today() )
                                             WITH SECURITY_ENFORCED]) {

               AccountContactRelation oldACR = oldACRMap!=null ? oldACRMap.get(acrRec.Id) : null;
               Boolean isValidACR = oldACR == null || (oldACR.Roles == null || !oldACR.Roles.contains(BILL_CONTACT_ROLE))
                                   || acrRec.EndDate == NULL || acrRec.EndDate > Date.today();

               if (isValidACR && (acrRec.Account.RecordTypeId == DIRECT_OPERATIONAL_ACCOUNT_RT_ID 
                                || acrRec.Account.RecordTypeId == DIRECT_SERVICE_ACCOUNT_RT_ID)) {
                   qualifyingACRs.add(acrRec);
                   accountDOAIds.add(acrRec.AccountId);
               } else if (isValidACR && acrRec.Account.RecordTypeId == INDIRECT_OPERATIONAL_ACCOUNT_RT_ID) {
                   qualifyingACRs.add(acrRec);
                   accountIOAIds.add(acrRec.AccountId);
               } else if (isValidACR && acrRec.Account.RecordTypeId == BILLING_ACCOUNT_LEGAL_ENTITY_RT_ID) {
                   qualifyingACRs.add(acrRec);
                   accountLEIds.add(acrRec.AccountId);
               }
           }
        
        Map<String, List<vlocity_cmt__Subscription__c>> accountToSubMap = getSubscriptions(accountDOAIds,accountIOAIds);

        if (!accountLEIds.isEmpty()) {
            // Client LE → {Client only, Client & Agency}
            List<vlocity_cmt__Subscription__c> clientLeSubs = Crt_Helper_AccountContactRelation.getSubscriptionListByLegalEntity(accountLEIds, false);
            // Agency LE → {Agency Only, Client & Agency}
            List<vlocity_cmt__Subscription__c> agencyLeSubs = Crt_Helper_AccountContactRelation.getSubscriptionListByLegalEntity(accountLEIds, true);


            Map<String, List<vlocity_cmt__Subscription__c>> leToSubMap = new Map<String, List<vlocity_cmt__Subscription__c>>();
            for (vlocity_cmt__Subscription__c s : clientLeSubs) {
                String key = (String)s.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c;
                if (key == null) continue;
                if (!leToSubMap.containsKey(key)) {
                    leToSubMap.put(key, new List<vlocity_cmt__Subscription__c>());
                } 
                leToSubMap.get(key).add(s);
                
            }
            for (vlocity_cmt__Subscription__c s : agencyLeSubs) {
                String key = (String)s.Crt_Contracted_Agency__c;
                if (key == null) continue;
                if (!leToSubMap.containsKey(key)) {
                    leToSubMap.put(key, new List<vlocity_cmt__Subscription__c>());
                }
                leToSubMap.get(key).add(s);
            }
            for (String accId : leToSubMap.keySet()) {
                if (!accountToSubMap.containsKey(accId)) {
                    accountToSubMap.put(accId, new List<vlocity_cmt__Subscription__c>());
                }
                accountToSubMap.get(accId).addAll(leToSubMap.get(accId));
            }
        }
        

        List<Crt_Subscription_Contact_Relationship__c> potentialNewSCRs = buildPotentialSCRs(qualifyingACRs,accountToSubMap,contactSubscriptionKeys);
        List<String> existingSCRKeys = new List<String>();
        if(!contactSubscriptionKeys.isEmpty()){
            existingSCRKeys = Crt_Helper_AccountContactRelation.getExistingSCRKeys(contactSubscriptionKeys);
        }
        
        List<Crt_Subscription_Contact_Relationship__c> existingSCR = getExistingSCRToMergeSource(contactsId,qualifyingACRs,accountToSubMap);
    
        List<Crt_Subscription_Contact_Relationship__c> sCRsToInsert = filterNewSCRs(potentialNewSCRs,existingSCRKeys,subIdsForLogs);
		
        if(!sCRsToInsert.isEmpty()){
             try {
                List<Database.SaveResult> results = new list<Database.SaveResult>();
                results = Database.Insert(sCRsToInsert);
                processResults(results,CLASS_NAME,String.join(subIdsForLogs, ','));
            } catch (DmlException ex) {
                Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(subIdsForLogs, ','));
            }
        }
        
        if(!existingSCR.isEmpty()){
             try {
                List<Database.SaveResult> results = new list<Database.SaveResult>();
                results = Database.update(existingSCR);
                processResults(results,CLASS_NAME,String.join(subIdsForLogs, ','));
            } catch (DmlException ex) {
                Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(subIdsForLogs, ','));
            }
        }
        
        if(!finalSCRsToDelete.isEmpty()){
             try {
                List<Database.DeleteResult> results = new list<Database.DeleteResult>();
                results = Database.delete(finalSCRsToDelete);
                processResultsDelete(results,CLASS_NAME,String.join(subIdsForLogs, ','));
            } catch (DmlException ex) {
                Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(subIdsForLogs, ','));
            }
        } 
    }
    private static List<Crt_Subscription_Contact_Relationship__c> filterToDelete(Map<Id, AccountContactRelation> newACRMap, Map<Id, AccountContactRelation> oldACRMap){
        	Set<Id> contactsIds = new Set<Id>();
        	Set<Id> accountIds = new Set<Id>();
            if(newACRMap == null && oldACRMap != null){
                for(AccountContactRelation acr : oldACRMap.values()){
                    contactsIds.add(acr.ContactId);
                    accountIds.add(acr.AccountId);
                }	            
            }
            else if(newACRMap != null && oldACRMap == null){
                return new List<Crt_Subscription_Contact_Relationship__c>();
            }
            else if(newACRMap.keySet().equals(oldACRMap.keySet())){
                for(AccountContactRelation newAcr : newACRMap.values()){
                    AccountContactRelation oldAcr = oldACRMap.get(newAcr.Id);
                    if(newAcr.Roles!=oldAcr.Roles || newAcr.EndDate != oldAcr.EndDate ){
                        if(newAcr.Roles == null || (newAcr.Roles != null && !newAcr.Roles.contains(BILL_CONTACT_ROLE)) || newAcr.EndDate <= Date.today()){
                            contactsIds.add(newAcr.ContactId);
                            accountIds.add(newAcr.AccountId);
                        }
                    }
                }
            }
        List<Crt_Subscription_Contact_Relationship__c> deletedSourcesUpdate = filterToDeleteSourceByAcr(contactsIds,accountIds,oldACRMap);
        
        if(!deletedSourcesUpdate.isEmpty()){
             try {
                List<Database.SaveResult> results = new list<Database.SaveResult>();
                results = Database.update(deletedSourcesUpdate);
                processResults(results,CLASS_NAME,String.join(deletedSourcesUpdate, ','));
            } catch (DmlException ex) {
                Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(deletedSourcesUpdate, ','));
            }
        }
        
        return [SELECT Id, Crt_Contact__c, Crt_Subscription__c, Crt_Source__c
                FROM Crt_Subscription_Contact_Relationship__c
                      WHERE Crt_Contact__c IN :contactsIds AND Crt_Source__c = NULL
                            AND (Crt_Subscription__r.Crt_Contracted_Agency__c IN :accountIds
                              OR Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c IN :accountIds
                              OR Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId IN :accountIds
                              OR Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c = :accountIds ) 
                             WITH SECURITY_ENFORCED];
    }
    private static List<Crt_Subscription_Contact_Relationship__c> filterToDeleteSourceByAcr(Set<Id> contactsIds,
        	Set<Id> accountIds, Map<Id, AccountContactRelation> oldACRMap){
       List<Crt_Subscription_Contact_Relationship__c> existingSCR =   [SELECT Id,Crt_Subscription__r.Crt_Contract_Version__r.Crt_Send_Bill_Option__c, Crt_Contact__c, Crt_Subscription__c, Crt_Source__c,Crt_Subscription__r.Crt_Contracted_Agency__c,
                                                                      Crt_Subscription__r.vlocity_cmt__BillingAccountId__c,Crt_Subscription__r.Crt_Service_Account__c,Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c,
                                                                      Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c,Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId
                                                                        FROM Crt_Subscription_Contact_Relationship__c
                                                                        WHERE Crt_Contact__c IN :contactsIds 
                                                                        AND (Crt_Subscription__r.Crt_Contracted_Agency__c IN :accountIds
                                                                          OR Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c IN :accountIds
                                                                          OR Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId IN :accountIds
                                                                          OR Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c = :accountIds ) 
                                                                        WITH SECURITY_ENFORCED];
                
                
                for(Crt_Subscription_Contact_Relationship__c scr : existingSCR){
                    for(AccountContactRelation acr : oldACRMap.values() ){
                        if(scr.Crt_Contact__c == acr.ContactId && 
                           (   acr.AccountId == scr.Crt_Subscription__r.Crt_Contracted_Agency__c
                            || acr.AccountId == scr.Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c
                            || acr.AccountId == scr.Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId
                            || acr.AccountId == scr.Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c) ){
                                if(acr.AccountId == scr.Crt_Subscription__r.Crt_Contracted_Agency__c){
                                    scr.Crt_Source__c = removeMultiPicklistValues(scr.Crt_Source__c,'Agency LE');
                                }
                                if(acr.AccountId == scr.Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c){
                                    scr.Crt_Source__c = removeMultiPicklistValues(scr.Crt_Source__c,'Client LE');
                                }
                                if(acr.AccountId == scr.Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId){
                                    scr.Crt_Source__c = removeMultiPicklistValues(scr.Crt_Source__c,'Direct OA');
                                }
                                if(acr.AccountId == scr.Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c){
                                    scr.Crt_Source__c = removeMultiPicklistValues(scr.Crt_Source__c,'Indirect OA');
                                }
                            }
					}
                }
                
        	return existingSCR;   
    }
    private static List<Crt_Subscription_Contact_Relationship__c>  getExistingSCRToMergeSource(Set<Id> contactsId,List<AccountContactRelation> qualifyingACRs,
                                                                                                Map<String, List<vlocity_cmt__Subscription__c>> accountToSubMap){

      Set<Id>  accountsIds = new Set<Id>(); 
        for(AccountContactRelation acr : qualifyingACRs){
            accountsIds.add(acr.AccountId);
        }                                                                                                       
      List<Crt_Subscription_Contact_Relationship__c> existingSCR =   [SELECT Id,Crt_Subscription__r.Crt_Contract_Version__r.Crt_Send_Bill_Option__c, Crt_Contact__c, Crt_Subscription__c, Crt_Source__c,Crt_Subscription__r.Crt_Contracted_Agency__c,
                                                                      Crt_Subscription__r.vlocity_cmt__BillingAccountId__c,Crt_Subscription__r.Crt_Service_Account__c,Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c,
                                                                      Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c,Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId
                                                                        FROM Crt_Subscription_Contact_Relationship__c
                                                                        WHERE Crt_Contact__c IN :contactsId 
                                                                        AND (Crt_Subscription__r.Crt_Contracted_Agency__c IN :accountsIds
                                                                          OR Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c IN :accountsIds
                                                                          OR Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId IN :accountsIds
                                                                          OR Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c IN :accountsIds )
                                                                        WITH SECURITY_ENFORCED];                                                                                                                                                   
            for(Crt_Subscription_Contact_Relationship__c scr : existingSCR){
                    for(AccountContactRelation acr: qualifyingACRs){
                        if(scr.Crt_Contact__c == acr.ContactId && 
                           (   acr.AccountId == scr.Crt_Subscription__r.Crt_Contracted_Agency__c
                            || acr.AccountId == scr.Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c
                            || acr.AccountId == scr.Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId
                            || acr.AccountId == scr.Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c) ){
                             	String whoReceivesAbill = scr.Crt_Subscription__r.Crt_Contract_Version__r.Crt_Send_Bill_Option__c;
                                if(acr.AccountId == scr.Crt_Subscription__r.Crt_Contracted_Agency__c
                                  && (whoReceivesAbill == 'Agency Only' || whoReceivesAbill == 'Client & Agency')){
                                    scr.Crt_Source__c = addMultiPicklistValues(scr.Crt_Source__c,'Agency LE');
                                }
                                if(acr.AccountId == scr.Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c
                                  && (whoReceivesAbill == 'Client only' || whoReceivesAbill == 'Client & Agency')){
                                    scr.Crt_Source__c = addMultiPicklistValues(scr.Crt_Source__c,'Client LE');
                                }
                                if(acr.AccountId == scr.Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId
                                  && (whoReceivesAbill == 'Client only' || whoReceivesAbill == 'Client & Agency')){
                                    scr.Crt_Source__c = addMultiPicklistValues(scr.Crt_Source__c,'Direct OA');
                                }
                                if(acr.AccountId == scr.Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c
                                  && (whoReceivesAbill == 'Agency Only' || whoReceivesAbill == 'Client & Agency')){
                                    scr.Crt_Source__c = addMultiPicklistValues(scr.Crt_Source__c,'Indirect OA');
                                }
                                
                    }
            }
        }
        return existingSCR;    
    }
    
    @TestVisible
    private static String addMultiPicklistValues(String fieldValue, String values) {
            if (String.isBlank(values)) {
                return fieldValue;
            }
            Set<String> existing = new Set<String>();
            List<String> result = new List<String>();

            if (!String.isBlank(fieldValue)) {
                for (String v : fieldValue.split(';')) {
                    String trimmed = v.trim();
                    if (!existing.contains(trimmed)) {
                        existing.add(trimmed);
                        result.add(trimmed);
                    }
                }
            }
                    for (String v : values.split(';')) {
                        String trimmed = v.trim();
                        if (!existing.contains(trimmed)) {
                            existing.add(trimmed);
                            result.add(trimmed);
                        }
                    }
            return String.join(result, ';');
        }


       @TestVisible 
       public static String removeMultiPicklistValues(
            String fieldValue,
            String valuesToRemove
        ) {
            if (String.isBlank(fieldValue) || String.isBlank(valuesToRemove)) {
                return fieldValue;
            }
        
            Set<String> toRemove = new Set<String>();
            for (String v : valuesToRemove.split(';')) {
                toRemove.add(v.trim());
            }
        
            List<String> result = new List<String>();
        
            for (String v : fieldValue.split(';')) {
                String trimmed = v.trim();
                if (!toRemove.contains(trimmed)) {
                    result.add(trimmed);
                }
            }
        
            return result.isEmpty() ? null : String.join(result, ';');
        }
    
    
    private static Map<String, List<vlocity_cmt__Subscription__c>> getSubscriptions(Set<String> accountDOAIds, Set<String> accountIOAIds) {
        Map<String, List<vlocity_cmt__Subscription__c>> accountToSubMap = new Map<String, List<vlocity_cmt__Subscription__c>>();
        
        if (!accountDOAIds.isEmpty()) {
            List<vlocity_cmt__Subscription__c> doaSubs = Crt_Helper_AccountContactRelation.getSubscriptionList(accountDOAIds, false);
            addSubscriptionsToMap(doaSubs, accountToSubMap, SUB_ACCOUNT_ID);
        }
        
        if (!accountIOAIds.isEmpty()) {
            List<vlocity_cmt__Subscription__c> ioaSubs = Crt_Helper_AccountContactRelation.getSubscriptionList(accountIOAIds, true);
            addSubscriptionsToMap(ioaSubs, accountToSubMap, SUB_CONTRACTED_AGENCY_ID);
        }
        
        return accountToSubMap;
    }
    
    private static void addSubscriptionsToMap(List<vlocity_cmt__Subscription__c> subscriptions, Map<String, List<vlocity_cmt__Subscription__c>> accountToSubMap, String accountField) {
        for (vlocity_cmt__Subscription__c sub : subscriptions) {
            String accountId = accountField == SUB_ACCOUNT_ID ? sub.Crt_Contract_Version__r.CRT_QuoteId__r.Opportunity.AccountId : sub.Crt_Contracted_OA_Agency__c;
            if(accountId != null) {
                if (!accountToSubMap.containsKey(accountId)) {
                    accountToSubMap.put(accountId, new List<vlocity_cmt__Subscription__c>());
                }
                accountToSubMap.get(accountId).add(sub);
            }
        }
    }
    
    private static List<Crt_Subscription_Contact_Relationship__c> buildPotentialSCRs(
        List<AccountContactRelation> qualifyingACRs,
        Map<String, List<vlocity_cmt__Subscription__c>> accountToSubMap,
        Set<String> contactSubscriptionKeys
    ) {
        List<Crt_Subscription_Contact_Relationship__c> potentialNewSCRs = new List<Crt_Subscription_Contact_Relationship__c>();
        
        if(!accountToSubMap.isEmpty()){
            for (AccountContactRelation acr : qualifyingACRs) {
                if(accountToSubMap.containsKey(acr.AccountId) && accountToSubMap.get(acr.AccountId) != null) {
                    List<vlocity_cmt__Subscription__c> subscriptions = accountToSubMap.get(acr.AccountId);
                    for (vlocity_cmt__Subscription__c sub : subscriptions) {
                            String key = acr.ContactId + ':' + sub.Id;
                            contactSubscriptionKeys.add(key);  
                        		String sourceValues = '';
                        		String whoReceivesAbill = sub.Crt_Contract_Version__r.Crt_Send_Bill_Option__c;
                                if(acr.AccountId == sub.Crt_Contracted_Agency__c
                                  && (whoReceivesAbill == 'Agency Only' || whoReceivesAbill == 'Client & Agency')){
                                    sourceValues = addMultiPicklistValues(sourceValues,'Agency LE');
                                }
                                if(acr.AccountId == sub.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c
                                  && (whoReceivesAbill == 'Client only' || whoReceivesAbill == 'Client & Agency')){
                                    sourceValues = addMultiPicklistValues(sourceValues,'Client LE');
                                }
                                if(acr.AccountId == sub.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId
                                   && (whoReceivesAbill == 'Client only' || whoReceivesAbill == 'Client & Agency')){
                                    sourceValues = addMultiPicklistValues(sourceValues,'Direct OA');
                                }
                        		if(acr.AccountId == sub.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c
                                  && (whoReceivesAbill == 'Agency Only' || whoReceivesAbill == 'Client & Agency')){
                                    sourceValues = addMultiPicklistValues(sourceValues,'Indirect OA');
                                }
                        
                            potentialNewSCRs.add(new Crt_Subscription_Contact_Relationship__c(
                                Crt_Contact__c = acr.ContactId,
                                Crt_Subscription__c = sub.Id,
                                Crt_Integration_Status__c = 'New',
                                Crt_Source__c = addMultiPicklistValues(null, sourceValues)
                            ));
                    }
                }
                
            }
        }
        
        return potentialNewSCRs;
    }
    
    private static List<Crt_Subscription_Contact_Relationship__c> filterNewSCRs(
        List<Crt_Subscription_Contact_Relationship__c> potentialNewSCRs,
        List<String> existingSCRKeys,
        List<Id> subIdsForLogs
    ) {
        List<Crt_Subscription_Contact_Relationship__c> finalSCRsToInsert = new List<Crt_Subscription_Contact_Relationship__c>();
        
        for (Crt_Subscription_Contact_Relationship__c scr : potentialNewSCRs) {
            String key = scr.Crt_Contact__c + ':' + scr.Crt_Subscription__c;
            if (!existingSCRKeys.contains(key)) {
                finalSCRsToInsert.add(scr);
                subIdsForLogs.add(scr.Crt_Subscription__c);
            }
        }
        return finalSCRsToInsert;
    }
    
    private static void processResults(list<Database.SaveResult> results, String className, String entityId) {
        for (Database.SaveResult sr : results) {
            if(!sr.isSuccess()) {
                for(Database.Error err : sr.getErrors()) {
                    Crt_Helper_LogManager.pushError('Status Code :'+err.getStatusCode() +'; Error Fields : '+err.getFields() +'; Error Message : '+err.getMessage(), className, entityId);
                }
            }   
        }
    }
    private static void processResultsDelete(list<Database.DeleteResult> results, String className, String entityId) {
        for (Database.DeleteResult sr : results) {
            if(!sr.isSuccess()) {
                for(Database.Error err : sr.getErrors()) {
                    Crt_Helper_LogManager.pushError('Status Code :'+err.getStatusCode() +'; Error Fields : '+err.getFields() +'; Error Message : '+err.getMessage(), className, entityId);
                }
            }   
        }
    }

}