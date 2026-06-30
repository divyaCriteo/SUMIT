@IsTest
public class Crt_ApprovalWorkItem_HandlerTest {

    @TestSetup
    static void setupData() {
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

        Contract contract = new Contract(Name='Test Contract', AccountId=directAcc.Id);
        insert contract;

        vlocity_cmt__ContractVersion__c version = new vlocity_cmt__ContractVersion__c(
            Name = 'Version 1',
            vlocity_cmt__ContractId__c = contract.Id
        );
        insert version;
    }

    private static Crt_TriggerContext ctxInsert(List<SObject> newList) {
        return new Crt_TriggerContext(
            new List<SObject>(),
            new Map<Id,SObject>(),
            newList,
            new Map<Id,SObject>(),
            false, true, true, false, false, false
        );
    }

    private static Crt_TriggerContext ctxUpdate(
        List<SObject> oldList,
        Map<Id,SObject> oldMap,
        List<SObject> newList,
        Map<Id,SObject> newMap
    ) {
        return new Crt_TriggerContext(
            oldList,
            oldMap,
            newList,
            newMap,
            false, true, false, true, false, false
        );
    }

    @IsTest
    static void testAfterInsert_AWI_CV() {
        vlocity_cmt__ContractVersion__c cv =
            [SELECT Id, Name FROM vlocity_cmt__ContractVersion__c LIMIT 1];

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
            AssignedToId = UserInfo.getUserId(),
            Status = Crt_ApprovalNotifications_Service.STATUS_ASSIGNED
        );
        insert awi;

        Crt_TriggerContext ctx = ctxInsert(
            new List<SObject>{ awi }
        );

        Test.startTest();
            Crt_Helper_EmailNotifications.emailLog.clear();
            new Crt_ApprovalWorkItem_Handler().afterInsert(ctx);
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
    static void testAfterUpdate_Rejected() {
        vlocity_cmt__ContractVersion__c cv =
            [SELECT Id, Name FROM vlocity_cmt__ContractVersion__c LIMIT 1];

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
            AssignedToId = UserInfo.getUserId(),
            Comments = 'Bad data'
        );
        insert oldAwi;

        ApprovalWorkItem newAwi = new ApprovalWorkItem(
            Id = oldAwi.Id,
            RelatedRecordId = cv.Id,
            RelatedRecordObjectName = Crt_ApprovalNotifications_Service.CONTRACT_VERSION,
            ApprovalSubmissionId = asub.Id,
            Status = Crt_ApprovalNotifications_Service.STATUS_REJECTED,
            Comments = 'Bad data',
            ReviewedById = UserInfo.getUserId(),
            AssignedToId = UserInfo.getUserId()
        );

        Crt_TriggerContext ctx = ctxUpdate(
            new List<SObject>{ oldAwi },
            new Map<Id,SObject>{ oldAwi.Id => oldAwi },
            new List<SObject>{ newAwi },
            new Map<Id,SObject>{ newAwi.Id => newAwi }
        );

        Test.startTest();
            Crt_Helper_EmailNotifications.emailLog.clear();
            new Crt_ApprovalWorkItem_Handler().afterUpdate(ctx);
        Test.stopTest();

        System.assertEquals(1, Crt_Helper_EmailNotifications.emailLog.size(),
            'Should have sent one email notification.');
        System.assertEquals(
            Crt_Helper_EmailNotifications.getContractVersionApprovalEmailTemplates().get(Crt_Helper_EmailNotifications.CONTRACT_VERSION_APPROVAL_REJECT_TEMPLATE).Subject, 
            Crt_Helper_EmailNotifications.emailLog[0].subject,
            'Email subject should be the rejection template subject.'
        );
        System.assert(Crt_Helper_EmailNotifications.emailLog[0].emailBody.contains('Bad data'), 'Email body should contain rejection comments.');
    }

    @IsTest
    static void testAfterUpdate_Recalled() {
        vlocity_cmt__ContractVersion__c cv =
            [SELECT Id, Name FROM vlocity_cmt__ContractVersion__c LIMIT 1];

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

        ApprovalWorkItem newAwi = new ApprovalWorkItem(
            Id = oldAwi.Id,
            RelatedRecordId = cv.Id,
            RelatedRecordObjectName = Crt_ApprovalNotifications_Service.CONTRACT_VERSION,
            ApprovalSubmissionId = asub.Id,
            Status = Crt_ApprovalNotifications_Service.STATUS_RECALLED,
            ReviewedById = UserInfo.getUserId(),
            AssignedToId = UserInfo.getUserId()
        );

        Crt_TriggerContext ctx = ctxUpdate(
            new List<SObject>{ oldAwi },
            new Map<Id,SObject>{ oldAwi.Id => oldAwi },
            new List<SObject>{ newAwi },
            new Map<Id,SObject>{ newAwi.Id => newAwi }
        );

        Test.startTest();
            Crt_Helper_EmailNotifications.emailLog.clear();
            new Crt_ApprovalWorkItem_Handler().afterUpdate(ctx);
        Test.stopTest();

        System.assertEquals(1, Crt_Helper_EmailNotifications.emailLog.size(),
            'Should have sent one email notification.');
        System.assertEquals(
            Crt_Helper_EmailNotifications.getContractVersionApprovalEmailTemplates().get(Crt_Helper_EmailNotifications.CONTRACT_VERSION_APPROVAL_RECALL_TEMPLATE).Subject, 
            Crt_Helper_EmailNotifications.emailLog[0].subject,
            'Email subject should be the recall template subject.'
        );
        System.assert(Crt_Helper_EmailNotifications.emailLog[0].emailBody.contains(cv.Name), 'Email body should contain contract version name.');
    }
}