/**
 * @description       : Handler Class for ContentDocumentLink Trigger 
 * @author            : Shruti Krishnamurthy(Salesforce)
 * @group             : 
 * Test Class         : Crt_ContentDocumentLink_HandlerTest
 * @last modified on  : 27-03-2025
 * @last modified by  : Shruti Krishnamurthy(Salesforce)
 * Ver   Date         Author                            Modification
 * 2.0   02-18-2026   Ranjith Kumar M(LTIM)             SF1-22845, created this afterInsert,afterDelete,afterUndelete and extractCVIds methods
 *
 **/
public with sharing class Crt_ContentDocumentLink_Handler extends Crt_Trigger_Handler{
    public override void beforeInsert(Crt_TriggerContext context) {
        Crt_ContentDocumentLink_Service.verifyUpload((List<ContentDocumentLink>) context.newList);
    }
    public override void afterInsert(Crt_TriggerContext context) {
        Crt_ContentDocumentLink_Service.recalcHasSignedDocument(extractCVIds(context.newList));
    }
    
    public override void afterDelete(Crt_TriggerContext context) {
        Crt_ContentDocumentLink_Service.recalcHasSignedDocument(extractCVIds(context.oldList));
    }
    
    public override void afterUndelete(Crt_TriggerContext context) {
        Crt_ContentDocumentLink_Service.recalcHasSignedDocument(extractCVIds(context.newList));
    }
    
    private static Set<Id> extractCVIds(List<SObject> records) {
        Set<Id> ids = new Set<Id>();
        if (records == null) return ids;
        
        for (SObject s : records) {
            ContentDocumentLink l = (ContentDocumentLink)s;
            if (l.LinkedEntityId != null &&
                l.LinkedEntityId.getSObjectType() == vlocity_cmt__ContractVersion__c.SObjectType) {
                    ids.add(l.LinkedEntityId);
                }
        }
        return ids;
    }
}