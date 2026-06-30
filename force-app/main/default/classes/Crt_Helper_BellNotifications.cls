public with sharing class Crt_Helper_BellNotifications {

    // Cache Custom Notification Type Ids by DeveloperName to minimize queries
    private static Map<String, Id> typeIdCache = new Map<String, Id>();

    /**
     * Send a Custom (bell) Notification to the given users.
     * - typeDeveloperName: DeveloperName of the Custom Notification Type (Setup > Notification Builder > Custom Notifications)
     * - title: The notification title (appears in the bell list)
     * - body: The notification body/message
     * - targetId: Optional record Id that the notification should deep-link to
     */
    public static void sendNotification(
        List<Id> userIds,
        String typeDeveloperName,
        String title,
        String body,
        Id targetId
    ) {
        if (userIds == null || userIds.isEmpty()) return;
        if (String.isBlank(typeDeveloperName)) return;

        Id typeId = getTypeId(typeDeveloperName);
        if (typeId == null) {
            try { Crt_Helper_LogManager.info('Unknown Custom Notification Type: ' + typeDeveloperName, 'Crt_Helper_BellNotifications', 'sendToUsers'); } catch (Exception e) {}
            return;
        }

        Set<Id> uniqueRecipients = new Set<Id>(userIds);
        Set<String> stringSet = new Set<String>( (List<String>)new List<Id>( uniqueRecipients ) );
        Messaging.CustomNotification notif = new Messaging.CustomNotification();
        notif.setNotificationTypeId(typeId);
        if (!String.isBlank(title)) notif.setTitle(title);
        if (!String.isBlank(body)) notif.setBody(body);
        if (targetId != null) notif.setTargetId(targetId);


        try {
            notif.send(stringSet);
            logSuccess(new List<Id>(uniqueRecipients), typeDeveloperName, title, body, targetId);
        } catch (Exception ex) {
            Crt_Helper_LogManager.error(ex, 'Crt_Helper_BellNotifications', 'sendNotification'); 
        }
    }

    /** Convenience overload accepting a Set of user Ids. */
    public static void sendNotification(
        Set<Id> userIds,
        String typeDeveloperName,
        String title,
        String body,
        Id targetId
    ) {
        sendNotification(userIds == null ? null : new List<Id>(userIds), typeDeveloperName, title, body, targetId);
    }

    /** Resolve CustomNotificationType Id by DeveloperName with simple cache. */
    public static Id getTypeId(String developerName) {
        if (String.isBlank(developerName)) return null;
        if (typeIdCache.containsKey(developerName)) return typeIdCache.get(developerName);

        for (CustomNotificationType t : [
            SELECT Id, DeveloperName
            FROM CustomNotificationType
            WHERE DeveloperName = :developerName
            LIMIT 1
        ]) {
            typeIdCache.put(t.DeveloperName, t.Id);
            return t.Id;
        }
        // cache miss as null to avoid repeated queries in the same tx
        typeIdCache.put(developerName, null);
        return null;
    }

    @TestVisible
    private static List<NotificationLog> successLog = new List<NotificationLog>();

    @TestVisible
    public class NotificationLog {
        public List<Id> recipients;
        public String typeDeveloperName;
        public String title;
        public String body;
        public Id targetId;
        public NotificationLog(List<Id> r, String tdn, String ti, String b, Id tid) {
            this.recipients = r;
            this.typeDeveloperName = tdn;
            this.title = ti;
            this.body = b;
            this.targetId = tid;
        }
    }

    private static void logSuccess(List<Id> recipients, String typeDeveloperName, String title, String body, Id targetId) {
        try {
            successLog.add(new NotificationLog(recipients, typeDeveloperName, title, body, targetId));
        } catch (Exception e) {
            // no-op for tests
        }
    }
}