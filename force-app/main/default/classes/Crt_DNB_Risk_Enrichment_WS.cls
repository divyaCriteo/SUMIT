/**
 * @description       : SF1-680:Web service to retrieve Risk Enrichment Data from D&B
 * @author            : LTIM
 * @group             : 
 * @created on        : 03-27-2025
**/

public without sharing class Crt_DNB_Risk_Enrichment_WS {
    private static final String HTTP_CODE_ERROR = '500'; 
    private static final String ERROR_CODE = 'KO';
    private static final String SUCCESS_CODE = 'OK';
    private static final String BAD_TOKEN = 'Token Retrieval Failed';
    private static final String CLASS_NAME = 'Crt_DNB_Risk_Enrichment_WS';

    @AuraEnabled
    public static Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBResponse getDBRiskData(Id accId, String dunsNumber) {
        String token;
        Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBResponse wrpResponse = new Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBResponse();

        try {
            token = Crt_Helper_APIUtils.getDNBAuthorizationToken();
            if (token == null) {
                wrpResponse.status = ERROR_CODE;
                wrpResponse.message = BAD_TOKEN;
                // Logging token failure
            	Crt_Helper_LogManager.error('Token retrieval failed', CLASS_NAME, accId);
                return wrpResponse;
            }
            
			
            Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBData dbResponseData = new Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBData();
			// Fetch and parse all necessary data
            if (!fetchAndParseData(dunsNumber, 'financialstrengthinsight_L2_v1', token, dbResponseData, wrpResponse, 'parseFinancialStrength') ||
                !fetchAndParseData(dunsNumber, 'paymentinsight_L1_v1', token, dbResponseData, wrpResponse, 'parsePaymentInsights') ||
                !fetchAndParseData(dunsNumber, 'eventfilings_L1_v1', token, dbResponseData, wrpResponse, 'parseEventFilings')) {
                return wrpResponse;
            }

            wrpResponse.status = SUCCESS_CODE;
            wrpResponse.dbData = dbResponseData;
            Crt_Helper_LogManager.debug('Successfully processed risk enrichment data', CLASS_NAME, accId);
            return wrpResponse;
        } catch (Exception e) {
            return handleException(e, accId, wrpResponse);
        }
    }

    private static HttpResponse sendDNBRequest(String dunsNumber, String blockId, String token) {
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:Crt_Dnb_Named_Credential/v1/data/duns/' + dunsNumber + '?tradeUp=hq&orderReason=6332&blockIDs=' + blockId);
        req.setMethod('GET');
        req.setHeader('Authorization', 'Bearer ' + token);
        return http.send(req);
    }

    private static void parseFinancialStrength(String responseBody, Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBData dbResponseData) {
        Map<String, Object> responseJSON = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        Map<String, Object> orgData = (Map<String, Object>) responseJSON.get('organization');
        if (orgData == null) return;

        Map<String, Object> dnbAssessmentData = (Map<String, Object>) orgData.get('dnbAssessment');
        if(dnbAssessmentData != null) {
            Map<String, Object> failureScoreData = (Map<String, Object>) dnbAssessmentData.get('failureScore');
            if(failureScoreData != null) {
                // D&B Failure Score
                dbResponseData.dbFailureScore = String.valueOf(failureScoreData.get('classScore'));
                
                // D&B Failure Score Description
                dbResponseData.dbFailureScoreDescription = String.valueOf(failureScoreData.get('classScoreDescription'));
                
                // D&B Failure Score Last Refresh
                String failureScoreRefreshDate = String.valueOf(failureScoreData.get('scoreDate'));
                dbResponseData.dbFailureScoreRefreshDate = failureScoreRefreshDate != null ? (Date) JSON.deserialize('"' + failureScoreRefreshDate + '"', Date.class) : null;
            }
            
            Map<String, Object> delinquencyScoreData = (Map<String, Object>) dnbAssessmentData.get('delinquencyScore');
            if(delinquencyScoreData != null) {
                // D&B Delinquency Score
                dbResponseData.dbDelinquencyScore = String.valueOf(delinquencyScoreData.get('classScore'));
                
                // D&B Delinquency Score Description
                dbResponseData.dbDelinquencyScoreDescription = String.valueOf(delinquencyScoreData.get('classScoreDescription'));
                
                // D&B Delinquency Score last refresh
                String delinquencyScoreDate = String.valueOf(delinquencyScoreData.get('scoreDate'));
                dbResponseData.dbDelinquencyScoreDate = delinquencyScoreDate != null ? (Date) JSON.deserialize('"' + delinquencyScoreDate + '"', Date.class) : null;
            }
            
            Map<String, Object> creditLimitRecommendationData = (Map<String, Object>) dnbAssessmentData.get('creditLimitRecommendation');
            if(creditLimitRecommendationData != null) {
                // D&B Assessment Credit Limit Recommendation Date
                String creditLimitAssessmentDate = String.valueOf(delinquencyScoreData.get('assessmentDate'));
                dbResponseData.dbcreditLimitAssessmentDate = creditLimitAssessmentDate != null ? (Date) JSON.deserialize('"' + creditLimitAssessmentDate + '"', Date.class) : null;
                
                Map<String, Object> maxRecommendedLimitData = (Map<String, Object>) creditLimitRecommendationData.get('maximumRecommendedLimit');
                
                if (maxRecommendedLimitData != null) {
                    // D&B Assessment Credit Limit Recommendation Maximum Currency
                    dbResponseData.dbCreditLimitCurrency =  String.valueOf(maxRecommendedLimitData.get('currency'));
                    // D&B Assessment Credit Limit Recommendation Maximum Value
                    dbResponseData.dbCreditLimitValue = String.valueOf(maxRecommendedLimitData.get('value'));
                }
            }
            
            Map<String, Object> standardRatingData = (Map<String, Object>) dnbAssessmentData.get('standardRating');
            if(standardRatingData != null) {
                
                // D&B Assessment Standard Rating Risk Segment
                dbResponseData.dbStandardRiskSegment = String.valueOf(standardRatingData.get('riskSegment'));
                // D&B Assessment Standard Rating Value
                dbResponseData.dbStandardRating = String.valueOf(standardRatingData.get('rating'));
                // D&B Assessment Standard Rating Score Date
                String standardRatingRefreshDate = String.valueOf(standardRatingData.get('scoreDate'));
                dbResponseData.dbStandardRatingRefreshDate = standardRatingRefreshDate != null ? (Date) JSON.deserialize('"' + standardRatingRefreshDate + '"', Date.class) : null;
                // Extracting Rating Reasons (descriptions)
                /*List<String> ratingDescriptions = new List<String>();
                List<Object> ratingReasonsList = (List<Object>) standardRatingData.get('ratingReason');
                
                if (ratingReasonsList != null) {
                    for (Object reasonObj : ratingReasonsList) {
                        Map<String, Object> reasonMap = (Map<String, Object>) reasonObj;
                        if (reasonMap.containsKey('description')) {
                            ratingDescriptions.add(String.valueOf(reasonMap.get('description')));
                        }
                    }
                }
                
                // Join the descriptions into a single string
                String ratingReasonsStr = String.join(ratingDescriptions, '; ');
                
                // Truncate if it exceeds 255 characters
                if (ratingReasonsStr.length() > 255) {
                    ratingReasonsStr = ratingReasonsStr.substring(0, 255);
                }
                
                // D&B Assessment Standard Rating Reason
                dbResponseData.dbStandardRatingReasons = ratingReasonsStr;*/
            }
        }
    }

    private static void parsePaymentInsights(String responseBody, Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBData dbResponseData) {
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        List<Object> businessTrading = (List<Object>) ((Map<String, Object>) responseMap.get('organization')).get('businessTrading');

        if (businessTrading != null && !businessTrading.isEmpty()) {
            Map<String, Object> businessTradingObj = (Map<String, Object>) businessTrading[0];
            
            // D&B Paydex Score Summary Date
            String summaryDateStr = businessTradingObj.containsKey('summaryDate') ? String.valueOf(businessTradingObj.get('summaryDate')) : null;
            dbResponseData.dbPaydexScoreRefreshDate = summaryDateStr != null ? (Date) JSON.deserialize('"' + summaryDateStr + '"', Date.class) : null;
            
            List<Object> summaryList = (List<Object>) businessTradingObj.get('summary');
            
            if (summaryList != null && !summaryList.isEmpty()) {
                Map<String, Object> summary = (Map<String, Object>) summaryList[0];
                
                // D&B Paydex Score
                dbResponseData.dbPaydexScore = summary.containsKey('paydexScore') ? String.valueOf(summary.get('paydexScore')) : null;
                
                // D&B Payment Behavior Days
                dbResponseData.dbPaymentBehaviorDays = summary.containsKey('paymentBehaviorDays') ? String.valueOf(summary.get('paymentBehaviorDays')) : null;
                
                // D&B Payment Behavior Description
                if (summary.containsKey('paymentBehaviorResult')) {
                    Map<String, Object> paymentBehaviorResult = (Map<String, Object>) summary.get('paymentBehaviorResult');
                    dbResponseData.dbPaymentBehaviorDescription = paymentBehaviorResult.containsKey('description') 
                        ? String.valueOf(paymentBehaviorResult.get('description')) 
                        : null;
                }
            }
        }
    }

    private static void parseEventFilings(String responseBody, Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBData dbResponseData) {
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        Map<String, Object> organization = (Map<String, Object>) responseMap.get('organization');
        
        if (organization.containsKey('legalEvents')) {
            Map<String, Object> legalEvents = (Map<String, Object>) organization.get('legalEvents');
            
            //D&B Bankruptcy Indicator
            dbResponseData.dbHasBankruptcy = legalEvents.containsKey('hasBankruptcy') ? (Boolean) legalEvents.get('hasBankruptcy') : false;
            //D&B Legal Events Insolvency Indicator
            dbResponseData.dbHasInsolvency = legalEvents.containsKey('hasInsolvency') ? (Boolean) legalEvents.get('hasInsolvency') : false;
        }
    }
    
    private static Boolean fetchAndParseData(String dunsNumber, String requestType, String token, 
                                         Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBData dbResponseData, 
                                         Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBResponse wrpResponse, 
                                         String parserMethodName) {
        HttpResponse response = sendDNBRequest(dunsNumber, requestType, token);
        
        if (response == null || response.getStatusCode() != 200) {
            wrpResponse.status = ERROR_CODE;
            wrpResponse.message = 'Failed to fetch ' + requestType;
            Crt_Helper_LogManager.error('Failed request for ' + requestType, CLASS_NAME, null);
            return false;
        }
    
        try {
                if (parserMethodName == 'parseFinancialStrength') {
                    parseFinancialStrength(response.getBody(), dbResponseData);
                } else if (parserMethodName == 'parsePaymentInsights') {
                    parsePaymentInsights(response.getBody(), dbResponseData);
                } else if (parserMethodName == 'parseEventFilings') {
                    parseEventFilings(response.getBody(), dbResponseData);
                } else {
                    wrpResponse.status = ERROR_CODE;
                    wrpResponse.message = 'Unknown parser method: ' + parserMethodName;
                    Crt_Helper_LogManager.error('Unknown parser method: ' + parserMethodName, CLASS_NAME, null);
                    return false;
                }
        	} catch (Exception e) {
                wrpResponse.status = ERROR_CODE;
                wrpResponse.message = 'Parsing failed: ' + e.getMessage();
                Crt_Helper_LogManager.error('Parsing failed for ' + requestType + ': ' + e.getMessage(), CLASS_NAME, null);
                return false;
        	}
    
        return true;
    }

	private static Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBResponse handleException(Exception e, Id accId, Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBResponse wrpResponse) {
        wrpResponse.status = ERROR_CODE;
        wrpResponse.dbData = null;
        Crt_Helper_LogManager.error(e, CLASS_NAME, accId);
        return wrpResponse;
    }


}