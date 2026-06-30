public inherited sharing class Crt_Account_Detail_Service {
    public static void handleAfterUpdate(List<Crt_Account_Detail__c> newList, Map<Id, Crt_Account_Detail__c> oldMap) {
        Set<Id> parentAccountIds = new Set<Id>();
        List<Crt_Account_Detail__c> validDetails = new List<Crt_Account_Detail__c>();
        
        // Step 1: Filter for changed segment fields
        for (Crt_Account_Detail__c detail : newList) {
            Crt_Account_Detail__c oldDetail = oldMap.get(detail.Id);
            if (detail.Crt_Client_Segment__c != oldDetail.Crt_Client_Segment__c && detail.Crt_Account__c != null) {
                parentAccountIds.add(detail.Crt_Account__c);
                validDetails.add(detail);
            }
        }
        
        if (parentAccountIds.isEmpty()) return;
        
        // Fetch L3 Accounts to verify the level and extract the operational Platform
        Map<Id, Account> l3AccountsMap = new Map<Id, Account>([
            SELECT Id, Crt_Account_Level__c, Crt_Platform__c 
            FROM Account 
            WHERE Id IN :parentAccountIds AND Crt_Account_Level__c = 'L3'
        ]);
        
        Map<Id, String> l3AccountIdToNewSegment = new Map<Id, String>();
        Set<String> targetPlatforms = new Set<String>();
        
        for (Crt_Account_Detail__c detail : validDetails) {
            if (l3AccountsMap.containsKey(detail.Crt_Account__c)) {
                Account parentAcc = l3AccountsMap.get(detail.Crt_Account__c);
                l3AccountIdToNewSegment.put(parentAcc.Id, detail.Crt_Client_Segment__c);
                if (parentAcc.Crt_Platform__c != null) {
                    targetPlatforms.add(parentAcc.Crt_Platform__c);
                }
            }
        }
        
        if (l3AccountIdToNewSegment.isEmpty()) return;
        
        // Step 2: Query lower hierarchy Accounts matching the platform criteria
        List<Account> childAccounts = [
            SELECT Id, ParentId, Parent.ParentId, Crt_Platform__c 
            FROM Account 
            WHERE Crt_Platform__c IN :targetPlatforms 
            AND (ParentId IN :l3AccountIdToNewSegment.keySet() OR Parent.ParentId IN :l3AccountIdToNewSegment.keySet())
        ];
        
       // List<Account> l1AccountsToUpdate = new List<Account>();
        Set<Id> targetAccountIdsForDetails = new Set<Id>();
        Map<Id, String> accIdToNewSegmentMap = new Map<Id, String>();
        
        for (Account acc : childAccounts) {
            String targetSegment = null;
            Boolean isL1Record = false;
            
            // Check if it's an L2 Account (Direct child of L3)
            if (l3AccountIdToNewSegment.containsKey(acc.ParentId)) {
                targetSegment = l3AccountIdToNewSegment.get(acc.ParentId);
            } 
            // Check if it's an L1 Account (Grandchild of L3)
            else if (l3AccountIdToNewSegment.containsKey(acc.Parent.ParentId)) {
                targetSegment = l3AccountIdToNewSegment.get(acc.Parent.ParentId);
               // isL1Record = true; 
            }
            
            if (targetSegment != null) {
                // Collect IDs for both L1 and L2 accounts to update their child Account Details
                targetAccountIdsForDetails.add(acc.Id);
                accIdToNewSegmentMap.put(acc.Id, targetSegment);
               
            }
        }
        
        // Step 3: Query and process Account Details for both L2 and L1 accounts
        List<Crt_Account_Detail__c> detailsToUpdate = new List<Crt_Account_Detail__c>();
        if (!targetAccountIdsForDetails.isEmpty()) {
            List<Crt_Account_Detail__c> childDetails = [
                SELECT Id, Crt_Account__c
                FROM Crt_Account_Detail__c
                WHERE Crt_Account__c IN :targetAccountIdsForDetails 
                AND Crt_Platform__c IN :targetPlatforms
            ];
            
            for (Crt_Account_Detail__c detail : childDetails) {
                Crt_Account_Detail__c clonedAccDetail = new Crt_Account_Detail__c(); 
                
                if (accIdToNewSegmentMap.containsKey(detail.Crt_Account__c)) {
                    clonedAccDetail.Crt_Client_Segment__c = accIdToNewSegmentMap.get(detail.Crt_Account__c);
                    clonedAccDetail.Id = detail.Id;
                    
                    detailsToUpdate.add(clonedAccDetail);
                    
                }
            }
        }
        
        if (!detailsToUpdate.isEmpty()) {
            system.debug('Details to Update===> '+ detailsToUpdate);
            update detailsToUpdate;    // Updates both L2 and L1 Detail records
        }
    }
}