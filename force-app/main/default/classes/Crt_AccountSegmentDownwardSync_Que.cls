/**
 * @description       : Queueable to sync segmentation Account Detail records between L2 and L3 Business Accounts and cascade to L1 Direct Operation Accounts
 * @author            : Anurag Solanki (LTM)
 * Test Class         : Crt_AccountSegmentDownwardSync_QueTest
 * Jira               : SF1-30003
 **/
public with sharing class Crt_AccountSegmentDownwardSync_Que implements Queueable {

    private static final String CLASS_NAME = 'Crt_AccountSegmentDownwardSync_Que';
    private static final String ACCOUNT_LEVEL_L1 = 'L1';
    private static final String ACCOUNT_LEVEL_L2 = 'L2';
    private static final String ACCOUNT_LEVEL_L3 = 'L3';
    private static final String BUSINESS_ACCOUNT_RT = 'Crt_RT_Account_Business_Account';
    private static final String DIRECT_OPERATION_ACCOUNT_RT = 'Crt_RT_Account_Direct_Operation_Account';
    private static final String SEGMENTATION_DETAIL_RT = 'Crt_RT_AccountDetail_Segmentation_And_SLA';
    private static final Id BUSINESS_ACCOUNT_RT_ID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(BUSINESS_ACCOUNT_RT).getRecordTypeId();
    private static final Id DIRECT_OPERATION_ACCOUNT_RT_ID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(DIRECT_OPERATION_ACCOUNT_RT).getRecordTypeId();
    private static final Id SEGMENTATION_DETAIL_RT_ID = Schema.SObjectType.Crt_Account_Detail__c.getRecordTypeInfosByDeveloperName().get(SEGMENTATION_DETAIL_RT).getRecordTypeId();

    private Set<Id> l2AccountIds;
    private static Set<Id> expandedL2AccountIds;
    private static List<Crt_Account_Detail__c> detailsToInsertList;
    private static List<Crt_Account_Detail__c> detailsToUpdateList;

    /**
     * Initializes the queueable with the L2 Account Ids that triggered the downward sync.
     */
    public Crt_AccountSegmentDownwardSync_Que(Set<Id> l2AccountIds) {
        this.l2AccountIds = l2AccountIds == null ? new Set<Id>() : l2AccountIds;
    }

    /**
     * Syncs segmentation Account Details between L2 and L3 accounts, then cascades L2 values to L1 Direct Operation Accounts.
     */
    public void execute(QueueableContext context) {
        if(l2AccountIds.isEmpty()) return;

        // Fetch L2 Accounts
        try {
            List<Account> l2Accounts = [
                SELECT Id, ParentId
                FROM Account
                WHERE Id IN :l2AccountIds
                AND RecordTypeId = :BUSINESS_ACCOUNT_RT_ID
                AND Crt_Account_Level__c = :ACCOUNT_LEVEL_L2
                AND ParentId != NULL
                WITH SYSTEM_MODE
            ];

            if(l2Accounts.isEmpty()) return;

            Set<Id> l3ParentIds = new Set<Id>();
            for(Account l2Account : l2Accounts){
                l3ParentIds.add(l2Account.ParentId);
            }

            List<Account> allL2AccountsUnderL3 = [
                SELECT Id, ParentId
                FROM Account
                WHERE ParentId IN :l3ParentIds
                AND RecordTypeId = :BUSINESS_ACCOUNT_RT_ID
                AND Crt_Account_Level__c = :ACCOUNT_LEVEL_L2
                WITH SYSTEM_MODE
            ];

            Map<Id, Set<Id>> l3ToL2AccountIds = new Map<Id, Set<Id>>();
            Set<Id> relatedAccountIds = new Set<Id>();
            for(Account l2Account : allL2AccountsUnderL3){
                relatedAccountIds.add(l2Account.Id);
                relatedAccountIds.add(l2Account.ParentId);
                if(!l3ToL2AccountIds.containsKey(l2Account.ParentId)){
                    l3ToL2AccountIds.put(l2Account.ParentId, new Set<Id>());
                }
                l3ToL2AccountIds.get(l2Account.ParentId).add(l2Account.Id);
            }
            List<Crt_Account_Detail__c> accountDetails = [
                SELECT Id, Crt_Account__c, Crt_Platform__c, Crt_Client_Segment__c 
                FROM Crt_Account_Detail__c
                WHERE Crt_Account__c IN :relatedAccountIds
                AND RecordTypeId = :SEGMENTATION_DETAIL_RT_ID
                AND Crt_Platform__c != NULL
                WITH SYSTEM_MODE
            ];
            Map<Id, Map<String, Crt_Account_Detail__c>> detailsByAccountAndPlatform = buildDetailsByAccountAndPlatform(accountDetails);
            detailsToInsertList = new List<Crt_Account_Detail__c>();
            detailsToUpdateList = new List<Crt_Account_Detail__c>();
            expandedL2AccountIds = new Set<Id>(l2AccountIds);

            for(Account l2Account : l2Accounts){
                Id l3AccountId = l2Account.ParentId;
                if(l3AccountId == null) continue;
                Map<String, Crt_Account_Detail__c> l2DetailsByPlatform = detailsByAccountAndPlatform.containsKey(l2Account.Id)
                    ? detailsByAccountAndPlatform.get(l2Account.Id)
                    : new Map<String, Crt_Account_Detail__c>();
                Map<String, Crt_Account_Detail__c> l3DetailsByPlatform = detailsByAccountAndPlatform.containsKey(l3AccountId)
                    ? detailsByAccountAndPlatform.get(l3AccountId)
                    : new Map<String, Crt_Account_Detail__c>();
                syncL3DetailsToL2(l2Account.Id, l2DetailsByPlatform, l3DetailsByPlatform);
                syncL2DetailsToL3(l3AccountId, l2DetailsByPlatform, l3DetailsByPlatform, l3ToL2AccountIds, detailsByAccountAndPlatform);
            }
            saveAccountDetails(detailsToInsertList, detailsToUpdateList);
            l2AccountIds.addAll(expandedL2AccountIds);
            syncL2SegmentToL1DirectOperationAccounts(l2AccountIds);

        } catch(Exception ex){
            Crt_Helper_LogManager.pushError(ex, CLASS_NAME, String.valueOf(l2AccountIds));
        } finally {
            Crt_Helper_LogManager.flush();
        }
    }

    /**
     * When L3 has an Account Detail for a platform, create or update the matching L2 record.
     */
    private static void syncL3DetailsToL2(Id l2AccountId, Map<String, Crt_Account_Detail__c> l2DetailsByPlatform, Map<String, Crt_Account_Detail__c> l3DetailsByPlatform){
        for(String platform : l3DetailsByPlatform.keySet()){
            Crt_Account_Detail__c l3Detail = l3DetailsByPlatform.get(platform);
            if(l2DetailsByPlatform.containsKey(platform) && l3Detail.Crt_Client_Segment__c != null){
                Crt_Account_Detail__c l2Detail = l2DetailsByPlatform.get(platform);
                l2Detail.Crt_Client_Segment__c = l3Detail.Crt_Client_Segment__c;
                addDetailToUpdateList(l2Detail);
            } else if(!l2DetailsByPlatform.containsKey(platform)){
                addDetailToInsertList(buildAccountDetail(l2AccountId, l3Detail));
            }
        }
    }

    /**
     * When L3 has no Account Detail for a platform that exists on L2, create it on L3 from L2.
     */
    private static void syncL2DetailsToL3(
        Id l3AccountId,
        Map<String, Crt_Account_Detail__c> l2DetailsByPlatform,
        Map<String, Crt_Account_Detail__c> l3DetailsByPlatform,
        Map<Id, Set<Id>> l3ToL2AccountIds,
        Map<Id, Map<String, Crt_Account_Detail__c>> detailsByAccountAndPlatform
    ){
        for(String platform : l2DetailsByPlatform.keySet()){
            if(l3DetailsByPlatform.containsKey(platform)){
                Crt_Account_Detail__c l3Detail = l3DetailsByPlatform.get(platform);
                if(l3Detail.Crt_Client_Segment__c == null){
                    l3Detail.Crt_Client_Segment__c = l2DetailsByPlatform.get(platform).Crt_Client_Segment__c;
                    addDetailToUpdateList(l3Detail);
                }
            } else {
                Crt_Account_Detail__c sourceL2Detail = l2DetailsByPlatform.get(platform);
                detailsToInsertList.add(buildAccountDetail(l3AccountId, sourceL2Detail));
                syncAllL2DetailsForPlatform(l3AccountId, platform, sourceL2Detail, l3ToL2AccountIds, detailsByAccountAndPlatform);
            }
        }
    }

    /**
     * Aligns segmentation on every L2 account under the L3 with the source L2 detail used for the new L3 insert.
     * Creates missing L2 details and updates existing ones for the platform.
     */
    private static void syncAllL2DetailsForPlatform(
        Id l3AccountId,
        String platform,
        Crt_Account_Detail__c sourceL2Detail,
        Map<Id, Set<Id>> l3ToL2AccountIds,
        Map<Id, Map<String, Crt_Account_Detail__c>> detailsByAccountAndPlatform
    ){
        if(!l3ToL2AccountIds.containsKey(l3AccountId)) return;

        for(Id accIdL2 : l3ToL2AccountIds.get(l3AccountId)){
            expandedL2AccountIds.add(accIdL2);
            Map<String, Crt_Account_Detail__c> l2DetailsForAccount = detailsByAccountAndPlatform.get(accIdL2);
            if(l2DetailsForAccount != null && l2DetailsForAccount.containsKey(platform)){
                Crt_Account_Detail__c l2Detail = l2DetailsForAccount.get(platform);
                l2Detail.Crt_Client_Segment__c = sourceL2Detail.Crt_Client_Segment__c;
                addDetailToUpdateList(l2Detail);
            } else {
                addDetailToInsertList(buildAccountDetail(accIdL2, sourceL2Detail));
            }
        }
    }

    /**
     * Cascades L2 segmentation Account Detail values to child L1 Direct Operation Accounts.
     * @param parentL2Ids Set of L2 Account Ids whose segmentation should flow to L1 children.
     */
    private static void syncL2SegmentToL1DirectOperationAccounts(Set<Id> parentL2Ids) {
        if (parentL2Ids == null || parentL2Ids.isEmpty()) return;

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
            if (l2AccountDetails.isEmpty()) return;

            Map<String, Crt_Account_Detail__c> l2AccDetailsByPlatformMap = new Map<String, Crt_Account_Detail__c>();
            for (Crt_Account_Detail__c accDetail : l2AccountDetails) {
                l2AccDetailsByPlatformMap.put(
                    String.valueOf(accDetail.Crt_Account__c) + '_' + accDetail.Crt_Platform__c,
                    accDetail
                );
            }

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

            Map<Id, Crt_Account_Detail__c> l1DetailsToUpdateById = new Map<Id, Crt_Account_Detail__c>();
            for (Account acc : l1DirectOperationAccounts) {
                for (Crt_Account_Detail__c accDetail : acc.Account_Details__r) {
                    String lookupKey = String.valueOf(acc.ParentId) + '_' + accDetail.Crt_Platform__c;
                    if (l2AccDetailsByPlatformMap.containsKey(lookupKey)) {
                        Crt_Account_Detail__c l2AccDetail = l2AccDetailsByPlatformMap.get(lookupKey);
                        accDetail.Crt_Client_Segment__c = l2AccDetail.Crt_Client_Segment__c;
                        accDetail.Crt_Service_Level__c = l2AccDetail.Crt_Service_Level__c;
                        l1DetailsToUpdateById.put(accDetail.Id, accDetail);
                    }
                }
            }

            if (!l1DetailsToUpdateById.isEmpty()) {
                logDmlErrors(Database.update(l1DetailsToUpdateById.values(), false), 'update');
            }
        } catch (Exception ex) {
            Crt_Helper_LogManager.pushError(ex, CLASS_NAME, 'syncL2SegmentToL1DirectOperationAccounts');
        } finally {
            Crt_Helper_LogManager.flush();
        }
    }

    /**
     * Adds an Account Detail to the insert list if it is not already present.
     */
    private static void addDetailToInsertList(Crt_Account_Detail__c detail){
        for(Crt_Account_Detail__c existingDetail : detailsToInsertList){
            if(existingDetail.Crt_Account__c == detail.Crt_Account__c && existingDetail.Crt_Platform__c == detail.Crt_Platform__c) return;
        }
        detailsToInsertList.add(detail);
    }

    /**
     * Adds an Account Detail to the update list if it is not already present.
     */
    private static void addDetailToUpdateList(Crt_Account_Detail__c detail){
        for(Crt_Account_Detail__c existingDetail : detailsToUpdateList){
            if(existingDetail.Id == detail.Id) return;
        }
        detailsToUpdateList.add(detail);
    }

    /**
     * Builds a nested map of Account Details keyed by Account Id and Platform.
     */
    private static Map<Id, Map<String, Crt_Account_Detail__c>> buildDetailsByAccountAndPlatform(List<Crt_Account_Detail__c> accountDetails){
        Map<Id, Map<String, Crt_Account_Detail__c>> detailsByAccountAndPlatform = new Map<Id, Map<String, Crt_Account_Detail__c>>();

        for(Crt_Account_Detail__c detail : accountDetails){
            if(!detailsByAccountAndPlatform.containsKey(detail.Crt_Account__c)){
                detailsByAccountAndPlatform.put(detail.Crt_Account__c, new Map<String, Crt_Account_Detail__c>());
            }
            detailsByAccountAndPlatform.get(detail.Crt_Account__c).put(detail.Crt_Platform__c, detail);
        }
        return detailsByAccountAndPlatform;
    }

    /**
     * Creates a new segmentation Account Detail on the target Account from a source detail.
     */
    private static Crt_Account_Detail__c buildAccountDetail(Id targetAccountId, Crt_Account_Detail__c sourceDetail){
        Crt_Account_Detail__c targetDetail = new Crt_Account_Detail__c(
            Crt_Account__c = targetAccountId,
            RecordTypeId = SEGMENTATION_DETAIL_RT_ID,
            Crt_Platform__c = sourceDetail.Crt_Platform__c,
            Crt_Client_Segment__c = sourceDetail.Crt_Client_Segment__c
        );
        return targetDetail;
    }

    /**
     * Persists Account Detail (inserts and updates), logging any partial DML failures.
     */
    private static void saveAccountDetails(List<Crt_Account_Detail__c> detailsToInsert, List<Crt_Account_Detail__c> detailsToUpdate){
        if(!detailsToInsert.isEmpty()){
            logDmlErrors(Database.insert(detailsToInsert, false), 'insert');
        }
        if(!detailsToUpdate.isEmpty()){
            logDmlErrors(Database.update(detailsToUpdate, false), 'update');
        }
    }

    /**
     * Logs each failed DML result for the given insert or update operation.
     */
    private static void logDmlErrors(Database.SaveResult[] results, String operation){
        for(Database.SaveResult result : results){
            if(!result.isSuccess()){
                Crt_Helper_LogManager.pushError(operation + ' failed: ' + result.getErrors()[0].getMessage(), CLASS_NAME, String.valueOf(result.getId()));
            }
        }
    }
}