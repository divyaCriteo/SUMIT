public inherited sharing class Crt_Contract_Service {
    public static void checkActiveContracts(List<Contract> contractList, Map<Id, Contract> oldMap){
        Set<Id> accountIds = new Set<Id>();
        
        if(contractList == null) return;
        
        for(Contract con : contractList){
            if(con.AccountId != null){
                accountIds.add(con.AccountId);
            }
            //Check oldMap to handle Reparenting (moving conract from one Account to another)
            if(oldMap != null && oldMap.containsKey(con.Id)){
                Id oldAccountId = oldMap.get(con.Id).AccountId;
                if(oldAccountId != null && oldAccountId != con.AccountId){
                    accountIds.add(oldAccountId);
                }
            }
        }
        if(accountIds.isEmpty()) return;
            List<Account> accountsToUpdate = new List<Account>();
            
            //Query the parent Accounts and check for any active contracts using a subquery
            for(Account acc : [Select Id, CRT_Multipayor__c, 
                               (Select Id From Contracts Where Status = 'Activated' LIMIT 2)
                               From Account Where Id IN : accountIds]){
                                   
                                   Boolean hasMultiActiveContract = acc.Contracts.size() > 1;
                                   
                                   if(acc.CRT_Multipayor__c != hasMultiActiveContract){
                                       acc.CRT_Multipayor__c = hasMultiActiveContract;
                                       accountsToUpdate.add(acc);
                                   }
                               }
            if(!accountsToUpdate.isEmpty()){
                update accountsToUpdate;
            }
        }
    }