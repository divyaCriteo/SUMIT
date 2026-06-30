/**
 * @description       :  This class is used to populate Crt_Account_Strategist_FP_N_User_Detail__c records
 * @author            : Dipayan Chowdhury(LTIM)
 * @group             : 
 * @Test Class		  : Crt_AS_User_Details_BatchTest
 * @last modified on  : 09-01-2026
 * @last modified by  : Dipayan Chowdhury(LTIM)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   09-01-2026   Dipayan Chowdhury(LTIM)   		Initial Version
**/
public with sharing class Crt_AS_User_Details_Batch implements Database.Batchable<SObject>, Database.Stateful {
	public Database.QueryLocator start(Database.BatchableContext bc) {
         Set<String> profiles = new Set<String>();
         List<Crt_ApproverDetailSettings__c> appDetails = Crt_ApproverDetailSettings__c.getAll().values();
         for(Crt_ApproverDetailSettings__c appObj : appDetails){
             if(appObj.Crt_Commercial_Profiles__c != null){
                 profiles.add(appObj.Crt_Commercial_Profiles__c);
             }
         }
        
        return Database.getQueryLocator([
            SELECT Id, Username, ManagerId 
            FROM User 
            WHERE Profile.Name = :profiles
            AND IsActive = true
        ]);
    }
    public void execute(Database.BatchableContext bc, List<User> scope) {
		List<Crt_Account_Strategist_FP_N_User_Detail__c> usersToInsert= new List<Crt_Account_Strategist_FP_N_User_Detail__c>();
        
        for (User u : scope) {
            Crt_Account_Strategist_FP_N_User_Detail__c aStrategistUser= new Crt_Account_Strategist_FP_N_User_Detail__c();
            aStrategistUser.Crt_UserId__c= String.valueOf(u.Id);
            aStrategistUser.Crt_ManagerId__c= String.valueOf(u.ManagerId);
            aStrategistUser.Name= u.Username;
            aStrategistUser.Crt_Flag__c=true;
            usersToInsert.add(aStrategistUser);
        }

        if (!usersToInsert.isEmpty()) {
            upsert usersToInsert Name;
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.enqueueJob(new Crt_ApproverDetailQueueable());
    }
}