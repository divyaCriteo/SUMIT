public inherited sharing class Crt_Account_BillingLegalEntity_Service {
    
    public static final Integer DUN_AND_BRADSTREET_DNB_DUNS_LENGHT = 9;
    
    private static final String CLASS_NAME = 'Crt_Account_BillingLegalEntity_Service'; 
    
    public static void handleUpdateMonitoring(List<Account> newList, Map<Id, Account> oldAccountMap) {
        
        Map<String , Crt_DNB_Monitoring_Queue.API_ACTION> mapOfDunsToActionToPerform = mapDunsWithActionToPerformOnDNB_API(newList , oldAccountMap);
        String log = 'Identified these DUNS to be added / removed from monitoring : please check details' + mapOfDunsToActionToPerform;
        Crt_Helper_LogManager.pushInfo(log, CLASS_NAME , null);
        if(mapOfDunsToActionToPerform.isEmpty()){
            return;
        }
        Queueable updateMonitoringJob = new Crt_DNB_Monitoring_Queue(mapOfDunsToActionToPerform);
        System.enqueueJob(updateMonitoringJob);
    }
    
    
    @testVisible
    private static Map<String , Crt_DNB_Monitoring_Queue.API_ACTION> mapDunsWithActionToPerformOnDNB_API(List<Account> newList, Map<Id, Account> oldAccountMap){
        Map<String , Crt_DNB_Monitoring_Queue.API_ACTION> mapOfDunsToActionToPerform = new Map<String , Crt_DNB_Monitoring_Queue.API_ACTION>();
        Boolean isInsert = oldAccountMap == null;
        
        for(Account loopLegalEntity : newList){
            
            // Did the checkbox changed
            Boolean checkBoxValueChanged = isInsert;
            checkBoxValueChanged = checkBoxValueChanged || Crt_Helper_FieldUtils.fieldValueChanged(oldAccountMap , loopLegalEntity , Schema.Account.Crt_DB_Risk_Monitoring__c.getDescribe().getName());
            
            // Did the DUNS changed
            Boolean dunsValueChanged = isInsert;
            dunsValueChanged = isInsert || Crt_Helper_FieldUtils.fieldValueChanged(oldAccountMap , loopLegalEntity , Schema.Account.Crt_DUNS_Number__c.getDescribe().getName());
            
            // Did is the DUNS a valid one
            Boolean dunsIsAValidOne = isValidDuns(loopLegalEntity);
            
            Boolean createMonitoring = checkBoxValueChanged;
            createMonitoring = createMonitoring || dunsValueChanged;
            createMonitoring = createMonitoring && dunsIsAValidOne;
            createMonitoring = createMonitoring && loopLegalEntity.Crt_DB_Risk_Monitoring__c;
            
            Boolean removeMonitoring = checkBoxValueChanged && ! loopLegalEntity.Crt_DB_Risk_Monitoring__c;
            removeMonitoring = removeMonitoring || (dunsValueChanged && loopLegalEntity.Crt_DB_Risk_Monitoring__c);
            // no monitoring removal if we are on insert
            removeMonitoring = removeMonitoring && ! isInsert;
            
            
            if(createMonitoring){
                mapOfDunsToActionToPerform.put(loopLegalEntity.Crt_DUNS_Number__c, Crt_DNB_Monitoring_Queue.API_ACTION.ADD);
            }
            
            if(removeMonitoring){
                // We need the old DUNS
                Account oldLegalEntity = oldAccountMap.get(loopLegalEntity.Id);
                mapOfDunsToActionToPerform.put(oldLegalEntity.Crt_DUNS_Number__c, Crt_DNB_Monitoring_Queue.API_ACTION.REMOVE);
            }
        }
        return mapOfDunsToActionToPerform;
    }
    
    
    //Delete Duns number
    public static void handleDeleteMonitoring(Map<Id, Account> oldAccountMap){
        Map<String , Crt_DNB_Monitoring_Queue.API_ACTION> mapOfDunsToActionToPerform = new Map<String , Crt_DNB_Monitoring_Queue.API_ACTION>();
        for(Account loopDeletedLegalEntity : oldAccountMap.values()){
            Boolean removeMonitoring = String.isNotBlank(loopDeletedLegalEntity.Crt_DUNS_Number__c);
            removeMonitoring = removeMonitoring && loopDeletedLegalEntity.Crt_DB_Risk_Monitoring__c;
            if(removeMonitoring){
                mapOfDunsToActionToPerform.put(loopDeletedLegalEntity.Crt_DUNS_Number__c, Crt_DNB_Monitoring_Queue.API_ACTION.REMOVE);
            }
        }
        String log = 'Identified these DUNS to be removed from monitoring : please check details' + mapOfDunsToActionToPerform;
        Crt_Helper_LogManager.pushInfo(log, CLASS_NAME , null);
        if(mapOfDunsToActionToPerform.isEmpty()){
            return;
        }
        Queueable updateMonitoringJob = new Crt_DNB_Monitoring_Queue(mapOfDunsToActionToPerform);
        System.enqueueJob(updateMonitoringJob);
        
    } 
    
    
    private static Boolean isValidDuns(Account legalEntity){
        String dunsNumber = legalEntity.Crt_DUNS_Number__c;
        return String.isNotEmpty(dunsNumber) && dunsNumber.length() == DUN_AND_BRADSTREET_DNB_DUNS_LENGHT;
    }
    
    
        /**
         * @description
         *  This method updates Compliance-related fields on Account records.
         *  It is designed to be called ONLY from an AFTER UPDATE trigger.
         *  1) Compliance Review Update:
         *     - If Crt_Due_Diligences_Final_Status__c changes,
         *       then Crt_Compliance_Review__c is updated based on
         *       the mapped status values.
         *  2) Next Planned Compliance Review Update:
         *     - Update Crt_Next_Planned_Compliance_Review__c ONLY IF:
         *         a) Crt_Compliance_Date__c has changed, AND
         *         b) The new Crt_Compliance_Date__c value is NOT NULL.
         *     - If the Compliance Date is cleared (set to NULL),
         *       then DO NOT update or modify the Next Planned Compliance Review.
         */
        public static void updateComplianceFields(List<Account> newList, Map<Id, Account> oldAccountMap) {
        try {
            List<Account> accountsToUpdate = new List<Account>();
            for (Account acc : newList) {
            Account oldAcc = oldAccountMap.get(acc.Id);
            Account toUpdate = new Account(Id = acc.Id);
            Boolean needsUpdate = false;
            // Check if Due Diligences Status changed
            Boolean statusChanged = (acc.Crt_Due_Diligences_Status__c != oldAcc.Crt_Due_Diligences_Status__c)||
                                    (acc.Crt_Due_Diligences_Final_Status__c != oldAcc.Crt_Due_Diligences_Final_Status__c);
            if (statusChanged&& acc.Crt_Due_Diligences_Status__c!=null) {
                String compReview = null;
                String status = acc.Crt_Due_Diligences_Status__c.trim();
                if (status.equalsIgnoreCase('screening_in_progress')) {
                    compReview = 'Not Started Compliance review';
                } else if (status.equalsIgnoreCase('fpm_in_progress')) {
                    compReview = 'Pending compliance review';
                } else if (status.equalsIgnoreCase('fpm_done')&& acc.Crt_Due_Diligences_Final_Status__c!=null) {
                    String finalStatus = acc.Crt_Due_Diligences_Final_Status__c.trim();
                    if (finalStatus.equalsIgnoreCase('Rejected')) {
                        compReview = 'Blocked - Unbillable';
                    } else if (finalStatus.equalsIgnoreCase('Included')) {
                        compReview = 'Validated';
                    } else if (finalStatus.equalsIgnoreCase('Validation required')) {
                        compReview = 'Pending compliance review';
                    }
                }
                if (compReview != null) {
                    toUpdate.Crt_Compliance_Review__c = compReview;
                    needsUpdate = true;
                }
            }
            Boolean compDateChanged = acc.Crt_Compliance_Date__c != oldAcc.Crt_Compliance_Date__c;
            
            if (compDateChanged && acc.Crt_Compliance_Date__c != null) {
                toUpdate.Crt_Next_Planned_Compliance_Review__c = acc.Crt_Compliance_Date__c.addDays(365);
                needsUpdate = true;
            }
            
            if (needsUpdate) {
                accountsToUpdate.add(toUpdate);
            }
        }
        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;
        }
    } catch (Exception e) {
        Crt_Helper_LogManager.pushError(e, CLASS_NAME, null);
    }
    }
    }