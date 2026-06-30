/**
 * @description Class to handle DocuSign document flow and contract version status updates.
 * This class manages the lifecycle of contract versions through the DocuSign process,
 * updating statuses and related opportunity stages accordingly.
 * 
 * @author mcave
 */
global with sharing class Crt_DocusignDocFlow {
    
    // Constants for object and field values
    private static final String ORDER_OBJ_NAME = 'Order';
    private static final String CONTRACT_VERSION_OBJ_NAME = 'vlocity_cmt__ContractVersion__c';
    private static final String STATUS_SIGNED = 'Signed';
    private static final String STATUS_AWAITING_SIGNATURE = 'Awaiting Signature';
    private static final String STATUS_NOT_SIGNED = 'Not Sent for Signature';
    private static final String OPPORTUNITY_STAGE_DEAL_CLOSED = 'Deal Closed';
    private static final String STATUS_VALIDATED_INTERNALLY = 'Validated Internally'; 

    /**
     * @description Fetches ContractVersion based on SourceId and updates its status based on DocuSign status.
     * This method is called from a Flow to handle the contract version status updates after DocuSign operations.
     * 
     * @param inputWrapperList List containing sourceId (Contract Version Id) and docSignStatus (DocuSign status)
     * 
     * Flow:
     * 1. Validates input parameters
     * 2. Updates contract version status based on DocuSign status
     * 3. If document is not being sent for signature, updates related opportunity stage
     */
    @InvocableMethod(label='Get Contract Version by SourceId' 
                     description='Fetches ContractVersion based on SourceId and updates its status')
    global static void getContractVersionBySourceId(List<CvInputs> inputWrapperList) {
        if (inputWrapperList == null || inputWrapperList.isEmpty()) {
            return;
        }

        // Extract and validate input parameters
        Id sourceId = inputWrapperList[0].sourceId;
        String docuSignStatus = inputWrapperList[0].docSignStatus;
        
        // Validate if sourceId exists and is a Contract Version record
        Boolean sourceIdNotNull = sourceId != null;
        Boolean sourceIdContractVersion = sourceId.getSObjectType().getDescribe().getName() == CONTRACT_VERSION_OBJ_NAME;
        Boolean sourceIdOrder = sourceId.getSObjectType().getDescribe().getName() == ORDER_OBJ_NAME;
        Boolean docSignStatusSend = sourceIdNotNull && (sourceIdContractVersion || sourceIdOrder) && docuSignStatus == 'Sent';
        
        if (!sourceIdNotNull || (!sourceIdContractVersion && !sourceIdOrder)) {
            return;
        }

        // Update Order status
        if(sourceIdOrder  == true){
            updateOrderStatus(sourceId, docSignStatusSend);
        }       

        // Update Contract version status
        if(sourceIdContractVersion == true){
            //updateContractVersionStatus(sourceId, docSignStatusSend);
            updateContractVersionStatus(sourceId, docuSignStatus);
        }
        
        // If document is not being sent for signature, update opportunity stage
        if (!docSignStatusSend) {
            updateOpportunityStage(sourceId);
        }
    }
    /**
     * @description Updates the status of a order based on DocuSign status
     * @param sourceId The order Id
     * @param isBeingSentForSignature Whether the document is being sent for signature
     */
    private static void updateOrderStatus(Id sourceId, Boolean isBeingSentForSignature) {
        String status = isBeingSentForSignature ? 
            STATUS_NOT_SIGNED : 
            STATUS_SIGNED;
            
        Order ordToUpdate = new Order(
            Id = sourceId, 
            Crt_Client_Signature_Status__c = status,
            Crt_Order_Document_Type__c =  'Criteo Document'
        );
        if(status == STATUS_SIGNED){
            ordToUpdate.Crt_IsOrderModified__c = false;
            ordToUpdate.Crt_Client_Signature_Date__c = Date.today();
        }
        update ordToUpdate;

    }

    /**
     * @description Updates the status of a contract version based on DocuSign status
     * @param sourceId The Contract Version Id
     * @param isBeingSentForSignature Whether the document is being sent for signature
     */
    private static void updateContractVersionStatus(Id sourceId, String docuSignStatus) {
        
        Boolean isBeingSentForSignature = (docuSignStatus == 'Sent');
        Boolean isCompleted = (docuSignStatus == 'Completed');
        Boolean isVoided = (docuSignStatus == 'Voided');
        // SF1-29334 
        String status = isVoided ? STATUS_VALIDATED_INTERNALLY : isBeingSentForSignature ? STATUS_AWAITING_SIGNATURE : STATUS_SIGNED;

        
        //Update Contract Version Status
    //     vlocity_cmt__ContractVersion__c cv = new vlocity_cmt__ContractVersion__c(
    //         Id = sourceId, 
    //         vlocity_cmt__Status__c = status
    //    );
    
    //    if(status == STATUS_SIGNED){
    //         Crt_ContractVersion_Service.SpecialAmendment cvSp =  Crt_ContractVersion_Service.checkIfSpecialAmendment(new List<Id> {sourceId}).get(0);
    //         cv.Crt_IsSpecialAmendment__c = cvSp.ifSpecialAmendment;
    //     }

            vlocity_cmt__ContractVersion__c currentCv = [
            SELECT Id,
                Crt_Effective_Start_Date__c,
                RecordType.DeveloperName
            FROM vlocity_cmt__ContractVersion__c
            WHERE Id = :sourceId
            LIMIT 1
        ];

        vlocity_cmt__ContractVersion__c cv = new vlocity_cmt__ContractVersion__c(
            Id = sourceId,
            vlocity_cmt__Status__c = status
        );

        if (
            isCompleted &&
            currentCv.RecordType.DeveloperName == 'CRT_RT_ContractVersion_Operational_CGrowth'
        ) {
            Date signatureDate = Date.today();

            cv.Crt_Signature_Date__c = signatureDate;

            if (currentCv.Crt_Effective_Start_Date__c == null) {
                cv.Crt_Effective_Start_Date__c =
                    Date.newInstance(signatureDate.year(), signatureDate.month(), 1);
            }
        }

        if (status == STATUS_SIGNED) {
            Crt_ContractVersion_Service.SpecialAmendment cvSp =
                Crt_ContractVersion_Service.checkIfSpecialAmendment(new List<Id>{ sourceId }).get(0);

            cv.Crt_IsSpecialAmendment__c = cvSp.ifSpecialAmendment;
        }

        if (isVoided) {
            cv.crt_IsDocuSignVoided__c = true;
        }

        if (status == STATUS_AWAITING_SIGNATURE) {
            cv.crt_IsDocuSignVoided__c = false;
        }

        update cv;


        //start of SF1-29334 
        if(isVoided){
            cv.crt_IsDocuSignVoided__c = true;    
        }   
        if(status == STATUS_AWAITING_SIGNATURE){
             cv.crt_IsDocuSignVoided__c = false;
        }
        //end of SF1-29334      
    
        update cv;
        
        //If envelope completed, mark latest document version as Signed
        if (isCompleted) {
            
            // Get all ContentDocumentLinks for this Contract Version
            List<ContentDocumentLink> links = [
                SELECT ContentDocumentId
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :sourceId
            ];
            
            if (links.isEmpty()) {
                return;
            }
            
            Set<Id> docIds = new Set<Id>();
            for (ContentDocumentLink l : links) {
                docIds.add(l.ContentDocumentId);
            }
            
            // Identify latest published versions only
            List<ContentVersion> versionsToUpdate = [
                SELECT Id, ContentDocumentId, IsLatest
                FROM ContentVersion
                WHERE ContentDocumentId IN :docIds
                AND IsLatest = true
                ORDER BY createddate desc 
                LIMIT 1
            ];
            
            if (!versionsToUpdate.isEmpty()) {
                for (ContentVersion v : versionsToUpdate) {
                    v.Crt_Document_Status__c = STATUS_SIGNED;
                }
                update versionsToUpdate;
                
                //Recalculate Contract Version signing state
                Crt_ContentDocumentLink_Service.recalcHasSignedDocument(
                    new Set<Id>{ sourceId }
                );
            }
        }
    }
    
    /**
     * @description Updates the opportunity stage to 'Deal Closed' when contract is signed
     * @param sourceId The Contract Version Id or order Id
     */
    private static void updateOpportunityStage(Id sourceId) {
        String objectName = sourceId.getSObjectType().getDescribe().getName();
        if(objectName == 'Order'){
            List<Order> orderList = [
                SELECT Id, OpportunityId FROM Order 
                WHERE Id = :sourceId
            ];
            
            if (orderList.isEmpty()) {
                return;
            }

            // Get opportunity ID from direct reference of order
            String opportunityId = orderList[0].OpportunityId != null ? orderList[0].OpportunityId : null;
            
            if (opportunityId != null) {
                update new Opportunity(
                    Id = opportunityId, 
                    StageName = OPPORTUNITY_STAGE_DEAL_CLOSED
                );
            }
        }

        if(objectName == 'vlocity_cmt__ContractVersion__c'){
            List<vlocity_cmt__ContractVersion__c> contractVersionsList = [
                SELECT Id, Crt_OpportunityId__c, CRT_QuoteId__r.OpportunityId
                FROM vlocity_cmt__ContractVersion__c 
                WHERE Id = :sourceId
            ];

            if (contractVersionsList.isEmpty()) {
                return;
            }

            // Get opportunity ID from either direct reference or through quote
            String opportunityId = contractVersionsList[0].Crt_OpportunityId__c != null ? 
                contractVersionsList[0].Crt_OpportunityId__c : 
                contractVersionsList[0].CRT_QuoteId__r.OpportunityId;
            
            if (opportunityId != null) {
                update new Opportunity(
                    Id = opportunityId, 
                    StageName = OPPORTUNITY_STAGE_DEAL_CLOSED
                );
            }
        }
    }

    /**
     * @description Input wrapper class for the invocable method.
     * Contains the parameters required for the contract version status update.
     */
    global class CvInputs {
        @AuraEnabled @InvocableVariable 
        global String sourceId;        // Contract Version Id
        
        @AuraEnabled @InvocableVariable 
        global String docSignStatus;   // DocuSign status (e.g., 'Sent', 'Completed')
    }
}