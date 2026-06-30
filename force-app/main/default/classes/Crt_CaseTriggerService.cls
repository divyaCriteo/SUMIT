/**
* @description       : This class is used to populate the approver details on Case
* @author            : Priyanka Gupta
* @group             : 
* @last modified on  : 22-01-2026
**/
public  class Crt_CaseTriggerService {
    
    private static final String CONTRACT_TERM_NAME = 'Billing Currency';

    public static void populateApproverDetails(List<Case> newList, Map<Id,Case> newMap, Map<Id,Case> oldMap){
        List<String> caseCategory = new List<String>{'Request a credit note', 'Request a compensation', 'Request a free advertising (unbillable campaign)'};
        List<Case> casesToProcess = new List<Case>();
        List<String> casesIdsToProcess = new List<String>();
        if(newMap == null || newMap.isEmpty()){
            for(Case objCase : newList){
                if(caseCategory.contains(objCase.Category__c) && objCase.Crt_Requested_Amount_USD__c != null && objCase.AccountId != null){
                    casesToProcess.add(objCase);
                    casesIdsToProcess.add(objCase.Id);
                }
            }
        }else{
            for(Case objCase : newMap.values() ){
                if(caseCategory.contains(objCase.Category__c) && (
                (objCase.AccountId != oldMap.get(objCase.Id).AccountId) || (objCase.Crt_Requested_Amount_USD__c   != oldMap.get(objCase.Id).Crt_Requested_Amount_USD__c) || (objCase.Category__c   != oldMap.get(objCase.Id).Category__c))){
                    casesToProcess.add(objCase);
                    casesIdsToProcess.add(objCase.Id);
                }else if(!caseCategory.contains(objCase.Category__c)){
                    objCase.Crt_Commercial_Approver__c = null;
                    objCase.Crt_Financial_Approver__c = null;                
                }
            }
        }
        
        Map<String, String> asTeamMemberUserMap = new Map<String, String>();
        Map<String, String> asmTeamMemberUserMap = new Map<String, String>();
        Map<String, List<Crt_Approver_Detail__c>> userApproverDetailsMap = new Map<String, List<Crt_Approver_Detail__c>>();
        Map<String, Crt_Approver_Amount_Range_Org__mdt> caseMdtMap = new  Map<String, Crt_Approver_Amount_Range_Org__mdt>();
        if(!casesToProcess.isEmpty()){
            List<String> accountIds = new List<String>();
            for(Case objCase : casesToProcess){
                accountIds.add(objCase.AccountId);
            }
            //start of SF1-30217 
            //List<String> profiles = new List<String>{'Criteo Account Strategist', 'Criteo Account Strategist Manager'};
            Map<String, Crt_ApproverDetailSettings__c> adMap = Crt_ApproverDetailSettings__c.getAll();
            Set<String> profiles = new Set<String>();
             for(String key : adMap.keyset()){
        if(key != null && Crt_ApproverDetailSettings__c.getValues(key) != null && Crt_ApproverDetailSettings__c.getValues(key).Crt_Finance_Profiles__c != null){
            profiles.add(Crt_ApproverDetailSettings__c.getValues(key).Crt_Finance_Profiles__c);
        }
    }
            if (Test.isRunningTest()) {
                  profiles = new Set<String>{'Criteo Account Strategist', 'Criteo Account Strategist Manager'};
            }
            
             
            //end of SF1-30217
            List<AccountTeamMember> AccountTeamMemberList = [SELECT Id, createdDate, accountid, UserId, user.profile.name 
                from AccountTeamMember 
                where accountid in: accountIds and user.profile.name in: profiles  Order by createdDate DESC];
            if(!AccountTeamMemberList.isEmpty()){
                for(AccountTeamMember objAccountTeamMember : AccountTeamMemberList){
                    if(objAccountTeamMember.user.profile.name == 'Criteo Account Strategist'){
                        if(!asTeamMemberUserMap.containsKey(objAccountTeamMember.accountid)){
                                asTeamMemberUserMap.put(objAccountTeamMember.accountid, objAccountTeamMember.UserId);
                        }else{
                            continue;
                        }
                    }else{
                        if(!asmTeamMemberUserMap.containsKey(objAccountTeamMember.accountid)){
                                asmTeamMemberUserMap.put(objAccountTeamMember.accountid, objAccountTeamMember.UserId);
                        }else{
                            continue;
                        }
                    }
                    
                }
            }
            Set<String> allUserIds = new Set<String>();
            allUserIds.addAll(asTeamMemberUserMap.values());
            allUserIds.addAll(asmTeamMemberUserMap.values());
            if(!allUserIds.isEmpty()){
                List<Crt_Approver_Detail__c> approverDetails = [Select id, Crt_User_Name__c, Crt_Approver_Org_1__c,Crt_Approver_Org_2__c, Crt_Approver_Org_3__c,
                        Crt_Approver_Org_4__c, Crt_Approver_Org_5__c, Crt_User_Type__c from Crt_Approver_Detail__c 
                        where Crt_User_Name__c In: allUserIds];
                if(approverDetails != null && !approverDetails.isEmpty()){
                    for(Crt_Approver_Detail__c objApproverDetail : approverDetails){
                        if(userApproverDetailsMap.containsKey(objApproverDetail.Crt_User_Name__c)){
                            userApproverDetailsMap.get(objApproverDetail.Crt_User_Name__c).add(objApproverDetail);
                        }else{
                            userApproverDetailsMap.put(objApproverDetail.Crt_User_Name__c, new List<Crt_Approver_Detail__c>{objApproverDetail});
                        } 
                    }
                }
            }

            List<Crt_Approver_Amount_Range_Org__mdt> approverRangeMdt = [select id, DeveloperName,  Crt_Minimum_Amount__c,Crt_Maximum_Amount__c,Crt_Org_Label__c from Crt_Approver_Amount_Range_Org__mdt ];
            for(Case objCase : casesToProcess){
                for(Crt_Approver_Amount_Range_Org__mdt mdt: approverRangeMdt){
                    if(objCase.Crt_Requested_Amount_USD__c >= mdt.Crt_Minimum_Amount__c && objCase.Crt_Requested_Amount_USD__c < mdt.Crt_Maximum_Amount__c){
                        caseMdtMap.put(objCase.Id, mdt);
                    }
                }
            }   
        }
        
        if(!casesToProcess.isEmpty()){
            for(Case objCase : newList){
                objCase.Crt_Commercial_Approver__c = null;
                objCase.Crt_Financial_Approver__c = null;
                String asAsmUserId;
                if(casesIdsToProcess.contains(objCase.Id) && asTeamMemberUserMap != null && !asTeamMemberUserMap.isEmpty() && asTeamMemberUserMap.get(objCase.AccountId) != null){
                    asAsmUserId = asTeamMemberUserMap.get(objCase.AccountId);
                    
                }else if(casesIdsToProcess.contains(objCase.Id) && asmTeamMemberUserMap != null && !asmTeamMemberUserMap.isEmpty() && asmTeamMemberUserMap.get(objCase.AccountId) != null){
                     asAsmUserId = asmTeamMemberUserMap.get(objCase.AccountId);
                }
                if(userApproverDetailsMap != null && !userApproverDetailsMap.isEmpty() && userApproverDetailsMap.get(asAsmUserId) != null){
                       List<Crt_Approver_Detail__c> appdetails =  userApproverDetailsMap.get(asAsmUserId);
                       String orgLevel = caseMdtMap.get(objCase.Id)?.Crt_Org_Label__c;
                       Crt_Approver_Detail__c CommercialApprover;
                       Crt_Approver_Detail__c FinanceApprover;
                       for(Crt_Approver_Detail__c objApproverDetail : appdetails){
                           if(objApproverDetail.Crt_User_Type__c == 'Commercial'){
                                CommercialApprover = objApproverDetail;
                           }else if(objApproverDetail.Crt_User_Type__c == 'Finance'){
                                FinanceApprover = objApproverDetail;
                           }
                       }
                      
                       if(orgLevel == 'Approver Org 1'){
                           objCase.Crt_Commercial_Approver__c = CommercialApprover != null ? CommercialApprover.Crt_Approver_Org_1__c: null;
                           objCase.Crt_Financial_Approver__c = FinanceApprover != null ? FinanceApprover.Crt_Approver_Org_1__c: null;
                       }else if(orgLevel == 'Approver Org 2'){
                            objCase.Crt_Commercial_Approver__c = CommercialApprover != null ? CommercialApprover.Crt_Approver_Org_2__c: null;
                           objCase.Crt_Financial_Approver__c = FinanceApprover != null ? FinanceApprover.Crt_Approver_Org_2__c: null;
                       }else if(orgLevel == 'Approver Org 3'){
                            objCase.Crt_Commercial_Approver__c = CommercialApprover != null ? CommercialApprover.Crt_Approver_Org_3__c: null;
                           objCase.Crt_Financial_Approver__c = FinanceApprover != null ? FinanceApprover.Crt_Approver_Org_3__c: null;
                       }else if(orgLevel == 'Approver Org 4'){
                            objCase.Crt_Commercial_Approver__c = CommercialApprover != null ? CommercialApprover.Crt_Approver_Org_4__c: null;
                           objCase.Crt_Financial_Approver__c = FinanceApprover != null ? FinanceApprover.Crt_Approver_Org_4__c: null;
                       }else if(orgLevel == 'Approver Org 5'){
                            objCase.Crt_Commercial_Approver__c = CommercialApprover != null ? CommercialApprover.Crt_Approver_Org_5__c: null;
                           objCase.Crt_Financial_Approver__c = FinanceApprover != null ? FinanceApprover.Crt_Approver_Org_5__c: null;
                       }
                    }
            }
        }
        
    }

