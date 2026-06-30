public class Crt_Helper_OrderAutoSubmitQueueable implements Queueable {
    private final String flowApiName = 'CRT_AUTO_Order_AutoSubmit_CGrowth';
    private final List<String> orderIdsToProcess;
    @TestVisible
    private static Boolean bypassFlowStartInTest = false;
    @TestVisible
    private static Boolean forceFlowExceptionInTest = false;
    @TestVisible
    private static Boolean allowEnqueueInTest = false;
    @TestVisible
    private static Integer enqueueInvocationCountInTest = 0;
    private class ForcedFlowException extends Exception {}
    
    public Crt_Helper_OrderAutoSubmitQueueable(List<String> orderIdsToProcess) {
        this.orderIdsToProcess = orderIdsToProcess;
    }
    
    public void execute(QueueableContext ctx) {
        if (orderIdsToProcess == null || orderIdsToProcess.isEmpty()) {
            return;
        }
        String orderId = orderIdsToProcess.remove(0);
        if (Test.isRunningTest() && bypassFlowStartInTest) {
            return;
        }
        try {
            if (Test.isRunningTest() && forceFlowExceptionInTest) {
                throw new ForcedFlowException('Forced exception in test');
            }
            Map<String, Object> inputs = new Map<String, Object>{
                'orderId' => orderId
            };
            Flow.Interview.createInterview(flowApiName, inputs).start();
        } catch (Exception e) {
            Crt_Helper_LogManager.error(e, 'Crt_Helper_OrderAutoSubmitQueueable', orderId);
        }
        if (!orderIdsToProcess.isEmpty() && (!Test.isRunningTest() || allowEnqueueInTest)) {
            System.enqueueJob(
                new Crt_Helper_OrderAutoSubmitQueueable(orderIdsToProcess)
            );
            if (Test.isRunningTest()) {
                enqueueInvocationCountInTest++;
            }
        }
    }
}