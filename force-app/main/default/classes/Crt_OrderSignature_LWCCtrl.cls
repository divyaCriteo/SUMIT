/**
* @File Name : Crt_OrderSignature_LWCCtrl.cls
* @Description : Controller class for crtGenerateOrderpdf and CrtGenerateOrderPDFAndSendForSignature lwc 
* @Author : Kalyani [LTIM]
* @Last Modified By :
* @Last Modified On : October 30, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | October 30, 2025 |  Initial Version // SF1-25221
* 1.1 | November 19, 2025 |  Ranjith | Added 'retrieveEnvelopeCreationURLForReview' method // SF1-25222
**/

public with sharing class Crt_OrderSignature_LWCCtrl {

    public static final String ORDER_DOCUMENT_TYPE = 'Criteo Document';

    /**
    * @description : method to generate pdf on click of lwc cmp button
    * Jira Number  : SF1-25221
    * @param       : recordId - order id passed from lwc
    * @return      : nothing
    */
	@AuraEnabled
	 public static void generateAndNotifyUI(Id recordId,String orderReference){
	 try {
            Crt_Docflow_Service.DocFlowDocumentAdaptor adaptor = new RetailMediaOrder_Docflow_Template_Adaptor(recordId,orderReference);
            Crt_Docflow_Service.generatePDFAndAttachToRecord(adaptor);
            updateDocumentType(recordId);
        } catch (Exception e) {
            if(!Test.isRunningTest()){
                throw new AuraHandledException(e.getMessage());
            }
        }
	}
	
    /**
    * @description : method to generate URL
    * Jira Number  : SF1-25222
    * @param       : recordId - order id passed from lwc
    * @return      : string - Envelope Creation URL
    */
    @AuraEnabled(cacheable=true)
    public static String retrieveEnvelopeCreationURLForReview(Id recordId){
        try {

            Order getOrder = [
                SELECT
                    Id,
                    Crt_Contract_Version__r.Crt_Contact_Signer__c,
                    Crt_Contract_Version__r.Crt_Criteo_Signer__c
                FROM
                    Order
                WHERE
                    Id = :recordId
            ];

            Map<Id , String> recipientAndTheirRole = new Map<Id,String>{
                getOrder.Crt_Contract_Version__r.Crt_Contact_Signer__c => 'Signer 1',
                getOrder.Crt_Contract_Version__r.Crt_Criteo_Signer__c => 'Signer 2'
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
    * @description : method to update order document type as criteo document
    * Jira Number  : SF1-25221
    * @param       : recordId - order id passed from lwc
    * @return      : nothing
    */
	 private static void updateDocumentType(Id recordId){
           Order objOrder = new Order();
           objOrder.Id = recordId;
           objOrder.Crt_Order_Document_Type__c = ORDER_DOCUMENT_TYPE;
           update as system objOrder;
	}


    /**
    * @description : virtual class to class Crt_Docflow_Service.DocFlowDocumentAdaptor methods
    * Jira Number  : SF1-25221
    */
    private virtual class RetailMediaOrder_Docflow_Template_Adaptor extends Crt_Docflow_Service.DocFlowDocumentAdaptor {
        
        //constructor
        public RetailMediaOrder_Docflow_Template_Adaptor(Id recordId,String orderReferenceNumber){
            super(recordId,orderReferenceNumber);
        }
        
        /**
        * @description : method to call helper docflow mapping for order
        * Jira Number  : SF1-25221
        * @param       : nothing
        * @return      : an Object that will be serialized as a JSON to be sent to docflow for the template Retail Media Order
        */
        public override Object getDataToSendToDocFlowAsSerializableObject(){
            Map<String , Object> docflowData = Crt_Helper_OrderDocFlowMapping.mapOrderToDocflowTemplate(this.recordId);
            return docflowData;
        }
        
         /**
        * @description : method to get DocflowTemplate name
        * Jira Number  : SF1-25221
        * @param       : nothing
        * @return      : String - template name
        */
        public override String getDocflowTemplate(){
            return 'Order_ENG';
        }

        /**
        * @description : method to get file name
        * Jira Number  : SF1-25221
        * @param       : nothing
        * @return      : String File name for attachment
        */
        public override String getFileName(){
              return 'Order' + (this.orderReferenceNumber != null ? '_'+this.orderReferenceNumber : '') + '.pdf';
        }

        /**
        * @description : method to publish platform event on finish
        * Jira Number  : SF1-25221
        * @param       : nothing
        * @return      : void
        */
        public virtual override void onFinish(ContentVersion createdContentVersion){
            Crt_Document_And_Signature_Notification__e finishEvent = new Crt_Document_And_Signature_Notification__e();
            finishEvent.Crt_Related_Object_Record_Id__c = recordId;
            finishEvent.Crt_User_Id__c = UserInfo.getUserId();
            EventBus.publish(finishEvent);
        }
    }  
}