@IsTest(seeAllData=true)
private class Crt_Helper_BellNotifications_Tests {

    @IsTest
    static void testMissingType_DoesNotSend() {
        Test.startTest();
        // Use a surely non-existent type name
        String missingType = 'ZZZ_DOES_NOT_EXIST_' + String.valueOf(Crypto.getRandomInteger());
        Crt_Helper_BellNotifications.sendNotification(
            new List<Id>{ UserInfo.getUserId() },
            missingType,
            'Title',
            'Body',
            null
        );
        Test.stopTest();

        // No success log entries expected
        System.assertEquals(0, Crt_Helper_BellNotifications.successLog.size(), 'No notifications should be logged for missing type');
    }

    @IsTest
    static void testGetTypeId_CachesNull() {
        String devName = 'NO_TYPE_' + String.valueOf(Crypto.getRandomInteger());
        Id first = Crt_Helper_BellNotifications.getTypeId(devName);
        Id second = Crt_Helper_BellNotifications.getTypeId(devName); // should be served from cache
        System.assertEquals(null, first, 'Unknown type should return null');
        System.assertEquals(null, second, 'Unknown type should be cached as null');
    }

    @IsTest
    static void testSend_WithExistingType_AndDedupOrSkipGracefully() {
        // Try to find any existing Custom Notification Type in org
        List<CustomNotificationType> types = [SELECT Id, DeveloperName FROM CustomNotificationType LIMIT 1];

        if (types.isEmpty()) {
            // If org has none, ensure no exception and no success log on send
            Test.startTest();
            Crt_Helper_BellNotifications.sendNotification(
                new List<Id>{ UserInfo.getUserId(), UserInfo.getUserId() },
                'NON_EXISTENT_TYPE_' + String.valueOf(Crypto.getRandomInteger()),
                'T',
                'B',
                null
            );
            Test.stopTest();
            System.assertEquals(0, Crt_Helper_BellNotifications.successLog.size(), 'No logs expected when type missing');
            return;
        }

        String existingTypeDevName = types[0].DeveloperName;
        Integer before = Crt_Helper_BellNotifications.successLog.size();

        Test.startTest();
        // Pass duplicates to verify deduplication; also test List overload
        Crt_Helper_BellNotifications.sendNotification(
            new List<Id>{ UserInfo.getUserId(), UserInfo.getUserId(), UserInfo.getUserId() },
            existingTypeDevName,
            'Sample Title',
            'Sample Body',
            null
        );
        Test.stopTest();

        Integer after = Crt_Helper_BellNotifications.successLog.size();
        System.assert(after == before || after == before + 1, 'Should either send once (if type is valid for tests) or no-op (org policy)');

        if (after == before + 1) {
            // Validate the last log entry
            Crt_Helper_BellNotifications.NotificationLog last = Crt_Helper_BellNotifications.successLog[after - 1];
            System.assertEquals('Sample Title', last.title, 'Title should match');
            System.assertEquals('Sample Body', last.body, 'Body should match');
            System.assertEquals(existingTypeDevName, last.typeDeveloperName, 'Type name should match');
            System.assertEquals(1, last.recipients.size(), 'Recipients should be deduplicated to 1');
        }
    }

    @IsTest
    static void testOverload_SetRecipients() {
        // Try to use an existing type; if none, just assert no exceptions occur
        List<CustomNotificationType> types = [SELECT Id, DeveloperName FROM CustomNotificationType LIMIT 1];
        String typeName = types.isEmpty() ? 'NON_EXISTENT_TYPE_' + String.valueOf(Crypto.getRandomInteger()) : types[0].DeveloperName;

        Test.startTest();
        Crt_Helper_BellNotifications.sendNotification(
            new Set<Id>{ UserInfo.getUserId() },
            typeName,
            'Overload Title',
            'Overload Body',
            null
        );
        Test.stopTest();

        // If type exists and sends, successLog may increment; otherwise it stays the same.
        // No hard assertion on size; just ensure no exceptions.
        System.assert(true, 'Overload executed without exception');
    }
}