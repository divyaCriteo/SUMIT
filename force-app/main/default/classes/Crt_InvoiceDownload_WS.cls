public with sharing class Crt_InvoiceDownload_WS {
    @AuraEnabled
    public static Map<String, Object> downloadInvoicePdf(String invoiceUri) {

        try {
            String token = Crt_Helper_APIUtils.getAPIMToken('Crt_Ext_DS_Azure_ClientCredentia');
            String dxpEndpoint = getExternalServiceEndpoint('Crt_Ext_Dxp_Get_Blob_Content');

            Http http = new Http();
            HttpRequest request = new HttpRequest();

            request.setEndpoint(dxpEndpoint);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Authorization', 'Bearer ' + token);
            request.setBody(JSON.serialize(new Map<String, Object>{'blob' => invoiceUri}));
            request.setTimeout(60000);

            HttpResponse httpRes = http.send(request);

            if (httpRes.getStatusCode() == 200) {
                Blob pdfBlob = httpRes.getBodyAsBlob();
                String base64Data = EncodingUtil.base64Encode(pdfBlob);
                
                String contentType = 'application/pdf';
                String fileName = invoiceUri.substringAfterLast('/').substringBefore('.pdf') + '.pdf';

                return new Map<String, Object>{
                    'success' => true,
                    'contentType' => contentType,
                    'fileName' => fileName,
                    'base64Data' => base64Data
                };
            } else {
                Crt_Helper_LogManager.error('Failed to fetch PDF. Status: ' + httpRes.getStatus(), 'Crt_InvoiceDownload_WS', null);
                throw new AuraHandledException('Failed to fetch PDF. Status: ' + httpRes.getStatus());
            }
        } catch (Exception e) {
            Crt_Helper_LogManager.error('Error occurred while downloading invoice PDF: ' + e.getMessage(), 'Crt_InvoiceDownload_WS',null);
            throw new AuraHandledException('Error: ' + e.getMessage());
        }
    }

    private static String getExternalServiceEndpoint(String serviceName) {
        Crt_External_Service_Integration__mdt service = [SELECT Crt_API_Endpoint_URL__c FROM Crt_External_Service_Integration__mdt WHERE DeveloperName = :serviceName LIMIT 1];
        return service.Crt_API_Endpoint_URL__c;
    }
}