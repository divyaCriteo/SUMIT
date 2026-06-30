@IsTest
public class Crt_ApprovalNotifications_ServiceTest {
    private static final String UNIQUEID = UUID.randomUUID().toString(); 
    private static final String NO_BYPASS_USERNAME = 'pasdebypass@sysadmincriteo.user';
    public static final Id DIRECTOPSACC_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName()
        .get('Crt_RT_Account_Direct_Operation_Account')
        .getRecordTypeId();

    @TestSetup
    static void setupData() {
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(UNIQUEID+NO_BYPASS_USERNAME);
        userWithByPassToInsert.Crt_Bypass_Validation_Rules__c = TRUE;
        insert userWithByPassToInsert;

         System.runAs(userWithByPassToInsert) {
            Group g = new Group(
                Name='TestGroup2',
                DeveloperName='TestGroup2',
                DoesIncludeBosses=false,
                Type='Regular'
            );
            insert g;

            insert new GroupMember(GroupId = g.Id, UserOrGroupId = userWithByPassToInsert.Id);
        }

        System.runAs(new User(Id = UserInfo.getUserId())) {
            Group g = new Group(
                Name='TestGroup',
                DeveloperName='TestGroup',
                DoesIncludeBosses=false,
                Type='Regular'
            );
            insert g;

            insert new GroupMember(GroupId = g.Id, UserOrGroupId = UserInfo.getUserId());
        }

        Account directAcc = new Account(
            RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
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
    }

    @IsTest
    static void testApprovalRequest() {
        Group g = [SELECT Id FROM Group WHERE DeveloperName = 'TestGroup' LIMIT 1];
        vlocity_cmt__ContractVersion__c cv = [SELECT Id, Name FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        ApprovalSubmission asub = new ApprovalSubmission(
            RelatedRecordId = cv.Id,
            RelatedRecordObjectName = Crt_ApprovalNotifications_Service.CONTRACT_VERSION,
            SubmittedById = UserInfo.getUserId(),
            Status = Crt_ApprovalNotifications_Service.STATUS_INPROGRESS
        );
        insert asub;

        ApprovalWorkItem awi = new ApprovalWorkItem(
            RelatedRecordId = cv.Id,
            RelatedRecordObjectName = Crt_ApprovalNotifications_Service.CONTRACT_VERSION,
            ApprovalSubmissionId = asub.Id,
            AssignedToId = g.Id,
            Status = Crt_ApprovalNotifications_Service.STATUS_ASSIGNED
        );
        insert awi;

        Test.startTest();
            Crt_Helper_EmailNotifications.emailLog.clear();
            Crt_Helper_BellNotifications.successLog.clear();
            Crt_ApprovalNotifications_Service.handleNotificationsToCVFromApprovalWorkItem(
                new Map<Id, ApprovalWorkItem>{ awi.Id => awi },
                new Map<Id, ApprovalWorkItem>()
            );
        Test.stopTest();

        System.assertEquals(1, Crt_Helper_EmailNotifications.emailLog.size(),
            'Should have sent one email notification.');
        System.assertEquals(
            Crt_Helper_EmailNotifications.getContractVersionApprovalEmailTemplates().get(Crt_Helper_EmailNotifications.CONTRACT_VERSION_APPROVAL_REQUEST_TEMPLATE).Subject, 
            Crt_Helper_EmailNotifications.emailLog[0].subject, 
            'Email subject should be the request template subject.'
        );
        System.assert(Crt_Helper_EmailNotifications.emailLog[0].emailBody.contains(cv.Name), 'Email body should contain contract version name.');
    }

    @IsTest
    static void testRejected() {
        vlocity_cmt__ContractVersion__c cv = [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        ApprovalSubmission asub = new ApprovalSubmission(
            RelatedRecordId = cv.Id,
            RelatedRecordObjectName = Crt_ApprovalNotifications_Service.CONTRACT_VERSION,
            SubmittedById = UserInfo.getUserId(),
            Status = Crt_ApprovalNotifications_Service.STATUS_INPROGRESS
        );
        insert asub;

        ApprovalWorkItem oldAwi = new ApprovalWorkItem(
            RelatedRecordId = cv.Id,
            RelatedRecordObjectName = Crt_ApprovalNotifications_Service.CONTRACT_VERSION,
            ApprovalSubmissionId = asub.Id,
            Comments = 'Bad data',
            Status = Crt_ApprovalNotifications_Service.STATUS_ASSIGNED,
            ReviewedById = UserInfo.getUserId(),
            AssignedToId = UserInfo.getUserId()
        );
        insert oldAwi;

        ApprovalWorkItem newAwi = oldAwi.clone(false,true,false,false);
        newAwi.Status = Crt_ApprovalNotifications_Service.STATUS_REJECTED;
        newAwi.Comments = 'Bad data';
        newAwi.ReviewedById = UserInfo.getUserId();
        newAwi.AssignedToId = UserInfo.getUserId();
        newAwi.Id = oldAwi.Id;

        Test.startTest();
            Crt_Helper_EmailNotifications.emailLog.clear();
            Crt_Helper_BellNotifications.successLog.clear();
            Crt_ApprovalNotifications_Service.handleNotificationsToCVFromApprovalWorkItem(
                new Map<Id,ApprovalWorkItem>{ oldAwi.Id => newAwi },
                new Map<Id,ApprovalWorkItem>{ oldAwi.Id => oldAwi }
            );
        Test.stopTest();

        System.assertEquals(1, Crt_Helper_EmailNotifications.emailLog.size(), 
            'Should have sent one email notification.');
        System.assertEquals(
            Crt_Helper_EmailNotifications.getContractVersionApprovalEmailTemplates().get(Crt_Helper_EmailNotifications.CONTRACT_VERSION_APPROVAL_REJECT_TEMPLATE).Subject, 
            Crt_Helper_EmailNotifications.emailLog[0].subject,
            'Email subject should be the rejection template subject.'
        );
        System.assert(Crt_Helper_EmailNotifications.emailLog[0].emailBody.contains('Bad data'),
            'Email body should contain rejection comments.');
        System.assertEquals(1, Crt_Helper_BellNotifications.successLog.size(),
            'Should have sent one bell notification.');
        Crt_Helper_BellNotifications.NotificationLog rejectionNotif = Crt_Helper_BellNotifications.successLog[0];
        System.assertEquals(1, rejectionNotif.recipients.size(), 'Rejection notification should target single user.');
        System.assertEquals(asub.SubmittedById, rejectionNotif.recipients[0],
            'Rejection notification should reach the submitter.');
        System.assert(rejectionNotif.body.contains('Bad data'), 'Bell notification body should include rejection comments.');
    }

    @IsTest
    static void testRecalled() {
        vlocity_cmt__ContractVersion__c cv = [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        ApprovalSubmission asub = new ApprovalSubmission(
            RelatedRecordId = cv.Id,
            RelatedRecordObjectName = Crt_ApprovalNotifications_Service.CONTRACT_VERSION,
            SubmittedById = UserInfo.getUserId(),
            Status = Crt_ApprovalNotifications_Service.STATUS_INPROGRESS
        );
        insert asub;

        ApprovalWorkItem oldAwi = new ApprovalWorkItem(
            RelatedRecordId = cv.Id,
            RelatedRecordObjectName = Crt_ApprovalNotifications_Service.CONTRACT_VERSION,
            ApprovalSubmissionId = asub.Id,
            Status = Crt_ApprovalNotifications_Service.STATUS_ASSIGNED,
            ReviewedById = UserInfo.getUserId(),
            AssignedToId = UserInfo.getUserId()
        );
        insert oldAwi;

        ApprovalWorkItem newAwi = oldAwi.clone(false,true,false,false);
        newAwi.Status = Crt_ApprovalNotifications_Service.STATUS_RECALLED;
        newAwi.ReviewedById = UserInfo.getUserId();
        newAwi.AssignedToId = UserInfo.getUserId();
        newAwi.Id = oldAwi.Id;

        Test.startTest();
            Crt_Helper_EmailNotifications.emailLog.clear();
            Crt_Helper_BellNotifications.successLog.clear();
            Crt_ApprovalNotifications_Service.handleNotificationsToCVFromApprovalWorkItem(
                new Map<Id,ApprovalWorkItem>{ oldAwi.Id => newAwi },
                new Map<Id,ApprovalWorkItem>{ oldAwi.Id => oldAwi }
            );
        Test.stopTest();

        System.assertEquals(0, Crt_Helper_EmailNotifications.emailLog.size(),
            'Should skip email notification for recall.');
        System.assertEquals(1, Crt_Helper_BellNotifications.successLog.size(),
            'Should have sent one bell notification.');
        Crt_Helper_BellNotifications.NotificationLog recallNotif = Crt_Helper_BellNotifications.successLog[0];
        System.assertEquals(1, recallNotif.recipients.size(), 'Recall notification should target single user.');
        System.assertEquals(UserInfo.getUserId(), recallNotif.recipients[0],
            'Recall notification should reach the assignee.');
    }

    @IsTest
    static void testFinalApproval() {
        vlocity_cmt__ContractVersion__c cv = [SELECT Id, Name FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        ApprovalSubmission oldS = new ApprovalSubmission(
            RelatedRecordId = cv.Id,
            RelatedRecordObjectName = Crt_ApprovalNotifications_Service.CONTRACT_VERSION,
            SubmittedById = UserInfo.getUserId(),
            Status = Crt_ApprovalNotifications_Service.STATUS_INPROGRESS
        );
        insert oldS;

        ApprovalSubmission newS = oldS.clone(false,true,false,false);
        newS.Status = Crt_ApprovalNotifications_Service.STATUS_APPROVED;

        ApprovalWorkItem awi = new ApprovalWorkItem(
            RelatedRecordId = cv.Id,
            RelatedRecordObjectName = Crt_ApprovalNotifications_Service.CONTRACT_VERSION,
            ApprovalSubmissionId = oldS.Id,
            Status = Crt_ApprovalNotifications_Service.STATUS_ASSIGNED,
            ReviewedById = UserInfo.getUserId(),
            AssignedToId = UserInfo.getUserId()
        );
        insert awi;

        Test.startTest();
            Crt_Helper_EmailNotifications.emailLog.clear();
            Crt_Helper_BellNotifications.successLog.clear();
            Crt_ApprovalNotifications_Service.handleNotificationsToCVFromApprovalSubmission(
                new Map<Id,ApprovalSubmission>{ oldS.Id => newS },
                new Map<Id,ApprovalSubmission>{ oldS.Id => oldS }
            );
        Test.stopTest();

        System.assertEquals(1, Crt_Helper_EmailNotifications.emailLog.size(), 
            'Should have sent one email notification.');
        System.assertEquals(
            Crt_Helper_EmailNotifications.getContractVersionApprovalEmailTemplates().get(Crt_Helper_EmailNotifications.CONTRACT_VERSION_APPROVAL_ACCEPT_TEMPLATE).Subject, 
            Crt_Helper_EmailNotifications.emailLog[0].subject,
            'Email subject should be the acceptance template subject.'
        );
        System.assert(Crt_Helper_EmailNotifications.emailLog[0].emailBody.contains(cv.Name), 'Email body should contain contract version name.');
    }

     @IsTest
    static void testReassigned() {
        User noByPass = [SELECT Id FROM User WHERE Username Like :('%' + NO_BYPASS_USERNAME + '%') LIMIT 1];
        vlocity_cmt__ContractVersion__c cv = [SELECT Id FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        ApprovalSubmission asub = new ApprovalSubmission(
            RelatedRecordId = cv.Id,
            RelatedRecordObjectName = Crt_ApprovalNotifications_Service.CONTRACT_VERSION,
            SubmittedById = UserInfo.getUserId(),
            Status = Crt_ApprovalNotifications_Service.STATUS_INPROGRESS
        );
        insert asub;

        ApprovalWorkItem oldAwi = new ApprovalWorkItem(
            RelatedRecordId = cv.Id,
            RelatedRecordObjectName = Crt_ApprovalNotifications_Service.CONTRACT_VERSION,
            ApprovalSubmissionId = asub.Id,
            Status = Crt_ApprovalNotifications_Service.STATUS_ASSIGNED,
            ReviewedById = UserInfo.getUserId(),
            AssignedToId = UserInfo.getUserId()
        );
        insert oldAwi;

        ApprovalWorkItem newAwi = oldAwi.clone(false,true,false,false);
        newAwi.Status = Crt_ApprovalNotifications_Service.STATUS_ASSIGNED;
        newAwi.ReviewedById = UserInfo.getUserId();
        newAwi.AssignedToId = noByPass.Id;
        newAwi.Id = oldAwi.Id;

        Test.startTest();
            Crt_Helper_EmailNotifications.emailLog.clear();
            Crt_Helper_BellNotifications.successLog.clear();
            Crt_ApprovalNotifications_Service.handleNotificationsToCVFromApprovalWorkItem(
                new Map<Id,ApprovalWorkItem>{ oldAwi.Id => newAwi },
                new Map<Id,ApprovalWorkItem>{ oldAwi.Id => oldAwi }
            );
        Test.stopTest();

    
        System.assertEquals(1, Crt_Helper_BellNotifications.successLog.size(),
            'Should have sent one bell notification.');
        Crt_Helper_BellNotifications.NotificationLog reassignNotif = Crt_Helper_BellNotifications.successLog[0];
        System.assertEquals(1, reassignNotif.recipients.size(), 'Reassign notification should target single user.');
        System.assertEquals(noByPass.Id, reassignNotif.recipients[0],
            'Reassign notification should reach the assignee.');
    }
}