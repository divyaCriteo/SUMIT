/**
 * @description       : Batch Class to Sync Criteo User IDs to FP user IDs via DAAP and upsert custom object.
 * @author            : Priyanka Gupta
 * @group             : 
 * @last modified on  : 08-01-2026
 * @last modified by  : 07-05-2026 - Rajni Kant Roy | LTM | SF1-29366
**/
public class Crt_FPNAUserSyncBatch implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful {
    public class Crt_FPNAUserSyncBatchException extends Exception {}
    private static final String WAREHOUSE_ID_CATALOG_SEPARATOR_IN_CONFIGURATION = '#';
    public static Crt_External_Service_Integration__mdt DAAP_SERVICE;
    private static Organization cachedOrg;
    private static final String DAAP_EXTERNAL_SERVICE_API_NAME = 'DAAP_DATABRICKS_EXTERNAL_SERVICE';

    public List<Crt_Account_Strategist_FP_N_User_Detail__c> asfpnaProcessedRecords = new List<Crt_Account_Strategist_FP_N_User_Detail__c>();
	public Database.QueryLocator start(Database.BatchableContext bc) {
    
    Map<String, Crt_ApproverDetailSettings__c> adMap = Crt_ApproverDetailSettings__c.getAll();
    Set<String> profiles = new Set<String>();

    for(String key : adMap.keyset()){
        if(key != null && Crt_ApproverDetailSettings__c.getValues(key) != null && Crt_ApproverDetailSettings__c.getValues(key).Crt_Finance_Profiles__c != null){
            profiles.add(Crt_ApproverDetailSettings__c.getValues(key).Crt_Finance_Profiles__c);
        }
    }

    if (Test.isRunningTest()) {
        return Database.getQueryLocator([
            SELECT Id, Crt_Criteo_ID__c
            FROM User
            WHERE Profile.Name IN :profiles
            AND Crt_Criteo_ID__c != null
            LIMIT 1
        ]);
    }

    return Database.getQueryLocator([
        SELECT Id, Crt_Criteo_ID__c
        FROM User
        WHERE Profile.Name IN :profiles
        AND Crt_Criteo_ID__c != null
    ]);
}

    public void execute(Database.BatchableContext bc, List<User> scope) {
       if (scope.isEmpty()) return;

        List<String> criteoIdsForDAAP = new List<String>();
        List<Decimal> criteoIds = new List<Decimal>();
        // Collect Criteo IDs per user
        Map<String, User> userByCriteoId = new Map<String, User>();
        for (User u : scope) {
            if (u.Crt_Criteo_ID__c != null) {
                criteoIdsForDAAP.add(String.valueOf(u.Crt_Criteo_ID__c));
                criteoIds.add(u.Crt_Criteo_ID__c);
            }
        }

        if (criteoIdsForDAAP.isEmpty()) return;

        // Call DAAP in bulk to resolve FP user IDs.
        Map<String, String> fpIdByCriteoId = new Map<String, String>();
        try {
            fpIdByCriteoId = getFpUserIds(criteoIdsForDAAP);
        } catch (Exception ex) {
            System.debug('DAAP bulk call failed: ' + ex.getMessage());
            return;
        }

        // Build records to upsert
        List<Crt_Account_Strategist_FP_N_User_Detail__c> aSFNPUpsert = new List<Crt_Account_Strategist_FP_N_User_Detail__c>();

        for (Decimal criteoId : criteoIds) {
            Crt_Account_Strategist_FP_N_User_Detail__c rec = new Crt_Account_Strategist_FP_N_User_Detail__c();
            rec.Crt_AS_ASM_User_CriteoId__c     = criteoId; // external id / unique identifier
            if(fpIdByCriteoId.get(String.valueOf(criteoId)) != null){
                 rec.Crt_FP_A_User_Criteo_Id__c      = Decimal.valueOf(fpIdByCriteoId.get(String.valueOf(criteoId)));
            }
           
            aSFNPUpsert.add(rec);
        }
        if(!aSFNPUpsert.isEmpty()){
            upsert aSFNPUpsert Crt_AS_ASM_User_CriteoId__c;
            asfpnaProcessedRecords.addAll(aSFNPUpsert);
        } 
        
    }

