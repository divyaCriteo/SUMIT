/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : Crt_SCRCleanupOnACREndDate_Batch
 * Author          : M.Ranjith Kumar
 * Description     : Remove all SCR records linked to ACRs where the End Date equals today, covering direct OA, indirect OA, agency LE and client LE
 * Change History  :
 * Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Apr 07, 2026  │ Ranjith Kumar M   │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */
global class Crt_SCRCleanupOnACREndDate_Batch extends Crt_Common_Job_Abstract implements Schedulable, Database.Batchable<SObject>, Database.Stateful {

    private static final String COMPONENT_NAME = 'Crt_SCRCleanupOnACREndDate_Batch';

    /***************************** SCHEDULE **********************************************************/
    public void execute(SchedulableContext sc) {
        try {
            Date dt = Date.today();
            Crt_SCRCleanupOnACREndDate_Batch batch = new Crt_SCRCleanupOnACREndDate_Batch(dt);
            Integer scopeSize = 50;
            Database.executeBatch(batch, scopeSize);
        } catch (Exception ex) {
            Crt_Helper_LogManager.pushError(ex,getApexScheduledClassName(),null);
        }
        finally{
            Crt_Helper_LogManager.flush();
        }
    }

    /**Normal schedule**
    * String jobNameEvening = 'Crt_SCRTerminationBatch_Daily_0530PMUTC';
    * String cronMorning = '0 30 17 * * ?';
    * System.schedule(jobNameEvening, cronMorning, new Crt_SCRCleanupOnACREndDate_Batch());
    **/
    /**Specific date schedule**
    * Date runDate = Date.today() //any date(2026-04-10 00:00:00);
    * String jobNameEvening = 'Crt_SCRTerminatioBatch_Daily_0530UTC';
    * String cronMorning = '0 18 07 * * ?'; //Time
    * System.schedule(jobNameEvening, cronMorning, new Crt_SCRCleanupOnACREndDate_Batch(runDate));
    */


    /***********************************BATCH ************************************************************/
    private Date runDate;
    private List<String> errorLogs = new List<String>();
    
    global Crt_SCRCleanupOnACREndDate_Batch() {
        this.runDate = Date.today();
    }
    
    global Crt_SCRCleanupOnACREndDate_Batch(Date inputDate) {
        this.runDate = inputDate != null ? inputDate : Date.today();
    }

    global Database.QueryLocator start(Database.BatchableContext bc) {
        startTaskRun(bc.getJobId());
        Crt_Helper_LogManager.info('Starting batch job', getApexScheduledClassName(), getCurrentTaskRunID());
        return Database.getQueryLocator([SELECT Id, AccountId, ContactId
                                        FROM AccountContactRelation
                                        WHERE Roles INCLUDES ('Bill Contact')
                                        AND EndDate = :runDate
        ]);
    }
	
    global void execute(Database.BatchableContext bc, List<AccountContactRelation> acrList) {
        
        if (acrList == null || acrList.isEmpty()) {
            return;
        }
        processSCRCleanup(acrList);
        Crt_Helper_LogManager.flush();
    }

    global void finish(Database.BatchableContext bc) {
        Crt_Common_Job_Status.Status status = !errorLogs.isEmpty() ? Crt_Common_Job_Status.Status.Error : Crt_Common_Job_Status.Status.Finished;
        endTaskRun(status);
        if (!errorLogs.isEmpty()) {
            String message = 'Errors: ' + String.join(errorLogs, ' | ');
            Crt_Helper_LogManager.pushDebug(message, getApexScheduledClassName(), getCurrentTaskRunID());
        }
        Crt_Helper_LogManager.pushInfo('Finished correctly with ' + errorLogs.size() + ' errors', getApexScheduledClassName(), getCurrentTaskRunID());
        Crt_Helper_LogManager.flush();
    }
	@TestVisible
    private void processSCRCleanup(List<AccountContactRelation> acrList) {
        try{
            // Account → Set of Contacts
            Map<Id, Set<Id>> accountToContactsMap = new Map<Id, Set<Id>>();

            for (AccountContactRelation acr : acrList) {

                if (!accountToContactsMap.containsKey(acr.AccountId)) {
                    accountToContactsMap.put(acr.AccountId, new Set<Id>());
                }
                accountToContactsMap.get(acr.AccountId).add(acr.ContactId);
            }

            // Collect all ContactIds
            Set<Id> allContactIds = new Set<Id>();
            for (Set<Id> conSet : accountToContactsMap.values()) {
                allContactIds.addAll(conSet);
            }

            // Fetch SCRs
            List<Crt_Subscription_Contact_Relationship__c> scrCandidates = [
                SELECT Id, Crt_Contact__c,
                    Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId,
                    Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c,
                    Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__c
                FROM Crt_Subscription_Contact_Relationship__c
                WHERE Crt_Subscription__r.vlocity_cmt__Status__c != 'Terminated' and Crt_Contact__c IN :allContactIds
                AND (
                    Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c IN :accountToContactsMap.keySet()
                    OR Crt_Subscription__r.Crt_Contracted_Agency__c IN :accountToContactsMap.keySet()
                    OR Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId IN :accountToContactsMap.keySet()
                    OR Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c IN :accountToContactsMap.keySet()
                )
            ];

            List<Crt_Subscription_Contact_Relationship__c> scrsToDelete = new List<Crt_Subscription_Contact_Relationship__c>();

            for (Crt_Subscription_Contact_Relationship__c scr : scrCandidates) {

                Id contactId = scr.Crt_Contact__c;
                Id clientLegal = scr.Crt_Subscription__r.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c;
                Id agency = scr.Crt_Subscription__r.Crt_Contracted_Agency__c;
                Id directOA = scr.Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId;
                Id inDirectOA = scr.Crt_Subscription__r.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c;
                

                // Validate pairing
                if ((accountToContactsMap.containsKey(clientLegal) && accountToContactsMap.get(clientLegal).contains(contactId)) ||
                    (accountToContactsMap.containsKey(agency) && accountToContactsMap.get(agency).contains(contactId)) ||
                    (accountToContactsMap.containsKey(directOA) && accountToContactsMap.get(directOA).contains(contactId)) ||
                    (accountToContactsMap.containsKey(inDirectOA) && accountToContactsMap.get(inDirectOA).contains(contactId))) 
                    {
                    scrsToDelete.add(scr);
                }
            }

            // Delete matching SCRs
            if (!scrsToDelete.isEmpty()) {
                Database.DeleteResult[] results = Database.delete(scrsToDelete, false);
                processDeleteResults(results, 'Crt_Subscription_Contact_Relationship__c');
            }
        }catch (Exception ex){
            errorLogs.add('Error: ' + ex.getMessage());
            Crt_Helper_LogManager.pushError(ex,getApexScheduledClassName(),getCurrentTaskRunID());
        }
    }
	
    private void processDeleteResults(Database.DeleteResult[] drList, String objectName){
        for (Database.DeleteResult dr : drList) {
            if (!dr.isSuccess()) {
                Crt_Helper_LogManager.pushDataBaseError(dr.getErrors(),getApexScheduledClassName(),getCurrentTaskRunID());
                for (Database.Error e : dr.getErrors()) {
                    errorLogs.add('Delete error ' + objectName + ' ' + dr.getId() + ': ' + e.getMessage());
                }
            }
        }
    }

    public override String getApexScheduledClassName() {
        return COMPONENT_NAME;
    }
}