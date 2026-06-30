public with sharing class CustomReassignController {

    @TestVisible
    private static Boolean useTestData = false;
    @TestVisible
    private static ProcessInstanceWorkitem testWorkItem;
    @TestVisible
    private static Id testLatestWorkItemId;
    @TestVisible
    private static Boolean testGroupExists = true;
    @TestVisible
    private static Integer testGroupMemberCount = 0;
    @TestVisible
    private static Boolean useRealLatestQuery = false;
    @TestVisible
    private static Boolean useRealGroupQuery = false;

    @AuraEnabled(cacheable=true)
    public static Boolean shouldDisplayComponent(String workItemId) {

        if (String.isBlank(workItemId)) {
            return false;
        }

        ProcessInstanceWorkitem currentItem = getCurrentWorkItem(workItemId);
        if (currentItem == null) {
            return false;
        }

        if (currentItem.ProcessInstance.Status != 'Pending') {
            return false;
        }

        if (
            currentItem.ProcessInstance.TargetObjectId == null ||
            !String.valueOf(currentItem.ProcessInstance.TargetObjectId)
                .startsWith('500')
        ) {
            return false;
        }

        if (
            currentItem.ActorId != null &&
            String.valueOf(currentItem.ActorId).startsWith('00G')
        ) {
            return false;
        }

        if (!isLatestWorkItem(currentItem)) {
            return false;
        }

        return isCurrentUserCreditNoteAdmin();
    }

    private static ProcessInstanceWorkitem getCurrentWorkItem(String workItemId) {
        if (Test.isRunningTest() && useTestData) {
            if (testWorkItem == null || testWorkItem.Id != workItemId) {
                return null;
            }
            return testWorkItem;
        }

        List<ProcessInstanceWorkitem> currentItems = [
            SELECT Id,
                   ActorId,
                   CreatedDate,
                   ProcessInstanceId,
                   ProcessInstance.Status,
                   ProcessInstance.TargetObjectId
            FROM ProcessInstanceWorkitem
            WHERE Id = :workItemId
            LIMIT 1
        ];

        return currentItems.isEmpty() ? null : currentItems[0];
    }

    private static Boolean isLatestWorkItem(ProcessInstanceWorkitem currentItem) {
        if (Test.isRunningTest() && useTestData && !useRealLatestQuery) {
            return testLatestWorkItemId != null &&
                testLatestWorkItemId == currentItem.Id;
        }

        List<ProcessInstanceWorkitem> latestItems = [
            SELECT Id
            FROM ProcessInstanceWorkitem
            WHERE ProcessInstanceId = :currentItem.ProcessInstanceId
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];

        return !latestItems.isEmpty() && latestItems[0].Id == currentItem.Id;
    }

    private static Boolean isCurrentUserCreditNoteAdmin() {
        if (Test.isRunningTest() && useTestData && !useRealGroupQuery) {
            if (!testGroupExists) {
                return false;
            }
            return testGroupMemberCount > 0;
        }

        List<Group> groups = [
            SELECT Id
            FROM Group
            WHERE Name = 'Credit Note Admin'
            LIMIT 1
        ];

        if (groups.isEmpty()) {
            return false;
        }

        Integer memberCount = [
            SELECT COUNT()
            FROM GroupMember
            WHERE GroupId = :groups[0].Id
            AND UserOrGroupId = :UserInfo.getUserId()
        ];

        return memberCount > 0;
    }

    @TestVisible
    private static void resetTestData() {
        useTestData = false;
        testWorkItem = null;
        testLatestWorkItemId = null;
        testGroupExists = true;
        testGroupMemberCount = 0;
        useRealLatestQuery = false;
        useRealGroupQuery = false;
    }
}