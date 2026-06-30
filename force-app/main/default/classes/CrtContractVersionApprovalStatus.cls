public with sharing class CrtContractVersionApprovalStatus {

    private static final String STATUS_RECALLED = 'Recalled';

    @TestVisible
    private static ApprovalDataProvider dataProvider = new ApprovalDataProvider();

    public class ApprovalStatusResponse {
        @AuraEnabled
        public Boolean showModal;
        @AuraEnabled
        public Id approvalWorkItemId;
        @AuraEnabled
        public Boolean assignedViaGroup;

        public ApprovalStatusResponse() {
            showModal = false;
            assignedViaGroup = false;
        }
    }

    @TestVisible
    private static void setDataProvider(ApprovalDataProvider provider) {
        dataProvider = (provider == null) ? new ApprovalDataProvider() : provider;
    }

    @TestVisible
    private static void resetDataProvider() {
        dataProvider = new ApprovalDataProvider();
    }

    public virtual class ApprovalDataProvider {
        public virtual Set<Id> fetchRegularGroupIds(Id userId) {
            Set<Id> result = new Set<Id>();
            if (userId == null) {
                return result;
            }

            for (GroupMember gm : [
                SELECT GroupId
                FROM GroupMember
                WHERE UserOrGroupId = :userId AND Group.Type = 'Regular'
            ]) {
                result.add(gm.GroupId);
            }
            return result;
        }

        public virtual List<ApprovalWorkItem> fetchApprovalWorkItems(
            Id contractVersionId,
            Set<Id> assigneeIds
        ) {
            if (contractVersionId == null || assigneeIds == null || assigneeIds.isEmpty()) {
                return new List<ApprovalWorkItem>();
            }

            return [
                SELECT Id, Status, CreatedDate, AssignedToId
                FROM ApprovalWorkItem
                WHERE RelatedRecordId = :contractVersionId
                AND AssignedToId IN :assigneeIds
                ORDER BY CreatedDate DESC
            ];
        }
    }

    @AuraEnabled(cacheable=true)
    public static ApprovalStatusResponse getRecallStatus(Id contractVersionId) {
        ApprovalStatusResponse response = new ApprovalStatusResponse();
        if (contractVersionId == null) {
            return response;
        }

        Id currentUserId = UserInfo.getUserId();
        Set<Id> assigneeIds = new Set<Id>{ currentUserId };
        Set<Id> publicGroupIds = dataProvider.fetchRegularGroupIds(currentUserId);
        assigneeIds.addAll(publicGroupIds);

        if (assigneeIds.isEmpty()) {
            return response;
        }

        List<ApprovalWorkItem> awis = dataProvider.fetchApprovalWorkItems(contractVersionId, assigneeIds);

        if (awis.isEmpty()) {
            return response;
        }

        Map<Id, ApprovalWorkItem> latestByAssignee = new Map<Id, ApprovalWorkItem>();
        for (ApprovalWorkItem awi : awis) {
            if (!latestByAssignee.containsKey(awi.AssignedToId)) {
                latestByAssignee.put(awi.AssignedToId, awi);
            }
        }

        for (Id assigneeId : latestByAssignee.keySet()) {
            ApprovalWorkItem latest = latestByAssignee.get(assigneeId);
            if (latest != null && STATUS_RECALLED.equalsIgnoreCase(latest.Status)) {
                response.showModal = true;
                response.approvalWorkItemId = latest.Id;
                response.assignedViaGroup = publicGroupIds.contains(assigneeId);
                break;
            }
        }

        return response;
    }
}