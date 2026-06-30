public with sharing class UpdateATMRecordsSchedulable implements Schedulable {

    public void execute(SchedulableContext sc) {

        // Create list to hold all update records
        List<Crt_Account_Team_Membership__c> updates = new List<Crt_Account_Team_Membership__c>();

        // Record 1
        updates.add(new Crt_Account_Team_Membership__c(
            Id = 'a8yAU000000r2jdYAA',
            Crt_IsActive__c = false
        ));

        // Record 2
        updates.add(new Crt_Account_Team_Membership__c(
            Id = 'a8yAU000000r2q5YAA',
            Crt_IsActive__c = true
        ));

        // Record 3
        updates.add(new Crt_Account_Team_Membership__c(
            Id = 'a8yAU000000r2oTYAQ',
            Crt_IsActive__c = true
        ));

        // Record 4
        updates.add(new Crt_Account_Team_Membership__c(
            Id = 'a8yAU000000r2tJYAQ',
            Crt_IsActive__c = true
        ));

        // Record 5
        updates.add(new Crt_Account_Team_Membership__c(
            Id = 'a8yAU000000r2lFYAQ',
            Crt_IsActive__c = false
        ));

        // Single all‑or‑none DML — all update together
        Database.update(updates, false);
    }
}