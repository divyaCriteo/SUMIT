public with sharing class Crt_Helper_EmailNotifications {
    public static final String CONTRACT_VERSION_APPROVAL_REQUEST_TEMPLATE = 'Contract_Version_Approval_Request_Template';
    public static final String CONTRACT_VERSION_APPROVAL_ACCEPT_TEMPLATE = 'Contract_Version_Approval_Accept_Template';
    public static final String CONTRACT_VERSION_APPROVAL_REJECT_TEMPLATE = 'Contract_Version_Approval_Reject_Template';
    public static final String CONTRACT_VERSION_APPROVAL_RECALL_TEMPLATE = 'Contract_Version_Approval_Recall_Template';
    public static final String CONTRACT_VERSION_APPROVAL_REASSIGN_TEMPLATE = 'Contract_Version_Approval_Reassign_Template';

    private static final OrgWideEmailAddress OWEA_NO_REPLY = [
        SELECT Id, Address
        FROM OrgWideEmailAddress
        WHERE Address = 'no_reply@criteo.com'
        LIMIT 1
    ];

    public static Map<String, EmailTemplate> getContractVersionApprovalEmailTemplates() {
        List<String> apiNames = new List<String>{
            CONTRACT_VERSION_APPROVAL_REQUEST_TEMPLATE,
            CONTRACT_VERSION_APPROVAL_ACCEPT_TEMPLATE,
            CONTRACT_VERSION_APPROVAL_REJECT_TEMPLATE,
            CONTRACT_VERSION_APPROVAL_RECALL_TEMPLATE,
            CONTRACT_VERSION_APPROVAL_REASSIGN_TEMPLATE
        };

        Map<String, EmailTemplate> mapTemplates = new Map<String, EmailTemplate>();
        for (EmailTemplate t : [
            SELECT Id, DeveloperName, Subject, Body
            FROM EmailTemplate
            WHERE DeveloperName IN :apiNames
        ]) {
            mapTemplates.put(t.DeveloperName, t);
        }
        return mapTemplates;
    }

    public static Map<Id, List<Id>> getUserIdsForGroups(Set<Id> groupIds) {
        Map<Id, List<Id>> result = new Map<Id, List<Id>>();

        if (groupIds.isEmpty()) return result;
        for (GroupMember gm : [
            SELECT GroupId, UserOrGroupId
            FROM GroupMember
            WHERE GroupId IN :groupIds
        ]) {
            if (!result.containsKey(gm.GroupId)) {
                result.put(gm.GroupId, new List<Id>());
            }
            if (String.valueOf(gm.UserOrGroupId).startsWith('005')) {
                result.get(gm.GroupId).add(gm.UserOrGroupId);
            }
        }
        return result;
    }

    public static String mergeTemplateBody(String body, Map<String, String> mergeFields) {
        if (String.isBlank(body) || mergeFields == null || mergeFields.isEmpty()) {
            return body;
        }
        String result = body;
        for (String key : mergeFields.keySet()) {
            String mergeValue = '';
            if(mergeFields.get(key) != null) {
                mergeValue = mergeFields.get(key);
            }
            result = result.replace(key, mergeValue);
        }
        return result;
    }

    public static void sendSingleEmail(
        List<Id> userIds,
        String subject,
        String emailBody,
        String whatId
    ) {
        if (userIds == null || userIds.isEmpty()) {
            return;
        }

        Map<Id, User> usersMap = new Map<Id, User>([
            SELECT Id, Email
            FROM User
            WHERE Id IN :userIds
        ]);

        List<String> emails = new List<String>();
        for (Id uid : userIds) {
            if (usersMap.containsKey(uid) && !String.isBlank(usersMap.get(uid).Email)) {
                emails.add(usersMap.get(uid).Email);
            }
        }
        if (emails.isEmpty()) return;

        Messaging.SingleEmailMessage msg = new Messaging.SingleEmailMessage();
        msg.setToAddresses(emails);
        msg.setSubject(subject);
        msg.setHtmlBody(emailBody);
        msg.setOrgWideEmailAddressId(OWEA_NO_REPLY.Id);
        if( whatId != null && whatId != ''){
            msg.setWhatId(whatId);
        }
        try {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[]{ msg });
            emailLog.add(new EmailLogEntry(userIds, subject, emailBody));
        } catch (Exception ex) {
            Crt_Helper_LogManager.error(ex, 'Crt_Helper_EmailNotifications', 'sendSingleEmail');
        }
    }

    @TestVisible
    public static List<EmailLogEntry> emailLog = new List<EmailLogEntry>();

    public class EmailLogEntry {
        public List<Id> recipients;
        public String subject;
        public String emailBody;
        public EmailLogEntry(List<Id> r, String s, String b) {
            recipients = r; subject = s; emailBody = b;
        }
    }
}