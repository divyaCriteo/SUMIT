/*
    Class Name : Crt_Helper_AccountTeammembership
    Description : This class is used to call Util layer of Account Team membership Trigger
   
    Author : Sumit Otari
    Updated date : 27-Sept-2024
    
*/
public without sharing class Crt_Util_AccountTeammembership {
    
    public static final String ISVALIDFOR_CURRENT                                                  = 'Current';
    public static final String ISVALIDFOR_FORMER                                                   = 'Former';
    public static final String ISVALIDFOR_FUTURE                                                   = 'Future';
    public static final string STDACCTEAMRECORDTYPE_CORE                                           = 'Crt_RT_Account_Team_Core';
    public static final string STDACCTEAMRECORDTYPE_EXENDED                                        = 'Crt_RT_Account_Team_Extended';
    public static final string STDACCTEAMRECORDTYPE_SHADOW                                         = 'Crt_RT_Account_Team_Shadow';
    public static final String ACCESS_READ                                                         = 'Read';    
    public static final String SOBJECTTYPE_CUSTOM_ACCOUNT_TEAM                                     = 'Crt_Account_Team_Membership__c';
    public static final String ACCOUNT_LEVEL_L1                                                    = 'L1';
    public static final Map<String,Crt_Account_Team_And_Permissions__mdt> ACCOUNT_TEAM_PERMISSION  = getAccountTeamAndPermissions();
    public static final Map<Id,RecordType> CUSTOM_ACCOUNT_TEAM_RECORD_TYPE                         = getCustomAccountTeamRecordTypeName();
   
    
     /**
    * @description :  Method is used to get current quarter start date and end date                  
     * @param : List of Account Team Memberships , Map of Account with Ids
     * @return : Map<String,Date>
    */
    public static Map<String,Date> getCurrentQuarterStartEndDate(){
        Map<String,Date> quarterStartEndDateMap              = new Map<String,Date>();
        Date currentDate                                     = Date.today();
        Integer currentMonth                                 = currentDate.month();
        Integer currentYear                                  = currentDate.year();
        Integer quarterStartMonth                            = ((currentMonth - 1) / 3) * 3 + 1;
        Integer quarterEndMonth                              = quarterStartMonth + 2;
        Date quarterStartDate                                = Date.newInstance(currentYear, quarterStartMonth, 1);
        Date quarterEndDate                                  = Date.newInstance(currentYear, quarterEndMonth, Date.daysInMonth(currentYear, quarterEndMonth));
        quarterStartEndDateMap.put('quarterStartDate',quarterStartDate);
        quarterStartEndDateMap.put('quarterEndDate',quarterEndDate);
        return quarterStartEndDateMap;
        
    }
    
    public static void setvalidityQuarters(List<Crt_Account_Team_Membership__c> newCustomAccTeamMemeberList,Map<String,Date> quarterDateMap){
        for(Crt_Account_Team_Membership__c   cusAccTeamObj : newCustomAccTeamMemeberList){
            // cusAccTeamObj.OwnerId = cusAccTeamObj.Crt_User__c; // updated as per US -288
             
             Boolean isEndDateNotNull                        = cusAccTeamObj.Crt_End_Date__c != NULL;
             Boolean isStartDateisLTQutrEndDate              = cusAccTeamObj.Crt_Start_Date__c <= quarterDateMap.get('quarterEndDate');
             Boolean isEndDateGTQutrStartDate                = cusAccTeamObj.Crt_End_Date__c > quarterDateMap.get('quarterStartDate');
             Boolean isValidForCurrent                       = (isEndDateNotNull &&  isStartDateisLTQutrEndDate && isEndDateGTQutrStartDate) ||( !isEndDateNotNull  && isStartDateisLTQutrEndDate);
 
 
             Boolean isValidForFuture = cusAccTeamObj.Crt_Start_Date__c > quarterDateMap.get('quarterEndDate');
             
             Boolean isValidForFormer = cusAccTeamObj.Crt_End_Date__c < quarterDateMap.get('quarterStartDate');
             
             if(isValidForFormer){
                 cusAccTeamObj.Crt_IsValidFor__c            = ISVALIDFOR_FORMER;
             }
             if(isValidForCurrent){
                 cusAccTeamObj.Crt_IsValidFor__c            = ISVALIDFOR_CURRENT;
             }
 
             if(isValidForFuture){
                 cusAccTeamObj.Crt_IsValidFor__c            = ISVALIDFOR_FUTURE;
             }
 
             Boolean isStartDateLTEToday                    = cusAccTeamObj.Crt_Start_Date__c <= Date.today();
             Boolean isEndDateGTToday                       = Date.today() < cusAccTeamObj.Crt_End_Date__c;
             Boolean isActivestatus                         = (isEndDateNotNull  && isStartDateLTEToday && isEndDateGTToday) || (!isEndDateNotNull  && isStartDateLTEToday);            
            
             if(isActivestatus){
                 cusAccTeamObj.Crt_IsActive__c              = true;
             }else{
                 cusAccTeamObj.Crt_IsActive__c              = false;
             }
             
         }
    }

    /**
    * @description :  Method is used create  AccountTeamMember record               
     * @param : Custom account team record
     * @return : Standard Account Team Memeber
    */
    public static AccountTeamMember insertStdAccountTeam(Crt_Account_Team_Membership__c   custAccTeamObj){

        AccountTeamMember stdAccTeamObj = new AccountTeamMember();
        if(custAccTeamObj.Crt_IsPropagatedFromChild__c){
            stdAccTeamObj.accountId                       = custAccTeamObj.Crt_Account__c;
            stdAccTeamObj.userId                          = custAccTeamObj.Crt_User__c;
            stdAccTeamObj.AccountAccessLevel              = ACCESS_READ;
            stdAccTeamObj.ContactAccessLevel              = ACCESS_READ;
            stdAccTeamObj.OpportunityAccessLevel          = ACCESS_READ;
            stdAccTeamObj.CaseAccessLevel                 = ACCESS_READ;
            stdAccTeamObj.Crt_Record_Type__c              = CUSTOM_ACCOUNT_TEAM_RECORD_TYPE.get(custAccTeamObj.RecordTypeId).DeveloperName;
            stdAccTeamObj.TeamMemberRole                  = custAccTeamObj.Crt_Team_Role__c;
        }else{
            stdAccTeamObj.accountId                       = custAccTeamObj.Crt_Account__c;
            stdAccTeamObj.userId                          = custAccTeamObj.Crt_User__c;
            stdAccTeamObj.AccountAccessLevel              = ACCOUNT_TEAM_PERMISSION.get(custAccTeamObj.Crt_Team_Role__c).Crt_AccountAccessLevel__c;
            stdAccTeamObj.ContactAccessLevel              = ACCOUNT_TEAM_PERMISSION.get(custAccTeamObj.Crt_Team_Role__c).Crt_ContactAccessLevel__c;
            stdAccTeamObj.OpportunityAccessLevel          = ACCOUNT_TEAM_PERMISSION.get(custAccTeamObj.Crt_Team_Role__c).Crt_OpportunityAccessLevel__c;
            stdAccTeamObj.CaseAccessLevel                 = ACCOUNT_TEAM_PERMISSION.get(custAccTeamObj.Crt_Team_Role__c).Crt_CaseAccessLevel__c;
            stdAccTeamObj.Crt_Record_Type__c              = CUSTOM_ACCOUNT_TEAM_RECORD_TYPE.get(custAccTeamObj.RecordTypeId).DeveloperName;
            stdAccTeamObj.TeamMemberRole                  = custAccTeamObj.Crt_Team_Role__c;
        }
        

        return stdAccTeamObj;
    }

    /**
    * @description :  Method is used get map of Accuontteam User map to update AccountTeammember record if it is already present in the account team
     * @param : List of Account Id
     * @return : Map<Id,Map<Id,AccountTeamMember>>
    */
    public static Map<Id,Map<Id,AccountTeamMember>> getStdAccountTeamUserMap(List<Id> accountIdList){
        Map<Id,Map<Id,AccountTeamMember>> accountTeamUserMap = new Map<Id,Map<Id,AccountTeamMember>>();
        for(AccountTeamMember accTeamUserObj : [Select id,
                                                    AccountId,
                                                    TeamMemberRole,
                                                    UserId,
                                                    Crt_Record_Type__c,
                                                    AccountAccessLevel,
                                                    CaseAccessLevel,
                                                    ContactAccessLevel,
                                                    OpportunityAccessLevel 
                                                from 
                                                    AccountTeamMember 
                                                where AccountId IN :accountIdList WITH SYSTEM_MODE]){

            Map<Id,AccountTeamMember> userAccTeamMap = accountTeamUserMap.get(accTeamUserObj.AccountId) == NULL ? new Map<Id,AccountTeamMember>() : accountTeamUserMap.get(accTeamUserObj.AccountId);
            userAccTeamMap.put(accTeamUserObj.UserId,accTeamUserObj);
            accountTeamUserMap.put(accTeamUserObj.AccountId,userAccTeamMap);
            

        }
        
        return accountTeamUserMap;
    }

    /**
    * @description :  Method is used create  AccountTeamMember record to udpate           
     * @param : Custom account team record
     * @return : Standard Account Team Memeber, Custom account Team memeber 
    */
    public static AccountTeamMember updateStdAccountTeam(AccountTeamMember stdAccTeamObj,Crt_Account_Team_Membership__c   custAccTeamObj){
        if(stdAccTeamObj == null || custAccTeamObj == null){
            return null;
        }
        AccountTeamMember updatedStdAccTeamObj = new AccountTeamMember();
        
        if(custAccTeamObj.Crt_IsPropagatedFromChild__c){
            updatedStdAccTeamObj.TeamMemberRole                     = custAccTeamObj.Crt_Team_Role__c;
           updatedStdAccTeamObj.Id                                  = stdAccTeamObj.Id; 
           updatedStdAccTeamObj.AccountAccessLevel                  = ACCESS_READ;
           updatedStdAccTeamObj.ContactAccessLevel                  = ACCESS_READ;
           updatedStdAccTeamObj.OpportunityAccessLevel              = ACCESS_READ;
           updatedStdAccTeamObj.CaseAccessLevel                     = ACCESS_READ;
           updatedStdAccTeamObj.Crt_Record_Type__c                  = CUSTOM_ACCOUNT_TEAM_RECORD_TYPE.get(custAccTeamObj.RecordTypeId).DeveloperName;
        }else{
            updatedStdAccTeamObj.TeamMemberRole                     = custAccTeamObj.Crt_Team_Role__c;
            updatedStdAccTeamObj.Id                                 = stdAccTeamObj.Id;
            updatedStdAccTeamObj.AccountAccessLevel                 = ACCOUNT_TEAM_PERMISSION.get(custAccTeamObj.Crt_Team_Role__c).Crt_AccountAccessLevel__c;
            updatedStdAccTeamObj.ContactAccessLevel                 = ACCOUNT_TEAM_PERMISSION.get(custAccTeamObj.Crt_Team_Role__c).Crt_ContactAccessLevel__c;
            updatedStdAccTeamObj.OpportunityAccessLevel             = ACCOUNT_TEAM_PERMISSION.get(custAccTeamObj.Crt_Team_Role__c).Crt_OpportunityAccessLevel__c;
            updatedStdAccTeamObj.CaseAccessLevel                    = ACCOUNT_TEAM_PERMISSION.get(custAccTeamObj.Crt_Team_Role__c).Crt_CaseAccessLevel__c;
            updatedStdAccTeamObj.Crt_Record_Type__c                 = CUSTOM_ACCOUNT_TEAM_RECORD_TYPE.get(custAccTeamObj.RecordTypeId).DeveloperName;
        }
        

        return updatedStdAccTeamObj;
    }

    /**
    * @description :  Method is used get all custom account team membership record with is valid for CUrrect and isActive is true       
     * @param : List of Account ID , String isvalidForCurrent
     * @return : Standard Account Team Memeber, Custom account Team memeber 
    */
    public static Map<Id,Map<Id,List<Crt_Account_Team_Membership__c>>> getAllCurrentCustomAccountTeam(List<Id> currentContextAccIdList,String isvalidForCurrent){
        Map<Id,Map<Id,List<Crt_Account_Team_Membership__c  >>> currentAccUserCustAccTeamListMap = new Map<Id,Map<Id,List<Crt_Account_Team_Membership__c   >>>();
        for(Crt_Account_Team_Membership__c   custAccTeamObj : [Select Id, 
                                                                    Name,
                                                                    RecordType.DeveloperName,
                                                                    Crt_IsPropagatedFromChild__c,
                                                                    Crt_Account__c,
                                                                    Crt_IsValidFor__c,
                                                                    Crt_Start_Date__c,
                                                                    Crt_End_Date__c,Crt_Team_Role__c,Crt_User__c
                                                            FROM 
                                                                Crt_Account_Team_Membership__c   
                                                            Where   
                                                                Crt_IsValidFor__c =: isvalidForCurrent 
                                                                AND  Crt_Account__c IN: currentContextAccIdList 
                                                                AND Crt_IsActive__c = TRUE WITH SYSTEM_MODE]){
           
            Map<Id,List<Crt_Account_Team_Membership__c  >> userAccTeamListMap = currentAccUserCustAccTeamListMap.get(custAccTeamObj.Crt_Account__c) == Null ? New Map<Id,List<Crt_Account_Team_Membership__c  >>() : currentAccUserCustAccTeamListMap.get(custAccTeamObj.Crt_Account__c);
            List<Crt_Account_Team_Membership__c  > custAccList                = userAccTeamListMap.get(custAccTeamObj.Crt_User__c) == Null ? New List<Crt_Account_Team_Membership__c  >() : userAccTeamListMap.get(custAccTeamObj.Crt_User__c);
            custAccList.add(custAccTeamObj);
            userAccTeamListMap.put(custAccTeamObj.Crt_User__c,custAccList);
            currentAccUserCustAccTeamListMap.put(custAccTeamObj.Crt_Account__c,userAccTeamListMap);

        }
        return   currentAccUserCustAccTeamListMap;
    }

     /**
    * @description :  Method is used to calculate Max Privilages from between standard account team memebership, custom account team membership     
     * @param : standard account team memebership, custom account team membership
     * @return : Standard Account Team Memeber, Custom account Team memeber 
    */
    public static Crt_Account_Team_Membership__c   getMaxPrivilageCustAccTeam(AccountTeamMember stdAccTeamObj, Crt_Account_Team_Membership__c   cusAccTeamObj){
        Boolean isStdAccTeamPrivLTCustAccTeam              = ACCOUNT_TEAM_PERMISSION.get(stdAccTeamObj.TeamMemberRole).Crt_Privilege__c < ACCOUNT_TEAM_PERMISSION.get(cusAccTeamObj.Crt_Team_Role__c).Crt_Privilege__c;
        if(isStdAccTeamPrivLTCustAccTeam){
            return cusAccTeamObj; 
        }
        // If user is present and new role Privilege than existing one is same as existing one Privilege 
        Boolean isStdAccTeamPrivETCustAccTeam              = ACCOUNT_TEAM_PERMISSION.get(stdAccTeamObj.TeamMemberRole).Crt_Privilege__c == ACCOUNT_TEAM_PERMISSION.get(cusAccTeamObj.Crt_Team_Role__c).Crt_Privilege__c;
        Boolean isCustAccTeamCore                          = (STDACCTEAMRECORDTYPE_CORE.equals(CUSTOM_ACCOUNT_TEAM_RECORD_TYPE.get(cusAccTeamObj.RecordTypeId).DeveloperName));
        Boolean isStdAccTeamCore                           = STDACCTEAMRECORDTYPE_CORE.equals(stdAccTeamObj.Crt_Record_Type__c);
        
        if(isStdAccTeamPrivETCustAccTeam && isCustAccTeamCore && !isStdAccTeamCore){
        
            return  cusAccTeamObj;

        }

        // If user is present and new role Privilege than existing one is same as existing one Privilege  AND Std Account team record type is Non Core and and cust Record type is core
        Boolean isPrivilageEuqal                          = ACCOUNT_TEAM_PERMISSION.get(stdAccTeamObj.TeamMemberRole).Crt_Privilege__c == ACCOUNT_TEAM_PERMISSION.get(cusAccTeamObj.Crt_Team_Role__c).Crt_Privilege__c;
        Boolean isCustAccTeamExtended                     = STDACCTEAMRECORDTYPE_EXENDED.equals(CUSTOM_ACCOUNT_TEAM_RECORD_TYPE.get(cusAccTeamObj.RecordTypeId).DeveloperName);
        Boolean isStdAccteamShadow                        = STDACCTEAMRECORDTYPE_SHADOW.equals(stdAccTeamObj.Crt_Record_Type__c);
        if(isPrivilageEuqal && (isCustAccTeamExtended && isStdAccteamShadow )){
        
            return cusAccTeamObj;
        }
        return null;
    }

     /**
    * @description :   Method is used to calculate Max Privilages from between  custom account team membership record with is valid for CUrrect and isActive is true       
     * @param :  Custom account Team memeber, Map of User and List of Custom Account Team Memebership 
     * @return : Custom Account Team Memeber
    */
    public static Crt_Account_Team_Membership__c   getMaxPrivilageCustAccTeam(Crt_Account_Team_Membership__c   cusAccTeamObj,Map<Id,List<Crt_Account_Team_Membership__c   >> userCustAccTeamListMap){
        
                       
        List<Crt_Account_Team_Membership__c> custCurrentAccTeamList     = userCustAccTeamListMap.get(cusAccTeamObj.Crt_User__c);
        Crt_Account_Team_Membership__c   maxPrivlCustAccTeamObj         = custCurrentAccTeamList[0];
        for(Integer i = 1 ; i < custCurrentAccTeamList.size(); i++){
            
            Boolean isCustAccTeamPrivilageDifferent                     = ACCOUNT_TEAM_PERMISSION.get(maxPrivlCustAccTeamObj.Crt_Team_Role__c).Crt_Privilege__c < ACCOUNT_TEAM_PERMISSION.get(custCurrentAccTeamList[i].Crt_Team_Role__c).Crt_Privilege__c;
           
            if(isCustAccTeamPrivilageDifferent){
                 maxPrivlCustAccTeamObj                                 = custCurrentAccTeamList[i];
            }
            Boolean isCustPrivilagesEqual                               = ACCOUNT_TEAM_PERMISSION.get(maxPrivlCustAccTeamObj.Crt_Team_Role__c).Crt_Privilege__c == ACCOUNT_TEAM_PERMISSION.get(custCurrentAccTeamList[i].Crt_Team_Role__c).Crt_Privilege__c;
            Boolean isCustAccTypeCore                                   = STDACCTEAMRECORDTYPE_CORE.equals(CUSTOM_ACCOUNT_TEAM_RECORD_TYPE.get(custCurrentAccTeamList[i].RecordTypeId).DeveloperName);
            Boolean isMaxPrivCustAccTeamTypeCore                        = STDACCTEAMRECORDTYPE_CORE.equals(CUSTOM_ACCOUNT_TEAM_RECORD_TYPE.get(maxPrivlCustAccTeamObj.RecordTypeId).DeveloperName);
           
            if(isCustPrivilagesEqual && isCustAccTypeCore && !isMaxPrivCustAccTeamTypeCore){
                    maxPrivlCustAccTeamObj                              = custCurrentAccTeamList[i];
            }

            Boolean isMaxCustAccTeamPrivEqualToCustAccTeamPrv           = ACCOUNT_TEAM_PERMISSION.get(maxPrivlCustAccTeamObj.Crt_Team_Role__c).Crt_Privilege__c == ACCOUNT_TEAM_PERMISSION.get(custCurrentAccTeamList[i].Crt_Team_Role__c).Crt_Privilege__c;
            Boolean isCustAccTeamTypeExtended                           = STDACCTEAMRECORDTYPE_EXENDED.equals(CUSTOM_ACCOUNT_TEAM_RECORD_TYPE.get(custCurrentAccTeamList[i].RecordTypeId).DeveloperName);
            Boolean isMaxPrivCustAccTeamTypeShadow                      = STDACCTEAMRECORDTYPE_SHADOW.equals(CUSTOM_ACCOUNT_TEAM_RECORD_TYPE.get(maxPrivlCustAccTeamObj.RecordTypeId).DeveloperName);
            
            if(isMaxCustAccTeamPrivEqualToCustAccTeamPrv && isCustAccTeamTypeExtended && isMaxPrivCustAccTeamTypeShadow){
                    maxPrivlCustAccTeamObj                              = custCurrentAccTeamList[i];
            }
        }
        return maxPrivlCustAccTeamObj;
    }
    

     /**
    * @description :  Method is used to insert or update propofated custom account team
     * @param :   List of Custom Account Team Memeber, List of account Id, Map of account and Id
     * @return : List of Custom Account Team Memeber
    */
    public static List<Crt_Account_Team_Membership__c> upsertPropogateCustAccTeam(List<Crt_Account_Team_Membership__c> readyToPropogateList,List<Id> custAccTeamList,Map<Id,Account> accDataMap){
        
        Map<Id,Crt_Account_Team_Membership__c> proCustAccTeamMap                   = getpogatedCustAccountTeam(custAccTeamList);
        List<Crt_Account_Team_Membership__c> updatePropogatedCustAccTeamList       = new List<Crt_Account_Team_Membership__c>();
        for(Crt_Account_Team_Membership__c   proAccTeamObj :  readyToPropogateList){
           
            if(proCustAccTeamMap.containsKey(proAccTeamObj.Id)){
                updatePropogatedCustAccTeamList.add(UpdatePropogateCustAccTeam(proAccTeamObj,proCustAccTeamMap.get(proAccTeamObj.Id)));
            }else{
                updatePropogatedCustAccTeamList.add(InsertPropogatedCustAccountTeam(proAccTeamObj,accDataMap.get(proAccTeamObj.Crt_Account__c)));
            }
        }
       
        return  updatePropogatedCustAccTeamList;
       
    }

     /**
    * @description :  Method is used to delete propogated custom account team
     * @param :   List of Custom Account Id, List of parent cusotm account team
     * @return : List of Custom Account Team Memeber
    */
    public static List<Crt_Account_Team_Membership__c  > getProgatedCustAccTeamToDelete(List<Id> accIdList, List<Id> parentCustAccTeamIdList){

        List<Crt_Account_Team_Membership__c  > custAccTeamToDeleteList = [SELECT 
                                                                        Id 
                                                                    From 
                                                                        Crt_Account_Team_Membership__c   
                                                                    Where RecordType.DeveloperName =:STDACCTEAMRECORDTYPE_CORE
                                                                        AND  Crt_IsPropagatedFromChild__c = TRUE
                                                                        AND  Crt_Origin_Account__c IN:accIdList
                                                                        AND  Crt_Parent_Account_Team_Id__c IN: parentCustAccTeamIdList WITH SYSTEM_MODE];
     
        
        return custAccTeamToDeleteList;
    }

     /**
    * @description : method is used to get account team permission metadata
     * @param :  none
     * @return : Map<String,Crt_Account_Team_And_Permissions__mdt>
    */ 
    public static Map<String,Crt_Account_Team_And_Permissions__mdt> getAccountTeamAndPermissions(){
        Map<String,Crt_Account_Team_And_Permissions__mdt> accountTeamAndPermissionsMap = new Map<String,Crt_Account_Team_And_Permissions__mdt>();
        for(Crt_Account_Team_And_Permissions__mdt accountTeamAndPermissionsObj : [Select Id,
                                                                                        DeveloperName,
                                                                                        Crt_Account_Team_Role__c,
                                                                                        Crt_Privilege__c,
                                                                                        Crt_AccountAccessLevel__c,
                                                                                        Crt_ContactAccessLevel__c,
                                                                                        Crt_OpportunityAccessLevel__c,
                                                                                        Crt_CaseAccessLevel__c 
                                                                                    From 
                                                                                        Crt_Account_Team_And_Permissions__mdt WITH SYSTEM_MODE]){
            accountTeamAndPermissionsMap.put(accountTeamAndPermissionsObj.Crt_Account_Team_Role__c,accountTeamAndPermissionsObj);
        }   
        return accountTeamAndPermissionsMap;
    }

    /**
    * @description : method is used to get record type of cusstom account team 
     * @param :  none
     * @return :  Map<Id,RecordType>
    */ 
    public static Map<Id,RecordType> getCustomAccountTeamRecordTypeName(){
        Map<Id,RecordType> recordTypeMap = new Map<Id,RecordType>();
        for(RecordType recordTypeObj:[Select Id,
                                            DeveloperName 
                                        From 
                                            RecordType 
                                        Where 
                                            SobjectType =: SOBJECTTYPE_CUSTOM_ACCOUNT_TEAM WITH SYSTEM_MODE]){
            recordTypeMap.put(RecordTypeObj.Id,RecordTypeObj);
        }
        return RecordTypeMap;
    }

    
     /**
    * @description : method is used create updated propogated cusotm account team reocrd
     * @param :  parent custom account team, propogated custom account team
     * @return :  parent custom account team
    */ 
    public static Crt_Account_Team_Membership__c   updatePropogateCustAccTeam(Crt_Account_Team_Membership__c   parentCustAccTeam,Crt_Account_Team_Membership__c   propogatedCustAccTeam){
       
        
        propogatedCustAccTeam.Crt_Platfrom__c     =  parentCustAccTeam.Crt_Platfrom__c;
        propogatedCustAccTeam.Crt_End_Date__c     = parentCustAccTeam.Crt_End_Date__c;
        propogatedCustAccTeam.Crt_Start_Date__c   = parentCustAccTeam.Crt_Start_Date__c;
        propogatedCustAccTeam.Crt_IsValidFor__c   =  parentCustAccTeam.Crt_IsValidFor__c;
        propogatedCustAccTeam.Crt_IsActive__c     =  parentCustAccTeam.Crt_IsActive__c;
        return propogatedCustAccTeam;

    }

    /**
    * @description : method is used insert propogated cusotm account team reocrd
     * @param :  parent custom account team, parent account record
     * @return :  parent custom account team
    */ 
    public static Crt_Account_Team_Membership__c   insertPropogatedCustAccountTeam(Crt_Account_Team_Membership__c   parentCustAccTeam, Account parentAccount){
        
        
        
        Crt_Account_Team_Membership__c  proCustAccTeamObj     = new Crt_Account_Team_Membership__c  ();    
        proCustAccTeamObj.RecordTypeId                        = parentCustAccTeam.RecordTypeId;
        proCustAccTeamObj.Crt_Account__c                      = parentAccount.Crt_Custom_Parent_Account__c;
        proCustAccTeamObj.Crt_IsActive__c                     = parentCustAccTeam.Crt_IsActive__c;
        proCustAccTeamObj.Crt_IsPropagatedFromChild__c        = true;
        proCustAccTeamObj.Crt_User__c                         = parentCustAccTeam.Crt_User__c;
        proCustAccTeamObj.Crt_Origin_Account__c               = parentCustAccTeam.Crt_Account__c;
        proCustAccTeamObj.Crt_Parent_Account_Team__c          = parentCustAccTeam.Id;
        proCustAccTeamObj.Crt_Parent_Account_Team_Id__c       = parentCustAccTeam.Id;
        proCustAccTeamObj.Crt_Team_Role__c                    = parentCustAccTeam.Crt_Team_Role__c;
        proCustAccTeamObj.Crt_IsValidFor__c                   = parentCustAccTeam.Crt_IsValidFor__c;
        proCustAccTeamObj.Crt_Platfrom__c                     = parentCustAccTeam.Crt_Platfrom__c;
        proCustAccTeamObj.Crt_End_Date__c                     = parentCustAccTeam.Crt_End_Date__c;
        proCustAccTeamObj.Crt_Start_Date__c                   = parentCustAccTeam.Crt_Start_Date__c;
       
        return proCustAccTeamObj;
    }

    /**
    * @description : method is used get  propogated cusotm account team reocrd
     * @param :  List of parent account Id
     * @return :   Map of parent custom account team Id and propogated custom account team
    */ 
    public static Map<Id,Crt_Account_Team_Membership__c  > getpogatedCustAccountTeam(List<Id> custAccTeamList){
        Map<Id,Crt_Account_Team_Membership__c  > proCustAccTeamMap = new Map<Id,Crt_Account_Team_Membership__c  >();
        
       
        for(Crt_Account_Team_Membership__c   parentCustAccTeamObj :[Select Id,
                                                                Name,
                                                                Crt_Account__c,
                                                                Crt_End_Date__c,
                                                                Crt_IsActive__c,
                                                                Crt_IsPropagatedFromChild__c,
                                                                Crt_Managed_Agency_Reseller__c,
                                                                Crt_User__c,
                                                                Crt_Origin_Account__c,
                                                                Crt_Parent_Account_Team__c, 
                                                                Crt_Platfrom__c,
                                                                Crt_Start_Date__c,
                                                                Crt_Team_Role__c,
                                                                Crt_IsValidFor__c 
                                                            from 
                                                                Crt_Account_Team_Membership__c   
                                                            where 
                                                            Crt_Parent_Account_Team__c IN:custAccTeamList WITH SYSTEM_MODE]){
            
            proCustAccTeamMap.put(parentCustAccTeamObj.Crt_Parent_Account_Team__c,parentCustAccTeamObj);
        }

        return proCustAccTeamMap;
    }

    
    
}