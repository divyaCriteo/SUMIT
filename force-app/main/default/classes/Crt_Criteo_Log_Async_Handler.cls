public without sharing class Crt_Criteo_Log_Async_Handler extends Crt_Trigger_Handler{
    public override void afterInsert(Crt_TriggerContext context) {
        Crt_Helper_LogManager.pushAsyncLogPlatformEvents((List<Criteo_Async_Log__e>) context.newList);
    }
}