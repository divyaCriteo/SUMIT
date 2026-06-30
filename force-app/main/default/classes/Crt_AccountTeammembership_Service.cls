/*
    Class Name : Crt_AccountTeammembership_Service
    Description : This class is used to call Service layer of Account Team membership Trigger
    Author : Sumit Otari
    Updated date : 27-Sept-2024
    * Modifications Log
    * Ver   Date         Author                            Modification
    * 1.0   22-09-2025   Kalyani Vairagade (LTIM)          Added method name updateLegalEntityLastDateforBrim to Update the LE Last Modified Date for BRIM = now each time a Account team membership record is created or deleted or updated as terminated related to a LE with Integration status = Active 
     * 2.0   23-03-2026   Udai KC(LTM)                     AccountTeamMember upserts: group by AccountId + retry UNABLE_TO_LOCK_ROW with single-row upsert
*/
public without sharing class Crt_AccountTeammembership_Service {  

    /**
     * @description : Method is called on before Insert of Custom Account Team Memebership to calculate Is valid For field and Is active status 
     * @param : List of Account Team Memebership
     * @return : void
    */
    public static void calclateIsValidForStatusOnBeforeInsert(List<Crt_Account_Team_Membership__c  > newCustomAccTeamMemeberList){
      
        List<Crt_Account_Team_Membership__c> l1CustAccountTeamList = new List<Crt_Account_Team_Membership__c  >();

        for(Crt_Account_Team_Membership__c   accTeamObj : newCustomAccTeamMemeberList){
            if(!accTeamObj.Crt_IsPropagatedFromChild__c && accTeamObj.Crt_Origin_Account__c == NUll){
                l1CustAccountTeamList.add(accTeamObj);
            }
        }
        if(!l1CustAccountTeamList.isEmpty()){
            Crt_Helper_AccountTeammembership.calclateIsValidForStatus(l1CustAccountTeamList);
        }
       

    }

    /**
     * @description : //Method is called on after Insert on Custom Account Team Memebership to check privilages and insert/ update standard account team 
     * @param : Trigger Context
     * @return : void
    */
    public static void  insertUpdateStdAccTeamOnAfterInsert(Crt_TriggerContext context){
       
        List<Id> accIdList                                          = new List<Id>();
        List<Id> currentContextAccIdList                            = new List<Id>();
        Set<Id> agencyAccIdList                                     = new Set<Id>();
        List<AccountTeamMember> stdAccountTeamToUpdateList          = new List<AccountTeamMember>();    
        List<Crt_Account_Team_Membership__c> readyToPropogateList   = new List<Crt_Account_Team_Membership__c>();
        List<Crt_Account_Team_Membership__c> managedCustAccTeamList = new List<Crt_Account_Team_Membership__c>();
        
        for(Crt_Account_Team_Membership__c   cusAccTeamObj : (List<Crt_Account_Team_Membership__c  >) context.newList){
            accIdList.add(cusAccTeamObj.Crt_Account__c);
            if(cusAccTeamObj.Crt_IsActive__c ){
                currentContextAccIdList.add(cusAccTeamObj.Crt_Account__c);
            } 
            
            // Added for US 251 - propogate Custom Account team memebership using relationship
            Boolean isRoleAgnecy      = Crt_Helper_AccountRelationship.TEAMROLE_LIST.contains(cusAccTeamObj.Crt_Team_Role__c);
            Boolean ismanagedByNull   = cusAccTeamObj.Crt_Managed_Agency_Reseller__c == Null;
            
            if(cusAccTeamObj.Crt_IsActive__c && isRoleAgnecy &&  ismanagedByNull){
                agencyAccIdList.add(cusAccTeamObj.Crt_Account__c);
            }
        }
       
        Map<Id,Account> accDataMap = Crt_Helper_AccountTeammembership.getAccountWithParent(accIdList);
        
        if(!currentContextAccIdList.isEmpty()){
            stdAccountTeamToUpdateList = Crt_Helper_AccountTeammembership.insertUpdateStdAccountTeamforCurrent(currentContextAccIdList,(List<Crt_Account_Team_Membership__c  >) context.newList); 
            
        }
        
        // Added for US 251 - propogate Custom Account team memebership using relationship
        Crt_AccountTeammembership_Service.insertCustAccTeambyRelationShip(agencyAccIdList, (List<Crt_Account_Team_Membership__c>) context.newList);
        
        try {
            handleUpsertWithErrorLogging(stdAccountTeamToUpdateList, 'insertUpdateStdAccTeamOnAfterInsert');
            
            List<Crt_Account_Team_Membership__c> upsertCustAccountTeamList = Crt_Helper_AccountTeammembership.getReadyToPropogateListOnInsert((List<Crt_Account_Team_Membership__c  >) context.newList,accDataMap);
            handleUpsertWithErrorLogging(upsertCustAccountTeamList, 'insertUpdateStdAccTeamOnAfterInsert');
        } catch (Exception e ) {
            Crt_Helper_LogManager.pushError(e , 'Crt_AccountTeammembership_Service', null);
        }
        
    }
    
    /**
     * @description : Method is called on before Update of Custom Account Team Memebership to calculate Is valid For field and Is active status  
     * @param : Old Trigger Map, New Trigger List
     * @return : void
    */
    public static void calclateIsValidForStatusOnBeforeUpdate(Map<Id,Crt_Account_Team_Membership__c  > oldMap,List<Crt_Account_Team_Membership__c  > newList){
        
        List<Crt_Account_Team_Membership__c> newCusAccTeamList = new List<Crt_Account_Team_Membership__c  >();
       
        for(Crt_Account_Team_Membership__c   accTeamObj : newList){
            Boolean isEndDateChanged             = oldMap.get(accTeamObj.Id).Crt_End_Date__c != accTeamObj.Crt_End_Date__c;
            Boolean ispropogatedFromChild        = accTeamObj.Crt_IsPropagatedFromChild__c;
            Boolean isOriginAccountNull          = accTeamObj.Crt_Origin_Account__c == NUll;
            
            if(isEndDateChanged && !ispropogatedFromChild && isOriginAccountNull){
                newCusAccTeamList.add(accTeamObj);
               
            }
        }

        if(!newCusAccTeamList.isEmpty()){
            Crt_Helper_AccountTeammembership.calclateIsValidForStatus(newCusAccTeamList);
        }
        
    }
    /**
     * @description : Method is called on After update on Custom Account Team Memebership to check privilages and insert/ update standard account team 
     * @param : TriggerContext
     * @return : void
    */
    public static void updateStandardAccountTeamOnAfterUpdate(Crt_TriggerContext context){
      
        List<Id> accIdList                                  = new List<Id>();
        Map<Id,Account> accDataMap                          = new Map<Id,Account>();
        List<Id> currentContextAccIdList                    = new List<Id>();
        List<Id> formerContextAccIdList                     = new List<Id>();
        
        Map<Id,Crt_Account_Team_Membership__c> oldMapData   = (Map<Id,Crt_Account_Team_Membership__c>) context.oldMap;
        
        for(Crt_Account_Team_Membership__c cusAccTeamObj : (List<Crt_Account_Team_Membership__c>) context.newList){            
            accIdList.add(cusAccTeamObj.Crt_Account__c);
            
            Boolean isActiveChanged        = oldMapData.get(cusAccTeamObj.Id).Crt_IsActive__c != cusAccTeamObj.Crt_IsActive__c;
            Boolean isRoleAgnecy           = Crt_Helper_AccountRelationship.TEAMROLE_LIST.contains(cusAccTeamObj.Crt_Team_Role__c);
            Boolean ismanagedByNull        = cusAccTeamObj.Crt_Managed_Agency_Reseller__c == Null;

            if(isActiveChanged && !cusAccTeamObj.Crt_IsActive__c){
                formerContextAccIdList.add(cusAccTeamObj.Crt_Account__c);         
            }

            if(isActiveChanged && cusAccTeamObj.Crt_IsActive__c){
                currentContextAccIdList.add(cusAccTeamObj.Crt_Account__c);
            }
        }
        
        accDataMap = Crt_Helper_AccountTeammembership.getAccountWithParent(accIdList);
        try{
            if(!formerContextAccIdList.isEmpty()){
                Map<String,List<AccountTeamMember>> deleteUpdateStdAccMap =  Crt_Helper_AccountTeammembership.deleteUpdateStdAccountTeamforFormer(formerContextAccIdList,(List<Crt_Account_Team_Membership__c  >) context.newList);
                
                handleUpdateWithErrorLogging(deleteUpdateStdAccMap.get('Update'), 'updateStandardAccountTeamOnAfterUpdate');
                handleDeleteWithErrorLogging(deleteUpdateStdAccMap.get('Delete'), 'updateStandardAccountTeamOnAfterUpdate');
            }
            if(!currentContextAccIdList.isEmpty()){
                List<AccountTeamMember> stdAccountTeamToUpdateList = Crt_Helper_AccountTeammembership.insertUpdateStdAccountTeamforCurrent(currentContextAccIdList,(List<Crt_Account_Team_Membership__c  >) context.newList);
                handleUpsertWithErrorLogging(stdAccountTeamToUpdateList, 'updateStandardAccountTeamOnAfterUpdate');
                

            }
            List<Crt_Account_Team_Membership__c> upsertCustAccountTeamList = Crt_Helper_AccountTeammembership.getReadyToPropogateListOnUpdate((Map<Id,Crt_Account_Team_Membership__c  >) context.oldMap,(List<Crt_Account_Team_Membership__c  >) context.newList,accDataMap);
            handleUpsertWithErrorLogging(upsertCustAccountTeamList, 'updateStandardAccountTeamOnAfterUpdate');
           
           
            // Added for US 251 - propogate Custom Account team memebership using relationship
            Set<Id> activeAgencyAccIdList                       = Crt_Helper_AccountTeammembership.getactiveAgencyAccountIdSet(oldMapData,context.newList);
            Set<Id> inactiveAgencyAccIdList                     = Crt_Helper_AccountTeammembership.getInactiveAgencyAccountIdSet(oldMapData,context.newList);
            
            if(!activeAgencyAccIdList.isEmpty()){
                Crt_AccountTeammembership_Service.insertCustAccTeambyRelationShip(activeAgencyAccIdList, (List<Crt_Account_Team_Membership__c>) context.newList);
            }
           if(!inactiveAgencyAccIdList.isEmpty()){
                Crt_AccountTeammembership_Service.updateCustAccTeambyRelationShip(inactiveAgencyAccIdList,(List<Crt_Account_Team_Membership__c>) context.newList);
           }



           
        }catch(Exception e){
            Crt_Helper_LogManager.pushError(e , 'Crt_AccountTeammembership_Service', null);
        }
       
        
    }
   

    /**
     * @description : Method is called on After Delete on Custom Account Team Memebership to check privilages and insert/ update standard account team 
     * @param : List of Account Team Membership Records
     * @return : void
    */
    public static void insertDeleteStdAccTeamOnAfterDelete(List<Crt_Account_Team_Membership__c  > oldCustomAccTeamMemeberList){
       
        List<Id> formerContextAccIdList                               = new List<Id>();
        List<Id> custAccTeamIdList                                    = new List<Id>();
        List<Crt_Account_Team_Membership__c> readyToPropogateList     = new List<Crt_Account_Team_Membership__c  >();
        
        for(Crt_Account_Team_Membership__c  cusAccTeamObj : oldCustomAccTeamMemeberList){
            
            formerContextAccIdList.add(cusAccTeamObj.Crt_Account__c);
        }
       
        try{
            if(!formerContextAccIdList.isEmpty()){
                Map<String,List<AccountTeamMember>> deleteUpdateStdAccMap = Crt_Helper_AccountTeammembership.deleteUpdateStdAccountTeamforFormer(formerContextAccIdList,oldCustomAccTeamMemeberList);
                

                handleUpdateWithErrorLogging(deleteUpdateStdAccMap.get('Update'), 'insertDeleteStdAccTeamOnAfterDelete');
                handleDeleteWithErrorLogging(deleteUpdateStdAccMap.get('Delete'), 'insertDeleteStdAccTeamOnAfterDelete');
            }
           
            List<Crt_Account_Team_Membership__c  > custAccTeamToDeleteList  = Crt_Helper_AccountTeammembership.deletePropogatedCustAccTeam(oldCustomAccTeamMemeberList);
            handleDeleteWithErrorLogging(custAccTeamToDeleteList, 'insertDeleteStdAccTeamOnAfterDelete');
        }catch(Exception e){
            Crt_Helper_LogManager.pushError(e , 'Crt_AccountTeammembership_Service', null);
        }
    }
   

      /**
     * @description : Method is called on from Insert of Custom Account Team Memebership to create Customer Account Team Memebership based on Account relationship
     * @param : Sets of Accont Id, List of Cust account team memebership
     * @return : void
    */
    public static void insertCustAccTeambyRelationShip(Set<Id> agencyAccIdList, List<Crt_Account_Team_Membership__c> currentCustAccTeamList){
        try{
            List<Crt_Account_Team_Membership__c> newCustTeamRelList = new List<Crt_Account_Team_Membership__c>();
            Map<Id,List<Crt_Account_Team_Membership__c>> toAccountCustAccTeamMap = Crt_Helper_AccountRelationship.checkDuplicateCustAccTeamList(agencyAccIdList);
           
            Map<Id,List<Crt_Account_Relationship__c>> toAccountRelListMap        = Crt_Helper_AccountRelationship.getAccountRelationshipList(agencyAccIdList);
          
            for(Crt_Account_Team_Membership__c   cusAccTeamObj :currentCustAccTeamList){
            
                List<Crt_Account_Team_Membership__c> custAccTeamList = toAccountCustAccTeamMap.get(cusAccTeamObj.Crt_Account__c);
                
                if(!toAccountRelListMap.isEmpty() && custAccTeamList != Null && custAccTeamList.size() == 1 && agencyAccIdList.contains(cusAccTeamObj.Crt_Account__c)){
                    for(Crt_Account_Relationship__c accRelObj : toAccountRelListMap.get(cusAccTeamObj.Crt_Account__c)){
                            Crt_Account_Team_Membership__c cusAccTeam = new Crt_Account_Team_Membership__c(
                                RecordTypeId                   = cusAccTeamObj.RecordTypeId,
                                Crt_User__c                    = cusAccTeamObj.Crt_User__c,
                                Crt_Account__c                 = accRelObj.Crt_From_Account__c,
                                Crt_Team_Role__c               = cusAccTeamObj.Crt_Team_Role__c,
                                Crt_IsValidFor__c              = cusAccTeamObj.Crt_IsValidFor__c,
                                Crt_Platfrom__c                = cusAccTeamObj.Crt_Platfrom__c,
                                Crt_IsActive__c                = cusAccTeamObj.Crt_IsActive__c,
                                Crt_Start_Date__c              = system.Today(),
                                Crt_Managed_Agency_Reseller__c = cusAccTeamObj.Crt_Account__c
            
                            );
                            newCustTeamRelList.add(cusAccTeam);
                    }
                }
            }
            Upsert as System newCustTeamRelList;
        }catch (Exception e){

            Crt_Helper_LogManager.pushError(e , 'Crt_AccountTeammembership_Service', null);
        }
        
        
    }
       

      /**
     * @description : Method is called on from update of Custom Account Team Memebership to update Customer Account Team Memebership based on Account relationship
     * @param : Sets of Accont Id, List of Cust account team memebership
     * @return : void
    */
    public static void updateCustAccTeambyRelationShip(Set<Id> inactiveAgencyAccIdList, List<Crt_Account_Team_Membership__c> currentCustAccTeamList){
        try{

            List<Crt_Account_Team_Membership__c> updatedManagedAccteamList = new List<Crt_Account_Team_Membership__c>();
            Set<Id> currentAccIdSet = new Set<Id>();
            Set <Id> currentUserSet = new Set<Id>();
          
            List<Crt_Account_Team_Membership__c> managedCustAccTeamList              = Crt_Helper_AccountTeammembership.getmanagedCustAccTeamList(inactiveAgencyAccIdList);
          
             
            for(Crt_Account_Team_Membership__c   cusAccTeamObj :currentCustAccTeamList){
                Boolean isInactiveAgencyAccIdListContainsAcc = inactiveAgencyAccIdList.contains(cusAccTeamObj.Crt_Account__c);
               
                if(isInactiveAgencyAccIdListContainsAcc){
                    currentAccIdSet.add(cusAccTeamObj.Crt_Account__c);
                    currentUserSet.add(cusAccTeamObj.Crt_User__c);
                }
            }
           
            for(Crt_Account_Team_Membership__c custAccTeamObj :  managedCustAccTeamList){
                Boolean isAcountSetContains = currentAccIdSet.contains(custAccTeamObj.Crt_Managed_Agency_Reseller__c);
                Boolean isUserSetContains = currentUserSet.contains(custAccTeamObj.Crt_User__c);
                
                if(isAcountSetContains && isUserSetContains){
                    custAccTeamObj.Crt_End_Date__c = system.Today();
                    updatedManagedAccteamList.add(custAccTeamObj);
                }
            }
           
            Update as System updatedManagedAccteamList;  
        }catch (Exception e){
            
            Crt_Helper_LogManager.pushError(e , 'Crt_AccountTeammembership_Service', null);
        }
               
    }

    /**
     * @description : Common method to handle upsert operations with individual error logging.
     *                AccountTeamMember: groups by parent AccountId (ordered) to reduce lock contention, then retries
     *                UNABLE_TO_LOCK_ROW with single-row upsert (SF parent-account locking).
     * @param : List of SObjects to upsert, method name for logging
     * @return : void
    */
    public static void handleUpsertWithErrorLogging(List<SObject> recordsToUpsert, String methodName) {
        if(recordsToUpsert == null || recordsToUpsert.isEmpty()) {
            return;
        }
        Schema.SObjectType rowType = recordsToUpsert[0].getSObjectType();
        if(rowType == AccountTeamMember.SObjectType) {
            upsertAccountTeamMembersWithLockMitigation(recordsToUpsert);
        } else {
            Database.UpsertResult[] results = Database.upsert(recordsToUpsert, false, AccessLevel.SYSTEM_MODE);
            logUpsertFailures(recordsToUpsert, results);
        }
    }

    /**
     * @description : Upsert ATMs in AccountId chunks (deterministic order), then single-row retry for lock errors.
     */
    private static void upsertAccountTeamMembersWithLockMitigation(List<SObject> recordsToUpsert) {
        Map<Id, List<SObject>> byAccountId = new Map<Id, List<SObject>>();
        List<SObject> missingAccountId = new List<SObject>();

        for(SObject row : recordsToUpsert) {
            Id accountId = (Id)row.get('AccountId');
            if(accountId == null) {
                missingAccountId.add(row);
            } else {
                if(!byAccountId.containsKey(accountId)) {
                    byAccountId.put(accountId, new List<SObject>());
                }
                byAccountId.get(accountId).add(row);
            }
        }

        List<Id> accountIds = new List<Id>(byAccountId.keySet());
        accountIds.sort();

        List<SObject> lockRetryRows = new List<SObject>();

        for(Id accountId : accountIds) {
            List<SObject> chunk = byAccountId.get(accountId);
            Database.UpsertResult[] chunkResults = Database.upsert(chunk, false, AccessLevel.SYSTEM_MODE);
            for(Integer i = 0; i < chunkResults.size(); i++) {
                if(chunkResults[i].isSuccess()) {
                    continue;
                }
                if(hasUnableToLockRow(chunkResults[i])) {
                    lockRetryRows.add(chunk[i]);
                } else {
                    logUpsertFailureMessage(chunk[i], chunkResults[i]);
                }
            }
        }

        if(!missingAccountId.isEmpty()) {
            Database.UpsertResult[] orphanResults = Database.upsert(missingAccountId, false, AccessLevel.SYSTEM_MODE);
            for(Integer i = 0; i < orphanResults.size(); i++) {
                if(!orphanResults[i].isSuccess()) {
                    if(hasUnableToLockRow(orphanResults[i])) {
                        lockRetryRows.add(missingAccountId[i]);
                    } else {
                        logUpsertFailureMessage(missingAccountId[i], orphanResults[i]);
                    }
                }
            }
        }

        for(SObject row : lockRetryRows) {
            upsertSingleAccountTeamMemberWithRetry(row);
        }
    }

    private static Boolean upsertSingleAccountTeamMemberWithRetry(SObject row) {
        final Integer maxAttempts = 2;
        for(Integer attempt = 1; attempt <= maxAttempts; attempt++) {
            Database.UpsertResult[] one = Database.upsert(new List<SObject>{ row }, false, AccessLevel.SYSTEM_MODE);
            if(one[0].isSuccess()) {
                return true;
            }
            if(!hasUnableToLockRow(one[0]) || attempt == maxAttempts) {
                logUpsertFailureMessage(row, one[0]);
                return false;
            }
        }
        return false;
    }

    private static Boolean hasUnableToLockRow(Database.UpsertResult ur) {
        for(Database.Error err : ur.getErrors()) {
            if(err.getStatusCode() == StatusCode.UNABLE_TO_LOCK_ROW) {
                return true;
            }
        }
        return false;
    }

    private static void logUpsertFailures(List<SObject> recordsToUpsert, Database.UpsertResult[] results) {
        for(Integer i = 0; i < results.size(); i++) {
            if(!results[i].isSuccess()) {
                logUpsertFailureMessage(recordsToUpsert[i], results[i]);
            }
        }
    }

    private static void logUpsertFailureMessage(SObject record, Database.UpsertResult ur) {
        String errorMsg = 'Failed to upsert ' + record.getSObjectType() + ' record: ';
        for(Database.Error err : ur.getErrors()) {
            errorMsg += err.getStatusCode() + ': ' + err.getMessage() + ' Fields: ' + err.getFields() + '; ';
        }
        Crt_Helper_LogManager.pushError(errorMsg, 'Crt_AccountTeammembership_Service', record.Id);
    }

    /**
     * @description : Common method to handle update operations with individual error logging
     * @param : List of SObjects to update, method name for logging
     * @return : void
    */
    public static void handleUpdateWithErrorLogging(List<SObject> recordsToUpdate, String methodName) {
        if(recordsToUpdate != null && !recordsToUpdate.isEmpty()) {
            Database.SaveResult[] results = Database.update(recordsToUpdate, false, AccessLevel.SYSTEM_MODE);
            for(Integer i = 0; i < results.size(); i++) {
                if(!results[i].isSuccess()) {
                    String errorMsg = 'Failed to update ' + recordsToUpdate[0].getSObjectType() + ' record: ';
                    for(Database.Error err : results[i].getErrors()) {
                        errorMsg += err.getStatusCode() + ': ' + err.getMessage() + ' Fields: ' + err.getFields() + '; ';
                    }
                    Crt_Helper_LogManager.pushError(errorMsg, 'Crt_AccountTeammembership_Service', recordsToUpdate[i].Id);
                }
            }
        }
    }

    /**
     * @description : Common method to handle delete operations with individual error logging
     * @param : List of SObjects to delete, method name for logging
     * @return : void
    */
    public static void handleDeleteWithErrorLogging(List<SObject> recordsToDelete, String methodName) {
        if(recordsToDelete != null && !recordsToDelete.isEmpty()) {
            Database.DeleteResult[] results = Database.delete((new Map<Id, SObject>(recordsToDelete)).values(), false, AccessLevel.SYSTEM_MODE);
            for(Integer i = 0; i < results.size(); i++) {
                if(!results[i].isSuccess()) {
                    String errorMsg = 'Failed to delete ' + recordsToDelete[0].getSObjectType() + ' record: ';
                    for(Database.Error err : results[i].getErrors()) {
                        errorMsg += err.getStatusCode() + ': ' + err.getMessage() + ' Fields: ' + err.getFields() + '; ';
                    }
                    Crt_Helper_LogManager.pushError(errorMsg, 'Crt_AccountTeammembership_Service', recordsToDelete[i].Id);
                }
            }
        }
    }

    /**
     * @description : Method to update legal entity last modified date for brim based on account team membership insert,update and delete
     * @param       : List of Account Team Membership Records, Map of old Account Team Membership Records and List of Deleted Account Team Membership Records
     * @return      : void
    */
    public static void updateLegalEntityLastDateforBrim(List<Crt_Account_Team_Membership__c> newList,Map<Id,Crt_Account_Team_Membership__c> oldMap, List<Crt_Account_Team_Membership__c> deletedRecords) {
        // get active account team membership rec on insert,update delete 
        Set<Id> legalEntityId = Crt_Helper_AccountTeammembership.getActiveAccountTeamMembershipId(newList,oldMap,deletedRecords);
        if(legalEntityId.isEmpty()){return;}

        //update legal entity last modified date for brim as now if accTeamMembershipId found with status active and legal enity integration status is active
        List<Account> legalEnityToUpdate = new List<Account>();
        for(Account objLegalEntity:[SELECT Id,
                                           Crt_Last_Modified_Date_for_BRIM__c
                                         FROM Account 
                                         WHERE Id IN :legalEntityId
                                         AND RecordType.DeveloperName  =: Crt_Helper_AccountTeammembership.ACCOUNTRECORDTYPE_BILLING_LEGAL_ENTITY
                                         AND Crt_Integration_Status__c =: Crt_Helper_AccountTeammembership.INTEGRATION_STATUS_ACTIVE
                                         WITH SYSTEM_MODE]){
                                             
          objLegalEntity.Crt_Last_Modified_Date_for_BRIM__c = System.now();
          legalEnityToUpdate.add(objLegalEntity);
        }
        if(!legalEnityToUpdate.isEmpty()){
            try{
                update as System legalEnityToUpdate;
            }catch (Exception e){
                Crt_Helper_LogManager.pushError(e , 'Crt_AccountTeammembership_Service', null);
            }
        }
    }
      
   
}