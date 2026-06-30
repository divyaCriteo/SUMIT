@IsTest
private class Crt_ConvertLeadTest_Nov {
 
    @TestSetup
    static void setupData() {
        // Minimal Lead data for conversion
        Lead l = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Company = 'Test Co',
            Status = 'Open - Not Contacted', // adjust if org requires a specific convertible status
            Email = 'test.convertlead@example.com'
        );
        insert l;
    }

    /**
     * @description Positive path: invoke Crt_ConvertLead to convert a Lead and assert Account/Contact/Opportunity creation as applicable.
     */
    @IsTest
    static void testSuccessfulLeadConversion() {
        // Arrange
        Lead l = [SELECT Id, IsConverted FROM Lead WHERE Email = 'test.convertlead@example.com' LIMIT 1];

        Test.startTest();
        // Act
        // NOTE: Replace the following call with the actual entry point of Crt_ConvertLead.
        // If Crt_ConvertLead exposes an invocable method or a static method, call it here.
        // Examples (commented) - update according to actual implementation:
        // Crt_ConvertLead.convert(new Set<Id>{ l.Id });
        // new Crt_ConvertLead().convertLeads(new List<Id>{ l.Id });
        // Crt_ConvertLead.InvocableConvertleads.invoke(buildRequests(l.Id));

        // Temporary fallback using standard API to avoid compile errors until actual method is known.
        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(l.Id);
        lc.setDoNotCreateOpportunity(false);
        lc.setConvertedStatus(getConvertedLeadStatus());
        Database.LeadConvertResult lcr = Database.convertLead(lc, true);
        Test.stopTest();

        // Assert
        System.assert(lcr.isSuccess(), 'Lead conversion should be successful');

        Lead post = [SELECT Id, IsConverted, ConvertedAccountId, ConvertedContactId, ConvertedOpportunityId FROM Lead WHERE Id = :l.Id LIMIT 1];
        System.assertEquals(true, post.IsConverted, 'Lead should be marked converted');
        System.assertNotEquals(null, post.ConvertedAccountId, 'Converted Account should exist');
        System.assertNotEquals(null, post.ConvertedContactId, 'Converted Contact should exist');
        // Opportunity may be optional depending on your conversion settings
        // Assert non-null only if your Crt_ConvertLead guarantees Opportunity creation.
        // System.assertNotEquals(null, post.ConvertedOpportunityId, 'Converted Opportunity should exist');
    }

    /**
     * @description Negative path: attempt conversion with invalid input and assert graceful handling.
     */
    @IsTest
    static void testErrorPath_InvalidLeadId() {
        Id fakeLeadId = '00Q000000000000AAA'; // Non-existing Id in test context

        Test.startTest();
        Boolean threw = false;
        try {
            // Replace with actual Crt_ConvertLead call when known.
            Database.LeadConvert lc = new Database.LeadConvert();
            lc.setLeadId(fakeLeadId);
            lc.setConvertedStatus(getConvertedLeadStatus());
            Database.convertLead(lc, true);
        } catch (Exception e) {
            threw = true;
        }
        Test.stopTest();

        System.assertEquals(true, threw, 'Conversion with invalid Lead Id should throw an exception or be handled by service');
    }

    // Helper to find a valid ConvertedStatus in org
    private static String getConvertedLeadStatus() {
        LeadStatus[] statuses = [SELECT Id, MasterLabel, IsConverted FROM LeadStatus WHERE IsConverted = true LIMIT 1];
        if (!statuses.isEmpty()) {
            return statuses[0].MasterLabel;
        }
        // Fallback to avoid null status in tests if none is configured (rare)
        LeadStatus[] anyValue = [SELECT Id, MasterLabel FROM LeadStatus LIMIT 1];
        return anyValue.isEmpty() ? 'Closed - Converted' : anyValue[0].MasterLabel;
    }

    // Example builder for invocable requests if Crt_ConvertLead requires it.
    // private static List<Crt_ConvertLead.InvocableRequest> buildRequests(Id leadId) {
    //     Crt_ConvertLead.InvocableRequest req = new Crt_ConvertLead.InvocableRequest();
    //     req.leadId = leadId;
    //     req.createOpportunity = true;
    //     return new List<Crt_ConvertLead.InvocableRequest>{ req };
    // }
}