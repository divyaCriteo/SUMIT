/**
* @File Name        : Crt_AccountTeamOwnerTransferBatch.cls
* @description       : As part of this ticket SF1-23781 created this class
* @author            : Mallesh Gavara(LTM)
* @group             : 
* @last modified on  : 25-02-2026
* @last modified by  : Mallesh Gavara(LTM)         : 
* Modifications Log
* Ver   Date         Author                            Modification
* 1.0   25-02-2026   Mallesh Gavara(LTM)               Initial Version
*/
global class Crt_AccountTeamOwnerTransferBatch  extends Crt_Common_Job_Abstract implements Database.Stateful , Database.Batchable<SObject>, Schedulable {
    private Boolean ERRORS = false;
    private static final String COMPONENT_NAME = 'Crt_AccountTeamOwnerTransferBatch';
    private static final String ROLE_SALES = 'Sales';
    private static final String ROLE_AS = 'Account Strategist';
    private Date todayDate = Date.today();
    private Date yesterdayDate = Date.today().addDays(-1); 
    private Id coreRT = SObjectType.Crt_Account_Team_Membership__c .getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Team_Core').getRecordTypeId();
           
    global Database.QueryLocator start(Database.BatchableContext bc) {

        // Track status
        startTaskRun(bc.getJobId());

        
        String query = 'SELECT Id, Crt_Account__c, Crt_User__c,Crt_User__r.Isactive, Crt_Team_Role__c, ' +
            'Crt_Start_Date__c, Crt_End_Date__c ' +
            'FROM Crt_Account_Team_Membership__c ' +
            'WHERE RecordTypeId =:coreRT AND ((Crt_Start_Date__c = :todayDate AND Crt_User__r.Isactive = True) OR Crt_End_Date__c = :yesterdayDate) ' +
            'AND (Crt_Team_Role__c = :ROLE_SALES OR Crt_Team_Role__c = :ROLE_AS)';
            
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext bc, List<Crt_Account_Team_Membership__c> scope) {
        try{
            Map<Id,Map<Id, Id>> accOldtoNewSalesUserMap = new Map<Id,Map<Id, Id>>();
            Map<Id,Map<Id, Id>> accOldtoNewASUserMap = new Map<Id,Map<Id, Id>>();
            Map<Id, List<Crt_Account_Team_Membership__c>> accountTeamMembershipmap = new Map<Id, List<Crt_Account_Team_Membership__c>>();
            for (Crt_Account_Team_Membership__c rec : scope) {
                if(rec.Crt_Account__c == null) continue;
                if(!accountTeamMembershipmap.containsKey(rec.Crt_Account__c)) {
                    accountTeamMembershipmap.put(rec.Crt_Account__c, new List<Crt_Account_Team_Membership__c>{ rec });
                }else{
                    accountTeamMembershipmap.get(rec.Crt_Account__c).add(rec);
                }
            }
            for(Id accId : accountTeamMembershipmap.keySet()){
                Id oldSalesUserId;
                Id newSalesUserId;
                Id oldASUserId;
                Id newASUserId;
                Map<Id, Id> innerSalesMap = new Map<Id, Id>();
                Map<Id, Id> innerASMap = new Map<Id, Id>();
                for(Crt_Account_Team_Membership__c objatm : accountTeamMembershipmap.get(accId)) {
                    if(objatm.Crt_End_Date__c != null && objatm.Crt_End_Date__c == yesterdayDate && objatm.Crt_Team_Role__c == ROLE_SALES) {
                        oldSalesUserId = objatm.Crt_User__c;
                    }
                    if (objatm.Crt_Start_Date__c != null && objatm.Crt_Start_Date__c == todayDate && objatm.Crt_Team_Role__c == ROLE_SALES) {
                        newSalesUserId = objatm.Crt_User__c;
                    }
                    if(objatm.Crt_End_Date__c != null && objatm.Crt_End_Date__c == yesterdayDate && objatm.Crt_Team_Role__c == ROLE_AS) {
                        oldASUserId = objatm.Crt_User__c;
                    }
                    if (objatm.Crt_Start_Date__c != null && objatm.Crt_Start_Date__c == todayDate && objatm.Crt_Team_Role__c == ROLE_AS) {
                        newASUserId = objatm.Crt_User__c;
                    }
                    if (oldSalesUserId != null && newSalesUserId != null) {
                        innerSalesMap.put(oldSalesUserId, newSalesUserId);
                    }
                    if (oldASUserId != null && newASUserId != null) {
                        innerASMap.put(oldASUserId, newASUserId);
                    }
                }
                if(innerSalesMap != null && !innerSalesMap.isEmpty()) {
                    accOldtoNewSalesUserMap.put(accId, innerSalesMap);
                }
                if(innerASMap != null && !innerASMap.isEmpty()) {
                    accOldtoNewASUserMap.put(accId, innerASMap);
                }
            }
            if(!accOldtoNewSalesUserMap.isEmpty() || !accOldtoNewASUserMap.isEmpty()) {
                updateOwnership(accOldtoNewSalesUserMap,accOldtoNewASUserMap);
            }
        } catch (Exception e){
            ERRORS = true;
            Crt_Helper_LogManager.pushError(e , COMPONENT_NAME, getCurrentTaskRunID());
        }
        finally{
            Crt_Helper_LogManager.flush();
        }
    }
    private void updateOwnership(Map<Id,Map<Id, Id>> accountOldtoNewSalesMap,
                                 Map<Id,Map<Id, Id>> accountOldtoNewASMap) {
                                     try{
                                         List<SObject> recordsToUpdate = new List<SObject>();
                                         Set<Id> accountIdset = new Set<Id>();
                                         Set<Id> oldOwnerIdset = new Set<Id>();
                                         if(accountOldtoNewSalesMap != null && !accountOldtoNewSalesMap.isEmpty()) {
                                             accountIdset.addAll(accountOldtoNewSalesMap.keySet()); 
                                             for(Map<Id, Id> innerSalesMap : accountOldtoNewSalesMap.values()) {
                                                 oldOwnerIdSet.addAll(innerSalesMap.keySet());
                                             }
                                         }
                                         if(accountOldtoNewASMap != null && !accountOldtoNewASMap.isEmpty()) {
                                             accountIdset.addAll(accountOldtoNewASMap.keySet()); 
                                             for(Map<Id, Id> innerASMap : accountOldtoNewASMap.values()) {
                                                 oldOwnerIdSet.addAll(innerASMap.keySet());
                                             }
                                         }
                                         if(accountIdset.isEmpty()) return ;
                                         List<SObject> updateSObject = new List<SObject>();
                                         ownerChangeAccountTeam([SELECT Id, AccountId, OwnerId FROM Opportunity WHERE AccountId IN :accountIdset AND OwnerId IN :oldOwnerIdSet], accountOldtoNewSalesMap, accountOldtoNewASMap, updateSObject);
                                         ownerChangeAccountTeam([SELECT Id, AccountId, OwnerId FROM Contact WHERE AccountId IN :accountIdset AND OwnerId IN :oldOwnerIdSet], accountOldtoNewSalesMap, accountOldtoNewASMap, updateSObject);
                                         ownerChangeAccountTeam([SELECT Id, AccountId, OwnerId FROM Order WHERE AccountId IN :accountIdset AND OwnerId IN :oldOwnerIdSet], accountOldtoNewSalesMap, accountOldtoNewASMap, updateSObject);
                                         ownerChangeAccountTeam([SELECT Id, AccountId, OwnerId FROM Quote WHERE AccountId IN :accountIdset AND OwnerId IN :oldOwnerIdSet], accountOldtoNewSalesMap, accountOldtoNewASMap, updateSObject);
                                         ownerChangeAccountTeam([SELECT Id, AccountId, OwnerId FROM Contract WHERE AccountId IN :accountIdset AND OwnerId IN :oldOwnerIdSet], accountOldtoNewSalesMap, accountOldtoNewASMap, updateSObject);
                                         if(!updateSObject.isEmpty()) {
                                             Database.SaveResult[] results = Database.update(updateSObject, false);
                                             for (Integer i = 0; i < results.size(); i++) {
                                                 if (!results[i].isSuccess()) {
                                                    ERRORS = true;
                                                     for (Database.Error err : results[i].getErrors()) {
                                                         Crt_Helper_LogManager.pushError(err.getMessage() , COMPONENT_NAME, getCurrentTaskRunID());
                                                     }
                                                 } else {
                                                     Crt_Helper_LogManager.pushInfo(recordsToUpdate[i].Id, COMPONENT_NAME, getCurrentTaskRunID());
                                                 }
                                             }
                                         }
                                     } catch (Exception e){
                                         Crt_Helper_LogManager.pushError(e , COMPONENT_NAME, getCurrentTaskRunID());
                                     }
                                 }
    
    global void finish(Database.BatchableContext bc) {
        Crt_Common_Job_Status.Status finalStatus = ERRORS ? Crt_Common_Job_Status.Status.Error : Crt_Common_Job_Status.Status.Finished;
        Crt_Helper_LogManager.pushInfo('Finished account team owner transfer with status: ' + finalStatus, getApexScheduledClassName(), getCurrentTaskRunID());
        Crt_Helper_LogManager.flush();
        endTaskRun(finalStatus);
    }
    
    private void ownerChangeAccountTeam(List<SObject> records,Map<Id, Map<Id, Id>> salesOldtoNewMap, Map<Id, Map<Id, Id>> asOldtoNewMap,List<SObject> updateSObject){
        for (SObject rec : records) {
            Id accId = (Id)rec.get('AccountId');
            Id ownerId = (Id)rec.get('OwnerId');
            if (salesOldtoNewMap != null && !salesOldtoNewMap.isEmpty() && salesOldtoNewMap.containsKey(accId)) {
                Id newSalesOwnerID= getNewOwner(accId,ownerId,salesOldtoNewMap);
                If(newSalesOwnerID != Null ){
                    rec.put('OwnerId', newSalesOwnerID);
                    updateSObject.add(rec);
                }
                
            }
            if(asOldtoNewMap != null && !asOldtoNewMap.isEmpty() && asOldtoNewMap.containsKey(accId)) {
                Id newASOwnerID= getNewOwner(accId,ownerId,asOldtoNewMap);
                If(newASOwnerID != Null ){
                    rec.put('OwnerId', newASOwnerID);
                    updateSObject.add(rec);
                }
                
            }
        }    
    }
    private Id getNewOwner(Id accountId, Id currentOwnerId, Map<Id, Map<Id, Id>> accountNewOwnermap) {
        if (accountNewOwnermap != null && !accountNewOwnermap.isEmpty() && accountNewOwnermap.containsKey(accountId)) {
            Map<Id, Id> innerMap = accountNewOwnermap.get(accountId);
            if (innerMap != null && !innerMap.isEmpty() && innerMap.containsKey(currentOwnerId)) {
                return innerMap.get(currentOwnerId);
            }
        }
        return null;
    }
    global void execute(SchedulableContext sc) {
        Crt_AccountTeamOwnerTransferBatch batch = new Crt_AccountTeamOwnerTransferBatch();
        Database.executeBatch(batch, 100);
    }


    public override String getApexScheduledClassName() {
        return COMPONENT_NAME;
    }

    
}