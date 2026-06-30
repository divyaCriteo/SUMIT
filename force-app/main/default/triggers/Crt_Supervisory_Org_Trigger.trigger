trigger Crt_Supervisory_Org_Trigger on Crt_Supervisory_Org__c (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
    Crt_Trigger_Service.run();
}