    public void finish(Database.BatchableContext bc) {
        List<Decimal> AllAsmCretioIds = new List<Decimal>();
       if(!asfpnaProcessedRecords.isEmpty()){
            for(Crt_Account_Strategist_FP_N_User_Detail__c asfpna: asfpnaProcessedRecords ){
                if(asfpna.Crt_AS_ASM_User_CriteoId__c != null){
                    AllAsmCretioIds.add(asfpna.Crt_AS_ASM_User_CriteoId__c);
                }   
            }
            if(AllAsmCretioIds.size() > 0){
            if (!Test.isRunningTest()) {
                System.enqueueJob(
                new Crt_FPNAUserApproverSync_Queue(AllAsmCretioIds)
              );
}            }
       }
    }
    private static Organization getCurrentOrg() {
        if (cachedOrg == null) {
            cachedOrg = [SELECT OrganizationType, IsSandbox FROM Organization LIMIT 1];
        }
        return cachedOrg;
    }
    
    private static Boolean isSandbox() {
        return getCurrentOrg().IsSandbox;
    }
    
    public static String getStatement() {
        return isSandbox() ? System.Label.crt_DaaP_Query_sandbox: System.Label.crt_DaaP_Query ;
    }
    
    private static Crt_External_Service_Integration__mdt getExternalService(){
        if(DAAP_SERVICE == null){
            DAAP_SERVICE = [
                SELECT
                    Crt_API_Token__c,
                    Crt_API_Endpoint_URL__c,
                    Crt_Scope__c
                FROM
                    Crt_External_Service_Integration__mdt
                WHERE
                    DeveloperName = :DAAP_EXTERNAL_SERVICE_API_NAME
            ];
        }
        return DAAP_SERVICE;
    }
	
	public static Map<String, String> getFpUserIds(List<String> criteoIds) {
        Map<String, String> outMap = new Map<String, String>();
        if (criteoIds == null || criteoIds.isEmpty()) {
            return outMap;
        }
        
        Crt_External_Service_Integration__mdt daapService = getExternalService();
        String[] warehouseIdAndCatalog = daapService.Crt_Scope__c.split(WAREHOUSE_ID_CATALOG_SEPARATOR_IN_CONFIGURATION);
        String warehouseId = warehouseIdAndCatalog[0];
        String catalog = warehouseIdAndCatalog[1];
        
        // 1) Build the SQL: metadata Statement_Prefix__c must end right before "IN" or include "... IN "
        // We ensure the list becomes IN ('id1','id2',...)
        String inList = buildSqlInList(criteoIds);
        String statement = getStatement() + inList;
        
        // 2) Build JSON body
        DAAPRequestBody queryWrapper = new DAAPRequestBody();
        queryWrapper.statement = statement;
        queryWrapper.catalog = catalog;
        queryWrapper.disposition = 'INLINE';
        queryWrapper.format = 'JSON_ARRAY';
        queryWrapper.warehouse_id = warehouseId;
        
        // 3) Prepare HTTP callout using Named Credential + Path
        HttpRequest databricksHttpRequest = new HttpRequest();
        databricksHttpRequest = Crt_Helper_DaaP.buildHttpRequest(JSON.serialize(queryWrapper));
        
        // 4) Send
        Http http = new Http();
        HttpResponse res = new HttpResponse();
        res = http.send(databricksHttpRequest);
        
        // 5) Basic HTTP check
        Integer code = res.getStatusCode();
        
        if (code == null || code < 200 || code >= 300) {
            throw new Crt_FPNAUserSyncBatchException('DAAP HTTP ' + code + ': ' + res.getStatus() + ' - ' + res.getBody());
        }
        if (String.isBlank(res.getBody())) {
            return outMap; // nothing to map
        }

        String state = 'PENDING';
        Integer retryCount = 0;
        while(state == 'PENDING' && retryCount < 3){
            res = http.send(databricksHttpRequest);
            Map<String,Object> resMap = new Map<String,Object>();
            if(res.getStatusCode() == 200){
                resMap = (Map<String,Object>) JSON.deserializeUntyped(res.getBody());
                Map<String,Object>  statusMap = (Map<String,Object>)resMap.get('status');
                state = (String)statusMap.get('state'); 
            }
            retryCount++;
        }
        
        // 6) Parse JSON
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
            throw new Crt_FPNAUserSyncBatchException('Failed to parse DAAP response: ' + ex.getMessage());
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
    
    public class DAAPRequestBody {
        public String statement;
        public String catalog;
        public String disposition;
        public String format;
        public String warehouse_id;
    }
}