//SF1-25510 batch to update NonCopCountry in account if metadata changes
global class Crt_AccountCountryComplianceBatch extends Crt_Common_Job_Abstract  implements Database.Batchable<SObject>, Schedulable, Database.Stateful {

    private Boolean ERRORS = false;
    private static final String COMPONENT_NAME = 'Crt_AccountCountryComplianceBatch';
    // store metadata list
  global Set<String> nonCoopCountries = new Set<String>();
    string recType='Billing Account (Legal Entity)'; 

    global Crt_AccountCountryComplianceBatch() {

        for (Crt_Non_Cooperative_Countries__mdt metaRec : [

            SELECT Country__c,DeveloperName FROM Crt_Non_Cooperative_Countries__mdt where Crt_IsActive__c=true

        ]) {
            nonCoopCountries.add(metaRec.DeveloperName.trim().toLowerCase());
        }
        system.debug('======nonCoopCountries'+ nonCoopCountries);

    }

    // Query Accounts to process

    global Database.QueryLocator start(Database.BatchableContext bc) {
        startTaskRun(bc.getJobId());
         system.debug('======nonCoopCountries'+ nonCoopCountries);
        return Database.getQueryLocator('SELECT Id,Crt_Country__c, Crt_Non_cooperative_Country__c FROM Account WHERE Crt_Country__c != null and recordtype.Name=: recType');

    }
    // Execute logic
    global void execute(Database.BatchableContext bc, List<Account> scope) {
        try{
            Crt_Helper_Account.isTriggerRunning=true;        
            List<Account> updates = new List<Account>();
            for (Account acc : scope) {
                Boolean isNonCoop = nonCoopCountries.contains(acc.Crt_Country__c.trim().toLowerCase());
                if (acc.Crt_Non_cooperative_Country__c != isNonCoop) {
                    acc.Crt_Non_cooperative_Country__c = isNonCoop;
                    updates.add(acc);
                }
            }
            if (!updates.isEmpty()) {
                update updates;
            }
            Crt_Helper_Account.isTriggerRunning=false;       
        }catch(Exception e){
            ERRORS = true;
            Crt_Helper_LogManager.pushError(e , COMPONENT_NAME, getCurrentTaskRunID());
        }
        finally{
            Crt_Helper_LogManager.flush();
        }
    }
    global void finish(Database.BatchableContext bc) {
        Crt_Common_Job_Status.Status finalStatus = ERRORS ? Crt_Common_Job_Status.Status.Error : Crt_Common_Job_Status.Status.Finished;
        Crt_Helper_LogManager.pushInfo('Finished Country compliance batch with status: ' + finalStatus, getApexScheduledClassName(), getCurrentTaskRunID());
        Crt_Helper_LogManager.flush();
        endTaskRun(finalStatus);
    }
 
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new Crt_AccountCountryComplianceBatch());
    }

    public override String getApexScheduledClassName() {
        return COMPONENT_NAME;
    }

}