public class Crt_AfterRefreshDataUpdater_Batch implements Database.Batchable<sObject> , Database.Stateful{

    private static final String COMPONENT_NAME = 'Crt_AfterRefreshDataUpdater_Batch';

    private Schema.SObjectType targetType;
    private List<SObjectField> targetFields;
    private String appendValue;

    // for final count
    private Integer totalProcessed = 0;
    private Integer totalError = 0;

    public Crt_AfterRefreshDataUpdater_Batch(Schema.SObjectType sobjectType, List<SObjectField> fields, String valueToAppend){
        this.targetType = sobjectType;
        this.targetFields = fields;
        this.appendValue = valueToAppend;
    }

    public Database.QueryLocator start(Database.BatchableContext bc){
        String query = 'SELECT ';
        query += generateFieldsForSELECTClause();
        query += ' FROM ' + this.targetType.getDescribe().getName();
        query += ' WHERE ' + generateWhereClause();
        // The order by clause is here only to have a deterministic result to know which record will be managed next to next record...
        query += ' ORDER BY ' + generateOrderByClause();

        Crt_Helper_LogManager.info('Running this query to update fields: ' + query, COMPONENT_NAME, null);

        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<sObject> loopSobjectToModify){
        // Never execute in PROD
        Boolean isNotATestAndIsInPROD = ! Test.isRunningtest();
        isNotATestAndIsInPROD =  isNotATestAndIsInPROD && Crt_Helper_CommonUtils.isProd();
        if(isNotATestAndIsInPROD){
            Crt_Helper_LogManager.info('Preventing from executing in PROD', COMPONENT_NAME, null);
            return;
        }


        List<sObject> modifiedObjectList = new List<sObject>();
        for (SObject loopRecord : loopSobjectToModify) {
            for (SObjectField loopFieldToUpdate : targetFields) {
                Boolean skipRecord = skipRecord(loopRecord, loopFieldToUpdate);
                if(skipRecord){
                    continue;
                }
                
                String currentValue = (String) loopRecord.get(loopFieldToUpdate);
                String newValue = currentValue + appendValue;
                loopRecord.put(loopFieldToUpdate, newValue);
            }
            modifiedObjectList.add(loopRecord);
        }
        totalProcessed += modifiedObjectList.size();

        List<Database.SaveResult> results = Database.update(modifiedObjectList , false);
        for(Database.SaveResult loopResult : results){
            if(!loopResult.isSuccess()){
                totalError++;
                Crt_Helper_LogManager.pushDataBaseError(loopResult.getErrors(), COMPONENT_NAME, loopResult.getId());
            }
        }
        Crt_Helper_LogManager.flush();
    }

    private Boolean skipRecord(SOBject recordToManage , SObjectField fieldToManage){
        if(recordToManage.get(fieldToManage) == null){
            return true;
        }
        String currentValue = (String) recordToManage.get(fieldToManage);
        Boolean skipRecord = String.isBlank(currentValue) || currentValue.endsWith(appendValue);
        return skipRecord;
    }


    private String generateFieldsForSELECTClause(){
        Set<String> setOfFields = new Set<String>();
        for (SObjectField loopFieldToUpdate : targetFields) {
            setOfFields.add(loopFieldToUpdate.getDescribe().getName());
        }
        return String.join(setOfFields, ',');
    }
    

    private String generateWhereClause(){
        Set<String> setOfConditions = new Set<String>();
        for (SObjectField loopFieldToUpdate : targetFields) {
            String condition = loopFieldToUpdate.getDescribe().getName() + ' != null ';
            condition += ' AND (NOT ' + loopFieldToUpdate.getDescribe().getName() + ' LIKE \'%' + appendValue + '\')';
            condition = '(' + condition + ')';
            setOfConditions.add(condition);
        }
        return String.join(setOfConditions, ' OR ');
    }

    private String generateOrderByClause(){
        List<String> listOfOrderBy = new List<String>();
        for (SObjectField loopFieldToUpdate : targetFields) {
            String orderbyClause = loopFieldToUpdate.getDescribe().getName() + ' ASC';
            listOfOrderBy.add(orderbyClause);
        }
        return String.join(listOfOrderBy, ',');
    }

    public void finish(Database.BatchableContext bc){
        String logContent =  'The batch for ' + targetType.getDescribe().getName() + ' has completed. Total records updated: ' + totalProcessed + ' and error count ' + totalError;
        Crt_Helper_LogManager.info(logContent, COMPONENT_NAME, null);
    }
}