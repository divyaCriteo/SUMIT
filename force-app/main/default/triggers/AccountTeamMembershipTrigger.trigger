trigger AccountTeamMembershipTrigger on Crt_Account_Team_Membership__c (before insert,after insert,before update, after update,after Delete) {
     Crt_Trigger_Service.run();
}