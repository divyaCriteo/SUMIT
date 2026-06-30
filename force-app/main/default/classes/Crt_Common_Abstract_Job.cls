/**
 * 
 * This should be the parent class for all the batch classes in the CRT package.
 * 
 */
public abstract inherited sharing class Crt_Common_Abstract_Job implements Crt_Job_Status_Reporter{

    public static final String STATUS_RUNNING = 'Running';
    public static final String STATUS_FINISHED = 'Finished';
    public static final String STATUS_ERROR = 'Error';

    private Id taskRunId;



    public virtual Id startTaskRun(Id jobId){
        // If there is no task (the parent object to group task runs)
        Id taskId = getTaskRunId();
        if(taskId == null){
            Crt_Background_Job_Task__c task = new Crt_Background_Job_Task__c(Crt_Apex_Class_Flow__c = getApexScheduledClassName());
            createTask(task);
        }
        // Then create task run record to log this execution of the job
        Crt_Background_Job_Task_Run__c taskRun = new Crt_Background_Job_Task_Run__c(
            Crt_Background_Job_Task__c = taskId,
            Crt_Apex_Job_Id_Flow_Interview_ID__c = jobId,
            Crt_Job_start_date__c = System.now(),
            Crt_Job_status__c = STATUS_RUNNING
        );
        this.taskRunId = createTaskRun(taskRun);
        return taskRunId;
    }

    public void endTaskRun(String status){
        try{
            Crt_Background_Job_Task_Run__c taskRun = new Crt_Background_Job_Task_Run__c(
                Id = taskRunId,
                Crt_Job_end_date__c = System.now(),
                Crt_Job_status__c = status
            );
            update taskRun;
        }catch(Exception e){
            Crt_Helper_LogManager.pushError(e, getApexScheduledClassName(), getCurrentTaskRunID());
        }
    }



    protected virtual Id createTask(Crt_Background_Job_Task__c task){
        insert task;
        return task.Id;
    }

    protected virtual Id createTaskRun(Crt_Background_Job_Task_Run__c taskRun){
        insert taskRun;
        return taskRun.Id;
    }

    protected virtual Id getTaskRunId(){
        try{
            return [SELECT Id FROM Crt_Background_Job_Task__c WHERE Crt_Apex_Class_Flow__c = :getApexScheduledClassName()].Id;
        }
        catch(QueryException e){
            return null;

        }
        
    }

    public Id getCurrentTaskRunID(){
        return taskRunId;
    }

    public abstract String getApexScheduledClassName();

    public interface Crt_Job_Status_Reporter{
        void endTaskRun(String status);
    }

}