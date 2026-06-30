/**
 * @description       : This is a standalone batch class designed to create Entitlement records for existing Accounts when a new SLA Process is introduced. 
 * 						It is not scheduled and is intended to be executed on an as-needed basis. 
 * 						The SLA process name and SOQL query to define the scope is configued via a custom label (CRT_Create_Entitlement_Batch_Config).
 * @author            : Anurag Solanki (LTM)
 * @group             : 
 * @test Class        : Crt_CreateEntitlements_BatchTest
 * @last modified on  : 12-02-2026
 * @last modified by  : Anurag Solanki (LTM)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   12-02-2026   Anurag Solanki (LTM)              Initial Version
**/
public class Crt_CreateEntitlements_Batch implements Database.Batchable<SObject>, Database.Stateful {

    private Id slaProcessId;
    private Id businessHoursId;
    private String slaName;
    private String dynamicQuery;
    private Integer total_successful_Entitlements = 0;
    private Integer total_existing_Entitlements = 0;
    private Integer total_failed_Entitlements = 0;
    private String entitlementFailures = '';
    private String existingEntitlements = '';

    public Crt_CreateEntitlements_Batch() {
         try {
            String configJson = System.Label.CRT_Create_Entitlement_Batch_Config;
            if(String.isBlank(configJson)){
                System.debug('Custom Label CRT_Create_Entitlement_Batch_Config not found'); return;
            }

            Map<String, Object> configMap = (Map<String, Object>) JSON.deserializeUntyped(configJson);

            String slaProcessName = (String) configMap.get('SLA_ProcessName');
            this.dynamicQuery = (String) configMap.get('Query');

            if(String.isBlank(this.dynamicQuery) || String.isBlank(slaProcessName)){
                System.debug('EITHER SLA_ProcessName OR Query not found in Custom Label CRT_Create_Entitlement_Batch_Config'); return;
            }

            // Fetch SLA Process
            List<SlaProcess> slaList = [
                SELECT Id, Name, BusinessHoursId
                FROM SlaProcess
                WHERE Name = :slaProcessName
                AND IsActive = true
                ORDER BY IsVersionDefault DESC
                LIMIT 1
            ];

            if (slaList.isEmpty()) { System.debug('SLA Process not found for name: ' + slaProcessName); return;
            }

            slaProcessId = slaList[0].Id;
            businessHoursId = slaList[0].BusinessHoursId;
            slaName = slaList[0].Name;

        } catch (Exception ex) { System.debug('Error in constructor: ' + ex.getMessage()); }        
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        System.debug('Running Batch with Query: ' + dynamicQuery);
        return Database.getQueryLocator(dynamicQuery);
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        try{
            List<Account> accounts = (List<Account>) scope;
            Map<Id, Entitlement> existingEntitlementMap = new Map<Id, Entitlement>();
            List<Entitlement> entitlementsToInsert = new List<Entitlement>(); 
            
            if (accounts.isEmpty()){ System.debug('No Accounts found in scope'); return;}
            System.debug('Total Accounts in scope: ' + accounts.size());
            
            Set<Id> accountIds = new Set<Id>();
            for (Account acc : accounts) {
                accountIds.add(acc.Id);
            }

            // Query existing entitlements
            for (Entitlement ent : [
                SELECT Id, AccountId
                FROM Entitlement
                WHERE AccountId IN :accountIds
                AND SlaProcessId = :slaProcessId
            ]) {existingEntitlementMap.put(ent.AccountId, ent);}

            for (Account acc : accounts) {

                if (existingEntitlementMap.containsKey(acc.Id)) {
                    System.debug('Entitlement already exists for Account: ' + acc.Id + ' | ' + acc.Name);
                    total_existing_Entitlements++; existingEntitlements += 'Account Name: ' + acc.Name + ' | ' + 'Entitlement Id: ' + existingEntitlementMap.get(acc.Id).Id + '\n'; continue;
                }

                Entitlement entRecord = new Entitlement();
                entRecord.AccountId = acc.Id;
                entRecord.SlaProcessId = slaProcessId;
                entRecord.BusinessHoursId = businessHoursId;
                entRecord.Name = slaName;
                entRecord.StartDate = Date.today();

                entitlementsToInsert.add(entRecord);
            }
            
            System.debug('Total Entitlements to be created: ' + entitlementsToInsert.size());

            if (!entitlementsToInsert.isEmpty()) {
                Database.SaveResult[] results = Database.insert(entitlementsToInsert, false);

                for (Integer i = 0; i < results.size(); i++) {
                    if (results[i].isSuccess()) {
                        System.debug('SUCCESS - Entitlement created for Account: ' + entitlementsToInsert[i].AccountId);
                        total_successful_Entitlements++;        
                    } else {
                        for (Database.Error err : results[i].getErrors()) {
                            System.debug('FAILURE - Account: ' + entitlementsToInsert[i].AccountId + ' | Error: ' + err.getMessage() + ' ' + err.getFields() + ' ' + err.getStatusCode());
                            total_failed_Entitlements++; entitlementFailures += 'Account Id: ' + entitlementsToInsert[i].AccountId + '\n';
                        }
                    }
                }
            }

        } catch (Exception ex) { System.debug('Exception in execute: ' + ex.getMessage());}
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Batch Processing Completed.' + '\n' +
                     'Total Successful Entitlements Created: ' + total_successful_Entitlements + '\n' +
                     'Total Existing Entitlements Skipped: ' + total_existing_Entitlements + '\n' +
                     'Total Entitlement Creation Failed: ' + total_failed_Entitlements + '\n' +
                     'Existing Entitlements: ' + existingEntitlements + '\n' +
                     'Entitlement Creation Failures For Accounts: ' + entitlementFailures
                    );
    }
}