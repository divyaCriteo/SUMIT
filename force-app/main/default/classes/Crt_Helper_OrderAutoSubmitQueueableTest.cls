@IsTest
public with sharing class Crt_Helper_OrderAutoSubmitQueueableTest {

    @IsTest
    static void execute_whenOrderIdsHasValue_withoutBypass_coversFlowInvocationPath() {
        List<String> orderIdsToProcess = new List<String>{ '801000000000001AAA' };

        new Crt_Helper_OrderAutoSubmitQueueable(orderIdsToProcess).execute(null);

        System.assertEquals(0, orderIdsToProcess.size());
    }

    @IsTest
    static void execute_whenFlowThrowsException_entersCatchAndContinues() {
        List<String> orderIdsToProcess = new List<String>{ '801000000000001AAA' };

        Crt_Helper_OrderAutoSubmitQueueable.forceFlowExceptionInTest = true;
        try {
            new Crt_Helper_OrderAutoSubmitQueueable(orderIdsToProcess).execute(null);
        } finally {
            Crt_Helper_OrderAutoSubmitQueueable.forceFlowExceptionInTest = false;
        }

        System.assertEquals(0, orderIdsToProcess.size());
    }

    @IsTest
    static void execute_whenMoreThanOneId_andAllowEnqueueInTest_enqueuesNextJob() {
        List<String> orderIdsToProcess = new List<String>{
            '801000000000001AAA',
            '801000000000002AAA'
        };

        Crt_Helper_OrderAutoSubmitQueueable.allowEnqueueInTest = true;
        Crt_Helper_OrderAutoSubmitQueueable.enqueueInvocationCountInTest = 0;
        try {
            new Crt_Helper_OrderAutoSubmitQueueable(orderIdsToProcess).execute(null);
        } finally {
            Crt_Helper_OrderAutoSubmitQueueable.allowEnqueueInTest = false;
        }

        System.assertEquals(1, orderIdsToProcess.size());
        System.assertEquals(1, Crt_Helper_OrderAutoSubmitQueueable.enqueueInvocationCountInTest);
    }
}