/*
 * Scheduler for Crt_ContractRenewalReminderBatch
 * Job Name: CYIELD Renewal Reminder Job
*/
global class Crt_ContractRenewalReminderScheduler implements Schedulable{

    public static final String COMPONENT_NAME = 'Crt_ContractRenewalReminderScheduler';

     global void execute(SchedulableContext sc) {
        Crt_Helper_LogManager.pushInfo('Starting execution of contract renewal reminder batch', COMPONENT_NAME, null);
        try {
            Crt_ContractRenewalReminderBatch executeBatch = new Crt_ContractRenewalReminderBatch();
            Database.executeBatch(executeBatch,200);
        } catch (Exception ex) {
            Crt_Helper_LogManager.pushError(ex, COMPONENT_NAME, null);
        }
        finally{
            Crt_Helper_LogManager.flush();
        }
    }


    
}