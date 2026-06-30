public with sharing class Crt_Helper_AccountRelationship {
    
    public static final String TEAM_ROLE_AGENCY_MANAGER                 = 'Agency Manager';
    public static final String TEAM_ROLE_AGENCY_PARTNER                 = 'Agency Partner';
    public static final List<String> TEAMROLE_LIST                      = new List<String>{TEAM_ROLE_AGENCY_MANAGER,TEAM_ROLE_AGENCY_PARTNER};
    public static final String ACCOUNT_TEAM_RECORD_TYPE_CORE            = 'Crt_RT_Account_Team_Core';
    public static final String RELATIONTYPE_MANAGED_BY                  = 'Managed by';
    public static final String RELATION_STATUS_TERMINATED               = 'Terminated';

    
    public static Map<Id,List<Crt_Account_Team_Membership__c>> checkDuplicateCustAccTeamList(Set<Id> accList){
        Map<Id,List<Crt_Account_Team_Membership__c>> toAccountCustAccTeamMap = new Map<Id,List<Crt_Account_Team_Membership__c>>();
        for(Crt_Account_Team_Membership__c custaccTeamObj :[Select  id,
                                                                    Name,
                                                                    Crt_User__c,
                                                                    Crt_Account__c,
                                                                    Crt_Account__r.RecordType.DeveloperName,
                                                                    Crt_Team_Role__c,
                                                                    RecordTypeId,
                                                                    Crt_Platfrom__c,
                                                                    Crt_IsActive__c,
                                                                    Crt_IsValidFor__c,
                                                                    Crt_Start_Date__c,
                                                                    Crt_Managed_Agency_Reseller__c
                                                            From 
                                                                Crt_Account_Team_Membership__c 
                                                            where 
                                                                Crt_Team_Role__c IN : TEAMROLE_LIST
                                                                AND
                                                                    Crt_IsActive__c = true
                                                            AND
                                                                Crt_Account__c IN: accList
                                                            AND
                                                                RecordType.DeveloperName =: ACCOUNT_TEAM_RECORD_TYPE_CORE  WITH SYSTEM_MODE]){
                List<Crt_Account_Team_Membership__c> custAccTeamList = toAccountCustAccTeamMap.get(custaccTeamObj.Crt_Account__c) != Null ? toAccountCustAccTeamMap.get(custaccTeamObj.Crt_Account__c) : new List<Crt_Account_Team_Membership__c>();
                custAccTeamList.add(custaccTeamObj);
                toAccountCustAccTeamMap.put(custaccTeamObj.Crt_Account__c,custAccTeamList);
        }

        return toAccountCustAccTeamMap;
    }

    public static Map<Id,List<Crt_Account_Relationship__c>> getAccountRelationshipList(Set<Id> accIdSet){

        Map<Id,List<Crt_Account_Relationship__c>> accountRelMap = new Map<Id,List<Crt_Account_Relationship__c>>();
        for(Crt_Account_Relationship__c accRelObj : [Select Id,
                                                            Crt_Relation_Type__c,
                                                            Crt_To_Account__c,
                                                            Crt_From_Account__c
                                                        From 
                                                            Crt_Account_Relationship__c 
                                                        Where 
                                                            Crt_To_Account__c IN : accIdSet 
                                                        AND 
                                                            Crt_Relation_Type__c =: RELATIONTYPE_MANAGED_BY
                                                        AND 
                                                            Crt_Relation_Status__c != : RELATION_STATUS_TERMINATED WITH SYSTEM_MODE] ){
            List<Crt_Account_Relationship__c>  accRelList = accountRelMap.get(accRelObj.Crt_To_Account__c) != null ? accountRelMap.get(accRelObj.Crt_To_Account__c) : new List<Crt_Account_Relationship__c>(); 
            accRelList.add(accRelObj);
            accountRelMap.put(accRelObj.Crt_To_Account__c,accRelList);                                                 
        }
        return accountRelMap;
    }
}