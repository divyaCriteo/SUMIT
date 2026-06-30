trigger ApprovalWorkItemTrigger on ApprovalWorkItem (before insert, after insert, before update, after update, after delete) {
     Crt_Trigger_Service.run();
}