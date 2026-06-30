@IsTest
private class CrtContractVersionApprovalStatusTest {

    private static final String RELATED_OBJECT_NAME = 'ContractVersion';

    private static vlocity_cmt__ContractVersion__c createContractVersion() {
        Account directAcc = new Account(
            RecordTypeId = Crt_ApprovalNotifications_ServiceTest.DIRECTOPSACC_RECORDTYPEID,
            Crt_Client_Name__c = 'DirectOpAccount',
            Crt_Platform__c = 'CGrowth',
            Crt_Client_Type__c = 'Retailer',
            Crt_Client_Sub_type__c = 'Retailer',
            Crt_Campaign_Currency__c = 'INR',
            Crt_Client_Status__c = 'New',
            Crt_Client_Segment__c = 'CGrowth L',
            Website = 'www.test.com',
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'IN',
            Crt_Account_Level__c = 'L1'
        );
        insert directAcc;

        Contract contract = new Contract(Name = 'Test Contract', AccountId = directAcc.Id);
        insert contract;

        vlocity_cmt__ContractVersion__c version = new vlocity_cmt__ContractVersion__c(
            Name = 'Version 1',
            vlocity_cmt__ContractId__c = contract.Id
        );
        insert version;
        return version;
    }

    private static User createTestUser(String uniqueKey) {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User u = Crt_Test_Data_Factory.generateUser(uniqueKey + '@example.com', p.Id);
        u.Email = uniqueKey + '@example.com';
        insert u;
        return u;
    }

    private class StubDataProvider extends CrtContractVersionApprovalStatus.ApprovalDataProvider {
        public Map<Id, Set<Id>> membershipsByUser = new Map<Id, Set<Id>>();
        public List<ApprovalWorkItem> stubWorkItems = new List<ApprovalWorkItem>();

        public override Set<Id> fetchRegularGroupIds(Id userId) {
            if (membershipsByUser.containsKey(userId)) {
                return new Set<Id>(membershipsByUser.get(userId));
            }
            return new Set<Id>();
        }

        public override List<ApprovalWorkItem> fetchApprovalWorkItems(
            Id contractVersionId,
            Set<Id> assigneeIds
        ) {
            List<ApprovalWorkItem> filtered = new List<ApprovalWorkItem>();
            if (assigneeIds == null || assigneeIds.isEmpty()) {
                return filtered;
            }
            for (ApprovalWorkItem awi : stubWorkItems) {
                if (awi.RelatedRecordId == contractVersionId && assigneeIds.contains(awi.AssignedToId)) {
                    filtered.add(awi);
                }
            }
            return filtered;
        }
    }

    private static void cleanup() {
        CrtContractVersionApprovalStatus.resetDataProvider();
    }

    private static void registerMembership(StubDataProvider provider, Id userId, Id groupId) {
        if (!provider.membershipsByUser.containsKey(userId)) {
            provider.membershipsByUser.put(userId, new Set<Id>());
        }
        provider.membershipsByUser.get(userId).add(groupId);
    }

    private static Id fakeAwiId(Integer sequence) {
        String padded = String.valueOf(sequence);
        while (padded.length() < 12) {
            padded = '0' + padded;
        }
        return Id.valueOf('04h' + padded);
    }

    private static ApprovalWorkItem buildWorkItem(
        Id awiId,
        Id cvId,
        Id assigneeId,
        String status
    ) {
        ApprovalWorkItem awi = new ApprovalWorkItem();
        awi.Id = awiId;
        awi.RelatedRecordId = cvId;
        awi.RelatedRecordObjectName = RELATED_OBJECT_NAME;
        awi.AssignedToId = assigneeId;
        awi.Status = status;
        return awi;
    }

