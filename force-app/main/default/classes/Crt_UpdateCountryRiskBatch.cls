/**
 * @description       :  This class is uesd to update Country Risk Assessment field on Account records 
 * @author            : Sumit Otari(Salesforce)
 * @group             : 
 * @test Class        : Crt_Helper_AccountTeammembershipTest
 * @last modified on  : 06-03-2025
 * @last modified by  : Sumit Otari(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   06-03-2025   Sumit Otari(Salesforce).          Initial Version
**/
public with sharing class Crt_UpdateCountryRiskBatch implements Database.Batchable<SObject>{
    private static final String CLASS_NAME = 'Crt_UpdateCountryRiskBatch';
    private static final String CONST_ACCOUNT_RT_LEGAL_ENTITY = 'Crt_RT_Account_Billing_Account_Legal_Entity';
    private static final String RISK_ASSESSMENT_NO_GO = 'No Go';
    private static final String REVIEW_BLOCKED_UNBILLABLE = 'Blocked - Unbillable';
    private static final String REVIEW_NOT_STARTED              = 'Not Started Billing readiness review';
    private static final String REVIEW_NOT_STARTED_COMP_REVIEW  = 'Not Started Compliance review';
    private static Integer total_successful_Account = 0;

    public Database.QueryLocator start(Database.BatchableContext bc) {
        Id recordTypeId;
        recordTypeId = [SELECT Id FROM RecordType WHERE DeveloperName = :CONST_ACCOUNT_RT_LEGAL_ENTITY LIMIT 1].Id;
        String query = 'SELECT Id, Name, Crt_Compliance_Review__c, Crt_Billing_Readiness_Review__c,Crt_Country_Risk_Assessment__c, Crt_Country__c FROM Account WHERE RecordTypeId = :recordTypeId AND Crt_Country__c != NULL';
       
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Account> scope) {
        
             Map<String, Crt_Billing_Account_CountryRisk__mdt> contryRiskAssMap = Crt_Billing_Account_CountryRisk__mdt.getAll();
            List<Account> updatedAccList                      = new List<Account>();

            for(Account accObj : scope){
                Crt_Billing_Account_CountryRisk__mdt countryRiskMDTObj      = contryRiskAssMap.get(accObj.Crt_Country__c);
                Boolean isCountryRiskNotNull                                = countryRiskMDTObj != null;
                Boolean isRiskAssNoGo                                       = isCountryRiskNotNull && RISK_ASSESSMENT_NO_GO.equals(countryRiskMDTObj.Crt_Risk_Assessment__c);
                
                if(!isCountryRiskNotNull){
                     accObj.Crt_Compliance_Review__c                   = REVIEW_BLOCKED_UNBILLABLE;
                    accObj.Crt_Billing_Readiness_Review__c            = REVIEW_BLOCKED_UNBILLABLE;
                    accObj.Crt_Country_Risk_Assessment__c             = RISK_ASSESSMENT_NO_GO;
                }else if(isRiskAssNoGo){
                    accObj.Crt_Compliance_Review__c                   = REVIEW_BLOCKED_UNBILLABLE;
                    accObj.Crt_Billing_Readiness_Review__c            = REVIEW_BLOCKED_UNBILLABLE;
                    accObj.Crt_Country_Risk_Assessment__c             = countryRiskMDTObj.Crt_Risk_Assessment__c;
                }else if(isCountryRiskNotNull && !isRiskAssNoGo){
                    accObj.Crt_Country_Risk_Assessment__c             = countryRiskMDTObj.Crt_Risk_Assessment__c;
                }
                updatedAccList.add(accObj);
            }

            if (!updatedAccList.isEmpty()) {
                Database.SaveResult[] results = Database.update(updatedAccList, false);
                for (Database.SaveResult result : results) {
                    if (!result.isSuccess()) {
                        for (Database.Error error : result.getErrors()) {
                            Crt_Helper_LogManager.pushError(
                                error.getFields() + ' ' + error.getMessage() + ' ' + error.getStatusCode(), CLASS_NAME, result.getId()
                            );
                        }
                    } else {
                        total_successful_Account++;
                    }
                }
            }
       
    }

    public void finish(Database.BatchableContext bc) {
        Crt_Helper_LogManager.pushInfo('Batch Processing Completed. Total Successful Accounts Updated: ' + total_successful_Account, CLASS_NAME, '');
    }
}