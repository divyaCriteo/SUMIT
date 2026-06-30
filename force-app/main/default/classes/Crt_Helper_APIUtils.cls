public with sharing class Crt_Helper_APIUtils {

    public static String CONTENT_TYPE_HEADER_APIM_AUTH = 'application/x-www-form-urlencoded';

    private static final Map<String, String> APIM_SERVICE_CACHE_TOKEN_MAP = new Map<String, String>();
    
    private static final String CLASS_NAME = 'Crt_Helper_APIUtils';
    
    private static final String CRT_DNB_TOKEN = 'dnbToken';
    
    public static String getAPIMToken(String externalServiceName){
        Crt_External_Service_Integration__mdt service = [
            SELECT
                DeveloperName,
                Crt_Named_Credential_API_Name__c,
                Crt_Scope__c
            FROM
                Crt_External_Service_Integration__mdt
            WHERE 
                DeveloperName = :externalServiceName
        ];
        return getAPIMToken(service);
    }

    public static String getAPIMToken(Crt_External_Service_Integration__mdt externalService){
        String externalServiceName = externalService.DeveloperName;
        
        if(APIM_SERVICE_CACHE_TOKEN_MAP.get(externalServiceName) == null){

            String apimNamedCredentialName = externalService.Crt_Named_Credential_API_Name__c;
            Http http = new Http();
            HttpRequest httpRequestToPerform = new HttpRequest();
            
            // Build the request to APIM: it's done with a named credential
            httpRequestToPerform.setEndpoint('callout:' + apimNamedCredentialName);
            httpRequestToPerform.setMethod('POST');
            httpRequestToPerform.setTimeout(2 * 60 * 1000);
            httpRequestToPerform.setHeader('Content-Type', CONTENT_TYPE_HEADER_APIM_AUTH);
            String requestBody = 'grant_type=client_credentials';
            requestBody += '&client_id={!$Credential.UserName}';
            requestBody += '&client_secret={!$Credential.Password}';
            String serviceScope = externalService.Crt_Scope__c;
            if(String.isNotBlank(serviceScope)){
                requestBody += '&scope=' + serviceScope;
            }
            httpRequestToPerform.setBody(requestBody);
            HTTPResponse apimHttpResponse = http.send(httpRequestToPerform);

            // deserialize response
            APIMResponseWrapper apimResponse = (APIMResponseWrapper) JSON.deserialize(apimHttpResponse.getBody(), APIMResponseWrapper.class);


            if(apimHttpResponse.getStatusCode() != 200){
                throw new HandledException(apimResponse.error);
            }
            APIM_SERVICE_CACHE_TOKEN_MAP.put(externalServiceName , apimResponse.access_token);


        }
        return APIM_SERVICE_CACHE_TOKEN_MAP.get(externalServiceName);
    }
	
     /**
    * @description : SF1-680:Call D&B Service to fetch the D&B authorization token
    * @return : String: The token generated
    */
    public static String getDNBAuthorizationToken(){
        String METHOD_NAME = 'getDNBAuthorizationToken';

        // Check Org Cache for existing token
        String token = (String) Cache.Org.get(CRT_DNB_TOKEN);
        if (token != null) {
            return token;
        }
        try{
            // Perform callout to retrieve new token
            Http http = new Http();
            HttpRequest httpRequestToPerform = new HttpRequest();
            httpRequestToPerform.setEndpoint('callout:Crt_Dnb_Named_Credential/v2/token');
            httpRequestToPerform.setMethod('POST');
            httpRequestToPerform.setHeader('Authorization', 'Basic ' + '{!$Credential.AuthorizationHeaderValue}');
            httpRequestToPerform.setHeader('Content-Type', 'application/json;charset=UTF-8');
            httpRequestToPerform.setBody('{"grant_type":"client_credentials"}');
            HTTPResponse res = http.send(httpRequestToPerform);
    
            // OK Scenario
            if(res.getStatusCode() == 200) {
                Map<String, Object> responseJSON = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                if(responseJSON != null) {
                    token = String.valueOf(responseJSON.get('access_token'));
                    Integer ttl = Integer.valueOf(responseJSON.get('expiresIn'));
                    
                    // Storing the Access Token in Org Cache
                    Cache.Org.put(CRT_DNB_TOKEN, token, ttl);
                    Crt_Helper_LogManager.debug('New token stored in cache with TTL: ' + ttl, CLASS_NAME,null);
                }
            }
            else{
                // Log error response
                String errorMessage = 'Error fetching D&B authorization token. HTTP Code: ' + res.getStatusCode() +
                                      ', Response: ' + res.getBody();
                Crt_Helper_LogManager.error(errorMessage, CLASS_NAME,null);
                throw new HandledException(errorMessage);
            }
        }
        catch (Exception e) {
            // Log exception details
            Crt_Helper_LogManager.error('Exception in ' + METHOD_NAME + ': ' + e.getMessage(), CLASS_NAME, null);
            throw new HandledException('Exception while retrieving D&B token: ' + e.getMessage());
    	}
        
        return token;
    }


    private class APIMResponseWrapper{
		public String access_token;
		public String resource;
		public String status;
		public String message;
		public String error;
		public String error_description;
	}


}