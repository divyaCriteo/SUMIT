/** Ver   Date         Author                            Modification
 * 2.0   02-18-2026   Ranjith Kumar M(LTIM)              SF1-22845, created updateHasFileFieldUponBeforeUpdate method and called this method Crt_ContentDocumentLink_Service.recalcHasSignedDocument
 **/
public with sharing class Crt_ContentDocument_Service {
    private static final String CONTENT_VERSION_OBJ_NAME = 'vlocity_cmt__ContractVersion__c';
    private static final String ERROR_MESSAGE = 'You do not have necessary permissions to upload a file';

    public static void updateHasFileFieldUponDelete(Map<Id, ContentDocument> conDocOldMap) {
        // Query all ContentDocumentLinks associated with the given ContentDocuments
        List<ContentDocumentLink> contentDocList = [
            SELECT Id, LinkedEntityId, ContentDocumentId 
            FROM ContentDocumentLink 
            WHERE ContentDocumentId IN :conDocOldMap.keySet()
        ];
        
        // A Set to track contract versions that have file associations
        Set<Id> linkedEntityIdsDeleted = new Set<Id>();
        
        // A map to count how many times each contract version is associated with a file
        Map<Id, Integer> contractVersionFileCount = new Map<Id, Integer>();
        List<vlocity_cmt__ContractVersion__c> contractVersionsList = new  List<vlocity_cmt__ContractVersion__c>();

        // Process each ContentDocumentLink record
        for (ContentDocumentLink singleUpload : contentDocList) {
            if (singleUpload.LinkedEntityId.getSObjectType() == Schema.getGlobalDescribe().get(CONTENT_VERSION_OBJ_NAME).getDescribe().getSObjectType()) {
                linkedEntityIdsDeleted.add(singleUpload.LinkedEntityId);
                
                // Count how many times a contract version is associated with a file
                if (!contractVersionFileCount.containsKey(singleUpload.LinkedEntityId)) {
                    contractVersionFileCount.put(singleUpload.LinkedEntityId, 1);
                } else {
                    contractVersionFileCount.put(singleUpload.LinkedEntityId, contractVersionFileCount.get(singleUpload.LinkedEntityId) + 1);
                }
            }
        }
        
        // If no contract versions are linked to the files
        if (linkedEntityIdsDeleted.isEmpty()) {
            return;
        }

        // Check if there's more than one file linked to a contract version
        for (Id contractVersionId : linkedEntityIdsDeleted) {
            if (contractVersionFileCount.get(contractVersionId) > 1) {
                // Skip this contract version, as there are multiple files associated
                continue;
            }

            vlocity_cmt__ContractVersion__c contractVersion = new vlocity_cmt__ContractVersion__c(Id = contractVersionId);
            contractVersion.Crt_Has_File__c = false;
            
            contractVersionsList.add(contractVersion);
        }

        if (!contractVersionsList.isEmpty()) {
            try {
                update contractVersionsList;
            } catch (DmlException e) {
                System.debug('Error updating contract versions: ' + e.getMessage());
            }
        }
        
        
    }
	
    public static void updateHasFileFieldUponBeforeUpdate(Map<Id, ContentDocument> conDocNewMap) {
        
        // Query related ContentDocumentLinks
        List<ContentDocumentLink> contentDocLinks = [
            SELECT Id, LinkedEntityId, ContentDocumentId
            FROM ContentDocumentLink
            WHERE ContentDocumentId IN :conDocNewMap.keySet()
        ];
        
        // Collect Contract Version Ids
        Set<Id> linkedEntityIds = new Set<Id>();
        
        for (ContentDocumentLink cdl : contentDocLinks) {
            if (cdl.LinkedEntityId.getSObjectType() == 
                Schema.getGlobalDescribe().get(CONTENT_VERSION_OBJ_NAME).getDescribe().getSObjectType()) {
                    
                    linkedEntityIds.add(cdl.LinkedEntityId);
                }
        }
        
        // If no related contract versions found, exit
        if (linkedEntityIds.isEmpty()) {
            return;
        }
        
        // Call recalc method
        Crt_ContentDocumentLink_Service.recalcHasSignedDocument(linkedEntityIds);
    }
    



}