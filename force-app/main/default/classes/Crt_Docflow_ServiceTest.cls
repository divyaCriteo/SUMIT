@isTest
public with sharing class Crt_Docflow_ServiceTest {
    
    private static final String DOWNLOAD_URL = 'https://www.criteo.com';

    private static final Integer REQUEST_ID_OF_DOCFLOW = 123456789;

    private static final String CONTRACT_OBJECT_NAME = 'CONTRACT_OBJECT_NAME';
    private static final String CONTRACT_VERSION_OBJECT_NAME = 'CONTRACT_VERSION_OBJECT_NAME';

    public static final String CONTENT_VERSION_PATH = 'path_of_content_version.pdf';

    @TestSetup
    static void makeData(){
        Account accountToInsert = Crt_Test_Factory_Account.generate_DirectOperationAccount();
        insert accountToInsert;
        
        Contract contractToInsert = Crt_Test_Factory_Contract_Contract_Vers.generateContract(accountToInsert.Id, CONTRACT_OBJECT_NAME);
        insert contractToInsert;

        vlocity_cmt__ContractVersion__c version = Crt_Test_Factory_Contract_Contract_Vers.generateContractVersion(CONTRACT_VERSION_OBJECT_NAME, contractToInsert.Id);
        insert version;
    }


    @isTest
    private static void success(){
        HttpCalloutMock mock = new Success();
        Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        vlocity_cmt__ContractVersion__c contractVersion = [SELECT Id FROM vlocity_cmt__ContractVersion__c];
        TestDocfloAdaptor adaptor = new TestDocfloAdaptor(contractVersion.Id);
        Crt_Docflow_Service.generatePDFAndAttachToRecord(adaptor);
        Test.stopTest();

        List<ContentVersion> cdCreated = [SELECT Id FROM ContentVersion WHERE PathOnClient = :CONTENT_VERSION_PATH];
        Assert.areEqual(1, cdCreated.size(), 'One ContentVersion withe Appropriate PathOnClient should have been created');

    }


    @isTest
    private static void authError(){
        HttpCalloutMock mock = new AuthError();
        Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        vlocity_cmt__ContractVersion__c contractVersion = [SELECT Id FROM vlocity_cmt__ContractVersion__c];
        TestDocfloAdaptor adaptor = new TestDocfloAdaptor(contractVersion.Id);
        
        Boolean exceptionWasThrown = false;
        try{
            Crt_Docflow_Service.generatePDFAndAttachToRecord(adaptor);
        }catch(Exception e){
            exceptionWasThrown = true;
        }
        Test.stopTest();
        Assert.isTrue(exceptionWasThrown, 'An Exception should be thrown');
    }

    @isTest
    private static void getRequest500Error(){
        HttpCalloutMock mock = new GetRequest500Error();
        Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        vlocity_cmt__ContractVersion__c contractVersion = [SELECT Id FROM vlocity_cmt__ContractVersion__c];
        TestDocfloAdaptor adaptor = new TestDocfloAdaptor(contractVersion.Id);
        
        Boolean exceptionWasThrown = false;
        try{
            Crt_Docflow_Service.generatePDFAndAttachToRecord(adaptor);
        }catch(Exception e){
            exceptionWasThrown = true;
        }
        Test.stopTest();
        Assert.isTrue(exceptionWasThrown, 'An Exception should have been thrown since get request is not ok');
    }


    @isTest
    private static void noDownloadURL(){
        HttpCalloutMock mock = new NoDownloadURL();
        Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        vlocity_cmt__ContractVersion__c contractVersion = [SELECT Id FROM vlocity_cmt__ContractVersion__c];
        TestDocfloAdaptor adaptor = new TestDocfloAdaptor(contractVersion.Id);
        
        Boolean exceptionWasThrown = false;
        
        Crt_Docflow_Service.generatePDFAndAttachToRecord(adaptor);
        Test.stopTest();

        List<ContentVersion> cdCreated = [SELECT Id FROM ContentVersion WHERE PathOnClient = :CONTENT_VERSION_PATH];
        Assert.areEqual(0, cdCreated.size(), 'No ContentVersion should have been created');
    }



    @isTest
    private static void documentDownloadError(){
        HttpCalloutMock mock = new DocumentDownloadError();
        Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        vlocity_cmt__ContractVersion__c contractVersion = [SELECT Id FROM vlocity_cmt__ContractVersion__c];
        TestDocfloAdaptor adaptor = new TestDocfloAdaptor(contractVersion.Id);
        
        Boolean exceptionWasThrown = false;
        
        Crt_Docflow_Service.generatePDFAndAttachToRecord(adaptor);
        Test.stopTest();

        List<ContentVersion> cdCreated = [SELECT Id FROM ContentVersion WHERE PathOnClient = :CONTENT_VERSION_PATH];
        Assert.areEqual(0, cdCreated.size(), 'No ContentVersion should have been created');
    }

    



    /**
     * Master Mock - FULL SUCCESS
     * test name : success
     */
    public virtual class Success implements HttpCalloutMock {

        public HTTPResponse respond(HTTPRequest req) {

            // Now identify the mock to use, based on the caracteriscs of the request
            HttpCalloutMock mockToUse;
            // trying to get token
            Boolean isAuthentication = String.isNotBlank(req.getbody());
            isAuthentication = isAuthentication && req.getbody().contains('client_id');
            if(isAuthentication){
                mockToUse = tokenMock();
            }
            // doing a get request on docflow?
            Boolean isDocflowGetRequest = String.isNotBlank(req.getHeader('x-current-tenant-id'));
            if(isDocflowGetRequest){
                mockToUse = getRequestMock();
            }

            // Doing a get status?
            Boolean isGetStatusRequest = req.getEndpoint().contains(String.valueOf(REQUEST_ID_OF_DOCFLOW));
            if(isGetStatusRequest){
                mockToUse = docflowStatusMock();
            }

            Boolean isDownload = req.getEndpoint().contains(DOWNLOAD_URL);
            if(isDownload){
                mockToUse = downloadFileMock();
            }
            return mockToUse.respond(req);
        }

        protected virtual HttpCalloutMock tokenMock(){
            return new Crt_Helper_APIUtilsTest.APIMTokenHttpResponseSuccess();
        }

        protected virtual HttpCalloutMock getRequestMock(){
            return new Docflow_Success_GetRequest_MockHttp();
        }

        protected virtual HttpCalloutMock docflowStatusMock(){
            return new Docflow_Success_DocFlowStatus_MockHttp();
        }

        protected virtual HttpCalloutMock downloadFileMock(){
            return new Docflow_Success_Download_MockHttp();
        }
    }

    /**
     * Master Mock - auth error
     * Test name - authError
     */
    public virtual class AuthError extends Success {
        protected override HttpCalloutMock tokenMock(){
            return new Crt_Helper_APIUtilsTest.APIMTokenHttpResponseError();
        }
    }

    /**
     * Master Mock - getRequest error
     * Test Name - getRequest500Error
     */
    public virtual class GetRequest500Error extends Success {
        protected override HttpCalloutMock getRequestMock(){
            return new Docflow_Error500_GetRequest_MockHttp();
        }
    }


    /**
     * Master Mock - The get status will never contain a download URL so an error will be raised
     * Test Name - noDownloadURL
     */
    public virtual class NoDownloadURL extends Success {
        protected override HttpCalloutMock docflowStatusMock(){
            return new Docflow_Error_IncorrectStatus_MockHttp();
        }
    }

    /**
     * Master Mock - Download 404 error
     */
    public virtual class DocumentDownloadError extends Success {
        protected override HttpCalloutMock downloadFileMock(){
            return new Docflow_Error_Download_MockHttp();
        }
    }



    public class Docflow_Success_GetRequest_MockHttp implements HttpCalloutMock {

        
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200); // Simulating a successful response
            Map<String,Object> responseAsAMap = new Map<String,Object>();
            responseAsAMap.put('id', REQUEST_ID_OF_DOCFLOW);
            String responseAsAString = JSON.serialize(responseAsAMap);
            res.setBody(responseAsAString);
            return res;
        }
    }

    public class Docflow_Error500_GetRequest_MockHttp implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500); 
            return res;
        }
    }

    public class Docflow_Error_IncorrectStatus_MockHttp implements HttpCalloutMock {

        /**
         * This will keep on the same status and should raise an error
         */
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            Crt_Docflow_Service.DocflowStatus status = new Crt_Docflow_Service.DocflowStatus();
            status.status = 'generate-pdf';
            status.id = 123;
            String responseAsAString = JSON.serialize(status);
            res.setBody(responseAsAString);
            res.setStatusCode(200); 
            return res;
        }
    }

    public class Docflow_Success_DocFlowStatus_MockHttp implements HttpCalloutMock {

        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200); // Simulating a successful response
            
            // Build status
            
            
            Crt_Docflow_Service.DocflowResult result = new Crt_Docflow_Service.DocflowResult();
            result.url = DOWNLOAD_URL;


            Crt_Docflow_Service.DocflowState state = new Crt_Docflow_Service.DocflowState();
            state.code = 'sender-storage';
            state.result = result;


            Crt_Docflow_Service.DocflowStatus status = new Crt_Docflow_Service.DocflowStatus();
            status.status = 'success';
            status.states = new List<Crt_Docflow_Service.DocflowState>{state};
            status.id = 123;


            String responseAsAString = JSON.serialize(status);
            res.setBody(responseAsAString);
            return res;
        }
    }

    public class Docflow_Success_Download_MockHttp implements HttpCalloutMock {

        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200); // Simulating a successful response
            Blob fakeFile = Blob.toPdf('SuperFile');
            res.setBodyAsBlob(fakeFile);
            return res;
        }
    }

    public class Docflow_Error_Download_MockHttp implements HttpCalloutMock {

        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(404);
            return res;
        }
    }

    /**
     * Adaptor
     */
    private class TestDocfloAdaptor extends Crt_Docflow_Service.DocFlowDocumentAdaptor {
        public TestDocfloAdaptor(Id recordId){
            super(recordId);
        }
        public override Object getDataToSendToDocFlowAsSerializableObject(){
            Map<String , Object> testMap = new Map<String , Object>();
            testMap.put('titi', 'tata');
            return testMap;
        }

        public override String getDocflowTemplate(){
            return 'faketemplateName';
        }

        public override String getFileName(){
            return CONTENT_VERSION_PATH;
        }

        public override void onFinish(ContentVersion cv){
            System.debug('We are just testing, Do nothing ^^ ');
        }
    }
    
}