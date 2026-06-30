trigger DownstreamRequestTrigger on Crt_Downstream_Request__c (before insert,after insert,before update, after update,after Delete) {
    Crt_Trigger_Service.run();
}