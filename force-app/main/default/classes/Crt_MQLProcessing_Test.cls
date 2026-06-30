@isTest
private class Crt_MQLProcessing_Test {
	@isTest
    static void testCreateMQL() {
        // Create test Campaign 
        Id campaignRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Campaign' AND DeveloperName = 'Crt_RT_Marketing_Campaign' LIMIT 1].Id;

        Campaign testCampaign = new Campaign(
        Name = 'TestCampaign',
        StartDate = Date.today(),
        EndDate = Date.today().addDays(30),
        Status = 'Planned',
        IsActive = true,
        Type = 'Event',
        CurrencyIsoCode='USD',
        RecordTypeId= campaignRecordTypeId
    );
    insert testCampaign;
        // Create test leads
        List<Lead> lsttestLeads = new List<Lead>();
        
        Lead testLead1 = new Lead(
            LastName='Test1',
            FirstName='Lead',
            Company='Test Company',
            Crt_Lead_Source_Detail__c='Social Media',
            LeadSource='Outbound Lead',
            Status='Disqualified',
            Crt_Lead_Sub_Status__c='',
            Crt_Last_Status_Update__c=System.today(),
            Crt_Most_Recent_Campaign__c= testCampaign.Id,
            Crt_Unique_Visitors__c='Under 50,000',
            Crt_Client_Sub_Type__c='Advertiser',
            Crt_Client_Type__c='Advertiser',
        Crt_Vertical__c='200009',
        Crt_Sub_Vertical__c='159',
        Crt_Sector__c= '1',
        Crt_Region__c='AMERICAS',
        Country='United States',
        Crt_Main_Language__c='English',
        //Crt_Lead_Source_Detail__c='Social Media',
        Email='vivek.nayak2@ltimindtree.com'
        
        );
        
        Lead testLead2 = new Lead(
            LastName='Test2',
            FirstName='Lead2',
            Company='Test Company',
            Crt_Lead_Source_Detail__c='Social Media',
            LeadSource='Outbound Lead',
            Status='Lead Assessment',
            Crt_Lead_Sub_Status__c='',
            Crt_Last_Status_Update__c=System.today(),
            Crt_Most_Recent_Campaign__c= testCampaign.Id,
            Crt_Unique_Visitors__c='Under 50,000',
            Crt_Client_Sub_Type__c='Advertiser',
            Crt_Client_Type__c='Advertiser',
        Crt_Vertical__c='200009',
        Crt_Sub_Vertical__c='159',
        Crt_Sector__c= '1',
        Crt_Region__c='AMERICAS',
        Country='United States',
        Crt_Main_Language__c='English',
        //Crt_Lead_Source_Detail__c='Social Media',
        Email='vivek.nayak2@ltimindtree.com'
        
        );
        
        insert new List<Lead> {testLead1, testLead2};
        
        // Test the method 
        // Put both leadId in a list
            List<Id> leadIds = new List<Id> {testLead1.Id, testLead2.Id};
        Test.startTest();
        Crt_MQLProcessing.invokeMQLCreation(leadIds);
        Test.stopTest();
        // Verify MQL records were created
        List<Crt_MQL__c> mqlRecords = [SELECT Id, Crt_Lead__c, Crt_Inital_Lead_status__c, 
                                      Crt_Initial_Lead_Sub_status__c, Crt_Initial_Lead_status_Date__c,
                                      Crt_Unique_Visitors__c, Crt_Most_Recent_Campaign__c, Crt_Is_active__c
                                      FROM Crt_MQL__c WHERE Crt_Lead__c IN :leadIds Order by Id Asc];
        
        System.assertEquals(2, mqlRecords.size(), 'Should create 2 MQL records');
        
        leadIds.sort();
        // Verify first record
        Crt_MQL__c mql1 = mqlRecords[0];
        System.assertEquals(leadIds[0], mqlRecords[0].Crt_Lead__c);
       /* System.assertEquals('Disqualified', mqlRecords[0].Crt_Inital_Lead_status__c);
        System.assertEquals('Call Back', mqlRecords[0].Crt_Initial_Lead_Sub_status__c);
        System.assertEquals(System.today(), mqlRecords[0].Crt_Initial_Lead_status_Date__c);
        System.assertEquals('Under 50,000', mqlRecords[0].Crt_Unique_Visitors__c);
        System.assertEquals('TestCampaign', mqlRecords[0].Crt_Most_Recent_Campaign__c);
        System.assert(mql1.Crt_Is_active__c);*/
        
        // Verify second record (empty values)
        Crt_MQL__c mql2 = mqlRecords[1];
        System.assertEquals(leadIds[1], mql2.Crt_Lead__c);
      /*  System.assertEquals('Lead Assessment', mql2.Crt_Inital_Lead_status__c);
        System.assertEquals(null, mql2.Crt_Initial_Lead_Sub_status__c);
        System.assertEquals(null,mql2.Crt_Initial_Lead_status_Date__c);
        System.assertEquals(null,mql2.Crt_Unique_Visitors__c);
        System.assertEquals(null,mql2.Crt_Most_Recent_Campaign__c);
        System.assert(mql2.Crt_Is_active__c);*/
    }

}