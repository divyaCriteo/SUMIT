public with sharing class Crt_CVApprovalWorkItemsController {

    private static final String STATUS_IN_PROGRESS = 'InProgress';
    private static final String STATUS_COMPLETED = 'Completed';
    private static final String STATUS_REJECTED = 'Rejected';
    private static final String STATUS_REMOVED = 'Removed';
    private static final String STATUS_RECALLED = 'Recalled';
    private static final String STATUS_APPROVED = 'Approved';
    private static final String USER_PREFIX = '005';
    private static final String GROUP_PREFIX = '00G';
    public static final String ADMIN_APPROVAL_PERMISSION = 'CRT_Approval_Admin';

    public class CVApprovalDTO {
        @AuraEnabled public List<Row> rows;
        @AuraEnabled public Id activeApprovalSubmissionId;
        @AuraEnabled public LabelsDTO labels;
    }

    public class LabelsDTO {
        @AuraEnabled public String approvalCondition;
        @AuraEnabled public String reviewedDate;
        @AuraEnabled public String reviewedBy;
        @AuraEnabled public String status;
        @AuraEnabled public String assignedTo;
        @AuraEnabled public String comments;
        @AuraEnabled public String objectLabel;
    }

    public class Row {
        @AuraEnabled public Id workItemId;
        @AuraEnabled public String workItemName;
        @AuraEnabled public String workItemUrl;
        @AuraEnabled public String approvalConditionName;
        @AuraEnabled public Datetime reviewedDate;
        @AuraEnabled public String reviewedByName;
        @AuraEnabled public String status;
        @AuraEnabled public String assignedToName;
        @AuraEnabled public String comments;
        @AuraEnabled public Id approvalSubmissionId;
        @AuraEnabled public Boolean isCurrent;
        @AuraEnabled public Boolean canRecall;
        @AuraEnabled public Boolean canReview;
        @AuraEnabled public Boolean canReassign;
    }

    @AuraEnabled(cacheable=true)
    public static CVApprovalDTO getApprovalWorkItems(Id contractVersionId) {
        Id currentUserId = UserInfo.getUserId();
        Boolean isAdmin = FeatureManagement.checkPermission(ADMIN_APPROVAL_PERMISSION);

        CVApprovalDTO dto = new CVApprovalDTO();
        dto.rows = new List<Row>();
        dto.labels = getLabels();
        
        List<ApprovalSubmission> submissions = loadSubmissions(contractVersionId);
        if (submissions.isEmpty()) {
            return dto;
        }

        Map<Id, ApprovalSubmission> subMap = new Map<Id, ApprovalSubmission>(submissions);
        List<ApprovalWorkItem> workItems = loadWorkItems(subMap.keySet());
        ApprovalWorkItem currentWI = findCurrentWorkItem(workItems);
        Map<Id, Set<Id>> groupMembers = loadGroupMembers(workItems);

        dto.activeApprovalSubmissionId = findActiveSubmissionId(submissions);
        dto.rows = buildRows(workItems, subMap, currentWI, groupMembers, currentUserId, isAdmin);
        return dto;
    }

    private static List<ApprovalSubmission> loadSubmissions(Id contractVersionId) {
        return [
            SELECT Id, Status, SubmittedById
            FROM ApprovalSubmission
            WHERE RelatedRecordId = :contractVersionId
            ORDER BY CreatedDate DESC
        ];
    }

    private static Id findActiveSubmissionId(List<ApprovalSubmission> submissions) {
        for (ApprovalSubmission s : submissions) {
            if (s.Status == STATUS_IN_PROGRESS) {
                return s.Id;
            }
        }
        return null;
    }

    private static List<ApprovalWorkItem> loadWorkItems(Set<Id> submissionIds) {
        return [
            SELECT Id, ApprovalSubmissionId, Name, Status, AssignedToId, ReviewedDate, ReviewedById, Comments, ApprovalConditionName
            FROM ApprovalWorkItem
            WHERE ApprovalSubmissionId IN :submissionIds
            ORDER BY CreatedDate DESC
        ];
    }

    private static ApprovalWorkItem findCurrentWorkItem(List<ApprovalWorkItem> workItems) {
        for (ApprovalWorkItem wi : workItems) {
            if (wi.Status != STATUS_COMPLETED &&
                wi.Status != STATUS_REJECTED &&
                wi.Status != STATUS_REMOVED &&
                wi.Status != STATUS_RECALLED &&
                wi.Status != STATUS_APPROVED) {
                return wi;
            }
        }
        return null;
    }

    private static Map<Id, Set<Id>> loadGroupMembers(List<ApprovalWorkItem> workItems) {
        Set<Id> groupIds = new Set<Id>();
        for (ApprovalWorkItem wi : workItems) {
            if (wi.AssignedToId != null && String.valueOf(wi.AssignedToId).startsWith(GROUP_PREFIX)) {
                groupIds.add(wi.AssignedToId);
            }
        }

        Map<Id, Set<Id>> result = new Map<Id, Set<Id>>();
        if (groupIds.isEmpty()) {
            return result;
        }

        for (GroupMember gm : [
            SELECT GroupId, UserOrGroupId
            FROM GroupMember
            WHERE GroupId IN :groupIds
        ]) {
            if (String.valueOf(gm.UserOrGroupId).startsWith(USER_PREFIX)) {
                if (!result.containsKey(gm.GroupId)) {
                    result.put(gm.GroupId, new Set<Id>());
                }
                result.get(gm.GroupId).add(gm.UserOrGroupId);
            }
        }
        return result;
    }

    private static List<Row> buildRows(
        List<ApprovalWorkItem> workItems,
        Map<Id, ApprovalSubmission> subMap,
        ApprovalWorkItem currentWI,
        Map<Id, Set<Id>> groupMembers,
        Id currentUserId,
        Boolean isAdmin
    ) {
        List<Row> rows = new List<Row>();

        for (ApprovalWorkItem wi : workItems) {
            ApprovalSubmission sub = subMap.get(wi.ApprovalSubmissionId);

            Row r = new Row();
            r.workItemId = wi.Id;
            r.workItemUrl = '/' + wi.Id;
            r.approvalSubmissionId = wi.ApprovalSubmissionId;
            r.workItemName = wi.Name;
            r.approvalConditionName = wi.ApprovalConditionName;
            r.reviewedDate = wi.ReviewedDate;
            r.reviewedByName = wi.ReviewedById != null ? getUserName(wi.ReviewedById) : '';
            r.status = wi.Status;
            r.assignedToName = getActorName(wi.AssignedToId);
            r.comments = wi.Comments;

            r.isCurrent = currentWI != null && wi.Id == currentWI.Id;

            Boolean isSubmitter = sub != null && sub.SubmittedById == currentUserId;

            Boolean isAssignee =
                wi.AssignedToId == currentUserId ||
                (groupMembers.containsKey(wi.AssignedToId) &&
                 groupMembers.get(wi.AssignedToId).contains(currentUserId));

            r.canRecall = isSubmitter || isAdmin;
            r.canReview = r.isCurrent && isAssignee;
            r.canReassign = r.isCurrent && isAssignee;

            rows.add(r);
        }

        return rows;
    }

    private static String getActorName(Id actorId) {
        if (actorId == null) return '';
        if (String.valueOf(actorId).startsWith(USER_PREFIX)) {
            return [SELECT Name FROM User WHERE Id = :actorId].Name;
        }
        if (String.valueOf(actorId).startsWith(GROUP_PREFIX)) {
            return [SELECT Name FROM Group WHERE Id = :actorId].Name;
        }
        return '';
    }

    private static String getUserName(Id userId) {
        return [SELECT Name FROM User WHERE Id = :userId].Name;
    }

    private static LabelsDTO getLabels() {
        LabelsDTO l = new LabelsDTO();

        Schema.DescribeSObjectResult d = ApprovalWorkItem.SObjectType.getDescribe();
        Map<String, Schema.SObjectField> f = d.fields.getMap();

        l.objectLabel = d.getLabel();
        l.approvalCondition = f.get('ApprovalConditionName').getDescribe().getLabel();
        l.reviewedDate      = f.get('ReviewedDate').getDescribe().getLabel();
        l.reviewedBy        = f.get('ReviewedById').getDescribe().getLabel();
        l.status            = f.get('Status').getDescribe().getLabel();
        l.assignedTo        = f.get('AssignedToId').getDescribe().getLabel();
        l.comments          = f.get('Comments').getDescribe().getLabel();

        return l;
    }
}