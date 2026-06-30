trigger Crt_User_Trigger on User (before insert, before update, before delete, after insert, after update)  {
    Crt_Trigger_Service.run();
}