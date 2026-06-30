trigger OpportunityLineItemScheduleTrigger on OpportunityLineItemSchedule (before insert, before update, before delete, after insert, after update, after delete, after undelete)
{

    Crt_Trigger_Service.run();
}