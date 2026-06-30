/**
 * @description       : Class for handling change campaign management
 * @author            : Dipayan Chowdhury(LTIM)
 * @group             : 
 * Test Class         : Crt_UpdateManagingAgency_Test
 * @last modified on  : 08-08-2025
 * @last modified by  : Dipayan Chowdhury(LTIM)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   08-08-2025   Dipayan Chowdhury(LTIM)   		Initial Version
**/
global without sharing class Crt_UpdateManagingAgencyRelationship implements vlocity_cmt.VlocityOpenInterface,System.Callable{
    public static final String NODE_INPUT                               = 'input';
    public static final String NODE_OUTPUT                              = 'output';
    public static final String NODE_OPTIONS                             = 'options';
    public static final String METHOD_UPDATE_MANAGING_AGENCY            = 'getAccountDetails';
    public Object call(String action, Map<String,Object> args) {        
        Map<String,Object> inputMap = (Map<String,Object>)args.get(NODE_INPUT);
        Map<String,Object> outMap = (Map<String,Object>)args.get(NODE_OUTPUT);
        Map<String,Object> options = (Map<String,Object>)args.get(NODE_OPTIONS);
        return invokeMethod(action, inputMap, outMap, options); 
    }

    Public Boolean invokeMethod(String methodName, Map<String,Object> input, Map<String,Object> outMap, Map<String,Object> options) {
        if (methodName.equals('getAccountDetails')) {
            getAccountDetails(input, outMap);
            return true;
        }
        return false;
    }
	/*
    * @description       : Called from integration procedure to update Crt_Managed_Agency__c fields and create/update Account Relationships
    * @author            : Dipayan(LTIM)
    * Jira Number        : SF1-156
    */
    public void getAccountDetails(Map<String,Object> input, Map<String,Object> outMap) {
        String accId = String.valueOf(input.get('accId'));
        String accountType=String.valueOf(input.get('AccountType'));
        List<String> selectedAccountIds = (List<String>)input.get('selectedAccountIds ');
        String effectiveStartDateString=String.valueOf(input.get('EffectiveStartDate'));
        Date effectiveStartDate=Date.valueOf(effectiveStartDateString);
        List<Account> accountListToUpdate=new List<Account>();
        List<Crt_Account_Relationship__c> accRelToUpdate=new List<Crt_Account_Relationship__c>();
        List<Crt_Account_Relationship__c> accRelToInsert=new List<Crt_Account_Relationship__c>();
        Set<String> managedAgencySelected= new Set<String>();
        List<Account> accList=[SELECT Id, Name,Crt_Managed_Agency__c FROM Account WHERE Id IN:selectedAccountIds];
        Set<String> managedAgencyId=new Set<String>();
        for(Account acc:[SELECT Crt_Managed_Agency__c FROM Account WHERE Id NOT IN:selectedAccountIds AND parentId=:accId AND RecordType.DeveloperName IN ('Crt_RT_Account_Indirect_Service_Account','Crt_RT_Account_Direct_Service_Account')]){
                managedAgencyId.add(acc.Crt_Managed_Agency__c);
        }
        for(Account acc: accList){
            managedAgencySelected.add(acc.Crt_Managed_Agency__c);
        }
        List<Crt_Account_Relationship__c> accRelList=[SELECT Crt_From_Account__c, Crt_To_Account__c,Crt_End_Date__c FROM Crt_Account_Relationship__c WHERE Crt_From_Account__c=:accId AND Crt_To_Account__c IN:managedAgencySelected AND Crt_Relation_Type__c='Managed by' AND Crt_Relation_Status__c!='Terminated'];
        if(accountType=='Direct'){
            for(Account acc: accList){
                if(acc.Crt_Managed_Agency__c!=null){
                    acc.Crt_Managed_Agency__c=null;
                    accountListToUpdate.add(acc);
                }
            }
            for(Crt_Account_Relationship__c aR:accRelList){
                if(!managedAgencyId.contains(aR.Crt_To_Account__c)){
                    aR.Crt_End_Date__c=effectiveStartDate;
                    accRelToUpdate.add(aR);
                }else{
                    continue;
                }
            }
        }
        if(accountType=='ManagingAgency'){
            String newManagingAgencyId=String.valueOf(input.get('ManagingAgencyId'));
            List<Crt_Account_Relationship__c> existingRelations=[SELECT Id, Crt_To_Account__c,Crt_Start_Date__c,Crt_End_Date__c FROM Crt_Account_Relationship__c WHERE Crt_To_Account__c=:newManagingAgencyId AND Crt_From_Account__c=:accId AND Crt_Relation_Type__c='Managed by' AND Crt_Relation_Status__c!='Terminated'];
            for(Account acc: accList){
                acc.Crt_Managed_Agency__c=newManagingAgencyId;
                accountListToUpdate.add(acc);
            }
            for(Crt_Account_Relationship__c aR:accRelList){
                if(!managedAgencyId.contains(aR.Crt_To_Account__c)){
                    aR.Crt_End_Date__c=effectiveStartDate;
                    accRelToUpdate.add(aR);
                }else{
                    continue;
                }
            }
            if(existingRelations.isEmpty()){
                Crt_Account_Relationship__c newRelation=new Crt_Account_Relationship__c();
                newRelation.Crt_From_Account__c=accId;
                newRelation.Crt_To_Account__c=newManagingAgencyId;
                newRelation.Crt_Relation_Type__c='Managed by';
                newRelation.Crt_Start_Date__c=effectiveStartDate;
                accRelToInsert.add(newRelation);
            }
        }
        if(!accRelToUpdate.isEmpty()){
            update accRelToUpdate;
        }
        if(!accountListToUpdate.isEmpty()){
            update accountListToUpdate;
        }
        if(!accRelToInsert.isEmpty()){
            insert accRelToInsert;
        }
    }
    /*
    * @description       : Return all managing agency service accounts
    * @author            : Dipayan(LTIM)
    * Jira Number        : SF1-156
    */
    @AuraEnabled(cacheable=true)
    public static List<Account> getManagingAgencyAccounts(String accId) {
        return [
            SELECT Id, Name,
                   Crt_Platform__c,
                   Crt_Client_Type__c,
                   Crt_Country__c,
                   CurrencyIsoCode,
                   Crt_Managed_Agency__c,
            	   Crt_Managed_Agency__r.Name
            FROM Account
            WHERE RecordType.DeveloperName IN ('Crt_RT_Account_Indirect_Service_Account','Crt_RT_Account_Direct_Service_Account')
            AND ParentId=:accId
        ];
    }
}