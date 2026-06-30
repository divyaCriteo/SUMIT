@isTest
private class Crt_MQLProcessingTest {
@isTest
static void testCreateMQL() {
    
    // Create test leads
    List<Lead> testLeads = new List<Lead>();
    testLeads.add(new Lead(
        Company='Test Company',
        Crt_Client_Type__c='Advertiser',
        //  Crt_Client_Sub_Type__c='Advertiser',
        Crt_Region__c='AMERICAS',
        Country='United States',
        Crt_Main_Language__c='English',
        LeadSource='Outbound Lead',
        Crt_Lead_Source_Detail__c='Social Media',
        Crt_Sector__c='1',
        Crt_Vertical__c='200009',
        Crt_Sub_Vertical__c='159',
        LastName='Test1',
        FirstName='Lead',
        Email='Test131102025@ltimindtree.com',
        Status='Lead Assessment',
        Crt_Lead_Sub_Status__c='',
        Crt_Last_Status_Update__c=System.today(),
        Crt_Most_Recent_Campaign__c= null,
        Crt_Unique_Visitors__c='Under 50,000'
        
        
    ));

    
    insert testLeads;
    
    // Test the method 
    Test.startTest();
    //Crt_MQLProcessing.invokeMQLCreation(new List<ID>{testLeads[0].Id, testLeads[1].Id});
    Crt_MQLProcessing.invokeMQLCreation(new List<ID>{testLeads[0].Id});
    Test.stopTest();
    // Verify MQL records were created
    //testLeads.sort();
    List<Crt_MQL__c> mqlRecords = [SELECT Id, Crt_Lead__c, Crt_Inital_Lead_status__c, 
                                    Crt_Initial_Lead_Sub_status__c, Crt_Initial_Lead_status_Date__c,
                                    Crt_Unique_Visitors__c, Crt_Most_Recent_Campaign__c, Crt_Is_active__c
                                    FROM Crt_MQL__c WHERE Crt_Lead__c IN :testLeads];
    
    System.assertEquals(1, mqlRecords.size(), 'Should create 1 MQL records');
    
    // Verify first record
    Crt_MQL__c mql1 = mqlRecords[0];
    System.assertEquals(testLeads[0].Id, mql1.Crt_Lead__c);
    System.assertEquals('Lead Assessment', mql1.Crt_Inital_Lead_status__c);
    System.assertEquals(null, mql1.Crt_Initial_Lead_Sub_status__c);
    //System.assertEquals(System.now(), mql1.Crt_Initial_Lead_status_Date__c);
    System.assertEquals('Under 50,000', mql1.Crt_Unique_Visitors__c);
    System.assertEquals(null, mql1.Crt_Most_Recent_Campaign__c);
    System.assert(mql1.Crt_Is_active__c);
    
    
}
}