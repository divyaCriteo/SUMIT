/**
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
* Class Name      : Crt_MonthlyExpiringContractScheduler
* Author          : Ayushman Mishra
* Created Date    : Mar 27, 2026
* Last Modified By: Ayushman Mishra
* Last Modified On: Mar 27, 2026
* Description     : Scheduler class for Crt_MonthlyExpiringContractReminderBatch.
*                   Executes the batch job monthly on Sundays at 12:00 AM.
*  
* Change History  :
*  Date          │   Author       │   Change
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*  Mar 27, 2026  │ Ayushman Mishra │ Initial version
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――― ―― ―― ―― ―― ―― ―― ―― ―― ――
*/
global class Crt_MonthlyExpiringContractScheduler implements Schedulable {

    public static final String COMPONENT_NAME = 'Crt_MonthlyExpiringContractScheduler';
    
    /**
     * Executes the monthly expiring contract reminder batch job.
     * This method is called by the Salesforce scheduler.
     * 
     * @param sc The SchedulableContext object containing scheduling information
     */
    global void execute(SchedulableContext sc) {
        Crt_MonthlyExpiringContractReminderBatch executeBatch = new Crt_MonthlyExpiringContractReminderBatch();
        Database.executeBatch(executeBatch, 200);
    }
}