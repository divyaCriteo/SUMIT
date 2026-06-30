/**
 * @description       : Service Class for Account Trigger
 * @author            : Dinesh Kumar Voonna(Salesforce)
 * @group             : 
 * Test Class         : Crt_Account_ServiceTest
 * @last modified on  : 30-01-2025
 * @last modified by  : Dinesh Kumar Voonna(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   30-01-2025   Dinesh Kumar Voonna(Salesforce)   Initial Version
 * 2.0   25-03-2025   Dinesh Kumar Voonna(Salesforce)   SF1-766
 * 3.0   27-03-2025   Kalyani Vairagade (LTIM)          Added method to the class to calculate credit segment as part of SF1-1038 
 * 4.0   22-05-2025   Dipayan Chowdhury (LTIM)          SF1-989
 * 5.0   26-08-2025   Subhashish Sahu (LTIM)            SF1-24266 Update in Shipping Address Acc to update parent legal entity in After Context. LE DOA IOA to stay in before
 * 6.0   24-09-2025   Kalyani Vairagade (LTIM)          SF1-24363 added isLastModifiedDateforBrimChange each time a Account team membership record is created or deleted or updated as terminated related to a LE with Integration status = Active then send cash collector email address to brim
**/
public inherited sharing class Crt_Account_Service {
    
    private static List<Crt_Legal_Entity_Update_Event__e> updateLEEventList;
    private static List<Crt_Operational_Account_Event__e> updateOpsAccEventList;

    public static Map<String, String> uuidMap                            = new Map<String, String>(); 
    public static Set<Id> updatedLegalAccountIdSet                       = new Set<Id>();
    public static Set<Id> updatedOpsAccountIdSet                         = new Set<Id>();
    
    private static final String CLASS_NAME                               = 'Crt_Account_Service'; 
    private static Id legalEntityRecordTypeId   = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Crt_Helper_Account.RECTYPE_ACCLEGALENTITY).getRecordTypeId();
    private static final Id DIRECT_OPERATIONAL_ACCOUNT_RT_ID             = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
    private static final Id INDIRECT_OPERATIONAL_ACCOUNT_RT_ID           = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
    private static final Id BUSINESS_ACCOUNT_RT_ID                       = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Business_Account').getRecordTypeId();
    private static final String ACCOUNT_LEVEL_L2                         = 'L2';
    private static final String BILLED_TO= 'Billed to';
    private static final String AWAITING_START='Awaiting Start';
    
    public static void updateAccountFieldValues(Map<Id,Account> newMap, Map<Id,Account> oldMap, Crt_TriggerContext context) {
        Map<Id,RecordType> accountRecordTypeMap             = Crt_Opportunity_Service.getRecordTypeName(Crt_Helper_Account.CONST_ACCOUNT);
        Set<Id> updatedBillingParentAccIdSet                = new Set<Id>();
        List<String> legalEntityFieldList                   = Crt_Helper_Account.legalFieldsString?.split(',');
        List<String> opsAccountFieldList                    = Crt_Helper_Account.opsAccFieldsString?.split(',');
        List<String> serviceAccFieldList                    = Crt_Helper_Account.opAccFieldsByServiceAcc?.split(',');
        List<Account> updatedOpsAccList                     = new List<Account>();
        List<Id> opsAccToUpdateServiceAccList               = new List<Id>();

        for(Account acc : newMap.values()) {
            final Boolean isLegalEntity                                         = accountRecordTypeMap.get(acc.RecordTypeId).DeveloperName == Crt_Helper_Account.RECTYPE_ACCLEGALENTITY && acc.Crt_Integration_Status__c == Crt_Helper_Account.CONST_ACTIVE;
            final Boolean isBillingAddress                                      = accountRecordTypeMap.get(acc.RecordTypeId).DeveloperName == Crt_Helper_Account.RECTYPE_BILLINGACCADD && acc.Crt_Custom_Parent_Account__c != null;
            final Boolean isDirectOpsAccount                                    = accountRecordTypeMap.get(acc.RecordTypeId).DeveloperName == Crt_Helper_Account.RECTYPE_DIRECTOPSACC; 
            final Boolean isIndirectOpsAccount                                  = accountRecordTypeMap.get(acc.RecordTypeId).DeveloperName == Crt_Helper_Account.RECTYPE_INDIRECTOPSACC;
            final Boolean isLegalAccUpdated                                     = Crt_Helper_Account.platformEventCriteriaCheck(acc,oldMap.get(acc.Id),legalEntityFieldList);
            final Boolean isOpsAccUpdated                                       = Crt_Helper_Account.platformEventCriteriaCheck(acc,oldMap.get(acc.Id),opsAccountFieldList);
            final Boolean isFieldsUsedInServiceAccountIntegrationUpdated        = Crt_Helper_Account.platformEventCriteriaCheck(acc,oldMap.get(acc.Id),serviceAccFieldList);
            final Boolean isLastModifiedDateforBrimChange                       = Crt_Helper_Account.platformEventCriteriaCheck(acc,oldMap.get(acc.Id),new List<String>{'Crt_Last_Modified_Date_for_BRIM__c'});//this check added as part of SF1-24363
            
            //isLastModifiedDateforBrimChange check added as part of SF1-24363
            if(context.isBefore && isLegalEntity && (isLegalAccUpdated || isLastModifiedDateforBrimChange)) { // SF1-24266 Added Before Context here
				acc.Crt_Last_Modified_Date_for_BRIM__c = isLastModifiedDateforBrimChange ? acc.Crt_Last_Modified_Date_for_BRIM__c: System.Now();
                updatedLegalAccountIdSet.add(acc.Id);        
            } 
                 
            if(context.isAfter && isBillingAddress && isLegalAccUpdated) {// SF1-24266 Added After Context here
				updatedBillingParentAccIdSet.add(acc.Crt_Custom_Parent_Account__c);
            }
            if(context.isBefore && (isDirectOpsAccount || isIndirectOpsAccount) && isOpsAccUpdated) { //SF1-766 // SF1-24266 Added Before Context here
                updatedOpsAccList.add(acc);
            }
            if(context.isAfter && (isDirectOpsAccount || isIndirectOpsAccount) && isFieldsUsedInServiceAccountIntegrationUpdated) {
                opsAccToUpdateServiceAccList.add(acc.Id);
            }
        }
        updateBillingParentAccounts(updatedBillingParentAccIdSet);
        updateOpsAccounts(updatedOpsAccList,newMap);
        updateServiceAccountOnOpsAccountChange(opsAccToUpdateServiceAccList);
    }

    private static void updateBillingParentAccounts(Set<Id> updatedBillingParentAccIdSet) {
        list<Account> updateBillingAccounts                 = new list<Account>();

        if(!updatedBillingParentAccIdSet.isEmpty()) {
            for(Account acc : [select Id,Crt_Last_Modified_Date_for_BRIM__c from Account where Id =: updatedBillingParentAccIdSet AND Crt_Integration_Status__c =: Crt_Helper_Account.CONST_ACTIVE WITH SYSTEM_MODE]) {
                acc.Crt_Last_Modified_Date_for_BRIM__c = System.Now();
                updateBillingAccounts.add(acc);
                updatedLegalAccountIdSet.add(acc.Id);
            }
        }
        if(!updateBillingAccounts.isEmpty()) {
            Database.update(updateBillingAccounts,true,AccessLevel.SYSTEM_MODE);
        }
    }

    /*
    * @description       : Update Operation Account BRIM date when related fields are updated
    * @author            : Dinesh(Salesforce)
    * Jira Number        : SF1-766
    */
    private static void updateOpsAccounts(list<Account> updatedOpsAccList,Map<Id,Account> newMap) {
        List<Id> validOpsAccIdList = new List<Id>();

        if(!updatedOpsAccList.isEmpty()) {
            for(vlocity_cmt__Subscription__c sub : [select id,vlocity_cmt__AccountId__c from vlocity_cmt__Subscription__c where vlocity_cmt__AccountId__c =: updatedOpsAccList AND Crt_Integration_Status__c =: Crt_Helper_Account.CONST_ACTIVE AND vlocity_cmt__Status__c NOT IN (:Crt_Helper_Account.CONST_TERMINATED, :Crt_Helper_Account.CONST_CANCELLED) WITH SYSTEM_MODE]) {
                validOpsAccIdList.add(sub.vlocity_cmt__AccountId__c);
            }    
        }
        for(Account acc : newMap.values()) {
            if(validOpsAccIdList.contains(acc.Id)) {
                acc.Crt_Last_Modified_Date_for_BRIM__c = System.Now();
                updatedOpsAccountIdSet.add(acc.Id);
            }
        }
    }

    private static void updateServiceAccountOnOpsAccountChange(List<Id> opsAccToUpdateServiceAccList) {
        if(opsAccToUpdateServiceAccList.isEmpty()) {
            return;
        }
        updateServiceAccountInBRIMOnOpsAccountChange(opsAccToUpdateServiceAccList);
    }

    private static void updateServiceAccountInBRIMOnOpsAccountChange(List<Id> opsAccountIds) {
        List<Account> serviceAccountsToUpdate = [
            SELECT Id, Crt_Last_Modified_Date_for_BRIM__c
            FROM Account
            WHERE ParentId IN :opsAccountIds
            AND (RecordType.DeveloperName = 'Crt_RT_Account_Direct_Service_Account' OR RecordType.DeveloperName = 'Crt_RT_Account_Indirect_Service_Account')
            AND (Crt_Integration_Status__c = 'Active' OR Crt_Integration_Status__c = 'Synchronized')
            WITH SYSTEM_MODE
        ];

        if(!serviceAccountsToUpdate.isEmpty()) {
            for(Account sa : serviceAccountsToUpdate) {
                sa.Crt_Last_Modified_Date_for_BRIM__c = System.Now();
            }
            Database.update(serviceAccountsToUpdate, true, AccessLevel.SYSTEM_MODE);
        }
    }

    /*
    * @description       : invoke Platform Events based on Field Updates and RecordType
    * @author            : Dinesh(Salesforce)
    * Jira Number        : SF1-766, SF1-24363 added check so that when Crt_Last_Modified_Date_for_BRIM__c change then fire platform event
    */
    public static void invokePlatformEvents(Map<Id,Account> newMap, Map<Id,Account> oldMap) {
        Boolean isLastModifiedDateforBrimChange = false;
        for(Account newAccount : newMap.values()) {
           Account oldAccount = oldMap.get(newAccount.id);
          if(newAccount.Crt_Last_Modified_Date_for_BRIM__c != oldAccount.Crt_Last_Modified_Date_for_BRIM__c){
            isLastModifiedDateforBrimChange=true;
          }
        }
        if(isLastModifiedDateforBrimChange){
            invokeLegalEntityPF();
            invokeOperationAccountsPF(newMap);
            publishPlatformEvents(); 
        }
    }

    public static void invokeLegalEntityPF() {
        updateLEEventList                                   = new List<Crt_Legal_Entity_Update_Event__e>();

        if(updatedLegalAccountIdSet != null && !updatedLegalAccountIdSet.isEmpty()) {
            for(Account acc : Crt_Helper_Account.getAccountListBasedOnId(updatedLegalAccountIdSet)) {
                final String payload                        = Crt_Helper_Account.preparePayloadForLegalEntityAccount(acc);
                if(payload != '') {
                    Crt_Legal_Entity_Update_Event__e updateLEEvent      = (Crt_Legal_Entity_Update_Event__e)Crt_Legal_Entity_Update_Event__e.sObjectType.newSObject(null, true);
                    updateLEEvent.Crt_SF1_GUID__c                       = acc.Crt_SF1_GUID__c;
                    updateLEEvent.Crt_Payload__c                        = payload;

                    updateLEEventList.add(updateLEEvent);
                    uuidMap.put(updateLEEvent.EventUUID, acc.Crt_SF1_GUID__c);
                }
            }
            updatedLegalAccountIdSet.clear();
        }
    }

    /*
    * @description       : invoke Operation Account Platform Events 
    * @author            : Dinesh(Salesforce)
    * Jira Number        : SF1-766
    */
    public static void invokeOperationAccountsPF(Map<Id,Account> newMap) {
        updateOpsAccEventList                               = new List<Crt_Operational_Account_Event__e>();

        for(Account acc : newMap.values()) {
            if(updatedOpsAccountIdSet != null && !updatedOpsAccountIdSet.isEmpty() && updatedOpsAccountIdSet.contains(acc.Id)) {
                    final String payload                    = Crt_Helper_Account.preparePayloadForOperationalAccount(acc);
                    if(payload != '') {
                        Crt_Operational_Account_Event__e updateOpsAccEvent  = (Crt_Operational_Account_Event__e)Crt_Operational_Account_Event__e.sObjectType.newSObject(null, true);
                        //updateOpsAccEvent.Crt_SF1_GUID__c                   = acc.Crt_SF1_GUID__c;
                        updateOpsAccEvent.Crt_Payload__c                    = payload;
                    updateOpsAccEvent.Crt_Operation__c                  = Crt_Helper_Account.CONST_UPDATE;

                        updateOpsAccEventList.add(updateOpsAccEvent);
                        uuidMap.put(updateOpsAccEvent.EventUUID, acc.Crt_SF1_GUID__c);
                    }
                }
            }
            updatedOpsAccountIdSet.clear();
        }


    public static void publishPlatformEvents() {
        List<Database.SaveResult> results = new list<Database.SaveResult>();
        
        try {
            if(!updateLEEventList.isEmpty()) {
                results.addAll(EventBus.publish(updateLEEventList,new Crt_LEPFEvent_FailureSuccessCallback(uuidMap)));
            } 
            if(!updateOpsAccEventList.isEmpty()) {
                results.addAll(EventBus.publish(updateOpsAccEventList,new Crt_LEPFEvent_FailureSuccessCallback(uuidMap)));   
            }  
            if(!results.isEmpty()) {
                Crt_Helper_Account.processResults(results,CLASS_NAME,String.join(uuidMap.values(), ','));    
            }     
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(uuidMap.values(), ','));
        }
    }


    public static void checkCountryRiskAssessment(List<Account> newList, Map<Id,Account> oldMap) {
            
        for(Account accObj : newList) {
            final Boolean isInsertValid             = Trigger.isInsert && accObj.recordTypeId == legalEntityRecordTypeId && accObj.Crt_Country__c != null;
            final Boolean isUpdateValid             = Trigger.isUpdate && accObj.recordTypeId == legalEntityRecordTypeId && accObj.Crt_Country__c != null && accObj.Crt_Country__c != oldMap.get(accObj.Id).Crt_Country__c;
            
            if(isInsertValid || isUpdateValid) {
                Crt_Helper_Account.assignCountryRiskAssessment(accObj,Crt_Billing_Account_CountryRisk__mdt.getInstance(accObj.Crt_Country__c),oldMap?.get(accObj.Id));
            }
        }
    }

    /**
    * @description : SF1-1038 - Method is called on After update on Account to update credit segment on billing legal Entity account based on OA client segment
    * @param : List of Account Records, Map of old Account Records 
    * @return : void
    */
    public static void updateCreditSegmentOnClientSegChange(List<Account> newList, Map<Id,Account> oldMap){
        Set<Id> updatedOperationalAccountIds = new Set<Id>();
       
        if(!newList.isEmpty()){
            for (Account acc : newList) {
                Account oldAcc = oldMap.get(acc.Id);
                Boolean isOAAccount = acc.RecordTypeId  == DIRECT_OPERATIONAL_ACCOUNT_RT_ID || acc.RecordTypeId == INDIRECT_OPERATIONAL_ACCOUNT_RT_ID; 
                Boolean isChangeClientSegment = acc.Crt_Client_Segment__c != oldAcc.Crt_Client_Segment__c;
                if (isOAAccount && isChangeClientSegment) {
                    updatedOperationalAccountIds.add(acc.Id);
                }
            }
        }

        if (!updatedOperationalAccountIds.isEmpty()) {
            List<Crt_Account_Relationship__c> accAccountRelRec = [  
                SELECT Id, Crt_From_Account__c, Crt_To_Account__c, Crt_Relation_Status__c
                FROM Crt_Account_Relationship__c  
                WHERE Crt_From_Account__c IN :updatedOperationalAccountIds  
                AND Crt_To_Account__r.RecordTypeId  =: legalEntityRecordTypeId
                AND Crt_Relation_Status__c !=: Crt_AccountRelationship_Service.RELATION_STATUS_TERMINATED 
            ];
    
            if (!accAccountRelRec.isEmpty()) {
                Crt_AccountRelationship_Service.CreditSegmentationUpdater creditSegInstance= new Crt_AccountRelationship_Service.CreditSegmentationUpdater();
                creditSegInstance.updateLegalEntityCreditSegment(accAccountRelRec, new Map<Id,Crt_Account_Relationship__c>(), new List<Crt_Account_Relationship__c>());
            }
        }
    }
    /**
    * @description : SF1-989 - Method is called on before insert on Account to update credit segment on billing legal Entity account based on Custom credit segmentation
    * @param : List of Account Records, Map of old Account Records 
    * @return : void
    */
    Public static void handleCustomCreditSegmentationBeforeInsert(List<Account> newList,Map<Id,Account> oldMap){
        
        if(!newList.isEmpty() && newList!=Null){
            for(Account acc: newList){
                if(acc.Crt_Custom_Credit_Segmentation__c!=null){
                    acc.Crt_Credit_Segmentation__c=acc.Crt_Custom_Credit_Segmentation__c;
                }
            }
        }
    }
    /**
    * @description : SF1-989 - Method is called on before update on Account to update credit segment on billing legal Entity account based on Custom credit segmentation
    * @param : List of Account Records, Map of old Account Records 
    * @return : void
    */
    Public static void handleCustomCreditSegmentation(List<Account> newList,Map<Id,Account> oldMap){
        
        if(!newList.isEmpty()){
            for(Account acc: newList){
                Account oldAcc=(oldMap!=Null)?oldMap.get(acc.Id):null;
                Boolean customSegmentationChanged = oldAcc.Crt_Custom_Credit_Segmentation__c != acc.Crt_Custom_Credit_Segmentation__c;
                Boolean omrValueChanged=oldAcc.Crt_Observed_Monthly_Revenue__c!=acc.Crt_Observed_Monthly_Revenue__c;
                if(customSegmentationChanged && acc.Crt_Custom_Credit_Segmentation__c!=null){
                    acc.Crt_Credit_Segmentation__c=acc.Crt_Custom_Credit_Segmentation__c;
                }
            }
        }
    }
    /**
    * @description : SF1-989 - Method is called on after update on Account to update credit segment on billing legal Entity account based on OMR value and Client segment 
    * @param : List of Account Records, Map of old Account Records 
    * @return : void
    */
    Public static void handleCustomCreditSegmentationAfter(List<Account> newList,Map<Id,Account> oldMap){
        Set<Id> toAccountIds=new Set<Id>();
        if(!newList.isEmpty() && newList!=Null){
            for(Account acc: newList){
                Account oldAcc=(oldMap!=Null)?oldMap.get(acc.Id):null;
                Boolean customSegmentationChanged = oldAcc.Crt_Custom_Credit_Segmentation__c != acc.Crt_Custom_Credit_Segmentation__c;
                Boolean omrValueChanged=oldAcc.Crt_Observed_Monthly_Revenue__c!=acc.Crt_Observed_Monthly_Revenue__c;
                Boolean resetSegmentation=customSegmentationChanged && acc.Crt_Custom_Credit_Segmentation__c==null;
                if(resetSegmentation||omrValueChanged){
                    toAccountIds.add(acc.Id);
                }
            }
            
            if(!toAccountIds.isEmpty()){
                List<Crt_Account_Relationship__c> accAccountRelRec=[
                    SELECT Id, Crt_From_Account__c, Crt_To_Account__c,Crt_To_Account__r.Crt_Custom_Credit_Segmentation__c, Crt_Relation_Status__c
                    FROM Crt_Account_Relationship__c  
                    WHERE Crt_To_Account__c IN: toAccountIds
                ];
                if (!accAccountRelRec.isEmpty()) {
                    Crt_AccountRelationship_Service.CreditSegmentationUpdater creditSegInstance= new Crt_AccountRelationship_Service.CreditSegmentationUpdater();
                    creditSegInstance.updateLegalEntityCreditSegment(accAccountRelRec, new Map<Id,Crt_Account_Relationship__c>(), new List<Crt_Account_Relationship__c>());
                }
            }
        }
    }
    /**
    * @description : SF1-23130 - Method is called on after update on Account if operations account is updated 
    * @param : List of Account Records, Map of old Account Records 
    * @return : void
    */
    public static void linkOperationsAccount(list<Account> newList, Map<Id,Account> oldMap){
        Map<id,id> opAccEntityMap=new Map<id,id>();
        if(!newList.isEmpty() && newList!=Null){
            for(Account acc: newList){
                Account oldAcc=(oldMap!=Null)?oldMap.get(acc.Id):null;
                Boolean isOperationsAccountChanged=(oldAcc.Crt_Operations_Account__c==Null) && (oldAcc.Crt_Operations_Account__c!=acc.Crt_Operations_Account__c);
                if(isOperationsAccountChanged){
                    opAccEntityMap.put(acc.id,acc.Crt_Operations_Account__c);
                }
            }
            
            if(!opAccEntityMap.isEmpty()){
                try{
                    List<Crt_Account_Relationship__c> accRelationshipToInsert=new List<Crt_Account_Relationship__c>();
                    for(id accId: opAccEntityMap.keySet()){
                        Crt_Account_Relationship__c accRelation= new Crt_Account_Relationship__c();
                        accRelation.Crt_From_Account__c=opAccEntityMap.get(accId);
                        accRelation.Crt_To_Account__c=accId;
                        accRelation.Crt_Relation_Type__c=BILLED_TO;
                        accRelation.Crt_Relation_Status__c=AWAITING_START;
                        accRelationshipToInsert.add(accRelation);
                    }
                    if(!accRelationshipToInsert.isEmpty()){
                        insert as System accRelationshipToInsert;
                    }
                }catch(Exception e){
                    Crt_Helper_LogManager.pushError(e , 'Crt_Account_Service', null);
                }
            }
        }
    }

    /**
    * @description : SF1-23131 - Method to populate Client Segment from parent Account Detail record on Direct Operations Account creation/update
    * When a Direct Operations Account is created with a parent Account:
    * - If parent Account has a related Account Detail record with Crt_Client_Segment__c, use that segment
    * - Otherwise, user must provide the Client Segment manually
    * @param : List of Account Records
    * @return : void
    */
    public static void handleSegmentonDirectOperationsAccounts(List<Account> newAccounts) {
        // Get Direct Operations Record Type Id
        Id directOpsRtId = Schema.SObjectType.Account
            .getRecordTypeInfosByDeveloperName()
            .get('Crt_RT_Account_Direct_Operation_Account')
            .getRecordTypeId();
        
        Set<Id> parentIds = new Set<Id>();
        Map<Id,String> parentIdPlatformMap = new Map<Id,String>();
        // Collect Parent Ids from Direct Operations Accounts
        for(Account acc : newAccounts) {
            if(acc.RecordTypeId == directOpsRtId && acc.ParentId != null) {
                parentIds.add(acc.ParentId);
                parentIdPlatformMap.put(acc.ParentId, acc.Crt_Platform__c);
            }
        }
        // If no parent accounts, no segment to inherit
        if(parentIds.isEmpty()) {
            return;
        }
        
        // Query Account Detail records with Crt_Client_Segment__c for parent accounts
        // Map ParentId -> Client Segment from Account Detail
        Map<Id, String> parentToSegmentMap = new Map<Id, String>();
        
        List<Crt_Account_Detail__c> accountDetails = [
            SELECT Id, Crt_Account__c, Crt_Client_Segment__c,Crt_Platform__c 
            FROM Crt_Account_Detail__c
            WHERE Crt_Account__c IN :parentIds
            AND Crt_Client_Segment__c != NULL
        ];
        // Map parent account to first available segment from Account Detail
        for(Crt_Account_Detail__c acDetail : accountDetails) {
            if(!parentToSegmentMap.containsKey(acDetail.Crt_Account__c)
            && (parentIdPlatformMap.containsKey(acDetail.Crt_Account__c) && parentIdPlatformMap.get(acDetail.Crt_Account__c) == acDetail.Crt_Platform__c)) {
                parentToSegmentMap.put(acDetail.Crt_Account__c, acDetail.Crt_Client_Segment__c);
            }
        }

        // Apply segment logic to new accounts
        for(Account acc : newAccounts) {
            // Only process Direct Operations Accounts with parent
            if(acc.RecordTypeId != directOpsRtId || acc.ParentId == null) {
                continue;
            }
            
            // Scenario A: Parent Account Detail has a Client Segment -> Overwrite with segment from Account Detail
            if(parentToSegmentMap.containsKey(acc.ParentId)) {
                acc.Crt_Client_Segment__c = parentToSegmentMap.get(acc.ParentId);
            }
            // Scenario B: Parent doesn't have segment defined -> User must provide manually
            // No action needed; user input remains as-is
        }
    }

    /**
    * @description : SF1-30003 - Sync account segmentation when Business Account L2 parent is assigned or changed
    * @param : List of Account Records, Map of old Account Records
    * @return : void
    */
    public static void syncAccountSegmentation(List<Account> newList, Map<Id,Account> oldMap){
        Set<Id> accountIdsToSync = new Set<Id>();

        if(newList == null || newList.isEmpty() || oldMap == null || oldMap.isEmpty()) return;

        for(Account acc : newList){
            Account oldAcc = oldMap.get(acc.Id);
            if(oldAcc == null) continue;
            Boolean isBusinessAccount = acc.RecordTypeId == BUSINESS_ACCOUNT_RT_ID;
            Boolean isAccountLevelL2 = acc.Crt_Account_Level__c == ACCOUNT_LEVEL_L2;
            Boolean isParentIdChanged = acc.ParentId != null && acc.ParentId != oldAcc.ParentId;
            if(isBusinessAccount && isAccountLevelL2 && isParentIdChanged){
                accountIdsToSync.add(acc.Id);
            }
        }

        if(!accountIdsToSync.isEmpty()){
            System.enqueueJob(new Crt_AccountSegmentDownwardSync_Que(accountIdsToSync));
        }
    }
}