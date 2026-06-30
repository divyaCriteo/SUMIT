/**
 * @description       : Test class for Crt_DNB_Risk_Enrichment_Wrapper
 * @author            : Copilot
 * @created on        : 02-20-2026
**/

@isTest
private class Crt_DNB_Risk_Enrichment_WrapperTest {
    @isTest
    static void testWRP_DBResponseAndDBData() {
        // Test WRP_DBData
        Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBData dbData = new Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBData();
        dbData.dbCreditLimitAssessmentDate = Date.today();
        dbData.dbCreditLimitCurrency = 'USD';
        dbData.dbCreditLimitValue = '10000';
        dbData.dbDelinquencyScore = '80';
        dbData.dbDelinquencyScoreDescription = 'Low Risk';
        dbData.dbDelinquencyScoreDate = Date.today();
        dbData.dbFailureScore = '90';
        dbData.dbFailureScoreDescription = 'Very Low Risk';
        dbData.dbFailureScoreRefreshDate = Date.today();
        dbData.dbStandardRating = 'A';
        dbData.dbStandardRiskSegment = 'Segment1';
        dbData.dbStandardRatingReasons = 'Good payment history';
        dbData.dbStandardRatingRefreshDate = Date.today();
        dbData.dbPaydexScore = '75';
        dbData.dbPaymentBehaviorDays = '5';
        dbData.dbPaymentBehaviorDescription = 'On Time';
        dbData.dbPaydexScoreRefreshDate = Date.today();
        dbData.dbHasBankruptcy = false;
        dbData.dbHasInsolvency = true;
        
        // Assert assignments
        System.assertEquals('USD', dbData.dbCreditLimitCurrency);
        System.assertEquals('10000', dbData.dbCreditLimitValue);
        System.assertEquals('80', dbData.dbDelinquencyScore);
        System.assertEquals('Low Risk', dbData.dbDelinquencyScoreDescription);
        System.assertEquals('90', dbData.dbFailureScore);
        System.assertEquals('Very Low Risk', dbData.dbFailureScoreDescription);
        System.assertEquals('A', dbData.dbStandardRating);
        System.assertEquals('Segment1', dbData.dbStandardRiskSegment);
        System.assertEquals('Good payment history', dbData.dbStandardRatingReasons);
        System.assertEquals('75', dbData.dbPaydexScore);
        System.assertEquals('5', dbData.dbPaymentBehaviorDays);
        System.assertEquals('On Time', dbData.dbPaymentBehaviorDescription);
        System.assertEquals(false, dbData.dbHasBankruptcy);
        System.assertEquals(true, dbData.dbHasInsolvency);

        // Test WRP_DBResponse
        Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBResponse response = new Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBResponse();
        response.status = 'SUCCESS';
        response.message = 'Operation completed';
        response.dbData = dbData;
        
        System.assertEquals('SUCCESS', response.status);
        System.assertEquals('Operation completed', response.message);
        System.assertEquals(dbData, response.dbData);
    }
}