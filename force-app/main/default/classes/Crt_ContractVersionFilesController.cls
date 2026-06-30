/**
 * @description       : provides server-side logic for the Contract Version Files LWC(crtContractVersionFiles).
 * @author            : Ranjith Kumar M(LTIM)
 * @group             : 
 * @last modified on  : 2-13-2026
 * @last modified by  : Ranjith Kumar M(LTIM)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   08-19-2025   Ranjith Kumar M(LTIM)             Initial Version
 * 1.1   02-23-2016   Kalyani Vairagade                 Modified updateDocumentStatus as part of SF1-22844
**/

public with sharing class Crt_ContractVersionFilesController {

    public class FileRow {
        @AuraEnabled public Id contentDocumentId;
        @AuraEnabled public Id contentVersionId;
        @AuraEnabled public String title;
        @AuraEnabled public String fileType;
        @AuraEnabled public Datetime lastModifiedDate;
        @AuraEnabled public String ownerName;
        @AuraEnabled public String documentStatus;
    }

    @AuraEnabled(cacheable=true)
    public static List<FileRow> getFilesForContractVersion(Id contractVersionId) {
        if (contractVersionId == null) return new List<FileRow>();

        List<ContentDocumentLink> links = [
            SELECT ContentDocumentId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :contractVersionId
        ];

        Set<Id> docIds = new Set<Id>();
        for (ContentDocumentLink l : links) docIds.add(l.ContentDocumentId);
        if (docIds.isEmpty()) return new List<FileRow>();

        List<ContentVersion> versions = [
            SELECT Id, ContentDocumentId, Title, FileType,
                   LastModifiedDate, Owner.Name, Crt_Document_Status__c
            FROM ContentVersion
            WHERE IsLatest = true
              AND ContentDocumentId IN :docIds
            ORDER BY LastModifiedDate DESC
        ];

        List<FileRow> outRows = new List<FileRow>();
        for (ContentVersion v : versions) {
            FileRow r = new FileRow();
            r.contentDocumentId = v.ContentDocumentId;
            r.contentVersionId = v.Id;
            r.title = v.Title;
            r.fileType = v.FileType;
            r.lastModifiedDate = v.LastModifiedDate;
            r.ownerName = (v.Owner != null) ? v.Owner.Name : null;
            r.documentStatus = v.Crt_Document_Status__c;
            outRows.add(r);
        }
        return outRows;
    }

    @AuraEnabled
    public static void updateDocumentStatus(Id contentVersionId, String newStatus, String contractVersionId, String signatureDate,Boolean showSignatureDate){
        if (contentVersionId == null) throw new AuraHandledException('Missing contentVersionId');
        if (String.isBlank(newStatus)) throw new AuraHandledException('Status is required');

        ContentVersion v = [
            SELECT Id, Crt_Document_Status__c
            FROM ContentVersion
            WHERE Id = :contentVersionId
            LIMIT 1
        ];

        v.Crt_Document_Status__c = newStatus;
        update v;

       if (newStatus == 'Signed' && String.isNotBlank(signatureDate) && showSignatureDate) {
            Date parsedSignatureDate = Date.valueOf(signatureDate);

            vlocity_cmt__ContractVersion__c currentCv = [
                SELECT Id, Crt_Effective_Start_Date__c
                FROM vlocity_cmt__ContractVersion__c
                WHERE Id = :contractVersionId
                LIMIT 1
            ];

            vlocity_cmt__ContractVersion__c objContractVersion =
                new vlocity_cmt__ContractVersion__c(
                    Id = contractVersionId,
                    Crt_Signature_Date__c = parsedSignatureDate,
                    vlocity_cmt__Status__c = 'Signed'
                );

            if (currentCv.Crt_Effective_Start_Date__c == null) {
                objContractVersion.Crt_Effective_Start_Date__c =
                    Date.newInstance(parsedSignatureDate.year(), parsedSignatureDate.month(), 1);
            }

            update objContractVersion;
        }
    }

    
        @AuraEnabled
    public static void deleteFileLink(Id contractVersionId, Id contentDocumentId) {
        if (contractVersionId == null) throw new AuraHandledException('Missing contractVersionId');
        if (contentDocumentId == null) throw new AuraHandledException('Missing contentDocumentId');
    
        // Remove only the link for THIS Contract Version (safe!)
        List<ContentDocumentLink> links = [
            SELECT Id
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :contractVersionId
              AND ContentDocumentId = :contentDocumentId
        ];
    
        if (links.isEmpty()) {
            // nothing to delete; silently return or throw
            return;
        }
    
        delete links;
    }

  
}