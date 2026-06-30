public class Crt_Lead_SLA_Scheduled_Update implements Schedulable {
    public void execute(SchedulableContext sc) {
        Datetime now = Datetime.now();
        Datetime now_1 = now.addDays(1);

        List<Lead> leadsToUpdate = new List<Lead>();

        // First batch: Marketing Qualified or Sales Qualified Lead where due date passed
        List<Lead> leadsBatch1 = [
            SELECT Id, Status, Crt_SLA_Due_Date__c, Crt_SLA_Exceeded__c, Crt_Awaiting_final_Client_Information__c, LeadSource
            FROM Lead
            WHERE Crt_SLA_Due_Date__c != null
            AND Crt_Awaiting_final_Client_Information__c = false
            AND LeadSource IN ('Inbound Lead','Outbound Lead')
            AND Status IN ('Marketing Qualified','Sales Qualified Lead')
            AND Crt_SLA_Due_Date__c <= :now
        ];

        // Second batch: Lead Assessment where due date is before tomorrow
        List<Lead> leadsBatch2 = [
            SELECT Id, Status, Crt_SLA_Due_Date__c, Crt_SLA_Exceeded__c, Crt_Awaiting_final_Client_Information__c, LeadSource
            FROM Lead
            WHERE Crt_SLA_Due_Date__c != null
            AND Crt_Awaiting_final_Client_Information__c = false
            AND LeadSource IN ('Inbound Lead','Outbound Lead')
            AND Status = 'Lead Assessment'
            AND Crt_SLA_Due_Date__c < :now_1
        ];

        leadsToUpdate.addAll(leadsBatch1);
        leadsToUpdate.addAll(leadsBatch2);

        List<Lead> updates = new List<Lead>();

        for (Lead lead : leadsToUpdate) {
            String stEligible = '';
            if (lead.Status == 'Marketing Qualified' || lead.Status == 'Lead Assessment' || lead.Status == 'Sales Qualified Lead') {
                stEligible = lead.Status;
            }

            if (String.isNotBlank(stEligible)) {
                String varSLAExceededText = lead.Crt_SLA_Exceeded__c != null ? lead.Crt_SLA_Exceeded__c : '';
                String needle = ';' + stEligible + ';';
                String normExisting = ';' + varSLAExceededText + ';';
                Boolean notDuplicate = !normExisting.contains(needle);

                if (notDuplicate) {
                    String newValue = String.isBlank(varSLAExceededText) ? stEligible : varSLAExceededText + ';' + stEligible;
                    lead.Crt_SLA_Exceeded__c = newValue;
                    updates.add(lead);
                }
            }
        }

        if (!updates.isEmpty()) {
            update updates;
        }
    }
}