/**
 * @description       : Service Class for Contact Trigger
 * @author            : Sumith(Salesforce)
 * @group             : 
 * Test Class         : Crt_AccountTeamMember_ServiceTest
 * @last modified on  : 10/03/2025
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   25-03-2025   Dinesh Kumar Voonna(Salesforce)   SF1-766
 * 2.0   16-03-2026   Mallesh G(LTM)   SF1-23781
 * 3.0   19-03-2026   Udai KC  (LTM)   SF1-28189
 * 4.0   19-03-2026   Mallesh G(LTM)   SF1-28861
**/
public inherited sharing class Crt_AccountTeamMember_Service {
    private static final String CLASS_NAME = 'Crt_AccountTeamMember_Service';
    private static List<String> uuidList = new List<String>();
    private static final String ROLE_SALES = 'Sales';
    private static final String ROLE_AS = 'Account Strategist';
    private static final String CORE_RECORD_TYPE = 'Crt_RT_Account_Team_Core';
    @testVisible private static List<Crt_User_Portfolio_Create_Event__e> createEventsListToPublish = new List<Crt_User_Portfolio_Create_Event__e>();
    @testVisible private static List<Crt_User_Portfolio_Delete_Event__e> deleteEventsListToPublish = new List<Crt_User_Portfolio_Delete_Event__e>();
    // Custom label containing the list of valid roles
    private static List<String> validRoles = new List<String>(Label.Crt_Account_team_member_for_R_D_Platform_role.split(';'));
    private static final List<String> platformAccountTypeValidStatus = new List<String>{'Brand','Seller'};
    
    public static void publishUserPortfolioCreatePlatformEvent(Map<Id,AccountTeamMember> oldMap, List<AccountTeamMember> newList){
        List<Id> filteredATMIdsForCreateEvent = new List<Id>();
        List<Id> filteredATMIdsForDeleteEvent = new List<Id>();
    
        for (AccountTeamMember atm : newList) {
            AccountTeamMember oldAtm = oldMap!=null ? oldMap.get(atm.Id) : null;
    
            // Check if the current role is in the valid list and the previous role is not
            Boolean isValidRole = validRoles.contains(atm.TeamMemberRole);
            Boolean wasInvalidRole = oldAtm == null || !validRoles.contains(oldAtm.TeamMemberRole);
            if (isValidRole && wasInvalidRole) {
                
                filteredATMIdsForCreateEvent.add(atm.Id);
            }else if(!isValidRole && !wasInvalidRole) {
                filteredATMIdsForDeleteEvent.add(atm.Id);
            }
        }
        system.debug('filteredATMIdsForCreateEvent--'+filteredATMIdsForCreateEvent);
		if (!filteredATMIdsForCreateEvent.isEmpty()) {
            prepareDataForCreateDelete(filteredATMIdsForCreateEvent,'Create');
        }
        if (!filteredATMIdsForDeleteEvent.isEmpty()) {
            prepareDataForCreateDelete(filteredATMIdsForDeleteEvent,'Delete');
        }
    }
    
    public static void publishUserPortfolioDeletePlatformEvent(List<AccountTeamMember> oldList){
        List<Id> filteredATMIds = new List<Id>();
    
        for (AccountTeamMember atm : oldList) {
          	Boolean wasValidRole = validRoles.contains(atm.TeamMemberRole);
    		if (wasValidRole) {
                filteredATMIds.add(atm.Id);
            }
        }
        
        if (!filteredATMIds.isEmpty()) {
            prepareDataForCreateDelete(filteredATMIds,'After Delete');
        }
        
    }
    
    public static void prepareDataForCreateDelete(List<Id> filteredATMIds, String eventType){
        Set<Id> accountIds = new Set<Id>();
        List<AccountTeamMember> atmRelatedFieldRecords = Crt_Helper_AccountTeamMember.getAccountTeamMemberList(filteredATMIds,eventType);
        
        for (AccountTeamMember atm : atmRelatedFieldRecords) {
            accountIds.add(atm.AccountId);
        }
        
        Map<Id, List<Account>> accountToServiceAccounts = new Map<Id, List<Account>>();
        List<vlocity_cmt__Subscription__c> subscriptionRecords = [SELECT Id, Crt_Service_Account__c,vlocity_cmt__AccountId__c FROM 
                                                     vlocity_cmt__Subscription__c WHERE vlocity_cmt__Status__c NOT IN (:Label.Crt_Subscription_Status_Terminated ,:Label.Crt_Subscription_Status_Cancelled) 
                                                     AND Crt_Integration_Status__c = :Label.Crt_Integration_Status_Active AND vlocity_cmt__AccountId__c IN :accountIds AND Crt_Service_Account__r.Crt_Platform_Account_Type__c IN : platformAccountTypeValidStatus WITH SYSTEM_MODE];
        Set<Id> serviceAccIds = new Set<Id>();
 
        map<Id,Set<Id>> opAccVsSaIdList = new map<Id,Set<Id>>();
        for(vlocity_cmt__Subscription__c scr:subscriptionRecords){
            serviceAccIds.add(scr.Crt_Service_Account__c);
            if(!opAccVsSaIdList.containsKey(scr.vlocity_cmt__AccountId__c)){
                opAccVsSaIdList.put(scr.vlocity_cmt__AccountId__c,new Set<Id>());
            }
            opAccVsSaIdList.get(scr.vlocity_cmt__AccountId__c).add(scr.Crt_Service_Account__c);
        }
        
        Map<Id, Account> relatedServiceAccounts =  new Map<Id, Account>([SELECT Id, Crt_Platform__c , Crt_Platform_ID__c 
                                                  FROM Account WHERE Id IN :serviceAccIds WITH SYSTEM_MODE]);
        
        Set<String> processedCompositeKeys = new Set<String>();
        for (AccountTeamMember atm : atmRelatedFieldRecords) {
            if(opAccVsSaIdList.get(atm.AccountId)!=null){
                for (Id serviceAccId : opAccVsSaIdList.get(atm.AccountId)) {
                    String compositeKey = atm.UserId + '-' + serviceAccId + '-' + eventType;
                    if(!processedCompositeKeys.contains(compositeKey)) {
                        processedCompositeKeys.add(compositeKey);
                        handleEventCreation(atm,relatedServiceAccounts.get(serviceAccId),eventType);  
                    }
                }
            }
               
        }
        publishCreateDeleteEventList(createEventsListToPublish,deleteEventsListToPublish);
        
        
    }
    
    public static void handleEventCreation(AccountTeamMember atm, Account serviceAcc, String eventType) {
        if(eventType == 'Create'){
            Crt_User_Portfolio_Create_Event__e eventRecord = Crt_Helper_AccountTeamMember.createEvent(atm, serviceAcc);
            if(eventRecord != null) {
                eventRecord.Crt_Operation__c = 'Create';
                createEventsListToPublish.add(eventRecord);
                uuidList.add(eventRecord.EventUuid);
            }
        } else if(eventType.contains('Delete')){
            Crt_User_Portfolio_Delete_Event__e eventRecord = Crt_Helper_AccountTeamMember.createDeleteEvent(atm, serviceAcc);
            if(eventRecord != null) {
                eventRecord.Crt_Operation__c = 'Delete';
                deleteEventsListToPublish.add(eventRecord);
                uuidList.add(eventRecord.EventUuid);
            }
        }
    }

    public static void publishCreateDeleteEventList(List<Crt_User_Portfolio_Create_Event__e> createEventsListToPublish, List<Crt_User_Portfolio_Delete_Event__e> deleteEventsListToPublish){
        List<Database.SaveResult> results = new list<Database.SaveResult>();
        try {
            if(!createEventsListToPublish.isEmpty()) {
                results = EventBus.publish(createEventsListToPublish);
            }
            if(!deleteEventsListToPublish.isEmpty()) {
                results = EventBus.publish(deleteEventsListToPublish);
            }

            Crt_Util_AccountTeammember.processResults(results,CLASS_NAME,String.join(uuidList, ','));
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(uuidList, ','));
        } finally {
            if(!Test.isRunningTest()) {
                createEventsListToPublish.clear();
                deleteEventsListToPublish.clear();
                uuidList.clear();
            }
        }
        
    }
    //description       : Update the owner for all Opportunities, Contacts, Commercial Proposals, Contracts, and Orders from the previous Sales/AS roles to the new Account Team owner.
    public static void accountTeamOwnerTransfer(Map<Id,AccountTeamMember> oldMap, List<AccountTeamMember> newList){
        try{
            Set<Id> accountIds = new Set<Id>();
            Map<Id,Id> salesOwnerByAccount = new Map<Id,Id>();
            Map<Id,Id> asOwnerByAccount = new Map<Id,Id>();
            for(AccountTeamMember atm : newList){
                if(atm.TeamMemberRole == ROLE_SALES && atm.Crt_Record_Type__c == CORE_RECORD_TYPE){
                    salesOwnerByAccount.put(atm.AccountId , atm.UserId);
                    accountIds.add(atm.AccountId);
                }
                if(atm.TeamMemberRole == ROLE_AS && atm.Crt_Record_Type__c == CORE_RECORD_TYPE){
                    asOwnerByAccount.put(atm.AccountId , atm.UserId);
                    accountIds.add(atm.AccountId);
                }
            }
            if(accountIds.isEmpty()) return;
            ownerChangeAccountTeam(accountIds,salesOwnerByAccount,asOwnerByAccount);
        } catch (Exception e){
            Crt_Helper_LogManager.pushError(e , CLASS_NAME, null);
        }
    }
    private static void ownerChangeAccountTeam(
        Set<Id> accountIds,
        Map<Id,Id> salesOwnerByAccount,
        Map<Id,Id> asOwnerByAccount ){
            List<sObject> records = new List<sObject>();
            List<SObject> updateSObject = new List<SObject>();
            List<sObject> oppList = [SELECT Id, AccountId, OwnerId, Owner.Crt_Job_Function__c
                                     FROM Opportunity
                                     WHERE AccountId IN :accountIds];
            if(!oppList.isEmpty()){
                records.addAll(oppList);
            }
            List<sObject> conList =[SELECT Id, AccountId, OwnerId, Owner.Crt_Job_Function__c
                                    FROM Contact
                                    WHERE AccountId IN :accountIds];
            if(!conList.isEmpty()){
                records.addAll(conList);
            }
            List<sObject> contraList =[SELECT Id, AccountId, OwnerId, Owner.Crt_Job_Function__c
                                       FROM Contract
                                       WHERE AccountId IN :accountIds];
            if(!contraList.isEmpty()){
                records.addAll(contraList);
            }
            List<sObject> orderList =[SELECT Id, AccountId, OwnerId, 
                                      TYPEOF Owner
                                      WHEN User THEN Name, Crt_Job_Function__c
                                      END
                                      FROM Order
                                      WHERE AccountId IN :accountIds];
            if(!orderList.isEmpty()){
                records.addAll(orderList);
            }
            List<sObject> quoteList =[SELECT Id, AccountId, OwnerId, 
                                      TYPEOF Owner
                                      WHEN User THEN Name, Crt_Job_Function__c
                                      END
                                      FROM Quote
                                      WHERE AccountId IN :accountIds];
            if(!quoteList.isEmpty()){
                records.addAll(quoteList);
            }
            for(SObject rec : records){
                Id accId = (Id)rec.get('AccountId');
                Id ownerId = (Id)rec.get('OwnerId');
                SObject ownerObj = rec.getSObject('Owner');
                String jobFunction;
                if(ownerObj != null){
                    jobFunction = (String)ownerObj.get('Crt_Job_Function__c');
                }
                if(jobFunction == ROLE_SALES && salesOwnerByAccount.containsKey(accId)){
                    Id newOwner = salesOwnerByAccount.get(accId);
                    if(ownerId != newOwner){
                        rec.put('OwnerId', newOwner);
                        updateSObject.add(rec);
                    }
                }
                if(jobFunction == ROLE_AS && asOwnerByAccount.containsKey(accId)){
                    Id newOwner = asOwnerByAccount.get(accId);
                    if(ownerId != newOwner){
                        rec.put('OwnerId', newOwner);
                        updateSObject.add(rec);
                    }
                }
            }
            if(!updateSObject.isEmpty()) {
                Database.SaveResult[] results = Database.update(updateSObject, false);
                for (Integer i = 0; i < results.size(); i++) {
                    if (!results[i].isSuccess()) {
                        for (Database.Error err : results[i].getErrors()) {
                            Crt_Helper_LogManager.pushError(err.getMessage() , CLASS_NAME, null);
                        }
                    } else {
                        Crt_Helper_LogManager.info(updateSObject[i].Id, CLASS_NAME, null);
                    }
                }
            }
        }
    
    
    /*
    * @description       : Update Account Fields when Account team Member record is created with Sales/AS roles
    * @author            : Dinesh(Salesforce)
    * Jira Number        : SF1-766
    */
    public static void updateAccountFields(Map<Id,AccountTeamMember> oldMap, List<AccountTeamMember> newList) {
        final Map<Id,Map<String,String>> accountTeamEmailMap = new Map<Id,Map<String,String>>();
        final List<Account> updatedAccountList = new List<Account>();
        Map<Id,AccountTeamMember> newMap = new Map<Id,AccountTeamMember>(newList);
        final Map<Id,List<AccountTeamMember>> accountATMRecords = new Map<Id,List<AccountTeamMember>>();

        for(AccountTeamMember atm : [select id,TeamMemberRole,accountId,user.email from AccountTeamMember where Id =:newList WITH SYSTEM_MODE]) {
            final Boolean isValidRole = atm.TeamMemberRole == Crt_Helper_AccountTeamMember.CONST_SALES || atm.TeamMemberRole == Crt_Helper_AccountTeamMember.CONST_ACCOUNT_STRATEGIST;

            if(isValidRole && accountTeamEmailMap != null && accountTeamEmailMap.containsKey(atm.accountId)) {
                Map<String,String> roleMap = accountTeamEmailMap.get(atm.accountId);
                roleMap.put(atm.TeamMemberRole,atm.User.Email);
                accountTeamEmailMap.put(atm.accountId, roleMap);
            } else if(isValidRole) {
                accountTeamEmailMap.put(atm.accountId, new Map<String,String>{atm.TeamMemberRole => atm.User.Email});
            }

            if(accountATMRecords.containsKey(atm.accountId)) {
                accountATMRecords.get(atm.accountId).add(newMap.get(atm.Id));
            } else {
                accountATMRecords.put(atm.accountId, new List<AccountTeamMember>{newMap.get(atm.Id)});
            }
        }

        if(!accountTeamEmailMap.keySet().isEmpty()) {
            for(Id accId : accountTeamEmailMap.keySet()) {
                updatedAccountList.add(Crt_Helper_AccountTeamMember.prepareAccountData(accId,accountTeamEmailMap.get(accId)));
            }
            handleUpdateWithErrorLogging(updatedAccountList, accountATMRecords, 'updateAccountFields');
        }
    }

    

    /*
    * @description       : Nullify Account Fields when Account team Member record is deleted with Sales/AS roles
    * @author            : Dinesh(Salesforce),Udai KC(LTM)
    * Jira Number        : SF1-766,SF1-28189
    * Justification      : Use Map to ensure one Account per Id. Old code added one Account to list per deleted ATM,
    *                      so when same account had multiple ATMs deleted (e.g. Sales + AS, or scheduled path batch),
    *                      Database.update() received duplicate Ids and threw System.ListException: Duplicate id in list.
    */
    public static void deleteAccountFields(List<AccountTeamMember> oldList) {
        final Map<Id, Account> accountsToUpdateById = new Map<Id, Account>();
        final Map<Id,List<AccountTeamMember>> accountATMRecords = new Map<Id,List<AccountTeamMember>>();

        for (AccountTeamMember atm : oldList) {
            if(atm.TeamMemberRole == Crt_Helper_AccountTeamMember.CONST_SALES) {
                if (!accountsToUpdateById.containsKey(atm.AccountId)) {
                    accountsToUpdateById.put(atm.AccountId, new Account(Id = atm.AccountId));
                }
                accountsToUpdateById.get(atm.AccountId).Crt_SalesEmail__c = null;
            }
            if(atm.TeamMemberRole == Crt_Helper_AccountTeamMember.CONST_ACCOUNT_STRATEGIST) {
                if (!accountsToUpdateById.containsKey(atm.AccountId)) {
                    accountsToUpdateById.put(atm.AccountId, new Account(Id = atm.AccountId));
                }
                accountsToUpdateById.get(atm.AccountId).Crt_ASEmail__c = null;
            }

            if(accountATMRecords.containsKey(atm.accountId)) {
                accountATMRecords.get(atm.accountId).add(atm);
            } else {
                accountATMRecords.put(atm.accountId, new List<AccountTeamMember>{atm});
            }
        }
        if(!accountsToUpdateById.isEmpty()) {
            List<Account> uniqueAccountList = new List<Account>();
            for (Id accId : accountsToUpdateById.keySet()) {
                uniqueAccountList.add(accountsToUpdateById.get(accId));
            }
            handleUpdateWithErrorLogging(uniqueAccountList, accountATMRecords, 'deleteAccountFields');
        }
    }

    /**
     * @description : Common method to handle update operations with individual error logging
     * @param : List of Account to update, method name for logging
     * @return : void
    */
    public static void handleUpdateWithErrorLogging(List<Account> recordsToUpdate, Map<Id,List<AccountTeamMember>> accountATMRecords, String methodName) {
        if(recordsToUpdate != null && !recordsToUpdate.isEmpty()) {
            Database.SaveResult[] results = Database.update(recordsToUpdate, false, AccessLevel.SYSTEM_MODE);
            for(Integer i = 0; i < results.size(); i++) {
                if(!results[i].isSuccess() && accountATMRecords.containsKey(recordsToUpdate[i].Id)) {
                    String errorMsg = 'Failed to update ' + recordsToUpdate[0].getSObjectType() + ' record: (' + recordsToUpdate[i].Id + ') ';
                    for(Database.Error err : results[i].getErrors()) {
                        errorMsg += err.getStatusCode() + ': ' + err.getMessage() + ' Fields: ' + err.getFields() + '; ';
                    }
                    for (AccountTeamMember atm : accountATMRecords.get(recordsToUpdate[i].Id)) {
                        atm.addError(errorMsg);
                    }
                }
            }
        }
    }

}