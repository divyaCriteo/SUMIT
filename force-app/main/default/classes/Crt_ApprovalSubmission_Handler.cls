public with sharing class Crt_ApprovalSubmission_Handler extends Crt_Trigger_Handler {

    public override void afterUpdate(Crt_TriggerContext context) {
        Map<Id, ApprovalSubmission> newMapCV = new Map<Id, ApprovalSubmission>();
        Map<Id, ApprovalSubmission> oldMapCV = new Map<Id, ApprovalSubmission>();

        for (ApprovalSubmission asub : (List<ApprovalSubmission>) context.newList) {
            ApprovalSubmission oldSub = (ApprovalSubmission) context.oldMap.get(asub.Id);

            if (asub.RelatedRecordObjectName == Crt_ApprovalNotifications_Service.CONTRACT_VERSION) {
                newMapCV.put(asub.Id, asub);
                oldMapCV.put(asub.Id, oldSub);
            }
        }

        if (!newMapCV.isEmpty()) {
            Crt_ApprovalNotifications_Service.handleNotificationsToCVFromApprovalSubmission(
                newMapCV,
                oldMapCV
            );
        }
    }
}