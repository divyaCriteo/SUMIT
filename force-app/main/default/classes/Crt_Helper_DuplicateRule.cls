/**
 * @description       : 
 * @author            : Niladri Chakraborty(Salesforce)
 * @group             : 
 * @last modified on  : 10-17-2024
 * @last modified by  : Niladri Chakraborty(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   10-10-2024   Niladri Chakraborty(Salesforce)   Initial Version 
**/
public inherited sharing class Crt_Helper_DuplicateRule {
    
    public static List< Map<String,Object>> getDuplicateResults(List<Sobject> objectsToInsert){
        List<Datacloud.FindDuplicatesResult> findDupeResults = Datacloud.FindDuplicates.findDuplicates(objectsToInsert);
        List<Datacloud.DuplicateResult>  duplicateResults = findDupeResults[0].getDuplicateResults();
        System.debug(JSON.serializePretty(duplicateResults));
        List< Map<String,Object>> duplicateResponseList = new List< Map<String,Object>>();
        for (Datacloud.DuplicateResult dupeResult : findDupeResults[0].getDuplicateResults()) {
            Map<String,Object> duplicateResponse = new Map<String, Object>();
            duplicateResponseList.add(duplicateResponse);
            duplicateResponse.put('AllowSave',dupeResult.isAllowSave());
            duplicateResponse.put('ErrorMessage',dupeResult.getErrorMessage());
            List<SObject> matchedRecords = new List<SObject>();
            duplicateResponse.put('MatchedRecords',matchedRecords);
            for (Datacloud.MatchResult matchResult : dupeResult.getMatchResults()) {
                for (Datacloud.MatchRecord matchRecord : matchResult.getMatchRecords()) {
                    Sobject dupeObj = matchRecord.getRecord();
                    matchedRecords.add(dupeObj);
                }
            }
        }
        return duplicateResponseList;
    }
    public static Map<String,Object> upsertDuplicateRecords(SObject objectToDML,boolean isInsert){
        Database.DMLOptions dml = new Database.DMLOptions(); 
        dml.DuplicateRuleHeader.allowSave = true;
        Map<String,Object> databaseResponse = new Map<String,Object>();
        try{
            AccessType accType = isInsert ? AccessType.CREATABLE : AccessType.UPDATABLE;
            SObjectAccessDecision decision = Security.stripInaccessible(accType,New List<SObject>{objectToDML});
            SObject strippedObject  = decision.getRecords()[0];
            Database.SaveResult sr = isInsert ? Database.insert(strippedObject, dml, AccessLevel.USER_MODE) : Database.update(strippedObject, dml, AccessLevel.USER_MODE);
            
            if (sr.isSuccess()) {
                // Operation was successful, so get the ID of the record that was processed
                databaseResponse.put('SuccessRecordId', sr.getId());
            }
            else {
                // Operation failed, so get all errors  
                Object errors =  sr.getErrors(); 
                databaseResponse.put('Errors', errors);
            }
        }
        catch(Exception e){
            System.debug(e.getStackTraceString());
            System.debug(e.getMessage());
            Crt_Helper_LogManager.pushError(e , 'Crt_Helper_DuplicateRule.upsertDuplicateRecords', null);
        }
        return databaseResponse;
        
    }
    
}