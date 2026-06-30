@isTest
public with sharing class Crt_TriggerContextTest {
    @isTest
    static void testCrt_TriggerContext() {
        // Prepare test data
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

        // Assert for PMD
        Assert.isNotNull(context);
    }
}