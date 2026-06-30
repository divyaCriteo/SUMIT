/**
 * @description       : SF1-680:Wrapper class for D&B Risk Enrichment Data
 * @author            : LTIM
 * @group             : 
 * @created on        : 03-27-2025
**/

public without sharing class Crt_DNB_Risk_Enrichment_Wrapper {
   


    public class WRP_DBResponse {
        public String status;
        public String message;
        public WRP_DBData dbData;
    }

    public class WRP_DBData {
        public Date dbCreditLimitAssessmentDate;
        public String dbCreditLimitCurrency;
        public String dbCreditLimitValue;
        public String dbDelinquencyScore;
        public String dbDelinquencyScoreDescription;
        public Date dbDelinquencyScoreDate;
        public String dbFailureScore;
        public String dbFailureScoreDescription;
        public Date dbFailureScoreRefreshDate;
        public String dbStandardRating;
        public String dbStandardRiskSegment;
        public String dbStandardRatingReasons;
        public Date dbStandardRatingRefreshDate;
        public String dbPaydexScore;
        public String dbPaymentBehaviorDays;
        public String dbPaymentBehaviorDescription;
        public Date dbPaydexScoreRefreshDate;
        public Boolean dbHasBankruptcy;
        public Boolean dbHasInsolvency;
    }
}