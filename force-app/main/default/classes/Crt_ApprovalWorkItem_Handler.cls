public with sharing class Crt_ApprovalWorkItem_Handler extends Crt_Trigger_Handler {

    public override void afterInsert(Crt_TriggerContext context) {

        Map<Id, ApprovalWorkItem> newMapCV = new Map<Id, ApprovalWorkItem>();

        for (ApprovalWorkItem awi : (List<ApprovalWorkItem>) context.newList) {
            if (awi.RelatedRecordObjectName == Crt_ApprovalNotifications_Service.CONTRACT_VERSION) {
                newMapCV.put(awi.Id, awi);
            }
        }

        if (!newMapCV.isEmpty()) {
            Crt_ApprovalNotifications_Service.handleNotificationsToCVFromApprovalWorkItem(
                newMapCV,
                new Map<Id, ApprovalWorkItem>()
            );
        }
    }

    public override void afterUpdate(Crt_TriggerContext context) {

        Map<Id, ApprovalWorkItem> newMapCV = new Map<Id, ApprovalWorkItem>();
        Map<Id, ApprovalWorkItem> oldMapCV = new Map<Id, ApprovalWorkItem>();

        for (ApprovalWorkItem awi : (List<ApprovalWorkItem>) context.newList) {
            ApprovalWorkItem oldAwi = (ApprovalWorkItem) context.oldMap.get(awi.Id);

            if (awi.RelatedRecordObjectName == Crt_ApprovalNotifications_Service.CONTRACT_VERSION) {
                newMapCV.put(awi.Id, awi);
                oldMapCV.put(awi.Id, oldAwi);
            }
        }

        if (!newMapCV.isEmpty()) {
            Crt_ApprovalNotifications_Service.handleNotificationsToCVFromApprovalWorkItem(
                newMapCV,
                oldMapCV
            );
        }
    }
}