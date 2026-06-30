@isTest
public class Crt_InvoiceDownload_WSTest {

    private static final String MOCK_PDF_URL = 'https://example.com/invoices/invoice123.pdf';
    private static final String API_ENDPOINT = 'https://dev.dxp.criteois.com/x-salesforceone/v1/api/get-blob-content';
    private static final String NAMED_CREDENTIAL = 'Crt_Ext_DS_Azure_ClientCredentia';
    private static final String SERVICE_NAME = 'Crt_Ext_Dxp_Get_Blob_Content';
    
    @isTest
    static void testDownloadInvoicePdfSuccess() {
        Test.setMock(HttpCalloutMock.class, new SuccessMock());
        
        Test.startTest();
        Map<String, Object> result = Crt_InvoiceDownload_WS.downloadInvoicePdf(MOCK_PDF_URL);
        Test.stopTest();
        
        System.assertEquals(true, result.get('success'), 'Expected success to be true');
        System.assertEquals('application/pdf', result.get('contentType'), 'Expected PDF content type');
        System.assertEquals('invoice123.pdf', result.get('fileName'), 'Expected correct file name');
        System.assertNotEquals(null, result.get('base64Data'), 'Expected base64 data to be present');
        
        String base64Data = (String)result.get('base64Data');
        Blob pdfBlob = EncodingUtil.base64Decode(base64Data);
        System.assert(pdfBlob.size() > 0, 'PDF blob should not be empty');
    }
    
    @isTest
    static void testDownloadInvoicePdfTokenError() {
        Test.setMock(HttpCalloutMock.class, new TokenErrorMock());
        
        Test.startTest();
        try {
            Crt_InvoiceDownload_WS.downloadInvoicePdf(MOCK_PDF_URL);
            System.assert(false, 'Expected an exception for token error');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('exception'), 'Expected script thrown exception');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testDownloadInvoicePdfHttpError() {
        Test.setMock(HttpCalloutMock.class, new HttpErrorMock());
        
        Test.startTest();
        try {
            Crt_InvoiceDownload_WS.downloadInvoicePdf(MOCK_PDF_URL);
            System.assert(false, 'Expected an exception for HTTP error');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('exception'), 'Expected script thrown exception');
        }
        Test.stopTest();
    }

    public virtual class SuccessMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            String endpoint = req.getEndpoint();
            if (endpoint != null) {
                String lowerEp = endpoint.toLowerCase();
                if (lowerEp.contains('named_credential') || lowerEp.contains('oauth2/token')){
                    return getTokenResponse();
                } else {
                    return getPdfResponse();
                }
            }
            // Fallback for any other endpoint: return a JSON body instead of empty response to avoid JSON parsing errors
            HttpResponse res = new HttpResponse();
            res.setStatusCode(404);
            res.setStatus('Not Found');
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"error":"not_found","message":"Endpoint not mocked"}');
            return res;
        }
        
        protected virtual HttpResponse getTokenResponse() {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"access_token":"mockedAccessToken123","token_type":"Bearer","expires_in":3600}');
            return res;
        }
        
        protected virtual HttpResponse getPdfResponse() {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/pdf');
            Blob pdfContent = Blob.valueOf('%PDF-1.5\n1 0 obj\n<</Type/Catalog>>\nendobj\n%%EOF');
            res.setBodyAsBlob(pdfContent);
            return res;
        }
    }
    
    public class TokenErrorMock extends SuccessMock {
        protected override HttpResponse getTokenResponse() {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(401);
            res.setStatus('Unauthorized');
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"error":"invalid_client","error_description":"Invalid client credentials"}');
            return res;
        }
    }
    
    public class HttpErrorMock extends SuccessMock {
        protected override HttpResponse getPdfResponse() {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setStatus('Internal Server Error');
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"error":"server_error","message":"Server error occurred"}');
            return res;
        }
    }
}