    /**
     * @description Populates the Bill_Currency field on Case records by querying associated contract terms
     * @param newList - List of new Case records being inserted/updated
     * @param newMap - Map of Case records (null in before triggers)
     * @param oldMap - Map of old Case records (null in before insert)
     */
    public static void populateBillCurrency(List<Case> newList, Map<Id,Case> newMap, Map<Id,Case> oldMap){
        // Extract all unique contract version IDs from the cases being processed
        Set<Id> contractVersionIds = new Set<Id>();
        for(Case caseRecord : newList){
            if(caseRecord.Crt_Current_Contract_Version__c != null){
                contractVersionIds.add(caseRecord.Crt_Current_Contract_Version__c);
            }
        }
        
        if(contractVersionIds.isEmpty()) return;
        
        // Query contract terms for the extracted contract versions
        Map<Id, vlocity_cmt__ContractTerm__c> contractTermMap = new Map<Id, vlocity_cmt__ContractTerm__c>();
        List<vlocity_cmt__ContractTerm__c> contractTerms = [
            SELECT vlocity_cmt__ContractVersionId__c, Crt_Contract_Term_Value__c 
            FROM vlocity_cmt__ContractTerm__c 
            WHERE vlocity_cmt__ContractVersionId__c IN :contractVersionIds 
            AND Name = :CONTRACT_TERM_NAME
        ];
        // Create a map of contract terms by their contract version ID
        for(vlocity_cmt__ContractTerm__c contractTerm : contractTerms){
            contractTermMap.put(contractTerm.vlocity_cmt__ContractVersionId__c, contractTerm);
        }
        // Populate the Bill_Currency field on Case records using the contract term data
        for(Case caseRecord : newList){
            if(caseRecord.Crt_Current_Contract_Version__c != null && 
               contractTermMap.containsKey(caseRecord.Crt_Current_Contract_Version__c)){
                caseRecord.Crt_Bill_Currency__c = contractTermMap.get(caseRecord.Crt_Current_Contract_Version__c).Crt_Contract_Term_Value__c;
            }
        }
    }
}