    @IsTest
    static void testModalShownForLatestUserRecall() {
        vlocity_cmt__ContractVersion__c cv = createContractVersion();
        User approver = createTestUser('recall-user');

        System.runAs(approver) {
            StubDataProvider provider = new StubDataProvider();
            ApprovalWorkItem recalled = buildWorkItem(
                fakeAwiId(1),
                cv.Id,
                approver.Id,
                Crt_ApprovalNotifications_Service.STATUS_RECALLED
            );
            ApprovalWorkItem olderAssignment = buildWorkItem(
                fakeAwiId(2),
                cv.Id,
                approver.Id,
                Crt_ApprovalNotifications_Service.STATUS_ASSIGNED
            );
            provider.stubWorkItems.addAll(new List<ApprovalWorkItem>{ recalled, olderAssignment });
            CrtContractVersionApprovalStatus.setDataProvider(provider);

            Test.startTest();
            CrtContractVersionApprovalStatus.ApprovalStatusResponse response =
                CrtContractVersionApprovalStatus.getRecallStatus(cv.Id);
            Test.stopTest();

            System.assertEquals(true, response.showModal, 'Modal should display for recalled assignment.');
            System.assertEquals(recalled.Id, response.approvalWorkItemId, 'Response should include latest AWI id.');
            System.assertEquals(false, response.assignedViaGroup, 'Assignment should be direct to user.');
        }
    }

    @IsTest
    static void testModalNotShownWhenNewerAssignmentExists() {
        vlocity_cmt__ContractVersion__c cv = createContractVersion();
        User approver = createTestUser('fresh-user');

        System.runAs(approver) {
            StubDataProvider provider = new StubDataProvider();
            ApprovalWorkItem fresherAssignment = buildWorkItem(
                fakeAwiId(3),
                cv.Id,
                approver.Id,
                Crt_ApprovalNotifications_Service.STATUS_ASSIGNED
            );
            ApprovalWorkItem olderRecall = buildWorkItem(
                fakeAwiId(4),
                cv.Id,
                approver.Id,
                Crt_ApprovalNotifications_Service.STATUS_RECALLED
            );
            provider.stubWorkItems.addAll(new List<ApprovalWorkItem>{ fresherAssignment, olderRecall });
            CrtContractVersionApprovalStatus.setDataProvider(provider);

            Test.startTest();
            CrtContractVersionApprovalStatus.ApprovalStatusResponse response =
                CrtContractVersionApprovalStatus.getRecallStatus(cv.Id);
            Test.stopTest();

            System.assertEquals(false, response.showModal, 'Modal should not display when a fresher assignment exists.');
            System.assertEquals(null, response.approvalWorkItemId, 'No AWI id expected when modal is hidden.');
        }
    }

    @IsTest
    static void testModalShownForGroupRecall() {
        vlocity_cmt__ContractVersion__c cv = createContractVersion();
        User approver = createTestUser('group-user');
        Group publicGroup = new Group(
            Name = 'Recall Approvers',
            DeveloperName = 'Recall_Approvers',
            Type = 'Regular'
        );
        insert publicGroup;
        System.runAs(approver) {
            StubDataProvider provider = new StubDataProvider();
            registerMembership(provider, approver.Id, publicGroup.Id);
            ApprovalWorkItem recalled = buildWorkItem(
                fakeAwiId(5),
                cv.Id,
                publicGroup.Id,
                Crt_ApprovalNotifications_Service.STATUS_RECALLED
            );
            provider.stubWorkItems.add(recalled);
            CrtContractVersionApprovalStatus.setDataProvider(provider);

            Test.startTest();
            CrtContractVersionApprovalStatus.ApprovalStatusResponse response =
                CrtContractVersionApprovalStatus.getRecallStatus(cv.Id);
            Test.stopTest();

            System.assertEquals(true, response.showModal, 'Modal should display for recalled group assignment.');
            System.assertEquals(recalled.Id, response.approvalWorkItemId, 'Response should include group AWI id.');
            System.assertEquals(true, response.assignedViaGroup, 'Assignment should be detected as group-based.');
        }
    }

    @IsTest
    static void testNoModalWhenNoAssignments() {
        vlocity_cmt__ContractVersion__c cv = createContractVersion();
        User approver = createTestUser('no-assignment-user');

        System.runAs(approver) {
            StubDataProvider provider = new StubDataProvider();
            CrtContractVersionApprovalStatus.setDataProvider(provider);
            Test.startTest();
            CrtContractVersionApprovalStatus.ApprovalStatusResponse response =
                CrtContractVersionApprovalStatus.getRecallStatus(cv.Id);
            Test.stopTest();

            System.assertEquals(false, response.showModal, 'Modal should be hidden when no assignments exist.');
            System.assertEquals(null, response.approvalWorkItemId, 'No AWI id expected without assignments.');
        }
    }
}