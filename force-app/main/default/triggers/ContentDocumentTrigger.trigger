trigger ContentDocumentTrigger on ContentDocument (before insert,after insert,before update, after update,before Delete,after Delete) {
    Crt_Trigger_Service.run();
}