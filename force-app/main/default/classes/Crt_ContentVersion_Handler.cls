public with sharing class Crt_ContentVersion_Handler extends Crt_Trigger_Handler {
    public override void afterUpdate(Crt_TriggerContext context) {
        List<ContentVersion> newList = (List<ContentVersion>) context.newList;
        Map<Id, ContentVersion> oldMap = (Map<Id, ContentVersion>) context.oldMap;

        Set<Id> docIds = new Set<Id>();
        for (ContentVersion v : newList) {
            ContentVersion oldV = oldMap.get(v.Id);
            if (oldV == null) continue;
                     //   if (v.IsLatest == true && v.Document_Status__c != oldV.Document_Status__c && v.ContentDocumentId != null) {

            if (v.IsLatest == true && v.ContentDocumentId != null) {
                docIds.add(v.ContentDocumentId);
            }
        }
        if (docIds.isEmpty()) return;

        Set<Id> cvIds = new Set<Id>();
        for (ContentDocumentLink l : [
            SELECT LinkedEntityId
            FROM ContentDocumentLink
            WHERE ContentDocumentId IN :docIds
        ]) {
            if (l.LinkedEntityId != null && l.LinkedEntityId.getSObjectType() == vlocity_cmt__ContractVersion__c.SObjectType) {
                cvIds.add(l.LinkedEntityId);
            }
        }

      //  Crt_ContentDocumentLink_Service.recalcHasSignedDocument(cvIds);
    }
}