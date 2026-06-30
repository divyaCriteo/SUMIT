@IsTest
public class Crt_CVApprovalWorkItemsControllerTest {

    public static final Id DIRECTOPSACC_RECORDTYPEID =
        SObjectType.Account
            .getRecordTypeInfosByDeveloperName()
            .get('Crt_RT_Account_Direct_Operation_Account')
            .getRecordTypeId();

    @TestSetup
    static void setupData() {

        User submitter = createUser('submitter@test.com');
        User approver  = createUser('approver@test.com');
        User groupUser = createUser('groupuser@test.com');

        System.runAs(new User(Id = UserInfo.getUserId())) {

            CustomPermission cp = [
                SELECT Id
                FROM CustomPermission
                WHERE DeveloperName = :Crt_CVApprovalWorkItemsController.ADMIN_APPROVAL_PERMISSION
                LIMIT 1
            ];

            PermissionSet ps = new PermissionSet(
                Name  = 'Crt_Approval_Admin_Test',
                Label = 'Crt Approval Admin Test'
            );
            insert ps;

            insert new SetupEntityAccess(
                ParentId      = ps.Id,
                SetupEntityId = cp.Id
            );

            insert new PermissionSetAssignment(
                PermissionSetId = ps.Id,
                AssigneeId      = approver.Id
            );

            Group g = new Group(
                Name = 'Crt_CVApprovalWorkItemsControllerTest',
                Type = 'Regular'
            );
            insert g;

            insert new GroupMember(
                GroupId       = g.Id,
                UserOrGroupId = groupUser.Id
            );
        }

        Account directAcc = new Account(
            RecordTypeId           = DIRECTOPSACC_RECORDTYPEID,
            Crt_Client_Name__c     = 'DirectOpAccount',
            Crt_Platform__c        = 'CGrowth',
            Crt_Client_Type__c     = 'Retailer',
            Crt_Client_Sub_type__c = 'Retailer',
            Crt_Campaign_Currency__c = 'INR',
            Crt_Client_Status__c   = 'New',
            Crt_Client_Segment__c  = 'CGrowth L',
            Website               = 'www.test.com',
            Crt_Sector__c          = '1',
            Crt_Vertical__c        = '200009',
            Crt_Sub_Vertical__c    = '159',
            Crt_Region__c          = 'APAC',
            Crt_Country__c         = 'IN',
            Crt_Account_Level__c   = 'L1'
        );
        insert directAcc;

        Contract contract = new Contract(
            Name      = 'Test Contract',
            AccountId = directAcc.Id
        );
        insert contract;

        vlocity_cmt__ContractVersion__c version =
            new vlocity_cmt__ContractVersion__c(
                Name                    = 'Version 1',
                vlocity_cmt__ContractId__c = contract.Id
            );
        insert version;
    }

    @IsTest
    static void testSubmitterSeesRecall() {

        User submitter = [
            SELECT Id FROM User WHERE Username LIKE 'submitter@test.com%' LIMIT 1
        ];
        User approver = [
            SELECT Id FROM User WHERE Username LIKE 'approver@test.com%' LIMIT 1
        ];
        vlocity_cmt__ContractVersion__c cv =
            [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        ApprovalSubmission sub = new ApprovalSubmission(
            RelatedRecordId = cv.Id,
            Status          = 'InProgress',
            SubmittedById   = submitter.Id
        );
        insert sub;

        ApprovalWorkItem wi = new ApprovalWorkItem(
            ApprovalSubmissionId = sub.Id,
            Status               = 'Assigned',
            AssignedToId         = approver.Id
        );
        insert wi;

        System.runAs(submitter) {
            Crt_CVApprovalWorkItemsController.CVApprovalDTO dto =
                Crt_CVApprovalWorkItemsController.getApprovalWorkItems(cv.Id);

            System.assertEquals(1, dto.rows.size());
            System.assertEquals(true,  dto.rows[0].canRecall);
            System.assertEquals(false, dto.rows[0].canReview);
        }
    }

    @IsTest
    static void testApproverCanReviewAndReassign() {

        User submitter = [
            SELECT Id FROM User WHERE Username LIKE 'submitter@test.com%' LIMIT 1
        ];
        User approver = [
            SELECT Id FROM User WHERE Username LIKE 'approver@test.com%' LIMIT 1
        ];
        vlocity_cmt__ContractVersion__c cv =
            [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        ApprovalSubmission sub = new ApprovalSubmission(
            RelatedRecordId = cv.Id,
            Status          = 'InProgress',
            SubmittedById   = submitter.Id
        );
        insert sub;

        ApprovalWorkItem wi = new ApprovalWorkItem(
            ApprovalSubmissionId = sub.Id,
            Status               = 'Assigned',
            AssignedToId         = approver.Id
        );
        insert wi;

        System.runAs(approver) {
            Crt_CVApprovalWorkItemsController.CVApprovalDTO dto =
                Crt_CVApprovalWorkItemsController.getApprovalWorkItems(cv.Id);

            Crt_CVApprovalWorkItemsController.Row r = dto.rows[0];

            System.assertEquals(true, r.isCurrent);
            System.assertEquals(true, r.canReview);
            System.assertEquals(true, r.canReassign);
            System.assertEquals(true, r.canRecall);
        }
    }

    @IsTest
    static void testGroupAssignment() {

        User submitter = [
            SELECT Id FROM User WHERE Username LIKE 'submitter@test.com%' LIMIT 1
        ];
        User groupUser = [
            SELECT Id FROM User WHERE Username LIKE 'groupuser@test.com%' LIMIT 1
        ];
        Group g = [
            SELECT Id FROM Group WHERE Name = 'Crt_CVApprovalWorkItemsControllerTest' LIMIT 1
        ];
        vlocity_cmt__ContractVersion__c cv =
            [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        ApprovalSubmission sub = new ApprovalSubmission(
            RelatedRecordId = cv.Id,
            Status          = 'InProgress',
            SubmittedById   = submitter.Id
        );
        insert sub;

        ApprovalWorkItem wi = new ApprovalWorkItem(
            ApprovalSubmissionId = sub.Id,
            Status               = 'Assigned',
            AssignedToId         = g.Id
        );
        insert wi;

        System.runAs(groupUser) {
            Crt_CVApprovalWorkItemsController.CVApprovalDTO dto =
                Crt_CVApprovalWorkItemsController.getApprovalWorkItems(cv.Id);

            System.assertEquals(true, dto.rows[0].canReview);
            System.assertEquals(true, dto.rows[0].canReassign);
        }
    }

    private static User createUser(String email) {

        Profile p = [
            SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1
        ];

        User u = new User(
            FirstName         = 'Test',
            LastName          = email,
            Email             = email,
            Username          = email + System.currentTimeMillis(),
            Alias             = email.substring(0, 5),
            TimeZoneSidKey    = 'Europe/Warsaw',
            LocaleSidKey      = 'en_US',
            EmailEncodingKey  = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId         = p.Id
        );
        insert u;

        return u;
    }
}