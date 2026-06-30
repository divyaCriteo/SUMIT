global class DeleteAllContactsBatch implements Database.Batchable<SObject> {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator('SELECT Id, recordtype.developername FROM account where Crt_SourceMigrationID__c != null');
        //return Database.getQueryLocator('SELECT Id FROM Crt_Account_Team_Membership__c where Crt_Account__r.Crt_SourceMigrationID__c != null');
        
        
        
    }
    
    global void execute(Database.BatchableContext BC, List<SObject> scope) {
       delete scope;
    }
    
    global void finish(Database.BatchableContext BC) {

    }
}