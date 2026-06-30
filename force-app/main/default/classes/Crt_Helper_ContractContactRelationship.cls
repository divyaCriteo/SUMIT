/**
* @File Name : Crt_Helper_ContractContactRelationship.cls
* @Description : This class is used to as helper 
* @Author :      Kalyani Vairagade (LTIM)
* @Last Modified By :
* @Last Modified On : August 6, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | August 6, 2025 | Kalyani Vairagade  | Initial Version
**/

public inherited sharing class Crt_Helper_ContractContactRelationship {


	/**
    * @description : Determine contract version records that need update based on new vs old
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-18616
    * @param       : newList - new Crt_Contract_Contact_Relationship__c records, oldMap - Old versions of the same records
    * @return      : Set<Id> contract version ids
    */
    public static Set<Id> getEligibleContractVersionIds( List<Crt_Contract_Contact_Relationship__c> newList,Map<Id, Crt_Contract_Contact_Relationship__c> oldMap) {
        Set<Id> contractVerIdsToUpdate = new Set<Id>();
        
        for (Crt_Contract_Contact_Relationship__c newRec : newList) {
            Crt_Contract_Contact_Relationship__c oldRec = oldMap.get(newRec.Id);
            Boolean isNew = oldRec == null;
            Boolean isChanged = oldRec != null && (newRec.Crt_Contract_OA_Type__c != oldRec.Crt_Contract_OA_Type__c ||newRec.Crt_Contact_Role__c != oldRec.Crt_Contact_Role__c);
            
            if (isNew || isChanged) {
                contractVerIdsToUpdate.add(newRec.Crt_Contract_Version__c);
            }
        }
        
        return contractVerIdsToUpdate;
    }

       /**
    * @description : wrapper class to hold contract version and its related records
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-18616
    */
    public class ContractVersionWrapper {
        public Set<Id> dealWithoutAgency = new Set<Id>();
        public Set<Id> dealWithAgency = new Set<Id>();
        public Map<Id, vlocity_cmt__ContractVersion__c> contractVersionMap = new Map<Id, vlocity_cmt__ContractVersion__c>();
    }

    /**
    * @description : Determine contract version records that need update based on new vs old
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-18616
    * @param       : contractVersionIdsToUpdate - contract version Ids to update , objWrapper - Contract Version Wrapper record
    * @return      : Set<Id> contract version ids
    */
    
    public static List<vlocity_cmt__ContractVersion__c> buildContractVersionToUpdate(Set<Id> contractVersionIdsToUpdate,ContractVersionWrapper objWrapper) {
        List<vlocity_cmt__ContractVersion__c> contractVersionToUpdate = new List<vlocity_cmt__ContractVersion__c>();
        
        for (Id versionId : contractVersionIdsToUpdate) {
            vlocity_cmt__ContractVersion__c existingVersion = objWrapper.contractVersionMap.get(versionId);
            if (existingVersion == null){
                continue;
            }
            
            Boolean newWithoutAgency = objWrapper.dealWithoutAgency.contains(versionId);
            Boolean newWithAgency = objWrapper.dealWithAgency.contains(versionId);
            
            Boolean currentWithoutAgency = existingVersion.Crt_IsDirectDealWithoutAgency__c;
            Boolean currentWithAgency = existingVersion.Crt_IsDirectDealWithAgency__c;
            
            Boolean needsUpdate = false;
            vlocity_cmt__ContractVersion__c versionUpdate = new vlocity_cmt__ContractVersion__c(Id = versionId);
            
            if (currentWithoutAgency != newWithoutAgency) {
                versionUpdate.Crt_IsDirectDealWithoutAgency__c = newWithoutAgency;
                needsUpdate = true;
            }
            
            if (currentWithAgency != newWithAgency) {
                versionUpdate.Crt_IsDirectDealWithAgency__c = newWithAgency;
                needsUpdate = true;
            }
            
            if (needsUpdate) {
                contractVersionToUpdate.add(versionUpdate);
            }
        }
        return contractVersionToUpdate;
    }

	 /**
    * @description : check if contact or contract version changed or is not null on the contract contact relationship
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-23240
    * @param       : rec - new Crt_Contract_Contact_Relationship__c, oldMap - Old versions of the same records
    * @return      : void
    */
    public static Boolean hasContactOrConVersionChanged(Crt_Contract_Contact_Relationship__c rec,Map<Id, Crt_Contract_Contact_Relationship__c> oldMap) {
        if (rec.Crt_Contact__c == null || rec.Crt_Contract_Version__c == null) {return false;}

        if (oldMap == null || !oldMap.containsKey(rec.Id)){ return true;}
        Crt_Contract_Contact_Relationship__c oldRec = oldMap.get(rec.Id);
        return oldRec == null ||
                oldRec.Crt_Contact__c != rec.Crt_Contact__c ||
                oldRec.Crt_Contract_Version__c != rec.Crt_Contract_Version__c;
    }

	
	/**
    * @description : fetch existing contract contact relationship records based on contact and contract version ids
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-23240
    * @param       : contactIds - set of contact Ids, contractVersionIds - set of contract versions id
    * @return      : Set of existings records
    */
    public static Set<String> fetchExistingRecords(Set<Id> contactIds, Set<Id> contractVersionIds) {
        Set<String> existingRecords = new Set<String>();

        for (Crt_Contract_Contact_Relationship__c rec : [
                                                            SELECT Id, Crt_Contact__c, Crt_Contract_Version__c, Crt_Contract_OA_Type__c
                                                            FROM Crt_Contract_Contact_Relationship__c
                                                            WHERE Crt_Contact__c IN :contactIds
                                                            AND Crt_Contract_Version__c IN :contractVersionIds
                                                            WITH SYSTEM_MODE
        ]) {
            existingRecords.add(rec.Crt_Contract_Version__c + '-' + rec.Crt_Contact__c + '-' + rec.Crt_Contract_OA_Type__c);
        }

        return existingRecords;
    }

    /**
    * @description : Determine contract version ids based on contact type for new vs old record
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-23241
    * @param       : newList - new Crt_Contract_Contact_Relationship__c records, oldMap - Old versions of the same records
    * @return      : Set<Id> contract version ids
    */
    public static Set<Id> collectAgencyContactTypeContactVersionIds(List<Crt_Contract_Contact_Relationship__c> newList,Map<Id, Crt_Contract_Contact_Relationship__c> oldMap) {
         Set<Id> contractVerIds = new Set<Id>();
      
        // Collect contract version Ids from newlist
        for (Crt_Contract_Contact_Relationship__c newRec : newList) {
            if(newRec.Crt_Contract_Version__c!=null && newRec.Crt_Contract_OA_Type__c == Crt_ContractContactRelationship_Service.CONTRACT_TYPE_AGENCY){

                Crt_Contract_Contact_Relationship__c oldRec = oldMap.get(newRec.Id);
                Boolean isNew = oldRec == null;
                Boolean isChanged = oldRec != null && (newRec.Crt_Contract_OA_Type__c != oldRec.Crt_Contract_OA_Type__c);

                if (isNew || isChanged) {
                    contractVerIds.add(newRec.Crt_Contract_Version__c);
                }

            }
        }
        return contractVerIds;
    }


    /**
    * @description : fetch and build a Set of Contract Versions where Crt_Contracted_Agency__c is not NULL
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-23241
    * @param       : contactIds - set of contact Ids, contractVersionIds - set of contract versions id
    * @return      : Map of contractVersionWithNullAgency
    */
    public static Map<Id,vlocity_cmt__ContractVersion__c> getContractVersionsWithoutAgency(Set<Id> contractVerIds) {
       //Query and build a Set of Contract Versions where Crt_Contracted_Agency__c is not NULL
        Map<Id,vlocity_cmt__ContractVersion__c> contractVersionWithNullAgency = new Map<Id,vlocity_cmt__ContractVersion__c>();
        for (vlocity_cmt__ContractVersion__c contractVersion  : [Select Id,
                                                                        CRT_QuoteId__c,
                                                                        CRT_QuoteId__r.Crt_Contracted_Agency__c,
                                                                        RecordTypeId
                                                                        FROM vlocity_cmt__ContractVersion__c 
                                                                        WHERE Id in : contractVerIds
                                                                        WITH SYSTEM_MODE]){

            Boolean isContactedAgencyBlank = contractVersion.CRT_QuoteId__c != null && contractVersion.CRT_QuoteId__r.Crt_Contracted_Agency__c == null ;                                                     
            if(!contractVersionWithNullAgency.containsKey(contractVersion.Id) && isContactedAgencyBlank){
                contractVersionWithNullAgency.put(contractVersion.Id,contractVersion);
            }
        }
        return contractVersionWithNullAgency;
    }
       
 
    
}