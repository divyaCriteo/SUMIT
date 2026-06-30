trigger AccountRelationshipTrigger on Crt_Account_Relationship__c (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
    Crt_Trigger_Service.run();
}