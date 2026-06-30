/**
 * @description       : Test Class for Crt_DNB_Risk_Enrichment_WS
 * @author            : LTIMindtree
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
 * Modifications Log
 * Ver   Date         Author       Modification
 * 1.0  
 * 
**/

@isTest
public class Crt_DNB_Risk_Enrichment_WSTest {

    private static final Id LEGALENTITY_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Crt_Helper_Account.RECTYPE_ACCLEGALENTITY).getRecordTypeId();
    private static final String NO_BYPASS_USERNAME = 'pasdebypass@sysadmincriteo.user';
    private static final String TEST_DUNS_NUMBER = '281729397';

    private static Id testAccountId; // Store Account ID for reuse in tests

    @TestSetup
    static void makeData() {
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(NO_BYPASS_USERNAME);
        userWithByPassToInsert.Crt_Bypass_Validation_Rules__c = TRUE;
        insert userWithByPassToInsert;

        System.runAs(userWithByPassToInsert) {
            Account legalEntityAcc = new Account(
                RecordTypeId = LEGALENTITY_RECORDTYPEID,
                Name = 'Legal Entity Acc Name',
                Crt_DUNS_Number__c = TEST_DUNS_NUMBER,
                Crt_Client_Name__c='Legal Entity Account2',
                Crt_Platform__c = 'CGrowth',
                Website = 'www.test.com',
                Crt_Region__c = 'AMERICAS',
                Crt_Country__c = 'CU',
                BillingStreet = 'street',
                BillingPostalCode = '500049',
                BillingState = '',
                BillingCity = 'Hyderabad',
                BillingCountry = 'Cuba',
                Crt_Integration_Status__c = Crt_Helper_Account.CONST_ACTIVE,
                ShippingStreet = 'street',
                ShippingCity = 'Hyderabad',
                ShippingPostalCode = '500049',
                ShippingCountryCode = 'IN',
                ShippingStateCode = 'AN',
                Crt_Last_Modified_Date_for_BRIM__c=System.Now()
            );
            insert legalEntityAcc;
            testAccountId = legalEntityAcc.Id;
        }
    }

    // Method to get test account ID
    private static Id getTestAccountId() {
        return testAccountId;
    }

    @isTest
    static void testGetDBRiskData_Success() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBResponse response = 
            Crt_DNB_Risk_Enrichment_WS.getDBRiskData(getTestAccountId(), TEST_DUNS_NUMBER);
        Test.stopTest();

        System.assertEquals('OK', response.status, 'Status should be OK');
        System.assertEquals('5', response.dbData.dbFailureScore, 'Failure score should be 5');
        System.assertEquals('Excellent', response.dbData.dbFailureScoreDescription, 'Failure score description should be Excellent');
        System.assertEquals('80', response.dbData.dbPaydexScore, 'Paydex score should be 80');
        System.assertEquals('Good', response.dbData.dbPaymentBehaviorDescription, 'Payment behavior description should be Good');
        System.assertEquals(true, response.dbData.dbHasBankruptcy, 'Bankruptcy indicator should be true');
        System.assertEquals(false, response.dbData.dbHasInsolvency, 'Insolvency indicator should be false');
    }
    
     @isTest
    static void testGetDBRiskData_Fail() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator_for_error());

        Test.startTest();
        Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBResponse response = 
            Crt_DNB_Risk_Enrichment_WS.getDBRiskData(getTestAccountId(), 'uuuuuuuu');
        Test.stopTest();

        System.assertEquals('KO', response.status, 'Status should be KO');
        
    }
     @isTest
    static void testGetDBRiskData_Fail2() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator_for_error2());

        Test.startTest();
        Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBResponse response = 
            Crt_DNB_Risk_Enrichment_WS.getDBRiskData(getTestAccountId(), 'uuuuuuuu');
        Test.stopTest();

        System.assertEquals('KO', response.status, 'Status should be KO');
        
    }

    @isTest
    static void testErrorResponse() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpErrorResponse());

        Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBResponse response = 
            Crt_DNB_Risk_Enrichment_WS.getDBRiskData(getTestAccountId(), 'INVALID_DUNS');

        Test.stopTest();

        System.assertEquals('KO', response.status, 'Error response should return KO status');
        
    }

    @isTest
    static void testHandleException() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpErrorResponse());

        Crt_DNB_Risk_Enrichment_Wrapper.WRP_DBResponse response = 
            Crt_DNB_Risk_Enrichment_WS.getDBRiskData(getTestAccountId(), 'INVALID_DUNS');

        Test.stopTest();

        System.assertEquals('KO', response.status, 'Exception response should return KO status');
        
    }

    // Mock class for successful response
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');

            if (req.getEndpoint().contains('token')) {
                res.setBody('{"access_token": "mock_access_token", "expiresIn": 3600}');
                res.setStatusCode(200);
            } else if (req.getEndpoint().contains('financialstrengthinsight_L2_v1')) {
                //res.setBody('{"organization":{"dnbAssessment":{"failureScore":{"classScore":5,"classScoreDescription":"Excellent","scoreDate":"2024-11-21","scoreModel":{"description":"US Failure Score Model 7.1","dnbCode":19884},"nationalPercentile":1.0,"scoreOverrideReasons":[]},"delinquencyScore":{"classScore":5,"classScoreDescription":"High risk of severe payment delinquency over next 12 months.","scoreDate":"2025-03-23","scoreModel":{"description":"U.S. Delinquency Predictor","dnbCode":26183},"nationalPercentile":3.0,"scoreOverrideReasons":[]},"creditLimitRecommendation":{"assessmentDate":null,"maximumRecommendedLimit":{"currency":"USD","value":45000.0}}}}}');
                res.setBody('{"organization":{"dnbAssessment":{"failureScore":{"classScore":5,"classScoreDescription":"Excellent","scoreDate":"2024-11-21","scoreModel":{"description":"US Failure Score Model 7.1","dnbCode":19884},"nationalPercentile":1.0,"scoreOverrideReasons":[]},"delinquencyScore":{"classScore":5,"classScoreDescription":"High risk of severe payment delinquency over next 12 months.","scoreDate":"2025-03-23","scoreModel":{"description":"U.S. Delinquency Predictor","dnbCode":26183},"nationalPercentile":3.0,"scoreOverrideReasons":[]},"creditLimitRecommendation":{"assessmentDate":null,"maximumRecommendedLimit":{"currency":"USD","value":45000.0}},"standardRating":{"rating":"5A2","scoreDate":"2025-02-12","riskSegment":"2"}}}}');
                res.setStatusCode(200);
            } else if (req.getEndpoint().contains('paymentinsight_L1_v1')) {
                res.setBody('{"organization": {"businessTrading": [{"summary": [{"paydexScore": "80", "paymentBehaviorResult": {"description": "Good"}}]}]}}');
                res.setStatusCode(200);
            } else if (req.getEndpoint().contains('eventfilings_L1_v1')) {
                res.setBody('{"organization": {"legalEvents": {"hasBankruptcy": true, "hasInsolvency": false}}}');
                res.setStatusCode(200);
            }
            else{               
                res.setStatusCode(500);
            res.setBody('{"fetchAndParseData error": "fetchAndParseData Internal Server Error"}');            
            }
            return res;
        }
    }
    
    
     // Mock class for successful response
    public class MockHttpResponseGenerator_for_error implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
             

            if (req.getEndpoint().contains('token')) {
               res.setBody('{"access_token": "", "expiresIn": 3600}');
                res.setStatusCode(200);
                
              
            }  if (req.getEndpoint().contains('financialstrengthinsight_L2_v1')) {
                //res.setBody('{"organization":{"dnbAssessment":{"failureScore":{"classScore":5,"classScoreDescription":"Excellent","scoreDate":"2024-11-21","scoreModel":{"description":"US Failure Score Model 7.1","dnbCode":19884},"nationalPercentile":1.0,"scoreOverrideReasons":[]},"delinquencyScore":{"classScore":5,"classScoreDescription":"High risk of severe payment delinquency over next 12 months.","scoreDate":"2025-03-23","scoreModel":{"description":"U.S. Delinquency Predictor","dnbCode":26183},"nationalPercentile":3.0,"scoreOverrideReasons":[]},"creditLimitRecommendation":{"assessmentDate":null,"maximumRecommendedLimit":{"currency":"USD","value":45000.0}}}}}');
                //res.setBody('{"organization":{"dnbAssessment":{"failureScore":{"classScore":5,"classScoreDescription":"Excellent","scoreDate":"2024-11-21","scoreModel":{"description":"US Failure Score Model 7.1","dnbCode":19884},"nationalPercentile":1.0,"scoreOverrideReasons":[]},"delinquencyScore":{"classScore":5,"classScoreDescription":"High risk of severe payment delinquency over next 12 months.","scoreDate":"2025-03-23","scoreModel":{"description":"U.S. Delinquency Predictor","dnbCode":26183},"nationalPercentile":3.0,"scoreOverrideReasons":[]},"creditLimitRecommendation":{"assessmentDate":null,"maximumRecommendedLimit":{"currency":"USD","value":45000.0}},"standardRating":{"rating":"5A2","scoreDate":"2025-02-12","riskSegment":"2"}}}}');
                res.setStatusCode(500);
            }  if (req.getEndpoint().contains('paymentinsight_L1_v1')) {
               // res.setBody('{"organization": {"businessTrading": [{"summary": [{"paydexScore": "80", "paymentBehaviorResult": {"description": "Good"}}]}]}}');
                res.setStatusCode(200);
            }   if (req.getEndpoint().contains('eventfilings_L1_v1')) {
                res.setBody('{ "organization": "hasBankruptcy" true "hasInsolvency"false');
                 //res.setBody('');
                res.setStatusCode(200);
                
            }
           /* else{               
                res.setStatusCode(500);
            res.setBody('{"fetchAndParseData error": "fetchAndParseData Internal Server Error"}');            
            }*/
            return res;
        }
    }
    
      // Mock class for successful response
    public class MockHttpResponseGenerator_for_error2 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
             

            if (req.getEndpoint().contains('token')) {
               res.setBody('{"access_token": "", "expiresIn": 3600}');
                res.setStatusCode(200);
                
              
            }  if (req.getEndpoint().contains('financialstrengthinsight_L2_v1')) {
                //res.setBody('{"organization":{"dnbAssessment":{"failureScore":{"classScore":5,"classScoreDescription":"Excellent","scoreDate":"2024-11-21","scoreModel":{"description":"US Failure Score Model 7.1","dnbCode":19884},"nationalPercentile":1.0,"scoreOverrideReasons":[]},"delinquencyScore":{"classScore":5,"classScoreDescription":"High risk of severe payment delinquency over next 12 months.","scoreDate":"2025-03-23","scoreModel":{"description":"U.S. Delinquency Predictor","dnbCode":26183},"nationalPercentile":3.0,"scoreOverrideReasons":[]},"creditLimitRecommendation":{"assessmentDate":null,"maximumRecommendedLimit":{"currency":"USD","value":45000.0}}}}}');
                //res.setBody('{"organization":{"dnbAssessment":{"failureScore":{"classScore":5,"classScoreDescription":"Excellent","scoreDate":"2024-11-21","scoreModel":{"description":"US Failure Score Model 7.1","dnbCode":19884},"nationalPercentile":1.0,"scoreOverrideReasons":[]},"delinquencyScore":{"classScore":5,"classScoreDescription":"High risk of severe payment delinquency over next 12 months.","scoreDate":"2025-03-23","scoreModel":{"description":"U.S. Delinquency Predictor","dnbCode":26183},"nationalPercentile":3.0,"scoreOverrideReasons":[]},"creditLimitRecommendation":{"assessmentDate":null,"maximumRecommendedLimit":{"currency":"USD","value":45000.0}},"standardRating":{"rating":"5A2","scoreDate":"2025-02-12","riskSegment":"2"}}}}');
                res.setStatusCode(200);
            }  if (req.getEndpoint().contains('paymentinsight_L1_v1')) {
               // res.setBody('{"organization": {"businessTrading": [{"summary": [{"paydexScore": "80", "paymentBehaviorResult": {"description": "Good"}}]}]}}');
                res.setStatusCode(200);
            }   if (req.getEndpoint().contains('eventfilings_L1_v1')) {
                res.setBody('{ "organization": "hasBankruptcy" true "hasInsolvency"false');
                 //res.setBody('');
                res.setStatusCode(200);
                
            }
           /* else{               
                res.setStatusCode(500);
            res.setBody('{"fetchAndParseData error": "fetchAndParseData Internal Server Error"}');            
            }*/
            return res;
        }
    }

    // Mock class for error response
    public class MockHttpErrorResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('{"error": "Internal Server Error"}');
            return res;
        }
    }
}