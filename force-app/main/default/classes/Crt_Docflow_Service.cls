/**
 * @description       : 
 * @author            : mcave
 * @group             : 
 * @last modified on  : 06-03-2025
 * @last modified by  : mcave* 
 *@Modification Log :
 *==============================================================================
 * Ver | Date | Author | Modification
 *==============================================================================
 * 1.1 | 10 Nov 2025 | added Kalyani 	| variable orderReferenceNumber in DocFlowDocumentAdaptor  // SF1-25221
 * 1.2 | 22 Dec 2025 | Udai KC 			| Added log //SF1-26534
**/
public without sharing class Crt_Docflow_Service {
    
    private static final String COMPONENT_NAME_FOR_LOGGING = 'Crt_Docflow_Service';
    
    private static final Integer DOCFLOW_HTTP_TIMEOUT = 2 * 60 * 1000;
    public static final String DOCFLOW_EXTERNAL_SERVICE_NAME = 'DOCFLOW_EXTERNAL_SERVICE_NAME';

    private static Integer MAX_DOWNLOAD_RETRIES = 60;

    private static Set<String> DOCFLOW_REQUEST_PENDING_STATUS = new Set<String>{'generate-pdf', 'sender-storage'};

    public static void generatePDFAndAttachToRecord(DocFlowDocumentAdaptor adaptor){
        try{
            Integer docflowRequestID = generateDocFlowDocumentGenerationRequest(adaptor);
            Crt_Helper_LogManager.pushDebug('Starting file retrieve process with request ID ' + docflowRequestID, COMPONENT_NAME_FOR_LOGGING, adaptor.recordId);
            DocflowDocumentDownloader_Queue queue = new DocflowDocumentDownloader_Queue(adaptor , docflowRequestID);
            System.enqueueJob(queue);

        }
        catch(Exception e){
            Crt_Helper_LogManager.pushError(e, COMPONENT_NAME_FOR_LOGGING, adaptor.recordId);
            throw e;
        }
        finally{
            Crt_Helper_LogManager.flush();
        }
    }

    
    private static Integer generateDocFlowDocumentGenerationRequest(DocFlowDocumentAdaptor adaptor){
        
        // Authentication
        Crt_External_Service_Integration__mdt externalService = getService();
        String apiTokenToDocflow = Crt_Helper_APIUtils.getAPIMToken(externalService);

        // Data transform
        Object objectToSerialize = adaptor.getDataToSendToDocFlowAsSerializableObject();
        String dataToSendToDocFlowAsAJSON = JSON.serializePretty(objectToSerialize);
        String doflowApiEndpoint = externalService.Crt_API_Endpoint_URL__c + adaptor.getDocflowTemplate();
        
        try{
            Http http = new Http();
            HttpRequest req = new HttpRequest();
            req.setEndpoint(doflowApiEndpoint);
            req.setMethod('POST');
            req.setTimeout(DOCFLOW_HTTP_TIMEOUT);
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Authorization', 'Bearer ' + apiTokenToDocflow);
            req.setHeader('x-current-tenant-id', '19');
            req.setBody(dataToSendToDocFlowAsAJSON);

            HTTPResponse response = http.send(req);
            handleGetRequestErrorIfAny(response);

            Map<String , Object> responseBodyAsAMap = (Map<String , Object>) JSON.deserializeUntyped(response.getBody());
            Integer requestId = (Integer) responseBodyAsAMap.get('id');
            
            String debugLogMessage = 'Performing a request to this URL ' + doflowApiEndpoint + ' with this PayLoad: \n ' + dataToSendToDocFlowAsAJSON+' \n, response : '+response.getBody();
  			Crt_Helper_LogManager.pushDebug(debugLogMessage, COMPONENT_NAME_FOR_LOGGING, adaptor.recordId);
            
            return requestId;
        }catch(Exception e){
            String errorMessage = 'The call of docflow API failed with the following instructions\n';
            errorMessage += 'Endpoint: ' + doflowApiEndpoint;
            errorMessage += '\nData ' + dataToSendToDocFlowAsAJSON;
            errorMessage += '\nSee exception / error : ' + e.getMessage();
            throw new HandledException(errorMessage);

        }
        
    }


    private static void handleGetRequestErrorIfAny(HTTPResponse response){
        if(response.getStatusCode() == 200){
            // It's success, don't do anything
            return;
        }
        String error = 'The http API request return a non 200 code ';
        error += 'Status Code: ' + response.getStatusCode();
        error += ' Response body: '+ response.getbody();
        throw new HandledException(error);

    }

    private static Crt_External_Service_Integration__mdt getService(){
        if(Test.isRunningTest()){
            return new Crt_External_Service_Integration__mdt();
        }
        return [SELECT DeveloperName, Crt_Named_Credential_API_Name__c, Crt_Scope__c, Crt_API_Endpoint_URL__c FROM Crt_External_Service_Integration__mdt WHERE DeveloperName = :DOCFLOW_EXTERNAL_SERVICE_NAME];
    }


    public class DocflowDocumentDownloader_Queue implements Queueable , Database.AllowsCallouts{

        

        private DocFlowDocumentAdaptor adaptor;
        private Integer docflowRequestId;
        private Integer currentDepth;
        private Datetime initialStart;
        
        private DocflowDocumentDownloader_Queue(DocFlowDocumentAdaptor adaptor , Integer docflowRequestId, Integer currentDepth, DateTime initialStart){
            this.adaptor = adaptor;
            this.docflowRequestId = docflowRequestId;
            this.currentDepth = currentDepth;
            this.initialStart = initialStart;

        }

        public DocflowDocumentDownloader_Queue(DocFlowDocumentAdaptor adaptor , Integer docflowRequestId){
            this(adaptor,docflowRequestId, 0, System.now());
        }

    
        public void execute(QueueableContext context) {
            try{
                verifyRetryCount();
                String downloadURL = getDownloadUrl();
                if(String.isBlank(downloadURL)){
                    // re-run the same process
                    Integer newQueuableDepth = currentDepth +1;
                    DocflowDocumentDownloader_Queue queue = new DocflowDocumentDownloader_Queue(adaptor , docflowRequestId, newQueuableDepth, initialStart);
                    System.enqueueJob(queue);
                }
                else{
                    Blob documentAsABlob = downloadDocument(downloadURL);
                    ContentVersion createdContentVersion = attachDocument(documentAsABlob);
                    String debugLog = 'Succeded to generate a Content version for the Entity';
                    debugLog += '\nNew Content Version Id : ' + createdContentVersion.Id;
                    debugLog += '\n(check Crt_Linked_Entity_ID__c field of this log)';
                    
                    Crt_Helper_LogManager.debug(debugLog, COMPONENT_NAME_FOR_LOGGING, adaptor.recordId);
                    adaptor.onFinish(createdContentVersion);
                }
            }
            
            catch(Exception e){
                Crt_Helper_LogManager.pushError(e, COMPONENT_NAME_FOR_LOGGING, adaptor.recordId);
            }
            finally{
                Crt_Helper_LogManager.flush();
            }
            
            
        }

        private ContentVersion attachDocument(Blob fileContent){
            // everything went well, now attaching document to the record

            String fileName = adaptor.getFileName();

            ContentVersion newContentVersion = new ContentVersion();
            newContentVersion.Title = fileName;
            newContentVersion.VersionData = fileContent;
            newContentVersion.PathOnClient = fileName;
            insert newContentVersion;

            //Link file to idObj
            ContentDocumentLink objContDocLink = new ContentDocumentLink();
            objContDocLink.ContentDocumentId = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :newContentVersion.Id].ContentDocumentId;
            objContDocLink.LinkedEntityId = adaptor.recordId;
            objContDocLink.ShareType = 'V';
            insert objContDocLink;

            return newContentVersion;
        }

        private Blob downloadDocument(String downloadURL){
            downloadURL = downloadURL.replace(' ', '%20');

            Http http = new Http();
            HttpRequest req = new HttpRequest();
            req.setEndpoint(downloadURL);
            req.setMethod('GET');
            req.setTimeout(DOCFLOW_HTTP_TIMEOUT);
            
            HTTPResponse res = http.send(req);

            if(res.getStatusCode() != 200){
                String error = 'During downloading the document, got a non 200 status: actual status: ' + res.getStatusCode();
                error += ' Response body : ' + res.getbody();
                error += ' The URL is : ' + downloadURL;
                throw new HandledException(error);
            }
            Blob fileContent = res.getBodyAsBlob();
            return fileContent;
        }

        private String getDownloadUrl(){

            Crt_External_Service_Integration__mdt externalService = getService();
            String apiTokenToDocflow = Crt_Helper_APIUtils.getAPIMToken(externalService);

            String doflowApiRequestStatusEndpoint = externalService.Crt_API_Endpoint_URL__c + '/' + this.docflowRequestId;

            Http http = new Http();
            HttpRequest req = new HttpRequest();
            req.setEndpoint(doflowApiRequestStatusEndpoint);
            req.setMethod('GET');
            req.setTimeout(DOCFLOW_HTTP_TIMEOUT);
            req.setHeader('Authorization', 'Bearer ' + apiTokenToDocflow);
            req.setHeader('Content-Type', 'application/json');
            
            HTTPResponse res = http.send(req);
            DocflowStatus docflowStatus = getDocFlowStatusAndManageGetRestesErrorsIfAny(res);
            if(docflowStatus == null){
                return null;
            }
            for(DocflowState objState: docflowStatus.states){
                if(objState.code == 'sender-storage'){
                    String documentUrl = objState.result.Url;
                    return documentUrl;
                }
            }
            return null;
        }

        private DocflowStatus getDocFlowStatusAndManageGetRestesErrorsIfAny(HTTPResponse res){
            // Handle incorrect http code
            if(res.getStatusCode() != 200){
                String error = 'During getting request status, got a non 200 status: actual status: ' + res.getStatusCode();
                error += ' Response body : ' + res.getbody();
                error += ' The doflow request Id is : ' + docflowRequestId;
                throw new HandledException(error);
            }
            DocflowStatus docflowStatus = (DocflowStatus)JSON.deserialize(res.getBody(), DocflowStatus.class);
            if(DOCFLOW_REQUEST_PENDING_STATUS.contains(docflowStatus.status)){
                return null;
            }
            // Handle error in status
            if(docflowStatus.status != 'success'){
                String error = 'The API return a code ' + res.getStatusCode();
                error += ' but the status is ' + docflowStatus.status;
                error += ' please check the body of the response : ' + res.getBody();
                throw new HandledException(error);
            }
            return docflowStatus;
        }

        private void verifyRetryCount(){
            if(MAX_DOWNLOAD_RETRIES <= currentDepth){
                String error = 'The number of retries (' + currentDepth + ')';
                error += ' have exceeded the threshold ';
                error += ' initial start date is ' + this.initialStart;
                error += ' Now the time is : ' + System.now();
                throw new HandledException(error);
            }
        }
    }
        


    /**
     * 
     * Generic adaptor to be extended upon the mapping to be performed and Docflow template to use
     * 
     */
    public abstract class DocFlowDocumentAdaptor{
        public Id recordId;
        public String orderReferenceNumber;

        public DocFlowDocumentAdaptor(Id recordId){
            this.recordId = recordId;
        }

        public DocFlowDocumentAdaptor(Id recordId, String orderReferenceNumber){
            this.recordId = recordId;
            this.orderReferenceNumber =orderReferenceNumber;
        }

        /**
         * implementation should return the formated data to be sent to the docflow API
         * 
         * @return Object
         */
        public abstract Object getDataToSendToDocFlowAsSerializableObject();

        /**
         * return the Docflow template to use
         * 
         * @return String the template name
         */
        public abstract String getDocflowTemplate();

        /**
         * returns the computed name of the file to give to the generated Docflow document
         */
        public abstract String getFileName();

        /**
         * This method is called at the end of the process. After creating the content version that is given in parameter
         */
        public abstract void onFinish(ContentVersion createdContentVersion);
    }

    public class DocflowStatus {
        public Integer id;
        public String status;
        public List<DocflowState> states;
    }

    public class DocflowState{
        public String code;
        public DocflowResult result;
    }
    
      //Wrapper for the Docflow result object
    public class DocflowResult{
        public String url;
        public String Message;
    }
    
    
}