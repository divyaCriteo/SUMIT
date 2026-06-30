public without sharing class Crt_Sales_Team_Org_Upd_Job extends Crt_Common_Job_Abstract  implements Database.Batchable<SOBject>, Schedulable , Database.Stateful, Database.AllowsCallouts{
    private static final String CRITEO_DOMAIN = '@criteo.com';
    
    private static String USER_FEDERATION_ID_FIELD_API_NAME = User.FederationIdentifier.getDescribe().getSObjectField().getDescribe().getName();

    private static final String COMPONENT_NAME = 'Crt_Sales_Team_Org_Upd_Job';

    private static String DATABRICKS_STO_SQL_QUERY = '';

    private Integer ERROR_COUNT = 0;
    private Integer SUCCESS_COUNT = 0;
    static{
        // Select part
        DATABRICKS_STO_SQL_QUERY += 'SELECT ';
        DATABRICKS_STO_SQL_QUERY += convertLoginColumnToLoginAndDomain('manager_ad_login') + ' AS manager_ad_login, ';
        DATABRICKS_STO_SQL_QUERY += convertLoginColumnToLoginAndDomain('employee_ad_login') + 'AS employee_ad_login, ';
        DATABRICKS_STO_SQL_QUERY += 'so_sto_level_1_name, ';
        DATABRICKS_STO_SQL_QUERY += 'so_sto_level_2_name, ';
        DATABRICKS_STO_SQL_QUERY += 'so_sto_level_3_name, ';
        DATABRICKS_STO_SQL_QUERY += 'so_sto_level_4_name, ';
        DATABRICKS_STO_SQL_QUERY += 'so_sto_level_5_name ';
        
        // from part
        DATABRICKS_STO_SQL_QUERY += 'FROM gold_sales.v_dim_sales_team_org_employee_latest ';
    }
    
    
    public void execute(SchedulableContext context) {
		Database.executeBatch(new Crt_Sales_Team_Org_Upd_Job());

    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        startTaskRun(BC.getJobId());
        if(Test.isRunningTest()){
            Crt_Helper_LogManager.pushInfo('Starting the Sales Team Organisation (STO) update of the users from DAAP to Salesforce', COMPONENT_NAME, getCurrentTaskRunID());
        return Database.getQueryLocator(
            [SELECT
                Id,
                UserName,
                FederationIdentifier,
                Crt_STO_Level1_Desc__c,
                Crt_STO_Level2_Desc__c,
                Crt_STO_Level3_Desc__c,
                Crt_STO_Level4_Desc__c,
                Crt_STO_Level5_Desc__c
            FROM
                User
            WHERE
                FederationIdentifier != null
            ORDER BY
                UserName ASC
            LIMIT 100

            ]
        );
        }
        else{
            Crt_Helper_LogManager.pushInfo('Starting the Sales Team Organisation (STO) update of the users from DAAP to Salesforce', COMPONENT_NAME, getCurrentTaskRunID());
            return Database.getQueryLocator(
                [SELECT
                    Id,
                    UserName,
                    FederationIdentifier,
                    Crt_STO_Level1_Desc__c,
                    Crt_STO_Level2_Desc__c,
                    Crt_STO_Level3_Desc__c,
                    Crt_STO_Level4_Desc__c,
                    Crt_STO_Level5_Desc__c
                FROM
                    User
                WHERE
                    FederationIdentifier != null
                ORDER BY
                    UserName ASC

                ]
            );
        }
    }


    public void execute(Database.BatchableContext BC, List<User> usersToHandle) {
        try{
            List<User> usersProceeded = runUsersUpdate(usersToHandle);
            String log = 'Proceeded these users, check logs other to see if processing was correct: ' + usersProceeded;
            Crt_Helper_LogManager.pushDebug(log, COMPONENT_NAME, getCurrentTaskRunID());

        }catch(Exception e){
            Crt_Helper_LogManager.pushError(e, COMPONENT_NAME, getCurrentTaskRunID());
            ERROR_COUNT++;
        }
        finally{
            Crt_Helper_LogManager.flush();
        }
    }

    private List<User> runUsersUpdate(List<User> usersToHandle){
        String databricksSQLQuery = DATABRICKS_STO_SQL_QUERY;
        databricksSQLQuery += ' WHERE employee_ad_login IN ' + generateUsernamesINClauseForSQL(usersToHandle);
        Crt_Helper_LogManager.pushDebug('SQL Query used to request remote system : [' + databricksSQLQuery + ']', COMPONENT_NAME, getCurrentTaskRunID());
        List<SalesTeamOrganisationModelWrapper> stoWrapper = (List<SalesTeamOrganisationModelWrapper>) Crt_Helper_DaaP.query(databricksSQLQuery, List<SalesTeamOrganisationModelWrapper>.class);
        Map<String, SOBject> federationIdToUser = Crt_Helper_FieldUtils.mapListOfSOBjectToExternalIdField(usersToHandle,USER_FEDERATION_ID_FIELD_API_NAME);
        List<User> usersToUpdateSTOFields = new List<User>();
        for(SalesTeamOrganisationModelWrapper rowFromSTO : stoWrapper){
            User userToUpdate = (User) federationIdToUser.get(rowFromSTO.employee_ad_login);
            Boolean needUpdate = ! wrapperAndUserValuesMatch(userToUpdate , rowFromSTO);
            if(needUpdate){
                updateUserFieldsAccordingToSTOInfo(userToUpdate , rowFromSTO);
                usersToUpdateSTOFields.add(userToUpdate);
            }
        }

        Database.SaveResult[] saveResultList = Database.update(usersToUpdateSTOFields , false);
        for (Database.SaveResult loopSaveResult : saveResultList) {
            if (loopSaveResult.isSuccess()) {
                SUCCESS_COUNT++;
            }
            else {
                ERROR_COUNT++;
                Crt_Helper_LogManager.pushDataBaseError(loopSaveResult.getErrors(), COMPONENT_NAME, loopSaveResult.getId());
            }
        }

        
        return usersToUpdateSTOFields;
    }


    private String generateUsernamesINClauseForSQL(List<User> usersInDatabase){
        
        Set<String> listOfUsernamesForInClause = new Set<String>();
        for(User loopUser : usersInDatabase){
            String suroundedByQuoteDaapFormatUsername = loopUser.FederationIdentifier.remove(CRITEO_DOMAIN);
            suroundedByQuoteDaapFormatUsername = '\'' + suroundedByQuoteDaapFormatUsername + '\'';
            listOfUsernamesForInClause.add(suroundedByQuoteDaapFormatUsername);
        }
        String usernameInWhereClause = String.join(listOfUsernamesForInClause, ',');
        usernameInWhereClause = '(' + usernameInWhereClause + ')';
        return usernameInWhereClause;
    }

    private static String convertLoginColumnToLoginAndDomain(String columnName){
        return 'CONCAT(' + columnName + ',\'' + CRITEO_DOMAIN + '\') ';
    }

    private static void updateUserFieldsAccordingToSTOInfo(User userToUpdate , SalesTeamOrganisationModelWrapper dataFromSTO){
        userToUpdate.Crt_STO_Level1_Desc__c = dataFromSTO.so_sto_level_1_name;
        userToUpdate.Crt_STO_Level2_Desc__c = dataFromSTO.so_sto_level_2_name;
        userToUpdate.Crt_STO_Level3_Desc__c = dataFromSTO.so_sto_level_3_name;
        userToUpdate.Crt_STO_Level4_Desc__c = dataFromSTO.so_sto_level_4_name;
        userToUpdate.Crt_STO_Level5_Desc__c = dataFromSTO.so_sto_level_5_name;
    }

    private static Boolean wrapperAndUserValuesMatch(User userFromDatabase , SalesTeamOrganisationModelWrapper wrapper){

        Boolean level1IsDifferent = userFromDatabase.Crt_STO_Level1_Desc__c != wrapper.so_sto_level_1_name;
        Boolean level2IsDifferent = userFromDatabase.Crt_STO_Level2_Desc__c != wrapper.so_sto_level_2_name;
        Boolean level3IsDifferent = userFromDatabase.Crt_STO_Level3_Desc__c != wrapper.so_sto_level_3_name;
        Boolean level4IsDifferent = userFromDatabase.Crt_STO_Level4_Desc__c != wrapper.so_sto_level_4_name;
        Boolean level5IsDifferent = userFromDatabase.Crt_STO_Level5_Desc__c != wrapper.so_sto_level_5_name;

        Boolean atLeastOneIsDifferent = level1IsDifferent || level2IsDifferent || level3IsDifferent || level4IsDifferent || level5IsDifferent;
        return !atLeastOneIsDifferent;
    }

    public void finish(Database.BatchableContext bc) {
        String endMessage = 'The STO Process ended successfuly, with ';
        endMessage += ERROR_COUNT + ' ERRORS';
        endMessage += ' and ' + SUCCESS_COUNT + ' records updated successfuly. If you see any error count > 0, please check other error logs';
        Crt_Helper_LogManager.pushInfo(endMessage, COMPONENT_NAME, getCurrentTaskRunID());
        Crt_Helper_LogManager.flush();

        Crt_Common_Job_Status.Status status = ERROR_COUNT > 0 ? Crt_Common_Job_Status.Status.Error : Crt_Common_Job_Status.Status.Finished;
        endTaskRun(status);
    }


    public class SalesTeamOrganisationModelWrapper{
        String employee_ad_login;
        String manager_ad_login;
        String so_sto_level_1_name;
        String so_sto_level_2_name;
        String so_sto_level_3_name;
        String so_sto_level_4_name;
        String so_sto_level_5_name;
    }

    public override String getApexScheduledClassName() {
        return COMPONENT_NAME;
    }
}