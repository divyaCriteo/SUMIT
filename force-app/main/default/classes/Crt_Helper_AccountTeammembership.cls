/*
    Class Name : Crt_Helper_AccountTeammembership
    Description : This class is used to call Helper layer of Account Team membership Trigger
   
    Author : Sumit Otari
    Updated date : 27-Sept-2024
    * Modifications Log
    * Ver   Date         Author                            Modification
    * 1.0   22-09-2025   Kalyani Vairagade (LTIM)          Added method name getActiveAccountTeamMembershipId and isRelevantMembership  to cover SF1-24363 changes
*/
public without sharing class Crt_Helper_AccountTeammembership {
    
    public static final String ACCOUNT_LEVEL_L1                        = 'L1';
    public static final String ISVALIDFOR_CURRENT                      = 'Current';
    public static final String ISVALIDFOR_FORMER                       = 'Former';
    public static final String ISVALIDFOR_FUTURE                       = 'Future';
    public static final String ACCESS_READ                             = 'Read'; 
    public static final string STDACCTEAMRECORDTYPE_CORE               = 'Crt_RT_Account_Team_Core';
    public static final string STDACCTEAMRECORDTYPE_EXENDED            = 'Crt_RT_Account_Team_Extended';
    public static final string STDACCTEAMRECORDTYPE_SHADOW             = 'Crt_RT_Account_Team_Shadow';
    public static final String SOBJECTTYPE_CUSTOM_ACCOUNT_TEAM         = 'Crt_Account_Team_Membership__c  ';
    public static final String CASH_COLLECTOR_ROLE                     = 'Cash Collector';// SF1-24363
    public static final String ACCOUNTRECORDTYPE_BILLING_LEGAL_ENTITY  = 'Crt_RT_Account_Billing_Account_Legal_Entity';
    public static final String INTEGRATION_STATUS_ACTIVE               = 'Active';
    
    
     /**
     * @description : Method is  used to calculate IsValidFor field And Active field
     * @param : List of Account Team Membership Records
     * @return : void
    */
    public static void calclateIsValidForStatus(List<Crt_Account_Team_Membership__c  > newCustomAccTeamMemeberList){
        
        Map<String,Date> quarterDateMap = Crt_Util_AccountTeammembership.getCurrentQuarterStartEndDate();
        Crt_Util_AccountTeammembership.setvalidityQuarters(newCustomAccTeamMemeberList,quarterDateMap);
        
    }
    
    /**
     * @description : Method is  used to get account data with parent 
     * @param : List of Account Id
     * @return : Map<Id,Account> 
    */
    public static Map<Id,Account> getAccountWithParent(List<Id> accountIdList){

        Map<Id,Account> accDataMap = new Map<Id,Account>();
        for(Account accObj: [Select Id,
                                RecordType.DeveloperName,
                                Crt_Account_Level__c,
                                Crt_Custom_Parent_Account__c,
                                Crt_Custom_Parent_Account__r.Crt_Account_Level__c,
                                Crt_Custom_Parent_Account__r.RecordType.DeveloperName
                            From 
                                Account 
                            Where 
                                Id IN : accountIdList WITH SYSTEM_MODE]){
            accDataMap.put(accObj.Id,accObj);               
        }

        return accDataMap;
    }

    /**
     * @description : Method is used to calculate privileges for Account Team Memberships
     * @param : List of Account Id and List of Account Team Memberships
     * @return : Map<Id,Account> 
    */
    public static List<AccountTeamMember> insertUpdateStdAccountTeamforCurrent(List<Id> currentContextAccIdList,List<Crt_Account_Team_Membership__c  > newCustomAccTeamMemeberList){
       
        List<Crt_Account_Team_Membership__c> custAccteamPropogateList       = new List<Crt_Account_Team_Membership__c>();
        List<AccountTeamMember> stdAccountTeamToUpdateList                  = new List<AccountTeamMember>();
        Map<Id,Map<Id,AccountTeamMember>> accountTeamUserMap                = Crt_Util_AccountTeammembership.getStdAccountTeamUserMap(currentContextAccIdList);
        
        for(Crt_Account_Team_Membership__c cusAccTeamObj : newCustomAccTeamMemeberList){
            
            Map<Id,AccountTeamMember> userAccTeamMap                       = accountTeamUserMap.get(cusAccTeamObj.Crt_Account__c);
            
            Boolean isuserAccTeamMapNull                                   = userAccTeamMap == NULL;
            Boolean isuserAccTeamMapContainsUser                           = !isuserAccTeamMapNull && userAccTeamMap.containsKey(cusAccTeamObj.Crt_User__c);
            boolean isStdAccNotExists                                      = isuserAccTeamMapNull || ( !isuserAccTeamMapNull && !isuserAccTeamMapContainsUser);
            
            if(isStdAccNotExists){ 
                stdAccountTeamToUpdateList.add(Crt_Util_AccountTeammembership.insertStdAccountTeam(cusAccTeamObj));
            }
            // boolean isStdAccExists = userAccTeamMap != Null 
            //                          && userAccTeamMap.containsKey(cusAccTeamObj.Crt_User__c);
                                    
            if(!isStdAccNotExists){ 
                AccountTeamMember accTeamObj                              = userAccTeamMap.get(cusAccTeamObj.Crt_User__c);
                Crt_Account_Team_Membership__c resultCusAccTeamObj        = Crt_Util_AccountTeammembership.getMaxPrivilageCustAccTeam(accTeamObj,cusAccTeamObj);
               if(resultCusAccTeamObj != NUll ){
                    stdAccountTeamToUpdateList.add(Crt_Util_AccountTeammembership.updateStdAccountTeam(accTeamObj,resultCusAccTeamObj));
               } 
                
            }
            
        }
        return stdAccountTeamToUpdateList;
        //Upsert as user stdAccountTeamToUpdateList;
    }
    
     /**
     * @description : Method is used to calculate privileges for Account Team Memberships when custom account delete and update active status
     * @param : List of Account Id and List of Account Team Memberships
     * @return : Map<Id,Account> 
    */
    public static Map<String,List<AccountTeamMember>> deleteUpdateStdAccountTeamforFormer(List<Id> currentContextAccIdList,List<Crt_Account_Team_Membership__c  > newCustomAccTeamMemeberList){
        
        Map<Id,Map<Id,List<Crt_Account_Team_Membership__c>>> currentAccUserCustAccTeamListMap  = Crt_Util_AccountTeammembership.getAllCurrentCustomAccountTeam(currentContextAccIdList,Crt_Helper_AccountTeammembership.ISVALIDFOR_CURRENT);
        Map<String,List<AccountTeamMember>> deleteUpdateStdAccMap                              = new Map<String,List<AccountTeamMember>>();
        List<AccountTeamMember> stdAccountTeamToDeleteList                                     = new List<AccountTeamMember>();
        List<AccountTeamMember> stdAccountTeamToInsertList                                     = new List<AccountTeamMember>();
        Map<Id,Map<Id,AccountTeamMember>> accountTeamUserMap                                   = Crt_Util_AccountTeammembership.getStdAccountTeamUserMap(currentContextAccIdList);
       
        for(Crt_Account_Team_Membership__c cusAccTeamObj : newCustomAccTeamMemeberList){
            // Check current custom accout team having same value as std AccountTeamMember
            List<Crt_Account_Team_Membership__c> custAccTeamList                               = new List<Crt_Account_Team_Membership__c>();
            Map<Id,AccountTeamMember> userAccTeamMap                                           = accountTeamUserMap.get(cusAccTeamObj.Crt_Account__c);
            
            Map<Id,List<Crt_Account_Team_Membership__c>> userCustAccTeamListMap                = currentAccUserCustAccTeamListMap.get(cusAccTeamObj.Crt_Account__c);
            
            
            Boolean isuserAccTeamMapNull                                                       = userAccTeamMap == NUll;
            Boolean isUserNotInUserAccTeamMap                                                  = !isuserAccTeamMapNull && userAccTeamMap.get(cusAccTeamObj.Crt_User__c) == Null;
            Boolean isNoCustrecordFoud                                                         = userCustAccTeamListMap == NUll;
            Boolean isuserCustAccTeamListMapContainsUser                                       = !isNoCustrecordFoud && userCustAccTeamListMap.containsKey(cusAccTeamObj.Crt_User__c);
            Boolean isNoCustAccTeamforUserFound                                                = !isuserAccTeamMapNull && !isUserNotInUserAccTeamMap && (!isNoCustrecordFoud  && !isuserCustAccTeamListMapContainsUser); 
            
            if(userAccTeamMap != NUll &&( isNoCustrecordFoud || isNoCustAccTeamforUserFound)){
              
                stdAccountTeamToDeleteList.add(userAccTeamMap.get(cusAccTeamObj.Crt_User__c));
            }
            
           
            // Boolean iscustrecordFound = userCustAccTeamListMap!= NUll 
            //                             && userAccTeamMap != Null 
            //                             && userCustAccTeamListMap.containsKey(cusAccTeamObj.Crt_User__c) 
            //                             && userCustAccTeamListMap.get(cusAccTeamObj.Crt_User__c).size() > 0;
            
            if(!isNoCustrecordFoud && !isNoCustAccTeamforUserFound){
                
                Crt_Account_Team_Membership__c   maxPrivlCustAccTeamObj = Crt_Util_AccountTeammembership.getMaxPrivilageCustAccTeam(cusAccTeamObj,userCustAccTeamListMap);
                stdAccountTeamToInsertList.add(Crt_Util_AccountTeammembership.updateStdAccountTeam(userAccTeamMap.get(cusAccTeamObj.Crt_User__c),maxPrivlCustAccTeamObj));
            }

        }
        deleteUpdateStdAccMap.put('Update',stdAccountTeamToInsertList);
        deleteUpdateStdAccMap.put('Delete',stdAccountTeamToDeleteList);
       
        return deleteUpdateStdAccMap;
    }

     /**
     * @description : Method is used to get list of account team memberships which are ready to propogate on Insert
     * @param : List of Account Team Memberships , Map of Account with Ids
     * @return : List<Crt_Account_Team_Membership__c  >
    */
    public static List<Crt_Account_Team_Membership__c  > getReadyToPropogateListOnInsert(List<Crt_Account_Team_Membership__c  > newList,Map<Id,Account> accDataMap){
        
        List<Id> accIdList = new List<Id>();
        List<Id> custAccTeamIdList = new List<Id>();
        List<Crt_Account_Team_Membership__c> readyToPropogateList           = new List<Crt_Account_Team_Membership__c  >();
        List<Crt_Account_Team_Membership__c> upsertCustAccountTeamList      = new List<Crt_Account_Team_Membership__c  >();
        for(Crt_Account_Team_Membership__c   cusAccTeamObj : newList){
            
            Boolean isAccTypeCore                                           = STDACCTEAMRECORDTYPE_CORE.equals(Crt_Util_AccountTeammembership.CUSTOM_ACCOUNT_TEAM_RECORD_TYPE.get(cusAccTeamObj.RecordTypeId).DeveloperName);
            Boolean isValidityCurrent                                       = ISVALIDFOR_CURRENT.equals(cusAccTeamObj.Crt_IsValidFor__c);
            Boolean isActive                                                = cusAccTeamObj.Crt_IsActive__c;
            Boolean isPropogated                                            = cusAccTeamObj.Crt_IsPropagatedFromChild__c;
            Boolean isParentAccountNull                                     = accDataMap.get(cusAccTeamObj.Crt_Account__c).Crt_Custom_Parent_Account__c == NUll;
            Boolean isAccountLevelL1                                        = ACCOUNT_LEVEL_L1.equals(accDataMap.get(cusAccTeamObj.Crt_Account__c).Crt_Account_Level__c);
            Boolean isCustAccTeamValid                                      = isAccTypeCore && isValidityCurrent && isActive && !isPropogated  && !isParentAccountNull && isAccountLevelL1;
             
            if(isCustAccTeamValid){
                accIdList.add(cusAccTeamObj.Crt_Account__c);  
                readyToPropogateList.add(cusAccTeamObj);
                custAccTeamIdList.add(cusAccTeamObj.Id);
            }
        }
       
        if(!readyToPropogateList.isEmpty()){
                
            upsertCustAccountTeamList = Crt_Util_AccountTeammembership.upsertPropogateCustAccTeam(readyToPropogateList,custAccTeamIdList,accDataMap);
           
        }

        return upsertCustAccountTeamList;
    }
    
    /**
    * @description :  Method is used to get list of account team memberships which are ready to propogate on Update                  
     * @param : List of Account Team Memberships , Map of Account with Ids
     * @return : List<Crt_Account_Team_Membership__c  >
    */
    public static List<Crt_Account_Team_Membership__c  > getReadyToPropogateListOnUpdate(Map<Id,Crt_Account_Team_Membership__c  > oldMapData, List<Crt_Account_Team_Membership__c  > newList,Map<Id,Account> accDataMap){
        
        List<Id> accIdList = new List<Id>();
        List<Id> custAccTeamIdList = new List<Id>();
        List<Crt_Account_Team_Membership__c> readyToPropogateList             = new List<Crt_Account_Team_Membership__c  >();
        List<Crt_Account_Team_Membership__c> upsertCustAccountTeamList        = new List<Crt_Account_Team_Membership__c  >();
        for(Crt_Account_Team_Membership__c   cusAccTeamObj : newList){
            Boolean isAccTypeCore                                             = (STDACCTEAMRECORDTYPE_CORE.equals(Crt_Util_AccountTeammembership.CUSTOM_ACCOUNT_TEAM_RECORD_TYPE.get(cusAccTeamObj.RecordTypeId).DeveloperName));
            Boolean isValidityCurrent                                         = ISVALIDFOR_CURRENT.equals(cusAccTeamObj.Crt_IsValidFor__c);
            Boolean isPRopogated                                              = cusAccTeamObj.Crt_IsPropagatedFromChild__c;
            Boolean isActive                                                  = cusAccTeamObj.Crt_IsActive__c;
            Boolean isParantCustAccTeam                                       = accDataMap.get(cusAccTeamObj.Crt_Account__c).Crt_Custom_Parent_Account__c != NUll;
            Boolean isAccLevelL1                                              = ACCOUNT_LEVEL_L1.equals(accDataMap.get(cusAccTeamObj.Crt_Account__c).Crt_Account_Level__c);
            
            Boolean isCustAccTeamValid                                        = isAccTypeCore && isValidityCurrent && !isPRopogated  && isParantCustAccTeam  && isAccLevelL1;
            
            Boolean isActiveChanged                                           = oldMapData.get(cusAccTeamObj.Id).Crt_IsActive__c != cusAccTeamObj.Crt_IsActive__c;
            Boolean isEndDateChanged                                          = oldMapData.get(cusAccTeamObj.Id).Crt_End_Date__c != cusAccTeamObj.Crt_End_Date__c;
            
            
            if(isCustAccTeamValid && (isEndDateChanged || isActiveChanged)){
                accIdList.add(cusAccTeamObj.Crt_Account__c);  
                readyToPropogateList.add(cusAccTeamObj);
                custAccTeamIdList.add(cusAccTeamObj.Id);
            }
        }  
        System.debug('readyToPropogateList--->'+readyToPropogateList);
        if(!readyToPropogateList.isEmpty()){
                
            upsertCustAccountTeamList = Crt_Util_AccountTeammembership.upsertPropogateCustAccTeam(readyToPropogateList,custAccTeamIdList,accDataMap);
            
        }
        return upsertCustAccountTeamList;
        
    }
    
     /**
    * @description :  Method is used to delete propogated custom account team records              
     * @param : List of Account Team Memberships
     * @return : List<Crt_Account_Team_Membership__c  >
    */
    public static List<Crt_Account_Team_Membership__c> deletePropogatedCustAccTeam(List<Crt_Account_Team_Membership__c> oldCustomAccTeamMemeberList){
        List<Id> accIdList                                              = new List<Id>();
        List<Id> custAccTeamIdList                                      = new List<Id>();
        List<Crt_Account_Team_Membership__c> custAccTeamToDeleteList    = new List<Crt_Account_Team_Membership__c>();
        List<Crt_Account_Team_Membership__c> readyToPropogateList       = new List<Crt_Account_Team_Membership__c>();
        for(Crt_Account_Team_Membership__c   cusAccTeamObj : oldCustomAccTeamMemeberList){
            
            Boolean isAccTeamTypeCore                                   = STDACCTEAMRECORDTYPE_CORE.equals(Crt_Util_AccountTeammembership.CUSTOM_ACCOUNT_TEAM_RECORD_TYPE.get(cusAccTeamObj.RecordTypeId).DeveloperName);
            Boolean isValidityCurrent                                   = ISVALIDFOR_CURRENT.equals(cusAccTeamObj.Crt_IsValidFor__c);
            Boolean isPropogated                                        = cusAccTeamObj.Crt_IsPropagatedFromChild__c;
            Boolean isCustAccTeamValid                                  = isAccTeamTypeCore && isValidityCurrent && !isPropogated;
            if(isCustAccTeamValid){
                custAccTeamIdList.add(cusAccTeamObj.Id);
                accIdList.add(cusAccTeamObj.Crt_Account__c);
            }
        }

        if(!custAccTeamIdList.isEmpty()){
            custAccTeamToDeleteList = Crt_Util_AccountTeammembership.getProgatedCustAccTeamToDelete(accIdList,custAccTeamIdList);    
        }
        return custAccTeamToDeleteList;
        
    }

   

    public static Set<Id> getactiveAgencyAccountIdSet(Map<Id,Crt_Account_Team_Membership__c> oldMapData ,List<Crt_Account_Team_Membership__c> newList ){
        
        Set<Id> activeAgencyAccIdSet = new Set<Id>();
        for(Crt_Account_Team_Membership__c cusAccTeamObj :  newList){    
            Boolean isActiveChanged        = oldMapData.get(cusAccTeamObj.Id).Crt_IsActive__c != cusAccTeamObj.Crt_IsActive__c;      
            Boolean isRoleAgnecy           = Crt_Helper_AccountRelationship.TEAMROLE_LIST.contains(cusAccTeamObj.Crt_Team_Role__c);
            Boolean ismanagedByNull        = cusAccTeamObj.Crt_Managed_Agency_Reseller__c == Null;
            if(isActiveChanged && cusAccTeamObj.Crt_IsActive__c && isRoleAgnecy &&  ismanagedByNull){
                activeAgencyAccIdSet.add(cusAccTeamObj.Crt_Account__c);
            }
        }

        return activeAgencyAccIdSet;
    }    
    
    public static Set<Id> getInactiveAgencyAccountIdSet(Map<Id,Crt_Account_Team_Membership__c> oldMapData ,List<Crt_Account_Team_Membership__c> newformaerList ){
        
        Set<Id> inactiveAgencyAccIdSet = new Set<Id>();
        for(Crt_Account_Team_Membership__c cusAccTeamObj :  newformaerList){          
            Boolean isActiveChanged        = oldMapData.get(cusAccTeamObj.Id).Crt_IsActive__c != cusAccTeamObj.Crt_IsActive__c;   
            Boolean isRoleAgnecy           = Crt_Helper_AccountRelationship.TEAMROLE_LIST.contains(cusAccTeamObj.Crt_Team_Role__c);
            Boolean ismanagedByNull        = cusAccTeamObj.Crt_Managed_Agency_Reseller__c == Null;
            if(isActiveChanged  && !cusAccTeamObj.Crt_IsActive__c && isRoleAgnecy &&  ismanagedByNull){
                inactiveAgencyAccIdSet.add(cusAccTeamObj.Crt_Account__c);
            }
        }

        return inactiveAgencyAccIdSet;
    }    
    
    public static  List<Crt_Account_Team_Membership__c>  getmanagedCustAccTeamList(Set<Id> inactiveAgencyAccIdList){

        LIst<Crt_Account_Team_Membership__c> custAccTeamList = [ Select Id, Crt_IsActive__c,Crt_User__c, Crt_End_Date__c,Crt_Account__c,Crt_Managed_Agency_Reseller__c From Crt_Account_Team_Membership__c Where  Crt_Managed_Agency_Reseller__c IN: inactiveAgencyAccIdList AND Crt_IsActive__c = true WITH SYSTEM_MODE];
        return custAccTeamList;   
    }

   
   /**
     * @description : Method to collect account team membership id on insert,update and delete rec with cash collector role
     * @param       : List of Account Team Membership Records, Map of old Account Team Membership Records and List of Deleted Account Team Membership Records
     * @return      : Id of legal entity Account 
    */
   public static Set<Id> getActiveAccountTeamMembershipId(List<Crt_Account_Team_Membership__c> newList, Map<Id, Crt_Account_Team_Membership__c> oldMap, List<Crt_Account_Team_Membership__c> deletedRecords) {
        Set<Id> legalEntityId = new Set<Id>();
        // Process new and updated records
        if(!newList.isEmpty()){
            for (Crt_Account_Team_Membership__c newAccTeamMembership : newList) {
                Crt_Account_Team_Membership__c oldAccTeamMembership = oldMap.get(newAccTeamMembership.Id);
                if (isRelevantMembership(oldAccTeamMembership, newAccTeamMembership)) {
                    legalEntityId.add(newAccTeamMembership.Crt_Account__c);
                }
            }
        }

        // Process deleted records
        if (!deletedRecords.isEmpty()) {
            for (Crt_Account_Team_Membership__c oldAccTeamMembership : deletedRecords) {
                if (oldAccTeamMembership.Crt_Team_Role__c == CASH_COLLECTOR_ROLE && oldAccTeamMembership.Crt_IsActive__c) {
                    legalEntityId.add(oldAccTeamMembership.Crt_Account__c);
                }
            }
        }
       
        return legalEntityId;
    }

    /**
    * @description : Method to status change and cash collector role
    * @param       :  Account Team Membership Record old, new Account Team Membership Record
    * @return      : boolean 
    */
    private static Boolean isRelevantMembership(Crt_Account_Team_Membership__c oldAccTeamMembership, Crt_Account_Team_Membership__c newAccTeamMembership){
        Boolean isNewActiveRec = (oldAccTeamMembership == null) && newAccTeamMembership.Crt_IsActive__c;
        Boolean isChangeStatus = (oldAccTeamMembership != null) && (newAccTeamMembership.Crt_IsActive__c != oldAccTeamMembership.Crt_IsActive__c);
        return (isNewActiveRec || isChangeStatus) && newAccTeamMembership.Crt_Team_Role__c == CASH_COLLECTOR_ROLE;
    }


}