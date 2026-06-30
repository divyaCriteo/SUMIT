@IsTest
private class Crt_PardotReengage_ServiceTest {

    // --- MOCK FRAMEWORK (MultiStaticMock) ---

    // A utility class to handle multiple, distinct callout responses within a single transaction.
    private class MultiStaticMock implements HttpCalloutMock {
        private Map<String, HttpCalloutMock> endpointMocks = new Map<String, HttpCalloutMock>();

        public void addMock(String endpointPrefix, HttpCalloutMock mockInstance) {
            this.endpointMocks.put(endpointPrefix, mockInstance);
        }

        public HTTPResponse respond(HTTPRequest req) {
            String endpoint = req.getEndpoint();
            // Look for the most specific matching mock based on URL prefix
            for (String prefix : endpointMocks.keySet()) {
                if (endpoint.contains(prefix)) {
                    return endpointMocks.get(prefix).respond(req);
                }
            }
            // Fallback for unexpected callouts (indicates a test setup error)
            System.debug('Unexpected HTTP callout to: ' + endpoint);
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('Unexpected callout in MultiStaticMock');
            return res;
        }
    }

    // A simple mock for one specific callout type
    private class SimpleMock implements HttpCalloutMock {
        private Integer statusCode;
        private String body;

        SimpleMock(Integer statusCode, String body) {
            this.statusCode = statusCode;
            this.body = (body != null) ? body : '';
        }

        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setBody(body);
            res.setHeader('Content-Type', 'application/json');
            return res;
        }
    }

    // --- UTILITY METHODS ---

    private static Lead makeLead(Boolean setScoreNull) {
        String uniqueEmail = 'pengage' + System.currentTimeMillis() + '@testemail.com';
        Lead l = new Lead(
            FirstName='testFirstName2',
            LastName = 'TestLead1',
            Company = 'TestCo1',
            Crt_Lead_Source_Detail__c='Social Media',
            LeadSource='Outbound Lead',
            Email=uniqueEmail,
            Status = 'Sales Qualified Lead',
            Crt_Client_Type__c='Advertiser',
            Crt_Region__c='EMEA',
            Crt_Sector__c='1',
            Crt_Lead_Country__c='FR',
            Crt_Main_Language__c='English',
            Crt_ReEngagement__c = 'Marketing re-engagement', // target value
            Crt_MQL__c = true
        );

        if (!setScoreNull) {
            l.Crt_Account_Engagement_Score__c = 15; // Note: Must be String for Custom Field
        }
        insert l;
        
        // Cause Status change to Pre-MQL to meet criteria
        l.Status = 'Pre-MQL';
        // Note: Crt_PardotReengage_Service.enqueueForLeads() would typically be called here via a trigger/flow,
        // but for a test class focusing on the service, we will call it explicitly.
        update l; 
        return l;
    }

    // --- TEST METHODS ---

    @IsTest
    static void test_Success_204_NoBody() {
        String getEndpoint = '/prospects?salesforceId=';
        String patchEndpoint = '/prospects/p123';
        
        // 1. Mock GET: Success (200) with prospect data
        String getBody = '{"values":[{"id":"p123","email":"a@b.com","score":25,"Lead_Status__c":"Pre-MQL","MQL__c":true}]}';
        SimpleMock getMock = new SimpleMock(200, getBody);
        
        // 2. Mock PATCH: Success (204) No Content
        SimpleMock patchMock = new SimpleMock(204, null); // null body for 204

        MultiStaticMock multiMock = new MultiStaticMock();
        multiMock.addMock(getEndpoint, getMock);
        multiMock.addMock(patchEndpoint, patchMock);
        
        Test.setMock(HttpCalloutMock.class, multiMock);

        Test.startTest();
        Lead l = makeLead(false);
        // Explicitly enqueue the job since the trigger logic is outside this test scope
        Crt_PardotReengage_Service.enqueueForLeads(new Set<Id>{l.Id});
        Test.stopTest();

        Lead reloaded = [SELECT Id, Crt_Pardot_Update_Status__c FROM Lead WHERE Id = :l.Id];
        System.assertEquals('OK', reloaded.Crt_Pardot_Update_Status__c, 'Lead should be marked OK on 204 PATCH.');
    }

    @IsTest
    static void test_Success_200_WithBody() {
        String getEndpoint = '/prospects?salesforceId=';
        String patchEndpoint = '/prospects/p234';

        // 1. Mock GET: Success (200) with prospect data
        String getBody = '{"values":[{"id":"p234","email":"c@d.com","score":30,"Lead_Status__c":"Pre-MQL","MQL__c":false}]}';
        SimpleMock getMock = new SimpleMock(200, getBody);
        
        // 2. Mock PATCH: Success (200) with body
        SimpleMock patchMock = new SimpleMock(200, '{"result":"updated"}');

        MultiStaticMock multiMock = new MultiStaticMock();
        multiMock.addMock(getEndpoint, getMock);
        multiMock.addMock(patchEndpoint, patchMock);
        
        Test.setMock(HttpCalloutMock.class, multiMock);

        Test.startTest();
        Lead l = makeLead(true); // score null => fScoreNumeric should be 0
        Crt_PardotReengage_Service.enqueueForLeads(new Set<Id>{l.Id});
        Test.stopTest();

        Lead reloaded = [SELECT Id, Crt_Pardot_Update_Status__c FROM Lead WHERE Id = :l.Id];
        System.assertEquals('OK', reloaded.Crt_Pardot_Update_Status__c, 'Lead should be marked OK on 2xx PATCH.');
    }

    @IsTest
    static void test_GET_Error_404_SetsError() {
        String getEndpoint = '/prospects?salesforceId=';
        
        // Mock GET: Failure (404)
        SimpleMock getMock = new SimpleMock(404, '{"message":"Not Found"}');
        
        MultiStaticMock multiMock = new MultiStaticMock();
        multiMock.addMock(getEndpoint, getMock);
        Test.setMock(HttpCalloutMock.class, multiMock);

        Test.startTest();
        Lead l = makeLead(false);
        Crt_PardotReengage_Service.enqueueForLeads(new Set<Id>{l.Id});
        Test.stopTest();

        Lead reloaded = [SELECT Id, Crt_Pardot_Update_Status__c FROM Lead WHERE Id = :l.Id];
        System.assertNotEquals(null, reloaded.Crt_Pardot_Update_Status__c, 'Error message should be set.');
        System.assert(reloaded.Crt_Pardot_Update_Status__c.contains('GET prospect failed with status 404'), 
                     'Expected GET failure text in status: ' + reloaded.Crt_Pardot_Update_Status__c);
    }

    @IsTest
    static void test_PATCH_Error_500_SetsError() {
        String getEndpoint = '/prospects?salesforceId=';
        String patchEndpoint = '/prospects/p999';

        // 1. Mock GET: Success (200) with prospect data
        String getBody = '{"values":[{"id":"p999","email":"x@y.com","score":10,"Lead_Status__c":"Pre-MQL","MQL__c":true}]}';
        SimpleMock getMock = new SimpleMock(200, getBody);
        
        // 2. Mock PATCH: Failure (500)
        SimpleMock patchMock = new SimpleMock(500, '{"message":"Server Error"}');

        MultiStaticMock multiMock = new MultiStaticMock();
        multiMock.addMock(getEndpoint, getMock);
        multiMock.addMock(patchEndpoint, patchMock);
        
        Test.setMock(HttpCalloutMock.class, multiMock);

        Test.startTest();
        Lead l = makeLead(false);
        Crt_PardotReengage_Service.enqueueForLeads(new Set<Id>{l.Id});
        Test.stopTest();

        Lead reloaded = [SELECT Id, Crt_Pardot_Update_Status__c FROM Lead WHERE Id = :l.Id];
        System.assertNotEquals(null, reloaded.Crt_Pardot_Update_Status__c, 'Error message should be set on PATCH error.');
        System.assert(reloaded.Crt_Pardot_Update_Status__c.contains('PATCH prospect failed with status 500'),
                     'Expected PATCH failure text in status: ' + reloaded.Crt_Pardot_Update_Status__c);
    }

    @IsTest
    static void test_NoProspects_NoUpdate() {
        String getEndpoint = '/prospects?salesforceId=';
        
        // Mock GET: Success (200) with empty values array
        String getBody = '{"values":[]}';
        SimpleMock getMock = new SimpleMock(200, getBody);
        
        MultiStaticMock multiMock = new MultiStaticMock();
        multiMock.addMock(getEndpoint, getMock);
        Test.setMock(HttpCalloutMock.class, multiMock);

        Test.startTest();
        Lead l = makeLead(false);
        Crt_PardotReengage_Service.enqueueForLeads(new Set<Id>{l.Id});
        Test.stopTest();

        Lead reloaded = [SELECT Id, Crt_Pardot_Update_Status__c FROM Lead WHERE Id = :l.Id];
        // The service logic dictates that if GET is 200 but returns no prospects, it simply continues
        // and does not update the Lead status field, leaving it null.
        System.assertEquals(null, reloaded.Crt_Pardot_Update_Status__c, 'Status should remain unchanged when no prospects and no HTTP error.');
    }

    @IsTest
    static void test_Bulk_MultipleLeads() {
        String getEndpoint = '/prospects?salesforceId=';
        String patchEndpoint = '/prospects/';

        // Mock GET: Success (200) with prospect data (generic response for all leads)
        String getBody = '{"values":[{"id":"p111","score":15,"Lead_Status__c":"Pre-MQL","MQL__c":true}]}';
        SimpleMock getMock = new SimpleMock(200, getBody);
        
        // Mock PATCH: Success (200) with body (generic response for all leads)
        SimpleMock patchMock = new SimpleMock(200, '{"result":"updated"}');

        MultiStaticMock multiMock = new MultiStaticMock();
        multiMock.addMock(getEndpoint, getMock);
        // Note: The PATCH endpoint is less specific here, '/prospects/', as the lead ID varies, 
        // but the MultiStaticMock will still catch it after the GET check fails.
        multiMock.addMock(patchEndpoint, patchMock);
        
        Test.setMock(HttpCalloutMock.class, multiMock);

        Test.startTest();
        Lead l1 = makeLead(false); // Score 15
        Lead l2 = makeLead(true);  // Score null (0 in callout)
        Set<Id> leadIds = new Set<Id>{l1.Id, l2.Id};
        Crt_PardotReengage_Service.enqueueForLeads(leadIds);
        Test.stopTest();

        Map<Id, Lead> results = new Map<Id, Lead>([
            SELECT Id, Crt_Pardot_Update_Status__c FROM Lead WHERE Id IN :leadIds
        ]);
        System.assertEquals('OK', results.get(l1.Id).Crt_Pardot_Update_Status__c, 'L1 should be OK');
        System.assertEquals('OK', results.get(l2.Id).Crt_Pardot_Update_Status__c, 'L2 should be OK');
    }
}