public with sharing class Crt_LeadSLAService {
    
   /* public class Request{
        @InvocableVariable(required=true)
        public Id recordId; //Lead Id
        
        @InvocableVariable public Id businessHoursId; // Optional: pick a specific BH (else default)
        @InvocableVariable public Decimal hoursPerBusinessDay; // Optional: default 9 if not provided
        
        @InvocableVariable public String eventFieldApiName;
        @InvocableVariable public String callCreatedFieldApiName;
    }
    
    public class Response{
        @InvocableVariable public Id recordId;
        @InvocableVariable public Decimal businessDays;
        @InvocableVariable public Datetime slaDueDate;
        @InvocableVariable public Boolean updated;
        @InvocableVariable public String message;
        @InvocableVariable public Datetime anchorUsed;
    }
    
    // ---------- Public Invocable----------
    @InvocableMethod( label ='Compute Lead SLA (Business Days + Due Date)'
                     description ='Uses BusinessHours to compute BusinessDaysSinceUpdate__c and Crt_SLA_Due_Date__c bvased on stage SLAs.'
                    )
    public static List<Response> run(List<Request> requests){
        List<Response> out = new List<Response>();
        if(requests == null || requests.isEmpty()) return out;
        
        //Collect Lead Ids
        Set<Id> leadIds = new Set<Id>();
        for(request r : requests) {
            if(r != null && r.recordId != null) leadIds.add(r.recordId);
        }
        if(leadIds.isEmpty()) return out;
        
        //Resolve Optional field API Name (auto detect if no provided)
        String eventEndField = resolveField(Lead.SObjectType, (requests[0] != null ? requests[0].eventFieldApiName : null),
                                           new List<String>{'Crt_Last_Event_End__c'}); 
		
        String callCreatedField = resolveField(Lead.SObjectType, (requests[0] != null ? requests[0].callCreatedFieldApiName : null),
                                           new List<String>{'Crt_Call_Created__c'});
        
        //Build a single dynamic Select with only the fields we need
        String soql = 'Select Id, LeadSource, Status, Crt_Last_Status_Update__c, Crt_BusinessDaysSinceUpdate__c' +
            (eventEndField != null ? ', ' + eventEndField : '') +
            (callCreatedField != null ? ', ' + callCreatedField : '') +
            ' From Lead Where Id IN : leadIds';
        
        Map<Id, SObject> rows = new Map<Id, SObject>(Database.query(soql));
        
        //Find a Business hours record (prefer default)
        Id defaultBhId;
        for(BusinessHours bh : [Select Id, IsDefault, IsActive From BusinessHours Where IsDefault = true LIMIT 1]){
            defaultBhId = bh.Id; break;
        }

        Datetime nowDt = System.now();
        final Long MS_PER_HOUR = 1000L * 60L * 60L;
        
        //Stage --> SLA Business days mapping (tune here if needed)
        Map<String, Integer> stageDays = new Map<String, Integer>();
        stageDays.put('Marketing Qualified', 1);
        stageDays.put('Lead Assessment', 2);
        stageDays.put('Sales Qualified Lead', 1);
        
        // Qualifying lead sources
        Set<String> qualifyingSources = new Set<String>{'Inbound Lead', 'Outbound Lead'};
            List<Lead> toUpdate = new List<Lead>();
        
        for(Request r : requests){
            Response resp = new Response();
            out.add(resp);
            resp.recordId = (r != null ? r.recordId : null);
            
            //Safety guards
            if(r == null || r.recordId == null){
                resp.updated = false; resp.message = 'Missing recordId'; continue;
            }
            
            SObject row = rows.get(r.recordId);
            if(row == null){
                resp.updated = false; resp.message = 'Lead not found'; continue;
            }
            
            //Read basic inputs from row
            String status = (String) row.get('Status');
            String leadSource = (String) row.get('LeadSource');
            Datetime lastUpdate = (Datetime) row.get('Crt_Last_Status_Update__c');
            Datetime lastEventEnd = (eventEndField != null) ? (Datetime) row.get(eventEndField) : null;
            Datetime callCreated = (callCreatedField != null) ? (Datetime) row.get(callCreatedField) : null;
            
            //Choose anchor
            Datetime anchor = (status == 'Sales Qualified Lead')
                ? latestDt(new List<Datetime>{ lastUpdate, lastEventend, callCreated })
                : lastUpdate;
            resp.anchorUsed = anchor;
                       
            //if no anchor Clear computed fields
            if(anchor == null){
                toUpdate.add(new Lead(Id = r.recordId, Crt_BusinessDaysSinceUpdate__c = null, Crt_SLA_Due_Date__c = null ));
                resp.updated = true; resp.message = 'Anchor datetime is null'; continue;
            }
            
            Id bhId = (r.businessHoursId != null) ? r.businessHoursId : defaultBhId;
            Long diffMs = BusinessHours.diff(bhId, anchor, nowDt);
            Decimal hours = (diffMs == null) ? 0 : (Decimal.valueOf(diffMs) / MS_PER_HOUR);
                
            Decimal hoursPerDay = (r.hoursPerBusinessDay != null && r.hoursPerBusinessDay > 0) ? r.hoursPerBusinessDay : 9;
            Decimal businessDays = hours / hoursPerDay;
            
            // Compute SLA due date (only if LeadSource qualifies and Status is in our map
            
            Datetime slaDue = null;
            if(qualifyingSources.contains(leadSource) && stageDays.containsKey(status)){
                Decimal targetDays = stageDays.get(status);
                Long msToAdd = (Long) (targetDays * hoursPerDay * MS_PER_HOUR);
                slaDue = Businesshours.add(bhId, anchor, msToAdd);
            }
            
            // Build Partial update
            toUpdate.add(new Lead(Id = r.recordId, Crt_BusinessDaysSinceUpdate__c = businessDays, Crt_SLA_Due_Date__c = slaDue));
            
            // Fill response
            resp.businessDays = businessDays.setScale(6);
            resp.slaDueDate = slaDue;
            resp.updated = true;
            resp.message = 'OK';
        }
        if(!toUpdate.isEmpty()) update toUpdate;
        return out;
    }
    
    // ---------- helpers ---------------
    //Returns the latest (max) non-null Datetime in the list, or null if all null
    private static Datetime latestDt(List<Datetime> dts){
        Datetime latest = null;
        if(dts != null){
            for(Datetime d : dts){
                if(d != null && (latest == null || d > latest)) latest = d;
            }
        }
        return latest;
    }
    
    private static String resolveField(Schema.SObjectType sType, String preferred, List<String> candidates){
        Map<String, Schema.SObjectField> fmap = sType.getDescribe().fields.getMap();
        
        if(preferred != null && fmap.containsKey(preferred)) return preferred;
        if (candidates != null){
            for(String c : candidates) if(fmap.containsKey(c)) return c;
        }
        return null; //none exists
    } */
}