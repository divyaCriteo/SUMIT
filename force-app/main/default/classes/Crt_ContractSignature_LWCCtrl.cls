public with sharing class Crt_ContractSignature_LWCCtrl {

    private static String COMPONENT_NAME_FOR_LOGGING = 'Crt_ContractSignature_LWCCtrl';
    

    @AuraEnabled
    public static void generateAndNotifyUI(Id recordId){
        try {
            Crt_Docflow_Service.DocFlowDocumentAdaptor adaptor = new RetailMediaContract_Docflow_Template_Adaptor(recordId);
            Crt_Docflow_Service.generatePDFAndAttachToRecord(adaptor);
        } catch (Exception e) {
            if(!Test.isRunningTest()){
                throw new AuraHandledException(e.getMessage());
            }
        }
    }

    
    @AuraEnabled(cacheable=true)
    public static String retrieveEnvelopeCreationURLForReview(Id recordId){
        try {

            vlocity_cmt__ContractVersion__c contractVersion = [
                SELECT
                    Id,
                    Crt_Contact_Signer__c,
                    Crt_Criteo_Signer__c
                FROM
                    vlocity_cmt__ContractVersion__c
                WHERE
                    Id = :recordId
            ];

            Map<Id , String> recipientAndTheirRole = new Map<Id,String>{
                contractVersion.Crt_Contact_Signer__c => 'Signer 1',
                contractVersion.Crt_Criteo_Signer__c => 'Signer 2'
            };
            
            String docusignCRLParameter = Crt_Docusign_Service.computeRecipientParameter(recipientAndTheirRole);
            PageReference  envelopeCreationPage = Page.dfsle__CustomEnvelopeCreation;
            envelopeCreationPage.getParameters().put('sId', recordId);
            envelopeCreationPage.getParameters().put('MRL', '1'); // Load the latest attachment of the record
            envelopeCreationPage.getParameters().put('CRL', docusignCRLParameter);
            return envelopeCreationPage.getUrl();
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    /**
    * Story: SF1-23030 
    * Author: Dipayan Chowdhury
    * Description: Checks whether a contract version has file or not and returns a boolean.
    */
    @AuraEnabled
    public static Boolean hasAttachedFiles(Id recordId) {
        List<ContentDocumentLink> cdl = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :recordId LIMIT 1];
        return !cdl.isEmpty();
    }



    private virtual class RetailMediaContract_Docflow_Template_Adaptor extends Crt_Docflow_Service.DocFlowDocumentAdaptor {
        public RetailMediaContract_Docflow_Template_Adaptor(Id recordId){
            super(recordId);
        }

        /**
         * @returns an Object that will be serialized as a JSON to be sent to docflow for the template Retail Media Contract
         */
        public override Object getDataToSendToDocFlowAsSerializableObject(){
            Map<String , Object> docflowData = Crt_Helper_DocflowMapping.mapContractVersionToDocflowTemplate(this.recordId);
            return docflowData;
        }

        public override String getDocflowTemplate(){
            return 'Retail_Media_IO';
        }

        public override String getFileName(){
            return 'contract_from_docflow_' + this.recordId + '.pdf';
        }

        public virtual override void onFinish(ContentVersion createdContentVersion){
            Crt_Document_And_Signature_Notification__e finishEvent = new Crt_Document_And_Signature_Notification__e();
            finishEvent.Crt_Related_Object_Record_Id__c = recordId;
            finishEvent.Crt_User_Id__c = UserInfo.getUserId();
            EventBus.publish(finishEvent);
        }
    }    
}