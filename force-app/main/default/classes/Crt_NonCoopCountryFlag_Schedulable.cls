/**
 * @description Schedulable wrapper to run Crt_NonCoopCountryFlag_Batch on demand or via schedule.
 */
global without sharing class Crt_NonCoopCountryFlag_Schedulable implements Schedulable {
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new Crt_NonCoopCountryFlag_Batch(), 200);
    }
}