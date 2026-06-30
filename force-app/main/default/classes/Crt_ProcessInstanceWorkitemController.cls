/**
 * @description Aura-enabled controller for customReassignButton LWC (Case / Request only).
 */
public with sharing class Crt_ProcessInstanceWorkitemController {

    @AuraEnabled(cacheable=true)
    public static Crt_ProcessInstanceWorkitemService.ReassignContext getReassignContext(
        Id workItemId
    ) {
        return Crt_ProcessInstanceWorkitemService.getReassignContext(workItemId);
    }
}