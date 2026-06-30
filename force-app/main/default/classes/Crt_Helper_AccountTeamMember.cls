/**
 * @description       : Helper Class for Contact Trigger
 * @author            : Sumith(Salesforce)
 * @group             : 
 * Test Class         : Crt_Helper_AccountTeamMemberTest
 * @last modified on  : 10/03/2025
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   25-03-2025   Dinesh Kumar Voonna(Salesforce)   SF1-766
**/
public inherited sharing class Crt_Helper_AccountTeamMember {
    
    private static Map<String, Object> queryBinds;
    private static String eventTypeParam = '';
    private static JsonGenerator generator;
    public static final String TYPE_STRING = 'String';
    public static final String TYPE_NUMBER = 'Number';
    private static final String CLASS_NAME = 'Crt_Helper_AccountTeamMember';
    public static final string CONST_SALES = 'Sales';
    public static final string CONST_ACCOUNT_STRATEGIST = 'Account Strategist';
    
    public static list<AccountTeamMember> getAccountTeamMemberList(List<Id> atmIdList,String eventType) {
        List<String> typeList = new List<String>{'Direct Operations Account','Partner Operations Account','Indirect Operations Account'};
        String queryFields = 'Id, UserId, User.Email, User.Crt_Criteo_ID__c, AccountId';
        queryBinds = new Map<String,Object>{'atmIdList' => atmIdList, 'typeList' => typeList};
        eventTypeParam = eventType;
        return (list<AccountTeamMember>)getSObjectList(queryFields,'AccountTeamMember','Id=:atmIdList And Account.Type=:typeList');
    }
    
    public static Crt_User_Portfolio_Create_Event__e  createEvent(AccountTeamMember atm, Account sa) {
        String payloadCreate = preparePayloadForUserPortfolioEvent(atm,sa,'Create');
        if(!String.isBlank(payloadCreate)) {
            return new Crt_User_Portfolio_Create_Event__e (
                Crt_Payload__c  = payloadCreate
            );
        }
        return null;
    }
    
    public static Crt_User_Portfolio_Delete_Event__e  createDeleteEvent(AccountTeamMember atm, Account sa) {
        String payloadDelete = preparePayloadForUserPortfolioEvent(atm,sa,'Delete');
        if(!String.isBlank(payloadDelete)) {
            return new Crt_User_Portfolio_Delete_Event__e (
                Crt_Payload__c  = payloadDelete
            );
        }
        return null;
    }    
    public static string preparePayloadForUserPortfolioEvent(AccountTeamMember atm, Account serviceAcc,String eventType) {
        string payload = '';
        generator = Json.createGenerator(true);
        try {
            generator.writeStartObject();

            generator.writeFieldName('User');
            generator.writeStartObject();
            generator.writeStringField('EmailAddress', (String)Crt_Util_AccountTeammember.reduceNode(TYPE_STRING, atm.User?.Email));
            generator.writeEndObject();
            
            generator.writeFieldName('AccountTeamMember');
            generator.writeStartObject();
            generator.writeNumberField('CriteoID', Integer.valueOf(Crt_Util_AccountTeammember.reduceNode(TYPE_NUMBER, atm.User?.Crt_Criteo_ID__c)));
            generator.writeEndObject();
            
			generator.writeFieldName('ServiceAccount');
            generator.writeStartObject();
            generator.writeStringField('Platform', (String)Crt_Util_AccountTeammember.reduceNode(TYPE_STRING, serviceAcc.Crt_Platform__c)); 
            generator.writeStringField('PlatformID',(String)Crt_Util_AccountTeammember.reduceNode(TYPE_STRING, serviceAcc.Crt_Platform_ID__c)); 
            generator.writeEndObject();

            generator.writeEndObject();
            payload = generator.getAsString();
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,atm.Id);
        } finally {
            generator.close();
        }
        return payload;
    }

    public static list<SObject> getSObjectList(String fields, String objectName, String whereClause) {
        String strFieldsQuery = 'select ' + fields + ' from ' + objectName;
        String strWhereQuery =  whereClause != null ?  ' where '+ whereClause : '';
        String eventTypeClause = eventTypeParam != null ? eventTypeParam == 'After Delete'? ' AND IsDeleted = TRUE ALL ROWS':'' :'';
        String strFinalQuery = strFieldsQuery + strWhereQuery+eventTypeClause;

        return Database.queryWithBinds(strFinalQuery,queryBinds,AccessLevel.SYSTEM_MODE);
    }

    /*
    * @description       : Helper method to prepare account data
    * @author            : Dinesh(Salesforce)
    * Jira Number        : SF1-766
    */
    public static Account prepareAccountData(String accId, Map<String,String> roleMap) {
        final String salesEmail = roleMap.get(CONST_SALES);
        final String asEmail = roleMap.get(CONST_ACCOUNT_STRATEGIST);
        
        Account acc = new Account(Id=accId);
        if(salesEmail != null) {
            acc.Crt_SalesEmail__c = salesEmail;
        }
        if(asEmail != null) {
            acc.Crt_ASEmail__c = asEmail;
        }
        return acc;
    }
}