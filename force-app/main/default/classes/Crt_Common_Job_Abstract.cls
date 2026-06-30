/**
 * 
 * This should be the parent class for all the batch classes in the CRT package.
 * 
 */
public abstract inherited sharing class Crt_Common_Job_Abstract implements Crt_Common_Job_Status.Crt_Common_Job_Status_Reporter {

    

    private Id taskRunId;



    public virtual Id startTaskRun(Id jobId){
        // If there is no task (the parent object to group task runs)
        Id taskId = getTaskRunId();
        if(taskId == null){
            Crt_Background_Job_Task__c task = new Crt_Background_Job_Task__c(Crt_Apex_Class_Flow__c = getApexScheduledClassName());
            taskId = insertSObject(task);
        }
        // Then create task run record to log this execution of the job
        Crt_Background_Job_Task_Run__c taskRun = new Crt_Background_Job_Task_Run__c(
            Crt_Background_Job_Task__c = taskId,
            Crt_Apex_Job_Id_Flow_Interview_ID__c = jobId,
            Crt_Job_start_date__c = System.now(),
            Crt_Job_status__c = Crt_Common_Job_Status.Status.Running.name()
        );
        this.taskRunId = insertSObject(taskRun);
        return taskRunId;
    }

    public void endTaskRun(final Crt_Common_Job_Status.Status status){
        try{
            Crt_Common_Job_Status.Status statusToSet = status;
            if(previouslyErrored()){
                statusToSet = Crt_Common_Job_Status.Status.Error;
            }
            Crt_Background_Job_Task_Run__c taskRun = new Crt_Background_Job_Task_Run__c(
                Id = taskRunId,
                Crt_Job_end_date__c = System.now(),
                Crt_Job_status__c = statusToSet.name()
            );
            updateSObject(taskRun);
        }catch(Exception e){
            Crt_Helper_LogManager.pushError(e, getApexScheduledClassName(), getCurrentTaskRunID());
        }
    }

    private Boolean previouslyErrored(){
        try{
            Crt_Background_Job_Task_Run__c lastRun = [SELECT Id, Crt_Job_status__c FROM Crt_Background_Job_Task_Run__c WHERE Id = :taskRunId ORDER BY CreatedDate DESC LIMIT 1];
            return lastRun.Crt_Job_status__c == Crt_Common_Job_Status.Status.Error.name();
        }catch(QueryException e){
            // If we can't find the task run, we assume it hasn't errored before
            return false;
        }
    }

    protected virtual void updateSObject(SObject objectToUpdate){
        update objectToUpdate;
    }


    protected virtual Id insertSObject(SObject objectToInsert){
        insert objectToInsert;
        return objectToInsert.Id;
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

    
}