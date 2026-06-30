@IsTest
public class Crt_ApprovalSubmission_HandlerTest {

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

        Contract contract = new Contract(Name = 'Test Contract', AccountId = directAcc.Id);
        insert contract;

        vlocity_cmt__ContractVersion__c version = new vlocity_cmt__ContractVersion__c(
            Name = 'Version 1',
            vlocity_cmt__ContractId__c = contract.Id
        );
        insert version;
    }

    private static Crt_TriggerContext buildContext(
        List<SObject> oldList,
        Map<Id, SObject> oldMap,
        List<SObject> newList,
        Map<Id, SObject> newMap
    ) {
        return new Crt_TriggerContext(
            oldList,
            oldMap,
            newList,
            newMap,
            false,  // isBefore
            true,   // isAfter
            false,  // isInsert
            true,   // isUpdate
            false,  // isDelete
            false   // isUndelete
        );
    }

    @IsTest
    static void testAfterUpdate_ApprovedStatus() {
        vlocity_cmt__ContractVersion__c cv =
            [SELECT Id, Name FROM vlocity_cmt__ContractVersion__c LIMIT 1];

        ApprovalSubmission asub = new ApprovalSubmission(
            RelatedRecordId = cv.Id,
            RelatedRecordObjectName = Crt_ApprovalNotifications_Service.CONTRACT_VERSION,
            SubmittedById = UserInfo.getUserId(),
            Status = Crt_ApprovalNotifications_Service.STATUS_INPROGRESS
        );
        insert asub;

        // REQUERY
        asub = [
            SELECT Id, Status, SubmittedById, RelatedRecordId, RelatedRecordObjectName
            FROM ApprovalSubmission
            WHERE Id = :asub.Id
        ];

        ApprovalSubmission newSub = asub.clone(false, true, false, false);
        newSub.Status = Crt_ApprovalNotifications_Service.STATUS_APPROVED;
        newSub.Id = asub.Id;

        Crt_TriggerContext ctx = buildContext(
            new List<SObject>{ asub },
            new Map<Id,SObject>{ asub.Id => asub },
            new List<SObject>{ newSub },
            new Map<Id,SObject>{ newSub.Id => newSub }
        );

        Test.startTest();
            Crt_Helper_EmailNotifications.emailLog.clear();
            new Crt_ApprovalSubmission_Handler().afterUpdate(ctx);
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
    static void testAfterUpdate_NoCV_NoExecution() {
        ApprovalSubmission asub = new ApprovalSubmission(
            RelatedRecordId = [Select Id From Account LIMIT 1].Id,
            RelatedRecordObjectName = 'Account',
            SubmittedById = UserInfo.getUserId(),
            Status = 'InProgress'
        );
        insert asub;

        ApprovalSubmission newSub = asub.clone(false,true,false,false);
        newSub.Status = 'Approved';
        newSub.Id = asub.Id;

        Crt_TriggerContext ctx = buildContext(
            new List<SObject>{ asub },
            new Map<Id,SObject>{ asub.Id => asub },
            new List<SObject>{ newSub },
            new Map<Id,SObject>{ newSub.Id => newSub }
        );

        Test.startTest();
            Crt_Helper_EmailNotifications.emailLog.clear();
            new Crt_ApprovalSubmission_Handler().afterUpdate(ctx);
        Test.stopTest();

        System.assertEquals(0, Crt_Helper_EmailNotifications.emailLog.size(), 
            'Should have sent zero email notifications.');
    }
}