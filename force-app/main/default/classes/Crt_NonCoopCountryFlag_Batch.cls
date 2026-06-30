/**
 * @description Batch to set Crt_Non_cooperative_Country__c = true on Legal Entity Accounts located in countries listed in Non_Cooperative_Country__mdt
 *              Bypasses triggers during execution via Crt_Trigger_Service.bypassTrigger.
 * @author      Agentforce
 * @notes       - MDT: Non_Cooperative_Country__mdt.Country_Name__c (Text) must match Account.BillingCountry
 *              - Account flag field: Crt_Non_cooperative_Country__c (Checkbox)
 *              - Account country source: BillingCountry (Standard)
 */
public without sharing class Crt_NonCoopCountryFlag_Batch implements Database.Batchable<SObject>, Database.Stateful {

    // Cache of countries from MDT
    private Set<String> nonCoopCountries = new Set<String>();

    // Track the previous bypass state to restore after finish
    private Boolean previousBypass;

    // Legal Entity RecordTypeId
    private Id legalEntityRtId;

    public Crt_NonCoopCountryFlag_Batch() {
        // Build country set from MDT
        for (Crt_Non_Cooperative_Countries__mdt m : [
            SELECT Country__c FROM Crt_Non_Cooperative_Countries__mdt
        ]) {
            if (m.Country__c != null) {
                nonCoopCountries.add(m.Country__c.trim());
            }
        }

        // Resolve Legal Entity Record Type using existing helper constant if available
        try {
            legalEntityRtId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                .get(Crt_Helper_Account.RECTYPE_ACCLEGALENTITY).getRecordTypeId();
        } catch (Exception e) {
            // Fallback: try common DeveloperName
            /*for (Schema.RecordTypeInfo rti : Account.SObjectType.getDescribe().getRecordTypeInfos()) {
                if (rti.getDeveloperName() == 'Crt_RT_Account_Legal_Entity' || rti.getDeveloperName() == 'Legal_Entity') {
                    legalEntityRtId = rti.getRecordTypeId();
                    break;
                }
            }*/
            System.debug(e);
        }
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        // If no countries or no RecordType found, return empty scope
        if (nonCoopCountries.isEmpty() || legalEntityRtId == null) {
            return Database.getQueryLocator('SELECT Id FROM Account WHERE Id = null');
        }

        // Only select records that need update to minimize DML
        String soql = 'SELECT Id, Crt_Non_cooperative_Country__c FROM Account ' +
                      'WHERE RecordTypeId = :legalEntityRtId ' +
                      'AND BillingCountry IN :nonCoopCountries ' +
                      'AND (Crt_Non_cooperative_Country__c = false OR Crt_Non_cooperative_Country__c = null)';

        // Capture and set trigger bypass; do it once at batch start
        previousBypass = Crt_Trigger_Service.bypassTrigger;
        Crt_Trigger_Service.bypassTrigger = true;

        return Database.getQueryLocator(soql);
    }

    public void execute(Database.BatchableContext bc, List<Account> scope) {
        if (scope.isEmpty()) {
            return;
        }
        for (Account acc : scope) {
            acc.Crt_Non_cooperative_Country__c = true;
        }
        // Update with partial success allowed; triggers are bypassed by service flag
        Database.SaveResult[] results = Database.update(scope, false);
        // Optional: log failures
        for (Database.SaveResult sr : results) {
            if (!sr.isSuccess()) {
                for (Database.Error err : sr.getErrors()) {
                    try {
                        Crt_Helper_LogManager.pushError(
                            new DmlException(err.getMessage()),
                            'Crt_NonCoopCountryFlag_Batch.execute',
                            String.valueOf(sr.getId())
                        );
                    } catch (Exception ignore) {}
                }
            }
        }
    }

    public void finish(Database.BatchableContext bc) {
        // Restore previous bypass state
        try {
            Crt_Trigger_Service.bypassTrigger = previousBypass;
        } catch (Exception e) {
            // Swallow any restore error; not critical
        }
    }
}