/**
 * @description       : SF1-680:Controller class for crtUpdateRiskIndicatorCmp
 * @author            : LTIM
 * @group             : 
 * @created on        : 03-27-2025
**/
public without sharing class Crt_UpdateRiskIndicator_LWCCtrl {

    private static final String ERROR_CODE = 'KO';
    private static final String SUCCESS_CODE = 'OK';
    private static final String ERROR_MESSAGE = 'No record found in D&B database. Please make sure the DUNS number is valid.';
    private static final String SUCCESS_MESSAGE = 'Risk indicators have been successfully updated.';
    private static final String CLASS_NAME = 'Crt_UpdateRiskIndicator_LWCCtrl';


    public class WRP_ResponseData {
        @AuraEnabled public String status;
        @AuraEnabled public String message;
    }

    /**
    * @description : Call D&B Service to retrive Risk Enrichment Data
    * @param accId : Id of the account record
    */
    
    @AuraEnabled
    public static WRP_ResponseData updateDBRiskData(Id accId) {
        WRP_ResponseData responseData = new WRP_ResponseData();
        Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBResponse dbResponse = new Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBResponse();
		
        try {
            if(accId != null){
                Account acc = [SELECT Id, Crt_DUNS_Number__c  FROM Account WHERE Id = :accId][0];
                dbResponse = Crt_DNB_Risk_Enrichment_WS.getDBRiskData(accId, acc.Crt_DUNS_Number__c );
    
                // OK Scenario
                if(dbResponse.status == SUCCESS_CODE) {
                    // Updating the Account record with Risk Enrichment Data
                    
                    acc.Crt_Credit_Limit_Recommend_Max_Value__c = parseDecimal(dbResponse.dbData.dbCreditLimitValue);
                    acc.Crt_Credit_Limit_Recommend_Max_Currency__c = dbResponse.dbData.dbCreditLimitCurrency;
                    acc.Crt_Credit_Limit_Recommendation_Date__c = dbResponse.dbData.dbcreditLimitAssessmentDate;
                    
                    acc.Crt_Delinquency_Score__c = parseDecimal(dbResponse.dbData.dbDelinquencyScore);
                    acc.Crt_Delinquency_Score_Description__c = dbResponse.dbData.dbDelinquencyScoreDescription;
                    acc.Crt_Assessment_Delinquency_Score_Date__c = dbResponse.dbData.dbDelinquencyScoreDate;
                    
                    acc.Crt_Failure_Score__c = parseDecimal(dbResponse.dbData.dbFailureScore);
                    acc.Crt_Failure_Score_Description__c = dbResponse.dbData.dbFailureScoreDescription ;
                    acc.Crt_Failure_Score_Last_Refresh__c = dbResponse.dbData.dbFailureScoreRefreshDate;
                    
                    acc.Crt_Standard_Rating__c = dbResponse.dbData.dbStandardRating;
                    acc.Crt_Standard_Rating_Risk_Segment__c = dbResponse.dbData.dbStandardRiskSegment;
                    //acc.Crt_Standard_Rating_Reason__c = dbResponse.dbData.dbStandardRatingReasons;
                    acc.Crt_Standard_Rating_Score_Last_Refresh__c = dbResponse.dbData.dbStandardRatingRefreshDate;
                    
                    acc.Crt_Paydex_Score__c = parseDecimal(dbResponse.dbData.dbPaydexScore);
                    acc.Crt_Payment_Behavior_Days__c = parseDecimal(dbResponse.dbData.dbPaymentBehaviorDays);
                    acc.Crt_Payment_Behavior_Description__c = dbResponse.dbData.dbPaymentBehaviorDescription;
                    acc.Crt_D_B_Summary_Date__c = dbResponse.dbData.dbPaydexScoreRefreshDate;
                    
                    
                    acc.Crt_Bankruptcy__c = dbResponse.dbData.dbHasBankruptcy != null ? dbResponse.dbData.dbHasBankruptcy : false;
                    acc.Crt_Legal_Events_Insolvency__c = dbResponse.dbData.dbHasInsolvency != null ? dbResponse.dbData.dbHasInsolvency : false;
                   
                    update acc;
    
                    responseData.status = SUCCESS_CODE;
                    responseData.message = SUCCESS_MESSAGE;
                }
                // KO Scenario
                else if(dbResponse.status == ERROR_CODE) {
                    responseData.status = ERROR_CODE;
                    responseData.message = ERROR_MESSAGE;
                    
                    // Reset all risk-related fields to NULL
                    acc.Crt_Credit_Limit_Recommend_Max_Value__c = null;
                    acc.Crt_Credit_Limit_Recommend_Max_Currency__c = null;
                    acc.Crt_Credit_Limit_Recommendation_Date__c = null;
                    
                    acc.Crt_Delinquency_Score__c = null;
                    acc.Crt_Delinquency_Score_Description__c = null;
                    acc.Crt_Assessment_Delinquency_Score_Date__c = null;
                    
                    acc.Crt_Failure_Score__c = null;
                    acc.Crt_Failure_Score_Description__c = null;
                    acc.Crt_Failure_Score_Last_Refresh__c = null;
                    
                    acc.Crt_Standard_Rating__c = null;
                    acc.Crt_Standard_Rating_Risk_Segment__c = null;
                    acc.Crt_Standard_Rating_Reason__c = null;
                    acc.Crt_Standard_Rating_Score_Last_Refresh__c = null;
                    
                    acc.Crt_Paydex_Score__c = null;
                    acc.Crt_Payment_Behavior_Days__c = null;
                    acc.Crt_Payment_Behavior_Description__c = null;
                    acc.Crt_D_B_Summary_Date__c = null;
                
                    acc.Crt_Bankruptcy__c = false;
                    acc.Crt_Legal_Events_Insolvency__c = false;
                
                    update acc; 
                    // Log the failure for debugging
                    Crt_Helper_LogManager.error('KO Scenario Triggered: ' + ERROR_MESSAGE,CLASS_NAME,accId);
                }
            }
            
        }
        // Technical Exception Scenario
        catch(Exception e) {
            responseData.status = ERROR_CODE;
            responseData.message = 'Technical error during processing: ' + e.getMessage() + ' - ' + e.getStackTraceString();
            Crt_Helper_LogManager.error(e, CLASS_NAME,accId);
        }

        return responseData;
    }
    private static Decimal parseDecimal(String value) {
    	return String.isNotBlank(value) ? Decimal.valueOf(value) : null;
	}

}