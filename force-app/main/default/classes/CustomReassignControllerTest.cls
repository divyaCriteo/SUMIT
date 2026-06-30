@IsTest
private class CustomReassignControllerTest {

    private static final String WORK_ITEM_ID = '04i000000000001AAA';
    private static final String PROCESS_INSTANCE_ID = '04g000000000001AAA';
    private static final String CASE_ID = '500000000000001AAA';
    private static final String USER_ID = '005000000000001AAA';
    private static final String QUEUE_ID = '00G000000000001AAA';

    @IsTest
    static void testShouldDisplayComponent_BlankWorkItemId() {
        CustomReassignController.resetTestData();

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(null);
        Test.stopTest();

        System.assertEquals(false, result, 'Blank work item id should return false');
    }

    @IsTest
    static void testShouldDisplayComponent_InvalidWorkItemId() {
        CustomReassignController.resetTestData();

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(
            '04i000000000099AAA'
        );
        Test.stopTest();

        System.assertEquals(false, result, 'Invalid work item id should return false');
    }

    @IsTest
    static void testShouldDisplayComponent_NonPendingProcess() {
        CustomReassignController.resetTestData();
        CustomReassignController.useTestData = true;
        CustomReassignController.testWorkItem = buildWorkItem(
            'Approved',
            CASE_ID,
            USER_ID
        );

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(WORK_ITEM_ID);
        Test.stopTest();

        System.assertEquals(false, result, 'Non-pending process should return false');
    }

    @IsTest
    static void testShouldDisplayComponent_NonCaseTarget() {
        CustomReassignController.resetTestData();
        configureTestWorkItem('Pending', '001000000000001AAA', USER_ID);

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(WORK_ITEM_ID);
        Test.stopTest();

        System.assertEquals(false, result, 'Non-case target should return false');
    }

    @IsTest
    static void testShouldDisplayComponent_NullTargetObject() {
        CustomReassignController.resetTestData();
        configureTestWorkItem('Pending', null, USER_ID);

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(WORK_ITEM_ID);
        Test.stopTest();

        System.assertEquals(false, result, 'Null target object should return false');
    }

    @IsTest
    static void testShouldDisplayComponent_QueueAssignedWorkItem() {
        CustomReassignController.resetTestData();
        configureTestWorkItem('Pending', CASE_ID, QUEUE_ID);

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(WORK_ITEM_ID);
        Test.stopTest();

        System.assertEquals(false, result, 'Queue-assigned work item should return false');
    }

    @IsTest
    static void testShouldDisplayComponent_NotLatestWorkItem() {
        CustomReassignController.resetTestData();
        configureTestWorkItem('Pending', CASE_ID, USER_ID);
        CustomReassignController.testLatestWorkItemId = '04i000000000002AAA';

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(WORK_ITEM_ID);
        Test.stopTest();

        System.assertEquals(false, result, 'Superseded work item should return false');
    }

    @IsTest
    static void testShouldDisplayComponent_GroupDoesNotExist() {
        CustomReassignController.resetTestData();
        configureTestWorkItem('Pending', CASE_ID, USER_ID);
        CustomReassignController.testLatestWorkItemId = WORK_ITEM_ID;
        CustomReassignController.testGroupExists = false;

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(WORK_ITEM_ID);
        Test.stopTest();

        System.assertEquals(false, result, 'Missing admin group should return false');
    }

    @IsTest
    static void testShouldDisplayComponent_UserNotInCreditNoteAdminGroup() {
        CustomReassignController.resetTestData();
        configureTestWorkItem('Pending', CASE_ID, USER_ID);
        CustomReassignController.testLatestWorkItemId = WORK_ITEM_ID;
        CustomReassignController.testGroupMemberCount = 0;

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(WORK_ITEM_ID);
        Test.stopTest();

        System.assertEquals(
            false,
            result,
            'User outside Credit Note Admin queue should return false'
        );
    }

    @IsTest
    static void testShouldDisplayComponent_AllConditionsMet() {
        CustomReassignController.resetTestData();
        configureTestWorkItem('Pending', CASE_ID, USER_ID);
        CustomReassignController.testLatestWorkItemId = WORK_ITEM_ID;
        CustomReassignController.testGroupMemberCount = 1;

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(WORK_ITEM_ID);
        Test.stopTest();

        System.assertEquals(
            true,
            result,
            'Eligible user-assigned latest work item should return true'
        );
    }

    @IsTest
    static void testShouldDisplayComponent_RealGroupMembership() {
        CustomReassignController.resetTestData();

        Group adminQueue = [
            SELECT Id
            FROM Group
            WHERE Name = 'Credit Note Admin'
            AND Type = 'Queue'
            LIMIT 1
        ];

        if ([
            SELECT COUNT()
            FROM GroupMember
            WHERE GroupId = :adminQueue.Id
            AND UserOrGroupId = :UserInfo.getUserId()
        ] == 0) {
            insert new GroupMember(
                GroupId = adminQueue.Id,
                UserOrGroupId = UserInfo.getUserId()
            );
        }

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(
            '04i000000000099AAA'
        );
        Test.stopTest();

        System.assertEquals(
            false,
            result,
            'Real group query path should execute even when work item is missing'
        );
    }

