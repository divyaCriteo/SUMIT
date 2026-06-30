trigger ContentVersionTrigger on ContentVersion (after update) {
    Crt_Trigger_Service.run();
}