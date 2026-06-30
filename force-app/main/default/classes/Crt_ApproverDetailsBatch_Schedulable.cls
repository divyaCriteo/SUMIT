/**
 * @description       : Schedulable to run AS User Details and FPNA User Sync batches daily at 5 AM.
 * @author            : Dipayan (LTIM)
 * @group             :
 * @last modified on  : 2026-01-15
 * @last modified by  : Dipayan
 * Notes:
 * - This class schedules the execution; actual schedule must be created once via Setup > Apex Classes > Schedule Apex
**/
public with sharing class Crt_ApproverDetailsBatch_Schedulable extends Crt_Common_Job_Abstract implements Schedulable {

    public static final String COMPONENT_NAME = 'Crt_ApproverDetailsBatch_Schedulable';

    public void execute(SchedulableContext sc) {
        try{
            startTaskRun(sc.getTriggerId());
            Crt_Helper_LogManager.pushInfo('Starting execution of Crt_AS_User_Details_Batch and Crt_FPNAUserSyncBatch from schedulable class', COMPONENT_NAME, getCurrentTaskRunID());
            Crt_AS_User_Details_Batch batch= new Crt_AS_User_Details_Batch();
            Database.executeBatch(batch);
            Crt_FPNAUserSyncBatch fpnaBatch=New Crt_FPNAUserSyncBatch();
            Database.executeBatch(fpnaBatch);
        }
        catch(Exception ex){
            Crt_Helper_LogManager.pushError(ex, COMPONENT_NAME ,getCurrentTaskRunID());
            endTaskRun(Crt_Common_Job_Status.Status.Error);
        }
        finally{
            Crt_Helper_LogManager.flush();
        }
    }

    public static String daily5AmCron() {
        return '0 0 5 * * ?';
    }

    public override String getApexScheduledClassName() {
        return COMPONENT_NAME;
    }
    

}