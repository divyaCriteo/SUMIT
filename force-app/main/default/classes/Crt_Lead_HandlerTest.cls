/**
 * @description       : Tests for Crt_Lead_Handler including Pardot Reengage integration enqueue and outcomes
 * @author            : Niladri Chakraborty(Salesforce) | updated by Agentforce
 * @group             :
 * @last modified on  : 11-27-2025
 * @last modified by  : Agentforce
 * Modifications Log
 * Ver   Date         Author                           Modification
 * 1.0   11-08-2024   Niladri Chakraborty(Salesforce)  Initial Version
 * 1.1   11-27-2025   Agentforce                       Cover Pardot Reengage Queueable path and outcomes
**/
@IsTest
private class Crt_Lead_HandlerTest {

    // Enhanced mock: return different responses for GET vs PATCH
    private class AEHttpMock implements HttpCalloutMock {
        Integer getStatus; String getBody;
        Integer patchStatus; String patchBody;
        AEHttpMock(Integer getStatus, String getBody, Integer patchStatus, String patchBody) {
            this.getStatus = getStatus; this.getBody = getBody;
            this.patchStatus = patchStatus; this.patchBody = patchBody;
        }
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getMethod() == 'GET') {
                res.setStatusCode(getStatus);
                res.setBody(getBody != null ? getBody : '');
            } else if (req.getMethod() == 'PATCH') {
                res.setStatusCode(patchStatus);
                res.setBody(patchBody != null ? patchBody : '');
            } else {
                res.setStatusCode(200);
                res.setBody('');
            }
            return res;
        }
    }

    private static final String LEAD_RECTYPE_DEVNAME_COMMERCIAL = 'CRT_RT_Lead_Commercial';

    private static Lead insertLeadData(Boolean setScoreNull, Boolean setReengage) {
        Id commercialLeadRecordId = SObjectType.Lead.getRecordTypeInfosByDeveloperName().get(LEAD_RECTYPE_DEVNAME_COMMERCIAL).getRecordTypeId();
        Lead commercialLead = new Lead(
            RecordTypeId = commercialLeadRecordId,
            FirstName='New',
            Email ='test@test.com',
            Company = 'TestCompany',
            LastName = 'Outbound Lead',
            Crt_Client_Type__c = 'Retailer',
            Crt_Client_Sub_type__c = 'Retailer',
            Crt_Lead_Source_Detail__c  = 'Social Media',
            Website = 'www.test.com',
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Lead_Country__c  = 'IN',
            Crt_Main_Language__c  = 'English',
            Crt_Region__c  ='APAC',
            Status = 'New',
            Crt_ReEngagement__c = setReengage ? 'Marketing re-engagement' : null,
            Crt_MQL__c = true
        );
        if (!setScoreNull) {
            commercialLead.Crt_Account_Engagement_Score__c = 15;
        }
        insert commercialLead;
        return commercialLead;
    }

    @IsTest
    static void updateLeadNameAndStatusComputedField_stillWorks() {
        Test.startTest();
        insertLeadData(false, false);
        Test.stopTest();
        Lead testLead = [SELECT Id, Crt_Lead_Name_and_Status__c, Email, Crt_Email_Last_Verification_Date__c, Crt_Email_Status__c
                         FROM Lead WHERE LastName='Outbound Lead' LIMIT 1];
        System.assert(testLead.Crt_Lead_Name_and_Status__c != null, 'Derived field should be populated');
    }

    // Covers Pardot Reengage happy-path: GET 200 with one prospect, PATCH 204 -> Lead status set to OK
    @IsTest
    static void pardotReengage_async_ok_204() {
        // GET must return a JSON body (service parses it), PATCH returns 204 with empty body
        String getBodyOk = '{"values":[{"id":"p123","email":"a@b.com","score":25,"Lead_Status__c":"Pre-MQL","MQL__c":true}]}';
        Test.setMock(HttpCalloutMock.class, new AEHttpMock(200, getBodyOk, 204, ''));

        Lead l = insertLeadData(false, true);

        Test.startTest();
        l.Status = 'Pre-MQL'; // trigger criteria: status changed to Pre-MQL and re-engagement value present
        update l;             // handler/trigger enqueues Queueable; start/stop executes it
        Test.stopTest();

        Lead reloaded = [SELECT Id, Crt_Pardot_Update_Status__c FROM Lead WHERE Id = :l.Id];
        System.assertEquals('OK', reloaded.Crt_Pardot_Update_Status__c, 'On 204/2xx, Lead should be marked OK');
    }

    // Covers Pardot Reengage with 2xx body path
    @IsTest
    static void pardotReengage_async_ok_200_withBody_and_nullScore() {
        String successGet = '{"values":[{"id":"p234","email":"c@d.com","score":30,"Lead_Status__c":"Pre-MQL","MQL__c":false}]}';
        Test.setMock(HttpCalloutMock.class, new AEHttpMock(200, successGet, 200, '{"result":"updated"}'));

        Lead l = insertLeadData(true, true); // score null path => fScoreNumeric = 0

        Test.startTest();
        l.Status = 'Pre-MQL';
        update l;
        Test.stopTest();

        Lead reloaded = [SELECT Id, Crt_Pardot_Update_Status__c FROM Lead WHERE Id = :l.Id];
        System.assertEquals('OK', reloaded.Crt_Pardot_Update_Status__c, 'On 2xx, Lead should be marked OK');
    }

    // Covers GET error path (404) -> error message stored on lead
    @IsTest
    static void pardotReengage_get_error_sets_error() {
        // GET 404 error; PATCH won't be invoked
        Test.setMock(HttpCalloutMock.class, new AEHttpMock(404, '{"message":"Not Found"}', 200, '{"unused":"unused"}'));

        Lead l = insertLeadData(false, true);

        Test.startTest();
        l.Status = 'Pre-MQL';
        update l;
        Test.stopTest();

        Lead reloaded = [SELECT Id, Crt_Pardot_Update_Status__c FROM Lead WHERE Id = :l.Id];
        System.assertNotEquals(null, reloaded.Crt_Pardot_Update_Status__c, 'Error should be stored on GET failure');
        System.assert(reloaded.Crt_Pardot_Update_Status__c.contains('GET prospect failed with status'),
                      'Expected GET failure message');
    }

    // Covers PATCH error path (500) -> error message stored on lead
    @IsTest
    static void pardotReengage_patch_error_sets_error() {
        String getBody = '{"values":[{"id":"p999","email":"x@y.com","score":10,"Lead_Status__c":"Pre-MQL","MQL__c":true}]}';
        // GET succeeds; PATCH fails with 500
        Test.setMock(HttpCalloutMock.class, new AEHttpMock(200, getBody, 500, '{"message":"Server Error"}'));

        Lead l = insertLeadData(false, true);

        Test.startTest();
        l.Status = 'Pre-MQL';
        update l;
        Test.stopTest();

        Lead reloaded = [SELECT Id, Crt_Pardot_Update_Status__c FROM Lead WHERE Id = :l.Id];
        System.assertNotEquals(null, reloaded.Crt_Pardot_Update_Status__c, 'Error should be stored on PATCH failure');
        System.assert(reloaded.Crt_Pardot_Update_Status__c.contains('PATCH prospect failed with status')
                      || reloaded.Crt_Pardot_Update_Status__c.contains('GET prospect failed with status'),
                      'Expected failure message due to 500 status');
    }

    // Ensures no enqueue happens when criteria not matched (e.g., re-engagement not set or status not Pre-MQL)
    @IsTest
    static void pardotReengage_criteria_not_met_no_change() {
        // No mock needed because no callout should occur when criteria not met
        Lead l = insertLeadData(false, false); // missing re-engagement value

        Test.startTest();
        // Change something else, but not Status to Pre-MQL
        l.Company = 'Another Co';
        update l;
        Test.stopTest();

        Lead reloaded = [SELECT Id, Crt_Pardot_Update_Status__c FROM Lead WHERE Id = :l.Id];
        System.assertEquals(null, reloaded.Crt_Pardot_Update_Status__c, 'No change expected when criteria not met');
    }
}