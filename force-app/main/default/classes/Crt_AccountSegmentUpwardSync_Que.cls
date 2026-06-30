/**
 * @description       : Cascades L2 segmentation Account Detail values to child L1 Direct Operation Accounts
 * @group             :
 * Test Class         :
 * Jira               : SF1-30003
 **/
public with sharing class Crt_AccountSegmentUpwardSync_Que implements Queueable {

    private static final String CLASS_NAME = 'Crt_AccountSegmentUpwardSync_Que';
    private static final String ACCOUNT_LEVEL_L1 = 'L1';
    private static final String DIRECT_OPERATION_ACCOUNT_RT = 'Crt_RT_Account_Direct_Operation_Account';
    private static final String SEGMENTATION_DETAIL_RT = 'Crt_RT_AccountDetail_Segmentation_And_SLA';
    private static final Id DIRECT_OPERATION_ACCOUNT_RT_ID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(DIRECT_OPERATION_ACCOUNT_RT).getRecordTypeId();
    private static final Id SEGMENTATION_DETAIL_RT_ID = Schema.SObjectType.Crt_Account_Detail__c.getRecordTypeInfosByDeveloperName().get(SEGMENTATION_DETAIL_RT).getRecordTypeId();

    private Set<Id> parentL2Ids;

    public Crt_AccountSegmentUpwardSync_Que(Set<Id> parentL2Ids) {
        this.parentL2Ids = parentL2Ids == null ? new Set<Id>() : parentL2Ids;
    }

    public void execute(QueueableContext context) {
        if(parentL2Ids.isEmpty()) return;
        System.debug('INSIDE Crt_AccountSegmentUpwardSync_Que');
        try {
            List<Crt_Account_Detail__c> l2AccountDetails = [
                SELECT Crt_Account__c,
                    Crt_Platform__c,
                    Crt_Client_Segment__c,
                    Crt_Service_Level__c
                FROM Crt_Account_Detail__c
                WHERE Crt_Account__c IN :parentL2Ids
                AND RecordTypeId = :SEGMENTATION_DETAIL_RT_ID
                AND Crt_Platform__c != NULL
                WITH SYSTEM_MODE
            ];
            System.debug('l2AccountDetails: ' + l2AccountDetails);
            if(l2AccountDetails.isEmpty()) return;

            Map<String, Crt_Account_Detail__c> l2AccDetailsByPlatformMap = new Map<String, Crt_Account_Detail__c>();
            for(Crt_Account_Detail__c accDetail : l2AccountDetails){
                l2AccDetailsByPlatformMap.put(String.valueOf(accDetail.Crt_Account__c) + '_' + accDetail.Crt_Platform__c, accDetail);
            }
            System.debug('l2AccDetailsByPlatformMap: ' + l2AccDetailsByPlatformMap);
            List<Account> l1DirectOperationAccounts = [
                SELECT Id,
                    ParentId,
                    Crt_Platform__c,
                    (SELECT Id,
                        Crt_Platform__c,
                        Crt_Client_Segment__c,
                        Crt_Service_Level__c
                    FROM Account_Details__r
                    WHERE RecordTypeId = :SEGMENTATION_DETAIL_RT_ID
                    AND Crt_Platform__c != NULL)
                FROM Account
                WHERE ParentId IN :parentL2Ids
                AND RecordTypeId = :DIRECT_OPERATION_ACCOUNT_RT_ID
                AND Crt_Account_Level__c = :ACCOUNT_LEVEL_L1
                WITH SYSTEM_MODE
            ];
            System.debug('l1DirectOperationAccounts: ' + l1DirectOperationAccounts);
            Map<Id, Crt_Account_Detail__c> l1DetailsToUpdateById = new Map<Id, Crt_Account_Detail__c>();
            
            for(Account acc : l1DirectOperationAccounts){
                for(Crt_Account_Detail__c accDetail : acc.Account_Details__r){
                    String lookupKey = String.valueOf(acc.ParentId) + '_' + accDetail.Crt_Platform__c;
                    if(l2AccDetailsByPlatformMap.containsKey(lookupKey)){
                        System.debug('lookupKey: ' + lookupKey);
                        Crt_Account_Detail__c l2AccDetail = l2AccDetailsByPlatformMap.get(lookupKey);
                        accDetail.Crt_Client_Segment__c = l2AccDetail.Crt_Client_Segment__c;
                        accDetail.Crt_Service_Level__c = l2AccDetail.Crt_Service_Level__c;
                        l1DetailsToUpdateById.put(accDetail.Id, accDetail);
                    }
                }
            }
            System.debug('l1DetailsToUpdateById: ' + l1DetailsToUpdateById);
            if(!l1DetailsToUpdateById.isEmpty()){
                System.debug('l1DetailsToUpdateById: ' + l1DetailsToUpdateById.values());
                logDmlErrors(Database.update(l1DetailsToUpdateById.values(), false),'update');
            }
        } catch(Exception ex){
            Crt_Helper_LogManager.pushError(ex, CLASS_NAME, 'execute');
        } finally {
            Crt_Helper_LogManager.flush();
        }
    }

    private static void logDmlErrors(Database.SaveResult[] results, String operation){
        for(Database.SaveResult result : results){
            if(!result.isSuccess()){
                System.debug('result: ' + result);
                //String recordRef = result.getId() != null ? String.valueOf(result.getId()) : 'unknown record';
                Crt_Helper_LogManager.pushError(operation + ' failed ' + result.getErrors()[0].getMessage(), CLASS_NAME, String.valueOf(result.getId()));
            }
        }
    }
}