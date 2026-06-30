public with sharing class Crt_Order_Handler extends Crt_Trigger_Handler{
    public override void afterInsert(Crt_TriggerContext context) {
        Crt_Order_Service.launchOrchestrationIfNecessary((List<Order>) context.newList);
    }


    public override void afterUpdate(Crt_TriggerContext context) {
        Crt_Order_Service.launchOrchestrationIfNecessary((List<Order>) context.newList);
    }
}