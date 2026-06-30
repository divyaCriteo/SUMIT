public with sharing class Crt_WorkdaySupervisoryOrgUpdate_Que extends Crt_Common_Job_Abstract implements Database.AllowsCallouts ,Queueable {

    private static final Integer SUPERVISORY_ORG_NAME_FIELD_LENGHT = 80; 

    

    private static final String ROUND_BRACKETS_REGEX = '\\(.*?\\)';
    public void execute(QueueableContext context) {
        try{
            startTaskRun(context.getJobId());
            startRetrieveRemoteAndUpdateLocalProcess();
            endTaskRun(Crt_Common_Job_Status.Status.Finished);
        }
        catch(Exception e){
            Crt_Helper_LogManager.pushError(e, getApexScheduledClassName(), getCurrentTaskRunID());
            endTaskRun(Crt_Common_Job_Status.Status.Error);
        }
        finally{
            Crt_Helper_LogManager.flush();
        }
    }

    private void startRetrieveRemoteAndUpdateLocalProcess(){
        // First retrieve the Supervisory Orgs from remote system
        List<DaapWorkdaySupervisoryOrgsWrapper> supervisoryOrgsToUpdate = retrieveListOfOrgsFromDaap();
        if(Crt_Helper_CommonUtils.isEmptyList(supervisoryOrgsToUpdate)){
            Crt_Helper_LogManager.pushInfo('The DaaP system returned an empty list, hence not updating the system', getApexScheduledClassName(), getCurrentTaskRunID());    
            return;
        }
        Set<String> superVOrgsToUpdateCreate = computeSuperVOrgsToUpdateCreate(supervisoryOrgsToUpdate);
        Crt_Helper_LogManager.pushDebug('The DaaP system returned these supervisory Org Ids to create / update in the system: [' + superVOrgsToUpdateCreate + ']', getApexScheduledClassName(), getCurrentTaskRunID());
        
        // Get Already in Database supervisory orgs to update
        List<Crt_Supervisory_Org__c> supervOrgsToUpdate = [
            SELECT
                Id,
                Crt_Supervisory_Org_ID__c,
                Crt_Superior_Supervisory_Org_ID__c,
                Crt_Supervisory_Org_Name__c
            FROM
                Crt_Supervisory_Org__c
            WHERE
                Crt_Supervisory_Org_ID__c  IN :superVOrgsToUpdateCreate
        ];
        
        List<Crt_Supervisory_Org__c> listOfSupervToUpsertInDatabase = new List<Crt_Supervisory_Org__c>();
        Map<Id, Crt_Supervisory_Org__c> updatedSupervisoryOrgs = new Map<Id, Crt_Supervisory_Org__c>();
        Map<String,SOBject> supervOrgsToUpdateAsAMap = (Map<String,SOBject>) Crt_Helper_FieldUtils.mapListOfSOBjectToExternalIdField(supervOrgsToUpdate, 'Crt_Supervisory_Org_ID__c');
        // For each Supervisory org in Daap: Update existing or create a new one
        for(DaapWorkdaySupervisoryOrgsWrapper loopSupervisoryOrgToUpdate : supervisoryOrgsToUpdate){
            Crt_Supervisory_Org__c recordToUpsertInSalesforce = (Crt_Supervisory_Org__c) supervOrgsToUpdateAsAMap.get(loopSupervisoryOrgToUpdate.organization_unit_code);
            String cleanSupervisoryOrgName = cleanSupervisoryOrgName(loopSupervisoryOrgToUpdate.organization_name);
            
            // If not already in database, create a new one
            if(recordToUpsertInSalesforce == null){
                recordToUpsertInSalesforce = new Crt_Supervisory_Org__c();
                recordToUpsertInSalesforce.Crt_Supervisory_Org_ID__c = loopSupervisoryOrgToUpdate.organization_unit_code;
            }
            else{
                Boolean updateInDatabase = recordToUpsertInSalesforce.Crt_Superior_Supervisory_Org_ID__c != loopSupervisoryOrgToUpdate.superior_organization_code;
                updateInDatabase = updateInDatabase || recordToUpsertInSalesforce.Crt_Supervisory_Org_Name__c != cleanSupervisoryOrgName;
                if(! updateInDatabase){
                    continue;
                }
                updatedSupervisoryOrgs.put(recordToUpsertInSalesforce.Id , recordToUpsertInSalesforce);
            }
            
            recordToUpsertInSalesforce.Crt_Superior_Supervisory_Org_ID__c = loopSupervisoryOrgToUpdate.superior_organization_code;
            recordToUpsertInSalesforce.Crt_Supervisory_Org_Name__c = cleanSupervisoryOrgName(loopSupervisoryOrgToUpdate.organization_name);
            // The supervisory org is active if there is no inactive date
            recordToUpsertInSalesforce.Crt_Is_Active__c = String.isBlank(loopSupervisoryOrgToUpdate.inactive_date_id);

            listOfSupervToUpsertInDatabase.add(recordToUpsertInSalesforce);
        }
        upsert listOfSupervToUpsertInDatabase Crt_Supervisory_Org_ID__c;
        String logMessage = 'Successfully upserted ' + listOfSupervToUpsertInDatabase.size() + ' supervisory Orgs records';
        logMessage += updatedSupervisoryOrgs.size() + ' were already existing and updated';
        Crt_Helper_LogManager.pushInfo(logMessage, getApexScheduledClassName(), getCurrentTaskRunID());
        Crt_Supervisory_Org_Service.onSupervisoryOrgUpdateFrom_Scheduled_Apex(updatedSupervisoryOrgs , this);

    }

    private List<DaapWorkdaySupervisoryOrgsWrapper> retrieveListOfOrgsFromDaap(){
        DateTime latestUpdate = getSalesforceDatabaseLatestUpdateOnSupervisoryOrg();
        String daapSQLQuery = 'SELECT ';
        daapSQLQuery += '		organization_unit_code, ';
        daapSQLQuery += '		organization_name, ';
        daapSQLQuery += '		superior_organization_code, ';
        daapSQLQuery += '		inactive_date_id, ';
        daapSQLQuery += '		daap_updated_at ';
        daapSQLQuery += '	FROM ';
        daapSQLQuery += '	  daap_p.gold_people.dim_supervisory_org ';
        daapSQLQuery += '	WHERE ';
        daapSQLQuery += '	  daap_current = true ';
        
        // No latest updated date ? get all supervisory orgs except the inactives
        if(latestUpdate == null){
            daapSQLQuery += ' AND ISNULL(inactive_date_id)';
        }
        // Else, get the orgs that were updated from last date
        else{
            String latestDateAsAString = latestUpdate.format('yyyy-MM-dd');
            daapSQLQuery += ' AND daap_updated_at >= \'' + latestDateAsAString + '\'' ;
        }
        Crt_Helper_LogManager.pushDebug('Performing SQL query on DAAP: ' + daapSQLQuery , getApexScheduledClassName(), getCurrentTaskRunID());
        List<DaapWorkdaySupervisoryOrgsWrapper> toReturn = (List<DaapWorkdaySupervisoryOrgsWrapper>) Crt_Helper_DaaP.query(daapSQLQuery, List<DaapWorkdaySupervisoryOrgsWrapper>.class);
        return toReturn;
    }


    public String cleanSupervisoryOrgName(String supervisoryOrgName){
        if(supervisoryOrgName.length() <= SUPERVISORY_ORG_NAME_FIELD_LENGHT){
            return supervisoryOrgName;
        }
        Pattern p = Pattern.compile(ROUND_BRACKETS_REGEX);
        Matcher m = p.matcher(supervisoryOrgName);

        String nameWithoutBrackets = m.replaceAll('');
        
        if(nameWithoutBrackets.length() <= SUPERVISORY_ORG_NAME_FIELD_LENGHT){
            return nameWithoutBrackets;
        }
        // if it's still too long, shorten it again
        return nameWithoutBrackets.substring(0, SUPERVISORY_ORG_NAME_FIELD_LENGHT);

    }




    private DateTime getSalesforceDatabaseLatestUpdateOnSupervisoryOrg(){
        try{
            Crt_Supervisory_Org__c latestSupOrg = [
                SELECT
                LastModifiedDate
                FROM
                    Crt_Supervisory_Org__c
                ORDER BY
                    LastModifiedDate DESC
                LIMIT 1
            ];
            return latestSupOrg.LastModifiedDate;
        }
        catch(Exception e){
            return null;
        }
    }

    private Set<String>  computeSuperVOrgsToUpdateCreate(List<DaapWorkdaySupervisoryOrgsWrapper> listOfSupervOrgs){
        Set<String> setOfSupervisoryOrgsToRetrieve = new Set<String>();
        for(DaapWorkdaySupervisoryOrgsWrapper loopSupervisoryOrg : listOfSupervOrgs){
            setOfSupervisoryOrgsToRetrieve.add(loopSupervisoryOrg.organization_unit_code);
        }
        return setOfSupervisoryOrgsToRetrieve;
    }




    public class DaapWorkdaySupervisoryOrgsWrapper{
        String organization_unit_code;
        String organization_name;
        String superior_organization_code;
        String inactive_date_id;
    }


    public override String getApexScheduledClassName() {
        return Crt_PeopleOrganizationUpd_Job.COMPONENT_NAME;
    }

    protected override Id insertSObject(SObject objectToInsert) {
        if(Test.isRunningTest()){
            return null;
        }
        Id returnedId = Crt_Helper_SalesforceRestAPI.insertWithSalesforceRESTAPI(objectToInsert);
        return returnedId;
    }

    protected override void updateSObject(SObject objectToUpdate) {
        if(Test.isRunningTest()){
            return;
        }
        update objectToUpdate;
    }
}