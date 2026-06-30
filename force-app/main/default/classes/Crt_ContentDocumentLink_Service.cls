//Added Without sharing as part of this SF1-25949 
/** Ver   Date         Author                            Modification
  * 2.0   02-18-2026   Ranjith Kumar M(LTIM)             SF1-22845, created this recalcHasSignedDocument methodn
  **/
public without sharing class Crt_ContentDocumentLink_Service {
    private static final String CONTENT_VERSION_OBJ_NAME = 'vlocity_cmt__ContractVersion__c';
    private static final String ERROR_MESSAGE = 'You can no necessary permissions to upload a file';

    public static void verifyUpload(List<ContentDocumentLink> allUploads) {

        // Check permissions and add error if necessary
        List<vlocity_cmt__ContractVersion__c> contractVersionsList = new  List<vlocity_cmt__ContractVersion__c>();
        Set<Id> linkedEntityIds = new Set<Id>();
        for (ContentDocumentLink singleUpload : allUploads) {
            String linkedEntityType = String.valueOf(singleUpload.linkedEntityId.getSObjectType());
            Boolean isOfTypeContentVersion = linkedEntityType.equals(CONTENT_VERSION_OBJ_NAME);
            Boolean userHasUpdateableAccess = Schema.getGlobalDescribe().get(CONTENT_VERSION_OBJ_NAME).getDescribe().isUpdateable();
            if (isOfTypeContentVersion) {
                if(!userHasUpdateableAccess){
                    singleUpload.addError(ERROR_MESSAGE);
                } else {
                    linkedEntityIds.add(singleUpload.linkedEntityId);
                }    
            }
        }
        if(linkedEntityIds.size() > 0){
            for(vlocity_cmt__ContractVersion__c contractVersion :[SELECT Id FROM vlocity_cmt__ContractVersion__c WHERE Id IN :linkedEntityIds]){
                contractVersion.Crt_Has_File__c = true;
                contractVersionsList.add(contractVersion);
        }
        update contractVersionsList;
        } else {
            return;
        }
    }
    
    //pass contractVersionIds and Call this method in Crt_ContentDocumentLink_Handler class
    public static void recalcHasSignedDocument(Set<Id> contractVersionIds) {
        if (contractVersionIds == null || contractVersionIds.isEmpty()) return;
        
        List<ContentDocumentLink> links = [
            SELECT LinkedEntityId, ContentDocumentId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :contractVersionIds
        ];
        
        Map<Id, Set<Id>> cvToDocIds = new Map<Id, Set<Id>>();
        Set<Id> allDocIds = new Set<Id>();
        
        for (ContentDocumentLink l : links) {
            if (l.LinkedEntityId == null || l.ContentDocumentId == null) continue;
            allDocIds.add(l.ContentDocumentId);
            if (!cvToDocIds.containsKey(l.LinkedEntityId)) {
                cvToDocIds.put(l.LinkedEntityId, new Set<Id>());
            }
            cvToDocIds.get(l.LinkedEntityId).add(l.ContentDocumentId);
        }
        
        Set<Id> signedDocIds = new Set<Id>();
        if (!allDocIds.isEmpty()) {
            for (ContentVersion v : [
                SELECT ContentDocumentId
                FROM ContentVersion
                WHERE IsLatest = true
                AND Crt_Document_Status__c = 'Signed'
                AND ContentDocumentId IN :allDocIds
            ]) {
                signedDocIds.add(v.ContentDocumentId);
            }
        }
        system.debug('signedDocIds'+signedDocIds);
        
        List<vlocity_cmt__ContractVersion__c> toUpdate = new List<vlocity_cmt__ContractVersion__c>();
        for (Id cvId : contractVersionIds) {
            Boolean shouldBeTrue = false;
            Set<Id> docIds = cvToDocIds.get(cvId);
            if (docIds != null) {
                for (Id dId : docIds) {
                    if (signedDocIds.contains(dId)) {
                        shouldBeTrue = true;
                        break;
                    }
                }
            }
            toUpdate.add(new vlocity_cmt__ContractVersion__c(
                Id = cvId,
                Crt_Has_Signed_Document__c = shouldBeTrue
            ));
        }
        
        if (!toUpdate.isEmpty()) {
            try {
                update toUpdate;
            } catch (DmlException e) {
                System.debug('Error updating contract versions in recalcHasSignedDocument method: ' + e.getMessage());
            }
        }
        
    }

}