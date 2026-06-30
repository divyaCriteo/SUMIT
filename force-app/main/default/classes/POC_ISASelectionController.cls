public without sharing class POC_ISASelectionController {

    @AuraEnabled(cacheable=true)
    public static ISAWrapper getISAAccounts(String orderId) {
    Order[] ords = [SELECT Id, Crt_Managed_Agency__c FROM Order WHERE Id = :orderId LIMIT 1];
    if(ords.isEmpty()){
        return null;
    }
        List<Account> isaAccounts = [
            SELECT
                Id,
                Name,
                Crt_Platform__c,
                toLabel(Crt_Country__c),
                Crt_Campaign_Currency__c,
                Crt_Time_Zone__c,
                Crt_Platform_ID__c
            FROM Account
            WHERE RecordType.DeveloperName = 'Crt_RT_Account_Indirect_Service_Account' 
            AND ParentId=:ords[0].Crt_Managed_Agency__c
            AND Crt_Integration_Status__c != 'Archived'
            ORDER BY Name
        ];
        system.debug('isaAccounts:'+isaAccounts.size());
        ISAWrapper result = new ISAWrapper();
        result.isaAccounts = isaAccounts;

        return result;
    }

    public class ISAWrapper {
        @AuraEnabled
        public List<Account> isaAccounts;
    }
}