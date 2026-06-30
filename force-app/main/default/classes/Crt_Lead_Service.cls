/** 
* @description       : Service class for handling Lead-related business logic.
* @test Class        : Crt_Lead_ServiceTest
**/
public with sharing class Crt_Lead_Service {
    private static final String CLASS_NAME = 'Crt_Lead_Service';
    private static final String PHASE_MIGRATION = 'Lead transfer SF0-SF1';
    private static final String STATUS_DISQUALIFIED = 'Disqualified';
    private static final String LEAD_REENGAGEMENT = 'Marketing re-engagement';
    private static final String TYPE_LEAD_STATUS_UPDATE = 'Lead Status Update';
    private static final String TYPE_LEAD_PRODUCTINTEREST_UPDATE = 'Lead Product Interest Update';
    private static final String TYPE_LEAD_REENGAGEMENT_UPDATE = 'Lead Re-engagement Update';
    
    /**
* @description Detetts the lead records that are eligible for disqualification and re-engagement sync based on specific criteria and creates downstream request records for them.
* @param newList List of new Lead records from the trigger context
* @param oldMap Map of old Lead records by Id for change detection
*/
    public static void leadDisqualificationAndReEngagementSync(List<Lead> newList, Map<Id, Lead> oldMap) {
        List<Crt_Downstream_Request__c> downstreamReqList = new List<Crt_Downstream_Request__c>();
        List<Database.SaveResult> saveResults = new List<Database.SaveResult>();
        
        try {
            Id marketingRTId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName()
                .get('Crt_RT_Marketing_Management').getRecordTypeId();
            
            for (Lead ld : newList) {
                Lead oldLd = oldMap.get(ld.Id);
                
                //Check Product_Interest__c not contains below values
                Set<String> notIncludeValues = new Set<String>{
                    'Retail media for Brands','Retail Media for Retailers','Retail Media',
                        'Retail media for retails - Onsite','Retail media for retails - Offsite',
                        'Retail media for brands - Onsite','Retail media for brands - Offsite'};
                Set<String> selectedValues = new Set<String>();
                if(String.isNotBlank(ld.Crt_Product_Interest__c)){
                    selectedValues.addAll(ld.Crt_Product_Interest__c.split(';'));
                }
                
                set<String> intersection = selectedValues.clone();
                intersection.retainAll(notIncludeValues);
                //End
                
                // Sync Criteria: Status changes to Disqualified + SF0 source
                if (ld.Status.equals(STATUS_DISQUALIFIED) && oldLd.Status != STATUS_DISQUALIFIED &&
                    ld.Crt_SourceMigrationID__c != null && ld.Crt_MigrationPhase__c != null && ld.Crt_MigrationPhase__c.equals(PHASE_MIGRATION)) {
                        downstreamReqList.add(getDownstreamReqRecord(ld, marketingRTId, TYPE_LEAD_STATUS_UPDATE));
                    }
                
                // Sync Criteria: Re-engagement changes to 'Marketing re-engagement' + SF0 source Data
               else if (ld.Crt_ReEngagement__c != null && ld.Crt_ReEngagement__c.equals(LEAD_REENGAGEMENT) &&
                    oldLd.Crt_ReEngagement__c != LEAD_REENGAGEMENT && ld.Crt_MigrationPhase__c != null && ld.Crt_MigrationPhase__c.equals(PHASE_MIGRATION) &&
                    ld.Crt_SourceMigrationID__c != null) {
                        downstreamReqList.add(getDownstreamReqRecord(ld, marketingRTId, TYPE_LEAD_REENGAGEMENT_UPDATE));
                    }
                
                // Sync Criteria: Send Product Interest + SF0 source Data 02-25-2026
               else if (intersection.isEmpty() && ld.Crt_Transfer_to_SF0__c.equals(true) && ld.Crt_SourceMigrationID__c != null && ld.Crt_MigrationPhase__c != null && ld.Crt_MigrationPhase__c.equals(PHASE_MIGRATION)) {
                    downstreamReqList.add(getDownstreamReqRecord(ld, marketingRTId, TYPE_LEAD_PRODUCTINTEREST_UPDATE));
                }
            }
            
            if (!downstreamReqList.isEmpty()) {
                saveResults = Database.insert(downstreamReqList, false);
                processInsertResults(saveResults);
            }
        } catch (Exception ex) { 
            Crt_Helper_LogManager.pushError(ex, CLASS_NAME, 'leadDisqualificationAndReEngagementSync'); Crt_Helper_LogManager.flush(); 
        }
    }
    
    /**
* @description Creates a downstream request record for lead synchronization.
* @param leadRecord The Lead record triggering the downstream request
* @param marketingRTId The record type ID for marketing management requests
* @param type The type of request (e.g., 'Lead Status Update', 'Lead Re-engagement Update')
* @return A configured Crt_Downstream_Request__c record ready for insertion
*/
    private static Crt_Downstream_Request__c getDownstreamReqRecord(Lead leadRecord, Id marketingRTId, String type){
        return new Crt_Downstream_Request__c(
            RecordTypeId = marketingRTId,
            Crt_Lead__c = leadRecord.Id,
            Crt_Object__c = 'Lead',
            Crt_Type__c = type,
            Crt_Operation__c = 'Update',
            Crt_Status__c = 'In progress'
        );
    }
    
    /**
* @description Processes the results from a Database.insert operation and logs any errors.
* @param saveResults List of Database.SaveResult from the insert operation
*/
    private static void processInsertResults(List<Database.SaveResult> saveResults) {
        for (Database.SaveResult sr : saveResults) {
            if (!sr.isSuccess()) {
                for (Database.Error err : sr.getErrors()) {
                    Crt_Helper_LogManager.pushError('Status Code: ' + err.getStatusCode() +'; Error Fields: ' + String.valueOf(err.getFields()) + '; Error Message: ' + err.getMessage(), CLASS_NAME, sr.getId());
                }
            }
        } Crt_Helper_LogManager.flush();
    }
}