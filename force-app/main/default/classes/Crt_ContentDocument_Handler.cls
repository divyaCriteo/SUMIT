/**
 * @description       : Handler Class for ContentDocument Trigger 
 * @author            : Shruti Krishnamurthy(Salesforce)
 * @group             : 
 * Test Class         : Crt_ContentDocument_HandlerTest
 * @last modified on  : 4-04-2025
 * @last modified by  : Shruti Krishnamurthy(Salesforce)
**/
public with sharing class Crt_ContentDocument_Handler extends Crt_Trigger_Handler{
 	
    public override void beforeDelete(Crt_TriggerContext context) {
        System.debug('inside delete handler');
        Crt_ContentDocument_Service.updateHasFileFieldUponDelete((Map<Id,ContentDocument>) context.oldMap);
    }
    public override void afterUpdate(Crt_TriggerContext context) {
        System.debug('after update handler');
        Crt_ContentDocument_Service.updateHasFileFieldUponBeforeUpdate((Map<Id,ContentDocument>) context.newMap);
    }
}