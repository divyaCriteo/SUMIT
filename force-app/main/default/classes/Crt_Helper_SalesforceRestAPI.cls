public  class Crt_Helper_SalesforceRestAPI {

    public static final String SALESFORCE_REST_API_VERSION = 'v61.0';
    


    public static Id insertWithSalesforceRESTAPI(Object objectToInsert, String objectAPINameToHandle){
        Http http = new Http();

        // Calculate URL
        String restUrlForTheRequest = URL.getOrgDomainUrl().toExternalForm();
        restUrlForTheRequest += '/services/data/' + SALESFORCE_REST_API_VERSION + '/sobjects/';
        restUrlForTheRequest += objectAPINameToHandle + '/';

        // Serialize Object to JSON
        String objectAsAJSONStringForPayload = JSON.serialize(objectToInsert);

        HttpRequest selfHTTPRequestToSalesforce = new HttpRequest();
        selfHTTPRequestToSalesforce.setEndpoint(restUrlForTheRequest);
        selfHTTPRequestToSalesforce.setBody(objectAsAJSONStringForPayload);
        selfHTTPRequestToSalesforce.setHeader('Authorization', 'OAuth ' + UserInfo.getSessionId());
        selfHTTPRequestToSalesforce.setHeader('Content-Type', 'application/json');
        selfHTTPRequestToSalesforce.setMethod('POST');

        HttpResponse salesforceResponse = http.send(selfHTTPRequestToSalesforce);
        Boolean httpCalloutIsSuccess = salesforceResponse.getStatusCode() == 200;
        httpCalloutIsSuccess = httpCalloutIsSuccess || salesforceResponse.getStatusCode() == 201;
        httpCalloutIsSuccess = httpCalloutIsSuccess || salesforceResponse.getStatusCode() == 204;
        if(! httpCalloutIsSuccess){
            String errorMessage = 'An Error occured while self-calling Salesforce. Status code is [' + salesforceResponse.getStatusCode();
            errorMessage += '] Response body is [' + salesforceResponse.getBody();
            errorMessage += ']';
            throw new HandledException(errorMessage);
        }
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(salesforceResponse.getBody());
        Id objectId = (Id) result.get('id');
        return objectId;
    }

    public static Id insertWithSalesforceRESTAPI(SObject objectToInsert){
        return insertWithSalesforceRESTAPI(objectToInsert, objectToInsert.getSObjectType().getDescribe().getName());
    }
}