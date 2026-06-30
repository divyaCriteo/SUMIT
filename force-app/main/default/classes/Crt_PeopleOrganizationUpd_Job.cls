public class Crt_PeopleOrganizationUpd_Job implements Schedulable{
    
    public static final String COMPONENT_NAME = 'Crt_PeopleOrganizationUpd_Job';

    public void execute(SchedulableContext context) {
		Crt_WorkdaySupervisoryOrgUpdate_Que queue = new Crt_WorkdaySupervisoryOrgUpdate_Que();
        Id queueableId = System.enqueueJob(queue);
        Crt_Helper_LogManager.info('Successfuly enqueued the People Org retrieve (supervisory org)', COMPONENT_NAME, queueableId);
	}
}