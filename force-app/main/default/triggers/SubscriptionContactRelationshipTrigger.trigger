trigger SubscriptionContactRelationshipTrigger on Crt_Subscription_Contact_Relationship__c (before insert,after insert,before update, after update,after Delete) {
    Crt_Trigger_Service.run();
}