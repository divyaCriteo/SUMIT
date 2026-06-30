/**
* @description       : Service Class for AccountContactRelation Trigger
* @author            : Divyanshi Sharma(Salesforce)
* @group             : 
* @created on        : 03-13-2025
**/
public inherited sharing class Crt_Helper_Subscription {
    
    private static Map<String, Object> queryBinds;
    private static final String CLASS_NAME = 'Crt_Helper_Subscription';
    private static List<String> validRoles = new List<String>(Label.Crt_Account_team_member_for_R_D_Platform_role.split(';'));
    
    public static list<AccountTeamMember> getAccountTeamMemberList(List<Id> opAccIdList) {
        String queryFields = 'Id, User.Email, User.Crt_Criteo_ID__c, AccountId';
        queryBinds = new Map<String,Object>{'opAccIdList' => opAccIdList,'validRoles' => validRoles};
            return (list<AccountTeamMember>)getSObjectList(queryFields,'AccountTeamMember','AccountId=:opAccIdList and TeamMemberRole IN:validRoles');
    }
    
    public static Set<AccountContactRelation > getACRList(Set<String> accIdList) {
        String billContactRole = 'Bill Contact';
        String queryFields = 'Id, AccountId, Account.RecordTypeId, ContactId, Roles, IsActive, EndDate';
        queryBinds = new Map<String,Object>{'accIdList' => accIdList, 'billContactRole' => billContactRole};
            return new Set<AccountContactRelation>((list<AccountContactRelation>)getSObjectList(queryFields,'AccountContactRelation','AccountId IN:accIdList And Roles INCLUDES (:billContactRole)'));
    }

    public static Set<AccountContactRelation > getACRListByAccRT(Set<Id> accIdList, Set<Id> recordTypIds) {
        String billContactRole = 'Bill Contact';
        String queryFields = 'Id, AccountId, Account.RecordTypeId, ContactId, Roles, IsActive, EndDate';
        queryBinds = new Map<String,Object>{
                'accIdList' => accIdList,
                'billContactRole' => billContactRole,
                'recordTypIds' => recordTypIds
        };
        return new Set<AccountContactRelation>((list<AccountContactRelation>)
                getSObjectList(
                        queryFields,
                        'AccountContactRelation',
                        'AccountId IN:accIdList ' +
                                'And Roles INCLUDES (:billContactRole)' +
                                'AND Contact.vlocity_cmt__Status__c = \'Active\' ' +
                                'AND Account.RecordTypeId IN:recordTypIds'
                )
        );
    }
    
    public static list<SObject> getSObjectList(String fields, String objectName, String whereClause) {
        String strFieldsQuery = 'select ' + fields + ' from ' + objectName;
        String strWhereQuery =  whereClause != null ?  ' where '+ whereClause : '';
        String strFinalQuery = strFieldsQuery + strWhereQuery;
        
        return Database.queryWithBinds(strFinalQuery,queryBinds,AccessLevel.SYSTEM_MODE);
    }

    
}