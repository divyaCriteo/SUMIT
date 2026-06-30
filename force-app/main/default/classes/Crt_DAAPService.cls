/**
 * @description       : DAAP Service integration Class to Sync Criteo User IDs to FP user IDs via DAAP.
 * @group             : 
 * @last modified on  : 08-01-2026
 * @last modified by  : 
**/
public  class Crt_DAAPService {
    public class DAAPException extends Exception {}
    
    // Minimal request wrapper that matches required DAAP request body
    public class DAAPRequestBody {
        public String statement;
        public String catalog;
        public String disposition;
        public String format;
        public String warehouse_id;
    }
    
    // Minimal response containers for the exact fields we need

    public static Crt_DAAP_Configuration__mdt getDAAPConfig(){
        Organization org = [SELECT OrganizationType,IsSandbox FROM Organization LIMIT 1];
        Crt_DAAP_Configuration__mdt DaapConfigData= new Crt_DAAP_Configuration__mdt();
        if(!org.isSandbox){
            DaapConfigData= [SELECT Id,Crt_Catalog__c,Crt_Disposition__c,Crt_Format__c,Crt_Statement_Prefix__c,Crt_Warehouse_Id__c,DeveloperName,Crt_Token__c,Crt_Endpoint__c FROM Crt_DAAP_Configuration__mdt where DeveloperName= 'DAAP_Prod' limit 1]; 
        }else{
            DaapConfigData =  [SELECT Id,Crt_Catalog__c,Crt_Disposition__c,Crt_Format__c,Crt_Statement_Prefix__c,Crt_Warehouse_Id__c,DeveloperName,Crt_Token__c,Crt_Endpoint__c FROM Crt_DAAP_Configuration__mdt where DeveloperName= 'DAAP_UAT' limit 1]; 
        }
        return DaapConfigData;
    }
    
    public static Map<String, String> getFpUserIds(List<String> criteoIds) {
        Map<String, String> outMap = new Map<String, String>();
        if (criteoIds == null || criteoIds.isEmpty()) {
            return outMap;
        }
        
        // 1) Load active metadata
        Crt_DAAP_Configuration__mdt cfg = getDAAPConfig();
        
        // 2) Build the SQL: metadata Statement_Prefix__c must end right before "IN" or include "... IN "
        // We ensure the list becomes IN ('id1','id2',...)
        String inList = buildSqlInList(criteoIds);
        String statement = cfg.Crt_Statement_Prefix__c + inList;
        
        // 3) Build JSON body
        DAAPRequestBody body = new DAAPRequestBody();
        body.statement    = statement;
        body.catalog      = cfg.Crt_Catalog__c;
        body.disposition  = cfg.Crt_Disposition__c;
        body.format       = cfg.Crt_Format__c;
        body.warehouse_id = cfg.Crt_Warehouse_Id__c;
        
        // 4) Prepare HTTP callout using Named Credential + Path
        HttpRequest req = new HttpRequest();
        req.setEndpoint(cfg.Crt_Endpoint__c);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Authorization', 'Bearer '+ cfg.Crt_Token__c);
        req.setTimeout(20000);
        req.setBody(JSON.serialize(body));
        
        // 5) Send
        Http http = new Http();
        HttpResponse res = new HttpResponse();
        res = http.send(req);
        
        // 6) Basic HTTP check
        Integer code = res.getStatusCode();
        
        if (code == null || code < 200 || code >= 300) {
            throw new DAAPException('DAAP HTTP ' + code + ': ' + res.getStatus() + ' - ' + res.getBody());
        }
        if (String.isBlank(res.getBody())) {
            return outMap; // nothing to map
        }

        String state = 'PENDING';
        Integer retryCount = 0;
        while(state == 'PENDING' && retryCount < 3){
            res = http.send(req);
            Map<String,Object> resMap = new Map<String,Object>();
            if(res.getStatusCode() == 200){
                resMap = (Map<String,Object>) JSON.deserializeUntyped(res.getBody());
                Map<String,Object>  statusMap = (Map<String,Object>)resMap.get('status');
                state = (String)statusMap.get('state'); 
            }
            retryCount++;
        }
        
        
        // 7) Parse JSON
        List<Object> data_array = new List<Object>();
        try {
            System.debug('Body' +res.getBody());
            Map<String,Object> resMap = new Map<String,Object>();
            if(res.getStatusCode() == 200){
               resMap = (Map<String,Object>) JSON.deserializeUntyped(res.getBody());
               Map<String,Object>  statusMap = (Map<String,Object>)resMap.get('status');
               if(statusMap.get('state') == 'SUCCEEDED'){
                  Map<String,Object>  resultMap = (Map<String,Object>)resMap.get('result');
                  data_array = (List<Object>)resultMap.get('data_array');
                 
                
               }
            }
           
        } catch (Exception ex) {
            throw new DAAPException('Failed to parse DAAP response: ' + ex.getMessage());
        }
        
        for (Object row : data_array) {
            if (row == null) continue;
            List<Object> obj = (List<Object>)row;
            String key   = String.valueOf(obj[0]);
            String value = String.valueOf(obj[1]);
            
            if (!String.isBlank(key) && !String.isBlank(value)) {
                outMap.put(key, value);
            }
        }
        
        return outMap;
    }
    
    public static String buildSqlInList(List<String> ids) {
        if (ids == null || ids.isEmpty()) {
            return ' ()';
        }
        return ' (' + String.join(ids, ',') + ')';
    }
    
    
    
}