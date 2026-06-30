trigger SubscriptionTrigger on vlocity_cmt__Subscription__c (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
Crt_Trigger_Service.run();
}