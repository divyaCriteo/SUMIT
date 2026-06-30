/**
 * @description Assigns ActorId on a pending ProcessInstanceWorkitem (classic approval).
 */
public with sharing class Crt_WorkItemActorAssignService {

    public class WorkItemActorAssignException extends Exception {
    }

    public class AssignActorRequest {
        @InvocableVariable(label='Record Id' required=true)
        public Id recordId;

        @InvocableVariable(label='New Actor Id' required=true)
        public Id newActorId;

        @InvocableVariable(label='Comments')
        public String comments;
    }

    @InvocableMethod(
        label='Assign Work Item Actor'
        description='Sets ActorId on a pending ProcessInstanceWorkitem'
        category='Approval'
    )
    public static void assignActor(List<AssignActorRequest> requests) {
        if (requests == null) {
            return;
        }

        for (AssignActorRequest request : requests) {
            assignActorSingle(request);
        }
    }

    private static void assignActorSingle(AssignActorRequest request) {
        if (request == null || request.recordId == null || request.newActorId == null) {
            throw new WorkItemActorAssignException(
                'Record Id and new assignee are required.'
            );
        }

        if (!String.valueOf(request.newActorId).startsWith('005')) {
            throw new WorkItemActorAssignException('New assignee must be a user.');
        }

        List<User> users = [
            SELECT Id
            FROM User
            WHERE Id = :request.newActorId
            AND IsActive = TRUE
            LIMIT 1
        ];
        if (users.isEmpty()) {
            throw new WorkItemActorAssignException('Selected user is not active.');
        }

        List<ProcessInstanceWorkitem> workItems = [
            SELECT Id, ActorId, ProcessInstance.Status
            FROM ProcessInstanceWorkitem
            WHERE Id = :request.recordId
            LIMIT 1
        ];

        if (workItems.isEmpty()) {
            throw new WorkItemActorAssignException(
                'No approval work item found for this record.'
            );
        }

        ProcessInstanceWorkitem workItem = workItems[0];
        if (workItem.ProcessInstance.Status != 'Pending') {
            throw new WorkItemActorAssignException(
                'Only pending approval work items can be reassigned.'
            );
        }

        workItem.ActorId = request.newActorId;
        update workItem;
    }
}