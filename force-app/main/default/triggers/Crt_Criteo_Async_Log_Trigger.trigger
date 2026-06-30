trigger Crt_Criteo_Async_Log_Trigger on Criteo_Async_Log__e (after insert) {
    Crt_Trigger_Service.run();
}