trigger AccountContactRelationTrigger on AccountContactRelation (before insert,after insert,before update, after update,after Delete) {
    Crt_Trigger_Service.run();

}