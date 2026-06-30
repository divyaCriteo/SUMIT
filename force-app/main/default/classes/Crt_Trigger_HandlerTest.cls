@isTest
public  class Crt_Trigger_HandlerTest {
    @isTest
    static void testCrt_Trigger_Handler() {
        // Prepare data for Crt_TriggerContext constructor
        List<sObject> oldList = new List<sObject>();
        Map<Id, sObject> oldMap = new Map<Id, sObject>();
        List<sObject> newList = new List<sObject>();
        Map<Id, sObject> newMap = new Map<Id, sObject>();
        Boolean isBefore = true;        
        Boolean isAfter = false;
        Boolean isInsert = true;
        Boolean isUpdate = false;
        Boolean isDelete = false;
        Boolean isUndelete = false;
        // Instantiate Crt_TriggerContext using the constructor
        Crt_TriggerContext context = new Crt_TriggerContext(oldList, oldMap, newList, newMap, isBefore, isAfter, isInsert, isUpdate, isDelete, isUndelete);

        // Instantiate your Crt_Trigger_Handler class
        Crt_Trigger_Handler handler = new Crt_Trigger_Handler();

        // Call methods on the handler - this test is just to ensure the methods can be called without error
        handler.beforeInsert(context);
        handler.afterInsert(context);
        handler.beforeUpdate(context);
        handler.afterUpdate(context);
        handler.beforeDelete(context);
        handler.afterDelete(context);
        handler.afterUndelete(context);
        handler.finish(context);

        Assert.isNotNull(handler);
    }
}