@IsTest(SeeAllData=true)
public class Crt_LeadSLAServiceTest {
    //------- Helpers ----------
    //Create Mon-Fri 9-5 Business Hours
    
  /*  private static Id getBhIdOrNull(){
        List<BusinessHours> bhs = [Select Id, IsDefault, IsActive From BusinessHours Where IsActive = true Order By IsDefault DESC, CreatedDate ASC LIMIT 1];
        return bhs.isEmpty() ? null : bhs[0].Id;
    }
    
    //Detect optional Event End filed on lead
    private static String findEventEndField(){
        Map<String, Schema.SObjectField> fMap = Lead.SObjectType.getDescribe().fields.getMap();
        if(fMap.containsKey('Crt_Last_Event_End__c')) return 'Crt_Last_Event_End__c';
        return null;
    }
    //Detect optional Call Created field on Lead
    private static String findCallCreatedField(){
        Map<String, Schema.SObjectField> fMap = Lead.SObjectType.getDescribe().fields.getMap();
        if(fMap.containsKey('Crt_Call_Created__c')) return 'Crt_Call_Created__c';
        return null;
    }
    
    //Dynamically set an optional datetime field on Lead (safe if field exists)
    private static void setOptionalLeadDate(Id leadId, String fieldApi, Datetime value){
        if(fieldApi == null) return;
        SObject sob = (SObject) Database.query('Select Id From Lead Where Id =: leadId LIMIT 1');
        sob.put('Id', leadId);
        sob.put(fieldApi, value);
        update sob;
    }
    
    // ---- Test --
    @IsTest
    static void test_MQL_uses_LastStatusUpdate_and_sets_due (){
        Id bhId = getBhIdOrNull();
        Datetime upd = Datetime.newInstance(2025, 1, 8, 10, 0, 0); //Wed 10:00
        
        Lead l = new Lead(
        LastName = 'MQL', Company ='Acme', LeadSource = 'Inbound Lead', 
            Status = 'Marketing Qualified', Crt_Client_Type__c =  'Advertiser', 
            Crt_Lead_Country__c = 'United States' , Crt_Sector__c = '1', Crt_Vertical__c = '200009', 
            Crt_Last_Status_Update__c = upd);
        insert l;
        
        //Expected due = anchor (upd) + 1 business day (9h) in that BH
        Long MS_PER_HOUR = 1000L * 60L * 60L;
        Datetime expectedDue = BusinessHours.add(bhId, upd, 8L * MS_PER_HOUR);
        
       Crt_LeadSLAService.Request req = new Crt_LeadSLAService.Request();
       req.recordId = l.Id;
        req.businessHoursId = bhId;
        req.hoursPerBusinessDay = 9;
        
        Test.startTest();
        List<Crt_LeadSLAService.Response> res = Crt_LeadSLAService.run(new List<Crt_LeadSLAService.request> {req});
        Test.stopTest();
        
        System.assertEquals(1, res.size(), 'one response');
        System.assertEquals(l.Id, res[0].recordId);
        System.assertEquals(upd, res[0].anchorUsed, 'Anchor should be Crt_Last_Status_Update__c for MQL');
        System.assertEquals(true, res[0].updated);
        
        Lead after = [Select Crt_BusinessDaysSinceUpdate__c, Crt_SLA_Due_Date__c From Lead Where Id =: l.Id];
        System.assert(after.Crt_BusinessDaysSinceUpdate__c >= 0, 'days computed');
        System.assertEquals(expecteddue, after.Crt_SLA_Due_Date__c, 'due matches BH add(1 business day)');
    }
    
    @IsTest
    static void test_SQL_anchor_is_latest_of_three_and_sets_due(){
        Id bhId = getBhIdOrNull();
        //Baseline times: Update (Wed 10), EventEnd (Thus 11), CallCreated (Fri 12)
        Datetime upd = Datetime.newInstance(2025, 1, 7, 10, 0, 0); // Tue 10
        Datetime evt = Datetime.newInstance(2025, 1, 8, 11, 0, 0);
        Datetime call = Datetime.newInstance(2025, 1, 9, 12, 0, 0);
        
        Lead l = new Lead(
        LastName = 'SQL', Company = 'Acme', LeadSource = 'Inbound Lead',
        Status = 'Sales Qualified Lead', Crt_Client_Type__c =  'Advertiser', 
            Crt_Lead_Country__c = 'US' , Crt_Sector__c = '1', Crt_Vertical__c = '200009',
            Crt_Last_Status_Update__c = upd);
        insert l;
        
        String evtField = findEventEndField();
        String callField = findCallCreatedField();
        
        //Set whichever is optional field exists
        setOptionalLeadDate(l.Id, evtField, evt);
        SetOptionalLeadDate(l.Id, callField, call);
        
        //Expected anchor = latest non-null among udp/evt/call
        Datetime expectedAnchor = upd;
        if(evtField != null && evt > expectedAnchor) expectedAnchor = evt;
        if(callField != null && call > expectedAnchor) expectedAnchor = call;
        
        Long MS_PER_HOUR = 1000L * 60L * 60L;
        Datetime expectedDue = BusinessHours.add(bhId, expectedAnchor, 9L * MS_PER_HOUR); // 1 business day
        
        Crt_LeadSLAService.Request req = new Crt_LeadSLAService.Request();
        req.recordId = l.Id;
        req.businessHoursId = bhId;
        req.hoursPerBusinessDay = 9;
        req.eventFieldApiName = evtField;
        req.callCreatedFieldApiName = callField;
        
        Test.startTest();
        List<Crt_LeadSLAService.Response> res = Crt_LeadSLAService.run(new List<Crt_LeadSLAService.request>{ req });
        Test.stopTest();
        
        System.assertEquals(1, res.size());
        System.assertEquals(expectedAnchor, res[0].anchorUsed, 'Anchor must be latest non-null');
        
        Lead after = [Select Crt_BusinessDaysSinceUpdate__c, Crt_SLA_Due_Date__c From Lead Where Id =: l.Id];
        System.assert(after.Crt_BusinessDaysSinceUpdate__c >= 0, 'days computed for SQL');
        System.assertEquals(expectedDue, after.Crt_SLA_Due_Date__c, 'due based on latest anchor');
    }
    @IsTest
    static void test_SQL_anchor_falls_back_when_optional_nulls(){
        Id bhId = getBhIdOrNull();
        Datetime upd = Datetime.newInstance(2025, 1, 8, 10, 0, 0); // Wed 10
        
        Lead l = new Lead(
        LastName = 'SQL2', Company = 'Acme', LeadSource = 'Inbound Lead',
        Status = 'Sales Qualified Lead', Crt_Client_Type__c =  'Advertiser', 
            Crt_Lead_Country__c = 'United States' , Crt_Sector__c = '1', Crt_Vertical__c = '200009',
            Crt_Last_Status_Update__c = upd);
        insert l;
        // Do not set event/call fields (null)
        Long MS_PER_HOUR = 1000L * 60L * 60L;
        Datetime expectedDue = BusinessHours.add(bhId, upd, 9L * MS_PER_HOUR);
        
        Crt_LeadSLAService.Request req = new Crt_LeadSLAService.Request();
        req.recordId = l.Id;
        req.businessHoursId = bhId;
        req.hoursPerBusinessDay = 9;
        
        Test.startTest();
        List<Crt_LeadSLAService.Response> res = Crt_LeadSLAService.run(new List<Crt_LeadSLAService.request>{ req });
        Test.stopTest();
        
        System.assertEquals(1, res.size());
        System.assertEquals(upd, res[0].anchorUsed, 'Anchor falls back to Crt_Last_Status_Update__c');
        
        Lead after = [Select Crt_BusinessDaysSinceUpdate__c, Crt_SLA_Due_Date__c From Lead Where Id =: l.Id];
        System.assert(after.Crt_BusinessDaysSinceUpdate__c >= 0);
        System.assertEquals(expectedDue, after.Crt_SLA_Due_Date__c, 'due from Crt_Last_Status_Update__c');

    }
    
    @IsTest
    static void test_null_anchor_clears_fields_and_no_NPE(){
        Id bhId = getBhIdOrNull();
        
        Lead l = new Lead(
        LastName = 'NoAnchor', Company = 'Acme', LeadSource = 'Inbound Lead',
        Status = 'Sales Qualified Lead', Crt_Client_Type__c =  'Advertiser', 
            Crt_Lead_Country__c = 'US' , Crt_Sector__c = '1', Crt_Vertical__c = '200009');
        insert l;
        
        Crt_LeadSLAService.Request req = new Crt_LeadSLAService.Request();
        req.recordId = l.Id;
        req.businessHoursId = bhId;
        req.hoursPerBusinessDay = 9;
        
        Test.startTest();
        List<Crt_LeadSLAService.Response> res = Crt_LeadSLAService.run(new List<Crt_LeadSLAService.request>{ req });
        Test.stopTest();
        
        System.assertEquals(1, res.size());
        System.assertEquals(null, res[0].anchorUsed, 'Anchor is null');
        System.assertEquals(true, res[0].updated);
        System.assertEquals('Anchor is null', res[0].message);
        
        Lead after = [Select Crt_BusinessDaysSinceUpdate__c, Crt_SLA_Due_Date__c From Lead Where Id =: l.Id];
        System.assertEquals(null, after.Crt_BusinessDaysSinceUpdate__c, 'cleared');
        System.assertEquals(null, after.Crt_SLA_Due_Date__c, 'cleared');

    }
    @IsTest
    static void test_non_qualifying_source_has_no_due(){
        Id bhId = getBhIdOrNull();
        Datetime upd = Datetime.newInstance(2025, 1, 8, 10, 0, 0);
        
        //Source not in {'Inbound Lead', 'Outbound Lead'}
        Lead l = new Lead(
        LastName = 'OtherSource', Company = 'Acme', LeadSource = 'Partner Referral',
        Status = 'Marketing Qualified', Crt_Client_Type__c =  'Advertiser', 
            Crt_Lead_Country__c = 'US' , Crt_Sector__c = '1', Crt_Vertical__c = '200009',
            Crt_Last_Status_Update__c = upd);
        insert l;
        
        Crt_LeadSLAService.Request req = new Crt_LeadSLAService.Request();
        req.recordId = l.Id;
        req.businessHoursId = bhId;
        req.hoursPerBusinessDay = 9;
        
        Test.startTest();
        List<Crt_LeadSLAService.Response> res = Crt_LeadSLAService.run(new List<Crt_LeadSLAService.request>{ req });
        Test.stopTest();
        
        Lead after = [Select Crt_BusinessDaysSinceUpdate__c, Crt_SLA_Due_Date__c From Lead Where Id =: l.Id];
        System.assert(after.Crt_BusinessDaysSinceUpdate__c >= 0, 'dyas computed even when no due');
        System.assertEquals(null, after.Crt_SLA_Due_Date__c, 'due omitted for non-qualifying source');

    }
    @IsTest
    static void test_non_tracked_status_has_no_due(){
        Id bhId = getBhIdOrNull();
        Datetime upd = Datetime.newInstance(2025, 1, 8, 10, 0, 0);
        
        Lead l = new Lead(
        LastName = 'OtherSource', Company = 'Acme', LeadSource = 'Inbound Lead',
        Status = 'Open - Not Contacted', Crt_Client_Type__c =  'Advertiser', 
            Crt_Lead_Country__c = 'US' , Crt_Sector__c = '1', Crt_Vertical__c = '200009',
            Crt_Last_Status_Update__c = upd);
        insert l;
        
        Crt_LeadSLAService.Request req = new Crt_LeadSLAService.Request();
        req.recordId = l.Id;
        req.businessHoursId = bhId;
        req.hoursPerBusinessDay = 9;
        
        Test.startTest();
        List<Crt_LeadSLAService.Response> res = Crt_LeadSLAService.run(new List<Crt_LeadSLAService.request>{ req });
        Test.stopTest();
        
        Lead after = [Select Crt_BusinessDaysSinceUpdate__c, Crt_SLA_Due_Date__c From Lead Where Id =: l.Id];
        System.assert(after.Crt_BusinessDaysSinceUpdate__c >= 0);
        System.assertEquals(null, after.Crt_SLA_Due_Date__c, 'due omitted for non-tracked Status');

    }
    @IsTest
    static void test_bulk_three_records(){
        Id bhId = getBhIdOrNull();
        Datetime t1 = Datetime.newInstance(2025, 1, 8, 10, 0, 0);
        
        Lead a = new Lead(LastName = 'A', Company = 'Acme', LeadSource = 'Inbound Lead',
        				Status = 'Marketing Qualified', Crt_Client_Type__c =  'Advertiser', 
            Crt_Lead_Country__c = 'US' , Crt_Sector__c = '1', Crt_Vertical__c = '200009',
                          Crt_Last_Status_Update__c = t1);
        Lead b = new Lead(LastName = 'B', Company = 'Acme', LeadSource = 'Inbound Lead',
        				Status = 'Lead Assessment', Crt_Client_Type__c =  'Advertiser', 
            Crt_Lead_Country__c = 'US' , Crt_Sector__c = '1', Crt_Vertical__c = '200009',
                          Crt_Last_Status_Update__c = t1);
        Lead c = new Lead(LastName = 'C', Company = 'Acme', LeadSource = 'Outbound Lead',
        				Status = 'Sales Qualified Lead', Crt_Client_Type__c =  'Advertiser', 
            Crt_Lead_Country__c = 'US' , Crt_Sector__c = '1', Crt_Vertical__c = '200009',
                          Crt_Last_Status_Update__c = t1);
        insert new List<Lead>{ a, b, c};
            
        
        List<Crt_LeadSLAService.Request> reqs = new List<Crt_LeadSLAService.Request>();
        for(Lead l : new List<Lead> {a, b, c}){
            Crt_LeadSLAService.Request r = new Crt_LeadSLAService.Request();
            r.recordId = l.Id;
            r.businessHoursId = bhId;
            r.hoursPerBusinessDay = 9;
            reqs.add(r);
        }
        
        Test.startTest();
        List<Crt_LeadSLAService.Response> res = Crt_LeadSLAService.run(reqs);
        Test.stopTest();
        
        System.assertEquals(3, res.size(), 'bulk response');
        
        Map<Id, Lead> after = new Map<Id, Lead>([Select Crt_BusinessDaysSinceUpdate__c, Crt_SLA_Due_Date__c
                                                 From Lead Where Id IN : new List<Id> {a.Id, b.Id, c.Id}]);
        // All row get dyas computed; all three statuses are tracked so due should be set (sources qualify)
        System.assert(after.get(a.Id).Crt_BusinessDaysSinceUpdate__c >= 0 && after.get(a.Id).Crt_SLA_Due_Date__c != null);
        System.assert(after.get(b.Id).Crt_BusinessDaysSinceUpdate__c >= 0 && after.get(b.Id).Crt_SLA_Due_Date__c != null);
        System.assert(after.get(c.Id).Crt_BusinessDaysSinceUpdate__c >= 0 && after.get(c.Id).Crt_SLA_Due_Date__c != null);

    } */
}