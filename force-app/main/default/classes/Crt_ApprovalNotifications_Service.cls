public with sharing class Crt_ApprovalNotifications_Service {

    public static final String CONTRACT_VERSION = 'ContractVersion';
    public static final String STATUS_APPROVED = 'Approved';
    public static final String STATUS_REJECTED = 'Rejected';
    public static final String STATUS_RECALLED = 'Recalled';
    public static final String STATUS_INPROGRESS = 'InProgress';
    public static final String STATUS_ASSIGNED = 'Assigned';

    public static final String ACTION_REASSIGN = 'Reassign';

    public static final String NOTIFICATION_DEV_NAME = 'Approvals_Notification';
    public static final String CV_NAME_PLACEHOLDER = '{!contractVersionName}';

    public static void handleNotificationsToCVFromApprovalWorkItem(
        Map<Id, ApprovalWorkItem> newMap,
        Map<Id, ApprovalWorkItem> oldMap
    ) {
        if (newMap == null || newMap.isEmpty()) return;

        List<ApprovalWorkItem> inserted = new List<ApprovalWorkItem>();
        List<ApprovalWorkItem> rejected = new List<ApprovalWorkItem>();
        List<ApprovalWorkItem> recalled = new List<ApprovalWorkItem>();
        List<ApprovalWorkItem> reassigned = new List<ApprovalWorkItem>();

        Set<Id> groupIds = new Set<Id>();

        for (Id awiId : newMap.keySet()) {
            ApprovalWorkItem newA = newMap.get(awiId);
            ApprovalWorkItem oldA = oldMap.get(awiId);

            Boolean isInsert = (oldA == null);
            Boolean statusChanged = (!isInsert && newA.Status != oldA.Status);

            if (isInsert) {
                inserted.add(newA);
                if (String.valueOf(newA.AssignedToId).startsWith('00G')) {
                    groupIds.add(newA.AssignedToId);
                }
                continue;
            }

            if (statusChanged && newA.Status == STATUS_REJECTED) {
                rejected.add(newA);
                continue;
            }

            if (statusChanged && newA.Status == STATUS_RECALLED) {
                recalled.add(newA);
                if (String.valueOf(newA.AssignedToId).startsWith('00G')) {
                    groupIds.add(newA.AssignedToId);
                }
                continue;
            }

            if (!isInsert
                && newA.Status == STATUS_ASSIGNED
                && oldA != null
                && newA.AssignedToId != oldA.AssignedToId) {

                reassigned.add(newA);
                if (String.valueOf(newA.AssignedToId).startsWith('00G')) {
                    groupIds.add(newA.AssignedToId);
                }
                continue;
            }
        }
        if (inserted.isEmpty() && rejected.isEmpty() && recalled.isEmpty() && reassigned.isEmpty()) return;

        Map<String, EmailTemplate> templates = Crt_Helper_EmailNotifications.getContractVersionApprovalEmailTemplates();
        Map<Id, ApprovalWorkItem> fullAwi = loadFullWorkItemData(newMap.keySet());
        Map<Id, vlocity_cmt__ContractVersion__c> cvMap = loadContractVersionData(fullAwi);
        Map<Id, List<Id>> groupUsers = loadGroupUsers(groupIds);

        if (!inserted.isEmpty()) {
            processInsertedAWI(inserted, fullAwi, cvMap, templates, groupUsers);
        }
        if (!rejected.isEmpty()) {
            processRejectedAWI(rejected, fullAwi, cvMap, templates);
        }
        if (!recalled.isEmpty()) {
            processRecalledAWI(recalled, fullAwi, cvMap, templates, groupUsers);
        }
        if (!reassigned.isEmpty()) {
            processReassignedAWI(reassigned, fullAwi, cvMap, templates, groupUsers, oldMap);
        }
    }

    public static void handleNotificationsToCVFromApprovalSubmission(
        Map<Id, ApprovalSubmission> newMap,
        Map<Id, ApprovalSubmission> oldMap
    ) {
        if (newMap == null || newMap.isEmpty()) return;

        List<ApprovalSubmission> approved = new List<ApprovalSubmission>();

        for (Id sid : newMap.keySet()) {
            ApprovalSubmission newS = newMap.get(sid);
            ApprovalSubmission oldS = oldMap.get(sid);

            Boolean changed = (oldS != null && newS.Status != oldS.Status);
            if (changed && newS.Status == STATUS_APPROVED) {
                approved.add(newS);
            }
        }

        if (approved.isEmpty()) return;

        Map<String, EmailTemplate> templates = Crt_Helper_EmailNotifications.getContractVersionApprovalEmailTemplates();
        Map<Id, List<ApprovalWorkItem>> asToAwi = loadWorkItemsForSubmission(newMap.keySet());
        Map<Id, vlocity_cmt__ContractVersion__c> cvMap = loadContractVersionData(approved);
        processFinalApprovedAS(approved, asToAwi, cvMap, templates);
    }

    private static Map<Id, ApprovalWorkItem> loadFullWorkItemData(Set<Id> awiIds) {
        Map<Id, ApprovalWorkItem> fullAwi = new Map<Id, ApprovalWorkItem>();
        for (ApprovalWorkItem a : [
            SELECT Id, Status, RelatedRecordId, Name, Comments,
                   ReviewedById, ReviewedBy.Name,
                   ApprovalSubmission.SubmittedById,
                   ApprovalSubmission.SubmittedBy.Name,
                   AssignedToId, ApprovalSubmission.CreatedDate,
                   Crt_Reassign_Comment_Buffer__c
            FROM ApprovalWorkItem
            WHERE Id IN :awiIds
        ]) {
            fullAwi.put(a.Id, a);
        }
        return fullAwi;
    }

    private static Map<Id, vlocity_cmt__ContractVersion__c> loadContractVersionData(Map<Id, ApprovalWorkItem> awiMap) {
        Set<Id> cvIds = new Set<Id>();
        for (ApprovalWorkItem a : awiMap.values()) {
            cvIds.add(a.RelatedRecordId);
        }
        return loadContractVersionData(cvIds);
    }

    private static Map<Id, vlocity_cmt__ContractVersion__c> loadContractVersionData(List<ApprovalSubmission> listAS) {
        Set<Id> cvIds = new Set<Id>();
        for (ApprovalSubmission a : listAS) {
            cvIds.add(a.RelatedRecordId);
        }
        return loadContractVersionData(cvIds);
    }

    private static Map<Id, vlocity_cmt__ContractVersion__c> loadContractVersionData(Set<Id> cvIds) {
        return new Map<Id, vlocity_cmt__ContractVersion__c>(
            [SELECT Id, Name, vlocity_cmt__ContractId__c FROM vlocity_cmt__ContractVersion__c WHERE Id IN :cvIds]
        );
    }

    private static Map<Id, List<Id>> loadGroupUsers(Set<Id> groupIds) {
        if (groupIds == null || groupIds.isEmpty()) return new Map<Id, List<Id>>();
        return Crt_Helper_EmailNotifications.getUserIdsForGroups(groupIds);
    }

    private static Map<Id, List<ApprovalWorkItem>> loadWorkItemsForSubmission(Set<Id> submissionIds) {
        Map<Id, List<ApprovalWorkItem>> result = new Map<Id, List<ApprovalWorkItem>>();
        for (ApprovalWorkItem awi : [
            SELECT Id, CreatedDate, ReviewedBy.Name, ApprovalSubmissionId
            FROM ApprovalWorkItem
            WHERE ApprovalSubmissionId IN :submissionIds
        ]) {
            if (!result.containsKey(awi.ApprovalSubmissionId)) {
                result.put(awi.ApprovalSubmissionId, new List<ApprovalWorkItem>());
            }
            result.get(awi.ApprovalSubmissionId).add(awi);
        }
        return result;
    }

    private static void processInsertedAWI(
        List<ApprovalWorkItem> inserted,
        Map<Id, ApprovalWorkItem> fullAwi,
        Map<Id, vlocity_cmt__ContractVersion__c> cvMap,
        Map<String, EmailTemplate> templates,
        Map<Id, List<Id>> groupUsers
    ) {
        EmailTemplate tmpl = templates.get(Crt_Helper_EmailNotifications.CONTRACT_VERSION_APPROVAL_REQUEST_TEMPLATE);

        for (ApprovalWorkItem awi : inserted) {
            ApprovalWorkItem rich = fullAwi.get(awi.Id);
            vlocity_cmt__ContractVersion__c cv = cvMap.get(rich.RelatedRecordId);

            String cvLink = link(cv.Id, cv.Name);

            Map<String,String> mergeFields = new Map<String,String>{
                '{!vlocity_cmt__ContractVersion__c.Name}' => cvLink,
                '{!Approval_Requesting_User.Name}'       => rich.ApprovalSubmission.SubmittedBy.Name
            };

            List<Id> recipients = buildRecipients(rich.AssignedToId, groupUsers);

            String rawBody = System.Label.crt_bell_notification_approval_request_body;
            if (rich.Comments != null) {
                rawBody += '\n\n' + rich.Comments;
            }

            Crt_Helper_BellNotifications.sendNotification(
                recipients,
                NOTIFICATION_DEV_NAME,
                System.Label.crt_bell_notification_approval_request,
                rawBody.replace(CV_NAME_PLACEHOLDER, cv.Name),
                cv.Id
            );

            Crt_Helper_EmailNotifications.sendSingleEmail(
                recipients,
                tmpl.Subject,
                Crt_Helper_EmailNotifications.mergeTemplateBody(tmpl.Body, mergeFields),
                cv.Id
            );
        }
    }

    private static void processRejectedAWI(
        List<ApprovalWorkItem> rejected,
        Map<Id, ApprovalWorkItem> fullAwi,
        Map<Id, vlocity_cmt__ContractVersion__c> cvMap,
        Map<String, EmailTemplate> templates
    ) {
        EmailTemplate tmpl = templates.get(Crt_Helper_EmailNotifications.CONTRACT_VERSION_APPROVAL_REJECT_TEMPLATE);

        for (ApprovalWorkItem awi : rejected) {
            ApprovalWorkItem rich = fullAwi.get(awi.Id);
            vlocity_cmt__ContractVersion__c cv = cvMap.get(rich.RelatedRecordId);

            Map<String,String> mergeFields = new Map<String,String>{
                '{!vlocity_cmt__ContractVersion__c.Name}' => link(cv.Id, cv.Name),
                '{!ApprovalRequest.Comments}'            => rich.Comments,
                '{!ApprovalRequest.Process_Approver}'     => rich.ReviewedBy.Name
            };

            String rawBody = System.Label.crt_bell_notification_approval_rejected_body;
            if (rich.Comments != null) {
                rawBody += '\n\n' + rich.Comments;
            }

            Crt_Helper_BellNotifications.sendNotification(
                new List<Id>{ rich.ApprovalSubmission.SubmittedById },
                NOTIFICATION_DEV_NAME,
                System.Label.crt_bell_notification_approval_rejected,
                rawBody.replace(CV_NAME_PLACEHOLDER, cv.Name),
                cv.Id
            );

            Crt_Helper_EmailNotifications.sendSingleEmail(
                new List<Id>{ rich.ApprovalSubmission.SubmittedById },
                tmpl.Subject,
                Crt_Helper_EmailNotifications.mergeTemplateBody(tmpl.Body, mergeFields),
                cv.Id
            );
        }
    }

    private static void processRecalledAWI(
        List<ApprovalWorkItem> recalled,
        Map<Id, ApprovalWorkItem> fullAwi,
        Map<Id, vlocity_cmt__ContractVersion__c> cvMap,
        Map<String, EmailTemplate> templates,
        Map<Id, List<Id>> groupUsers
    ) {
        EmailTemplate tmpl = templates.get(Crt_Helper_EmailNotifications.CONTRACT_VERSION_APPROVAL_RECALL_TEMPLATE);

        for (ApprovalWorkItem awi : recalled) {
            ApprovalWorkItem rich = fullAwi.get(awi.Id);
            vlocity_cmt__ContractVersion__c cv = cvMap.get(rich.RelatedRecordId);

            Map<String,String> mergeFields = new Map<String,String>{
                '{!vlocity_cmt__ContractVersion__c.Name}' => link(cv.Id, cv.Name),
                '{!ApprovalRequest.Process_Approver}'    => rich.ReviewedBy.Name
            };

            List<Id> recipients = buildRecipients(rich.AssignedToId, groupUsers);

            Crt_Helper_BellNotifications.sendNotification(
                recipients,
                NOTIFICATION_DEV_NAME,
                System.Label.crt_bell_notification_approval_recalled,
                System.Label.crt_bell_notification_approval_recalled_body.replace(CV_NAME_PLACEHOLDER, cv.Name),
                cv.Id
            );

            // email sendout removed as for recall we only need bell notification
        }
    }

    private static void processFinalApprovedAS(
        List<ApprovalSubmission> approved,
        Map<Id, List<ApprovalWorkItem>> asToAwi,
        Map<Id, vlocity_cmt__ContractVersion__c> cvMap,
        Map<String, EmailTemplate> templates
    ) {
        EmailTemplate tmpl = templates.get(Crt_Helper_EmailNotifications.CONTRACT_VERSION_APPROVAL_ACCEPT_TEMPLATE);

        for (ApprovalSubmission asub : approved) {
            vlocity_cmt__ContractVersion__c cv = cvMap.get(asub.RelatedRecordId);

            List<ApprovalWorkItem> awis = asToAwi.get(asub.Id);
            ApprovalWorkItem latest = null;

            if (awis != null) {
                for (ApprovalWorkItem a : awis) {
                    if (latest == null || a.CreatedDate > latest.CreatedDate) latest = a;
                }
            }

            String approverName = latest != null ? latest.ReviewedBy.Name : '';

            Map<String,String> mergeFields = new Map<String,String>{
                '{!vlocity_cmt__ContractVersion__c.Name}' => link(cv.Id, cv.Name),
                '{!ApprovalRequest.Process_Approver}'     => approverName
            };

            Crt_Helper_BellNotifications.sendNotification(
                new List<Id>{ asub.SubmittedById },
                NOTIFICATION_DEV_NAME,
                System.Label.crt_bell_notification_approval_approved,
                System.Label.crt_bell_notification_approval_approved_body.replace(CV_NAME_PLACEHOLDER, cv.Name),
                cv.Id
            );

            Crt_Helper_EmailNotifications.sendSingleEmail(
                new List<Id>{ asub.SubmittedById },
                tmpl.Subject,
                Crt_Helper_EmailNotifications.mergeTemplateBody(tmpl.Body, mergeFields),
                cv.Id
            );
        }
    }

    private static void processReassignedAWI(
        List<ApprovalWorkItem> reassigned,
        Map<Id, ApprovalWorkItem> fullAwi,
        Map<Id, vlocity_cmt__ContractVersion__c> cvMap,
        Map<String, EmailTemplate> templates,
        Map<Id, List<Id>> groupUsers,
        Map<Id, ApprovalWorkItem> oldMap
    ) {
        EmailTemplate tmpl =
            templates.get(Crt_Helper_EmailNotifications.CONTRACT_VERSION_APPROVAL_REASSIGN_TEMPLATE);

        Map<Id, ReassignDetail> details =
            loadLatestReassignDetails(new Map<Id, ApprovalWorkItem>(reassigned).keySet());

        Set<Id> assigneeIds = new Set<Id>();
        for (ApprovalWorkItem a : reassigned) {
            assigneeIds.add(a.AssignedToId);
            assigneeIds.add(oldMap.get(a.Id).AssignedToId);
        }
        Map<Id, String> assigneeNames = loadAssigneeNames(assigneeIds);

        for (ApprovalWorkItem awi : reassigned) {
            ApprovalWorkItem rich = fullAwi.get(awi.Id);
            vlocity_cmt__ContractVersion__c cv = cvMap.get(rich.RelatedRecordId);
            ApprovalWorkItem oldAwi = oldMap.get(awi.Id);

            ReassignDetail det = details.get(awi.Id);

            String commentForEmail = rich.Crt_Reassign_Comment_Buffer__c;

            if (String.isBlank(commentForEmail) && det != null) {
                commentForEmail = det.comments;
            }
                
            if (commentForEmail == null) {
                commentForEmail = '';
            }

            

            Map<String,String> mergeFields = new Map<String,String>{
                '{!vlocity_cmt__ContractVersion__c.Name}' => link(cv.Id, cv.Name),
                '{!ApprovalRequest.Process_Approver}'     => assigneeNames.get(oldAwi.AssignedToId),
                '{!ApprovalRequest.Comments}'             => commentForEmail,
                '{!ApprovalRequest.New_Approver}'         => assigneeNames.get(awi.AssignedToId),
                '{!ApprovalRequest.Submission_Date}'      =>
                    rich.ApprovalSubmission != null
                        ? String.valueOf(rich.ApprovalSubmission.CreatedDate)
                        : '',
                '{!Approval_Reassigning_User.Name}'       =>
                    det != null ? det.reassignedByName : UserInfo.getName()
            };

            List<Id> recipients = buildRecipients(awi.AssignedToId, groupUsers);

            Crt_Helper_BellNotifications.sendNotification(
                new Set<Id>(recipients),
                NOTIFICATION_DEV_NAME,
                System.Label.crt_bell_notification_approval_reassigned,
                System.Label.crt_bell_notification_approval_reassigned_body.replace(CV_NAME_PLACEHOLDER, cv.Name),
                cv.Id
            );

            Crt_Helper_EmailNotifications.sendSingleEmail(
                recipients,
                tmpl.Subject,
                Crt_Helper_EmailNotifications.mergeTemplateBody(tmpl.Body, mergeFields),
                cv.Id
            );
        }
    }

    private static String link(Id recordId, String label) {
        return '<a href="' + Url.getOrgDomainUrl().toExternalForm() + '/' + recordId + '">' + label + '</a>';
    }

    private static List<Id> buildRecipients(Id assignedToId, Map<Id, List<Id>> groupUsers) {
        if (assignedToId == null) {
            return new List<Id>();
        }
        if (String.valueOf(assignedToId).startsWith('00G')) {
            List<Id> recipientsFromGroup = (groupUsers != null) ? groupUsers.get(assignedToId) : null;
            return recipientsFromGroup == null ? new List<Id>() : recipientsFromGroup;
        }
        List<Id> recipients = new List<Id>{ assignedToId };
        return recipients;
    }

    private class ReassignDetail {
        String comments;
        String reassignedByName;
        Datetime actionDate;
        ReassignDetail(String c, String byName, Datetime d) {
            comments = c; reassignedByName = byName; actionDate = d;
        }
    }

    private static Map<Id, ReassignDetail> loadLatestReassignDetails(Set<Id> awiIds) {
        Map<Id, ReassignDetail> res = new Map<Id, ReassignDetail>();
        for (ApprovalSubmissionDetail d : [
            SELECT ApprovalWorkItemId, Comments, CreatedDate, ActionPerformedBy.Name
            FROM ApprovalSubmissionDetail
            WHERE ApprovalWorkItemId IN :awiIds
            AND ActionName = :ACTION_REASSIGN
            ORDER BY CreatedDate DESC
        ]) {
            if (!res.containsKey(d.ApprovalWorkItemId)) {
                res.put(
                    d.ApprovalWorkItemId,
                    new ReassignDetail(
                        d.Comments,
                        d.ActionPerformedBy != null ? d.ActionPerformedBy.Name : '',
                        d.CreatedDate
                    )
                );
            }
        }
        return res;
    }

    private static Map<Id, String> loadAssigneeNames(Set<Id> ids) {
        Map<Id, String> res = new Map<Id, String>();
        if (ids == null || ids.isEmpty()) return res;

        for (User u : [SELECT Id, Name FROM User WHERE Id IN :ids]) {
            res.put(u.Id, u.Name);
        }
        for (Group g : [SELECT Id, Name FROM Group WHERE Id IN :ids]) {
            res.put(g.Id, g.Name);
        }
        return res;
    }
}