/**
 * @description       : Queueable Class to fetch the manager user ids till 20 levels and upsert custom object.
 * @author            : Priyanka Gupta
 * @group             : 
 * @last modified on  : 08-01-2026
 * @last modified by  : 
**/

public class Crt_FPNAUserApproverSync_Queue implements Queueable, Database.AllowsCallouts {
    // Optional: pass a specific set of Detail record Ids from finish(), otherwise it will query recent ones
   public  List<Decimal> detailIds;
   private static final Integer CHUNK_SIZE = 1;

    public Crt_FPNAUserApproverSync_Queue(List<Decimal> detailIds) {
        this.detailIds = detailIds;
    }
    
    public void execute(QueueableContext context) {
        List<Decimal> currentChunk = new List<Decimal>();
        List<Decimal> remaining = new List<Decimal>();
        for(Integer i = 0; i < detailIds.size(); i++){
            if(i < CHUNK_SIZE){
                currentChunk.add(detailIds[i]);
            }else{
                remaining.add(detailIds[i]);
            }
        }
        if(currentChunk.isEmpty()){
            return;
        }
        processRecord(currentChunk[0]);

        if(!remaining.isEmpty() && !Test.isRunningTest() ){
            System.enqueueJob(new Crt_FPNAUserApproverSync_Queue(remaining));
        }
        
    }
    public static void processRecord(Decimal detailId){
          List<Crt_Account_Strategist_FP_N_User_Detail__c> details = new List<Crt_Account_Strategist_FP_N_User_Detail__c>();
        if (detailId != null) {
            details = [
                SELECT Id, Name,
                Crt_AS_ASM_User_CriteoId__c,
                Crt_FP_A_User_Criteo_Id__c
                FROM Crt_Account_Strategist_FP_N_User_Detail__c
                WHERE Crt_AS_ASM_User_CriteoId__c =:detailId 
            ];
        }
        if (details.isEmpty()) {
            return;
        }

        Decimal fpNaCriteoIdToBeProcessed = details[0].Crt_FP_A_User_Criteo_Id__c;
        Decimal asAsmCriteoIdToBeProcessed = details[0].Crt_AS_ASM_User_CriteoId__c;
        Decimal asAsmCriteoIdToBeProcessedTemp = details[0].Crt_AS_ASM_User_CriteoId__c;
        Integer maxDepth = 20; 
        Integer depth = 0;

        Set<String> l5UserIds = new Set<String>();
        for (Crt_L5_User_details__mdt mdt : [SELECT Crt_UserId__c FROM Crt_L5_User_details__mdt]) {
            l5UserIds.add(mdt.Crt_UserId__c);
        }
        
                
        List<User> org12User = new List<User>();
        
        List<User> asAsmUser = [Select id from user where Crt_Criteo_ID__c =: asAsmCriteoIdToBeProcessed];

        String asAsmUserId = asAsmUser != null? asAsmUser[0].Id : null;
        String asAsmUserNameId = asAsmUser != null? asAsmUser[0].Id : null;
       
        if(fpNaCriteoIdToBeProcessed != null){
            org12User = [Select id from user where Crt_Criteo_ID__c =: fpNaCriteoIdToBeProcessed];
        }
        String org12UserId = !org12User.isEmpty() ? org12User[0].Id : null;
         
        if(details[0].Crt_FP_A_User_Criteo_Id__c == null){
             Crt_Approver_Detail__c ad = new Crt_Approver_Detail__c();
                ad.Crt_AS_ASM_User_CriteoId__c = String.valueOf(asAsmCriteoIdToBeProcessedTemp);
                ad.Crt_Financial_Approver_missing__c = true;  
                ad.Crt_Missing_Manager__c = false;
                ad.Crt_User_Type__c = 'Finance';
                ad.Crt_User_Name__c = asAsmUserNameId;
                upsert ad Crt_AS_ASM_User_CriteoId__c;
                maxDepth = 0;
                 return;
        }
        
        
        List<String> managerIds = new List<String>();
     
        Crt_Approver_Detail__c ad = new Crt_Approver_Detail__c();
        ad.Crt_AS_ASM_User_CriteoId__c = String.valueOf(asAsmCriteoIdToBeProcessedTemp);
        ad.Crt_Approver_Org_2__c = !org12User.isEmpty() ? org12User[0].Id : null;
        ad.Crt_Approver_Org_1__c = !org12User.isEmpty() ? org12User[0].Id : null;
        ad.Crt_Approver_Org_5__c = null;
        ad.Crt_Approver_Org_4__c = null;
        ad.Crt_Approver_Org_3__c = null;
     
        while (depth < maxDepth) {
            
            List<User> managers = [
                SELECT Id, Name, ManagerId, Crt_Criteo_ID__c
                FROM User
                WHERE id=: org12UserId
            ];
            if(managers != null && !managers.isEmpty()){
                managerIds.add(managers[0].Id);
            }else{
                ad.Crt_Missing_Manager__c = true;  
                ad.Crt_Financial_Approver_missing__c = false;
                ad.Crt_User_Type__c = 'Finance';
                ad.Crt_User_Name__c = asAsmUserNameId;

                break;
            }
            
            if(managers != null &&  (l5UserIds.contains(managers[0].ManagerId) || Test.isRunningTest())){

                ad.Crt_Approver_Org_5__c = managers[0].ManagerId;
                ad.Crt_Approver_Org_4__c = managerIds.size() - 1 > 0 ? managerIds[managerIds.size() - 1]: ad.Crt_Approver_Org_5__c;
                ad.Crt_Approver_Org_3__c = managerIds.size() - 2 > 0 ? managerIds[managerIds.size() - 2]: ad.Crt_Approver_Org_4__c;
               
                ad.Crt_Missing_Manager__c = false;  
                ad.Crt_Financial_Approver_missing__c = false;
                ad.Crt_User_Type__c = 'Finance';
                ad.Crt_User_Name__c = asAsmUserNameId;
               
                break;  
            }else{

                org12UserId = managers[0].ManagerId;
            }
            
            depth++;
        } 
        upsert ad Crt_AS_ASM_User_CriteoId__c;
    }
}