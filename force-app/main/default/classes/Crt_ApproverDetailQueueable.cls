/**
 * @description       :  This class is used to find approver details
 * @author            :  Dipayan Chowdhury(LTIM)
 * @group             : 
 * Test Class         : Crt_ApproverDetailQueueableTest
 * @last modified on  : 09-01-2026
 * @last modified by  : Dipayan Chowdhury(LTIM)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   09-01-2026   Dipayan Chowdhury(LTIM)   		Initial Version
**/
public class Crt_ApproverDetailQueueable implements Queueable {
    private Id currentUserId;
    private List<Id> managerChain;
    private Id strategistRecordId;
    private Id aStrategistUserId;

    public Crt_ApproverDetailQueueable() {
        this.managerChain = new List<Id>();
    }

    public Crt_ApproverDetailQueueable(Id strategistRecordId, Id currentUserId, List<Id> managerChain) {
        this.strategistRecordId = strategistRecordId;
        this.currentUserId = currentUserId;
        this.managerChain = managerChain;
    }
    
    public void execute(QueueableContext context) {
        if (strategistRecordId == null) {
            List<Crt_Account_Strategist_FP_N_User_Detail__c> records = [
                SELECT Id, Crt_UserId__c, Crt_Flag__c 
                FROM Crt_Account_Strategist_FP_N_User_Detail__c 
                WHERE Crt_Flag__c = true 
                ORDER BY CreatedDate DESC 
                LIMIT 1
            ];
            
            if (records.isEmpty()) return;
            strategistRecordId = records[0].Id;
            currentUserId = records[0].Crt_UserId__c;
            aStrategistUserId=records[0].Crt_UserId__c;
        }
        
        
        Set<String> l5UserIds = new Set<String>();
        for (Crt_L5_User_details__mdt mdt : [SELECT Crt_UserId__c FROM Crt_L5_User_details__mdt]) {
            l5UserIds.add(mdt.Crt_UserId__c);
        }
        
        Integer stepsInThisJob = 0;
        Boolean l5Found = false;
        Id foundL5Id = null;
        
        while (stepsInThisJob < 30) {
            User u = [SELECT Id, ManagerId FROM User WHERE Id = :currentUserId LIMIT 1];
            stepsInThisJob++;
            if (u.ManagerId == null){
                Crt_Approver_Detail__c app = new Crt_Approver_Detail__c();
                List<Crt_Approver_Detail__c> existingRecord=[SELECT Id, Crt_User_Name__c FROM Crt_Approver_Detail__c WHERE Crt_User_Type__c='Commercial' AND Crt_User_Name__c=:aStrategistUserId LIMIT 1];
                if(!existingRecord.isEmpty()){
                    app.Id=existingRecord[0].Id;
                }
                app.Crt_User_Name__c = aStrategistUserId;
                app.Crt_Missing_Manager__c = true;
                app.Crt_Approver_Org_1__c = null;
                app.Crt_Approver_Org_2__c = null;
                app.Crt_Approver_Org_3__c = null;
                app.Crt_Approver_Org_4__c = null;
                app.Crt_Approver_Org_5__c = null;
                app.Crt_User_Type__c = 'Commercial';
                upsert app;
                
                break;
            } 

            if (l5UserIds.contains(u.ManagerId)) {
                foundL5Id = u.ManagerId;
                l5Found = true;
                break; 
            } else {
                managerChain.add(u.ManagerId);
                currentUserId = u.ManagerId;
            }
        }
        
        // 4. Handle Results
        if (l5Found) {
            finalizeProcess(foundL5Id);
            if(!Test.isRunningTest()){
            	System.enqueueJob(new Crt_ApproverDetailQueueable());
        	}
        } else if (stepsInThisJob >= 30) {
            System.enqueueJob(new Crt_ApproverDetailQueueable(strategistRecordId, currentUserId, managerChain));
        } else {
            updateStrategistFlag(false); 
            if(!Test.isRunningTest()){
                System.enqueueJob(new Crt_ApproverDetailQueueable());
            }
        }
    }
    
    private void finalizeProcess(Id l5Id) {
    Integer size = managerChain.size();
    
    Crt_Approver_Detail__c app = new Crt_Approver_Detail__c();
    List<Crt_Approver_Detail__c> existingRecord = [
        SELECT Id, Crt_User_Name__c 
        FROM Crt_Approver_Detail__c 
        WHERE Crt_User_Type__c = 'Commercial' AND Crt_User_Name__c = :aStrategistUserId 
        LIMIT 1
    ];
    if (!existingRecord.isEmpty()) {
        app.Id = existingRecord[0].Id;
    }
    app.Crt_User_Name__c = aStrategistUserId;
    app.Crt_Missing_Manager__c = (l5Id == null);
    app.Crt_Approver_Org_1__c = (size >= 1) ? managerChain[0] : l5Id;
    app.Crt_Approver_Org_2__c = (size >= 2) ? managerChain[1] : l5Id;
    app.Crt_Approver_Org_3__c = (size >= 3) ? managerChain[2] : l5Id;
    app.Crt_Approver_Org_4__c = (size >= 4) ? managerChain[3] : l5Id;
    app.Crt_User_Type__c = 'Commercial';
    app.Crt_Approver_Org_5__c = l5Id;
    Database.UpsertResult sr = Database.upsert(app, false);
    if (sr.isSuccess()) {
        Id upsertedId = sr.getId();
    }
    updateStrategistFlag(false);
}
    
    private void updateStrategistFlag(Boolean val) {
        update new Crt_Account_Strategist_FP_N_User_Detail__c(Id = strategistRecordId, Crt_Flag__c = val);
    }
}