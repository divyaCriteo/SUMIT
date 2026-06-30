trigger AccountDetailTrigger on Crt_Account_Detail__c (before insert,after insert,before update, after update,after Delete) {
     Crt_Trigger_Service.run();
}