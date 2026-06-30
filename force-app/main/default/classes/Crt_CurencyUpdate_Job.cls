public with sharing class Crt_CurencyUpdate_Job implements Schedulable{

    public static final String COMPONENT_NAME = 'Crt_CurencyUpdate_Job';

    public void execute(System.SchedulableContext sc){
        Id jobId = System.enqueueJob(new Crt_APIMCosmosDBCurencyUpdate_Que());
        Crt_Helper_LogManager.info('Started Curency update Job with Id ' + jobId, COMPONENT_NAME, jobId);
     }
}