    @IsTest
    static void testShouldDisplayComponent_TestWorkItemMissing() {
        CustomReassignController.resetTestData();
        CustomReassignController.useTestData = true;

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(WORK_ITEM_ID);
        Test.stopTest();

        System.assertEquals(false, result, 'Null test work item should return false');
    }

    @IsTest
    static void testShouldDisplayComponent_TestWorkItemIdMismatch() {
        CustomReassignController.resetTestData();
        configureTestWorkItem('Pending', CASE_ID, USER_ID);

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(
            '04i000000000099AAA'
        );
        Test.stopTest();

        System.assertEquals(false, result, 'Mismatched work item id should return false');
    }

    @IsTest
    static void testShouldDisplayComponent_NullActorId() {
        CustomReassignController.resetTestData();
        configureTestWorkItem('Pending', CASE_ID, null);
        CustomReassignController.testLatestWorkItemId = WORK_ITEM_ID;
        CustomReassignController.testGroupMemberCount = 1;

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(WORK_ITEM_ID);
        Test.stopTest();

        System.assertEquals(
            true,
            result,
            'Null actor id should skip queue check and return true when other conditions pass'
        );
    }

    @IsTest
    static void testShouldDisplayComponent_RealLatestWorkItemQuery() {
        CustomReassignController.resetTestData();
        configureTestWorkItem('Pending', CASE_ID, USER_ID);
        CustomReassignController.useRealLatestQuery = true;

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(WORK_ITEM_ID);
        Test.stopTest();

        System.assertEquals(
            false,
            result,
            'Real latest-work-item query should return false when no matching records exist'
        );
    }

    @IsTest
    static void testShouldDisplayComponent_RealGroupQueryWithMembership() {
        CustomReassignController.resetTestData();
        configureTestWorkItem('Pending', CASE_ID, USER_ID);
        CustomReassignController.testLatestWorkItemId = WORK_ITEM_ID;
        CustomReassignController.useRealGroupQuery = true;

        Group adminQueue = [
            SELECT Id
            FROM Group
            WHERE Name = 'Credit Note Admin'
            AND Type = 'Queue'
            LIMIT 1
        ];

        if ([
            SELECT COUNT()
            FROM GroupMember
            WHERE GroupId = :adminQueue.Id
            AND UserOrGroupId = :UserInfo.getUserId()
        ] == 0) {
            insert new GroupMember(
                GroupId = adminQueue.Id,
                UserOrGroupId = UserInfo.getUserId()
            );
        }

        Test.startTest();
        Boolean result = CustomReassignController.shouldDisplayComponent(WORK_ITEM_ID);
        Test.stopTest();

        System.assertEquals(
            true,
            result,
            'Real group membership query should return true when user belongs to queue'
        );
    }

    @IsTest
    static void testResetTestData() {
        CustomReassignController.useTestData = true;
        CustomReassignController.testWorkItem = buildWorkItem('Pending', CASE_ID, USER_ID);
        CustomReassignController.testLatestWorkItemId = WORK_ITEM_ID;
        CustomReassignController.testGroupExists = false;
        CustomReassignController.testGroupMemberCount = 5;
        CustomReassignController.useRealLatestQuery = true;
        CustomReassignController.useRealGroupQuery = true;

        CustomReassignController.resetTestData();

        System.assertEquals(false, CustomReassignController.useTestData);
        System.assertEquals(null, CustomReassignController.testWorkItem);
        System.assertEquals(null, CustomReassignController.testLatestWorkItemId);
        System.assertEquals(true, CustomReassignController.testGroupExists);
        System.assertEquals(0, CustomReassignController.testGroupMemberCount);
        System.assertEquals(false, CustomReassignController.useRealLatestQuery);
        System.assertEquals(false, CustomReassignController.useRealGroupQuery);
    }

    private static void configureTestWorkItem(
        String processStatus,
        String targetObjectId,
        String actorId
    ) {
        CustomReassignController.useTestData = true;
        CustomReassignController.testWorkItem = buildWorkItem(
            processStatus,
            targetObjectId,
            actorId
        );
    }

    private static ProcessInstanceWorkitem buildWorkItem(
        String processStatus,
        String targetObjectId,
        String actorId
    ) {
        ProcessInstance processInstance = new ProcessInstance(
            Id = PROCESS_INSTANCE_ID,
            Status = processStatus,
            TargetObjectId = targetObjectId
        );

        return new ProcessInstanceWorkitem(
            Id = WORK_ITEM_ID,
            ActorId = actorId,
            ProcessInstanceId = PROCESS_INSTANCE_ID,
            ProcessInstance = processInstance
        );
    }
}