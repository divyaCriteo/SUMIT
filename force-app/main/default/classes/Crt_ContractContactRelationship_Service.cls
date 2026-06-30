/**
* @File Name : Crt_ContractContactRelationship_Handler.cls
* @Description : This class is used to call service layer of Contract Contact Relationship Trigger
* @Author :   Kalyani Vairagade (LTIM)
* @Last Modified By : Kalyani Vairagade (LTIM)
* @Last Modified On : August 6, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | July 28, 2025 | Kalyani Vairagade  | Initial Version method updateTechicalFieldsOnContractVersion SF1-18616
* 1.0 | August 5, 2025 | Kalyani Vairagade  | Created method verifyDuplicateContractContactRelationship as part of SF1-23240
* 1.0 | August 6, 2025 | Kalyani Vairagade  | Created method populateContactTypeOnContractContactRel as part of SF1-23241
* 1.1 | January 8, 2025 | Kalyani Vairagade  | Updated the method updateTechicalFieldsOnContractVersion as part of SF1-24734
**/

public inherited sharing class Crt_ContractContactRelationship_Service {
    
    public static final Set<String> CONTACT_ROLES_SET = new Set<String>{'Commercial', 'Receives Invoice', 'Receives Payment reminder' };
    public static final String CONTRACT_TYPE_CLIENT = 'Client';
    public static final String CONTRACT_TYPE_AGENCY = 'Agency';
    public static final Set<String> CONTRACT_TYPES = new Set<String>{CONTRACT_TYPE_CLIENT, CONTRACT_TYPE_AGENCY};
    public static final String SEND_BILL_OPTION_CLIENT_AGENCY = 'Client & Agency';
    public static final String SEND_BILL_OPTION_AGENCY = 'Agency Only';
    public static final String CONTRACT_VERSION_OPERACTIONAL_CMAX_RECORD_TYPE_ID = SObjectType.vlocity_cmt__ContractVersion__c.getRecordTypeInfosByDeveloperName().get('CRT_RT_ContractVersion_Operational_CMax').getRecordTypeId();
        
    
    /**
    * @description : Updates technical fields on contract version if roles and contract types match on insert or update of contract contact relationship.
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-18616 ,SF1-24734 
    * @param       : newList - new Crt_Contract_Contact_Relationship__c records, oldMap - Old versions of the same records
    * @return      : void
    */
    public static void updateTechicalFieldsOnContractVersion(List<Crt_Contract_Contact_Relationship__c> newList,Map<Id, Crt_Contract_Contact_Relationship__c> oldMap) {
        // collect contract version ids if roles and contract types match
        Set<Id> contractVersionIdsToUpdate = Crt_Helper_ContractContactRelationship.getEligibleContractVersionIds(newList, oldMap);
        
        if (contractVersionIdsToUpdate.isEmpty()) {
            return;
        }
        
        // wrapper to hold contract version and its related records
        Crt_Helper_ContractContactRelationship.ContractVersionWrapper objWrapper = new Crt_Helper_ContractContactRelationship.ContractVersionWrapper();

        // Track roles per Contract Version per Contact Type
        Map<Id, Set<String>> clientRolesMap = new Map<Id, Set<String>>();
        Map<Id, Set<String>> agencyRolesMap = new Map<Id, Set<String>>();

        for (Crt_Contract_Contact_Relationship__c contractContactRel : [SELECT Id,
                                                                Crt_Contract_Version__c,
                                                                Crt_Contract_OA_Type__c,
                                                                Crt_Contact_Role__c,
                                                                Crt_Contract_Version__r.Crt_IsDirectDealWithoutAgency__c,
                                                                Crt_Contract_Version__r.Crt_IsDirectDealWithAgency__c,
                                                                Crt_Contract_Version__r.CRT_QuoteId__c,
                                                                Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c,
                                                                Crt_Contract_Version__r.Crt_Send_Bill_Option__c
                                                                FROM Crt_Contract_Contact_Relationship__c
                                                                WHERE Crt_Contract_Version__c IN :contractVersionIdsToUpdate
                                                                AND Crt_Contract_OA_Type__c IN :CONTRACT_TYPES
                                                                AND Crt_Contact_Role__c INCLUDES ('Commercial','Receives Invoice','Receives Payment reminder')
                                                                WITH SYSTEM_MODE]) {
            
            Id versionId = contractContactRel.Crt_Contract_Version__c;
            if (!objWrapper.contractVersionMap.containsKey(versionId)) {
                objWrapper.contractVersionMap.put(versionId, contractContactRel.Crt_Contract_Version__r);
            }

            // Split multi-select picklist into individual roles
            Set<String> individualRoles = new Set<String>();
            if (String.isNotBlank(contractContactRel.Crt_Contact_Role__c)) {
                for (String r : contractContactRel.Crt_Contact_Role__c.split(';')) {
                    individualRoles.add(r.trim());
                }
            }

            // Add roles to correct map
            if (contractContactRel.Crt_Contract_OA_Type__c == CONTRACT_TYPE_CLIENT) {
                if (!clientRolesMap.containsKey(versionId)) {
                    clientRolesMap.put(versionId, new Set<String>());
                }   
                clientRolesMap.get(versionId).addAll(individualRoles);
                
            } else if (contractContactRel.Crt_Contract_OA_Type__c == CONTRACT_TYPE_AGENCY) {
                if (!agencyRolesMap.containsKey(versionId)) {
                    agencyRolesMap.put(versionId, new Set<String>());
                }
                agencyRolesMap.get(versionId).addAll(individualRoles);
            }
            }

            //  check for at least one roles based on type
            for (Id versionId : contractVersionIdsToUpdate) {
                vlocity_cmt__ContractVersion__c contractVersion = objWrapper.contractVersionMap.get(versionId);
                
                if (contractVersion == null){ continue;}

                Boolean hasAgency = contractVersion.CRT_QuoteId__r != null && contractVersion.CRT_QuoteId__r.Crt_Contracted_Agency__c != null;

                String billOption = contractVersion.Crt_Send_Bill_Option__c;
                Boolean hasClientRoles = hasAllRequiredRoles(clientRolesMap.get(versionId));
                Boolean hasAgencyRoles = hasAllRequiredRoles(agencyRolesMap.get(versionId));

            
                // Direct Without Agency
                if (!hasAgency && hasClientRoles) {
                    objWrapper.dealWithoutAgency.add(versionId);
                }

                // Agency Only 
                if (hasAgency && billOption == SEND_BILL_OPTION_AGENCY && hasAgencyRoles) {
                    objWrapper.dealWithAgency.add(versionId);
                }

                // Client & Agency
                if (hasAgency && billOption == SEND_BILL_OPTION_CLIENT_AGENCY && hasClientRoles && hasAgencyRoles) {
                    objWrapper.dealWithAgency.add(versionId);
                }
        }

       List<vlocity_cmt__ContractVersion__c> contractVersionToUpdate = Crt_Helper_ContractContactRelationship.buildContractVersionToUpdate(contractVersionIdsToUpdate,objWrapper);
        
        if (!contractVersionToUpdate.isEmpty()) {
            try {
                update as System contractVersionToUpdate;
            } catch (Exception e) {
                Crt_Helper_LogManager.pushError(e, 'Crt_ContractContactRelationship_Service', null);
            }
        }
    }
    
     /**
    * @description : logic for check all required roles
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-24734
    * @param       : role - contract role
    * @return      : boolean true/false based on criteria match
    */
    private static Boolean hasAllRequiredRoles(Set<String> roles){
        if (roles == null) {return false;}

        return roles.contains('Commercial') &&
            roles.contains('Receives Invoice') &&
            roles.contains('Receives Payment reminder');
    }

    
      /**
    * @description : verify duplicates contacts in contract contact relationship and add error 
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-23240
    * @param       : newList - new Crt_Contract_Contact_Relationship__c records, oldMap - Old versions of the same records
    * @return      : void
    */
    public static void verifyDuplicateContractContactRelationship( List<Crt_Contract_Contact_Relationship__c> newList, Map<Id, Crt_Contract_Contact_Relationship__c> oldMap){
        Set<Id> contactIds = new Set<Id>();
        Set<Id> contractVersionIds = new Set<Id>();
        Set<String> duplicateKey = new Set<String>(); // Track if two records trying to insert or update with same contact id
        Set<String> duplicatesInSameTransaction = new Set<String>(); 

        //get contact and contract version from rel
        for (Crt_Contract_Contact_Relationship__c newRec : newList) {
               if (Crt_Helper_ContractContactRelationship.hasContactOrConVersionChanged(newRec, oldMap)) {
                    contactIds.add(newRec.Crt_Contact__c);
                    contractVersionIds.add(newRec.Crt_Contract_Version__c);
                    String key = newRec.Crt_Contract_Version__c + '-' + newRec.Crt_Contact__c; // + '-' + newRec.Crt_Contract_OA_Type__c;
                    if (!duplicateKey.add(key)) {
                        // Duplicate found in input
                        duplicatesInSameTransaction.add(key);
                    }
               }
       }

        //if not changing contact then returns
        if (contactIds.isEmpty() || contractVersionIds.isEmpty()) {return;}

        // query exsting contacts related to contract version and add it in set
        Set<String> existingContacts  = Crt_Helper_ContractContactRelationship.fetchExistingRecords(contactIds, contractVersionIds);
        existingContacts.addAll(duplicatesInSameTransaction);
         
        // if duplicate contacts are presents then add error
        if (!existingContacts.isEmpty()){
            for (Crt_Contract_Contact_Relationship__c record : newList) {
                String key = record.Crt_Contract_Version__c + '-' + record.Crt_Contact__c; // + '-' + record.Crt_Contract_OA_Type__c;
                if (existingContacts.contains(key)) {
                    record.Crt_Contact__c.addError(Label.CRT_Duplicate_Contract_Contact_Relationship_Error);
                }
                
            }
        }
    }

   
    /**
    * @description : if contracted agency blank on cp of contract version then populate contact type as client
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-23241
    * @param       : newList - new Crt_Contract_Contact_Relationship__c records
    */
    public static void populateContactTypeOnContractContactRel( List<Crt_Contract_Contact_Relationship__c> newList) {
        Set<Id> contractVerIds = new Set<Id>();
      
        // Collect contract version Ids from newlist
        for (Crt_Contract_Contact_Relationship__c newRec : newList) {
            if(newRec.Crt_Contract_Version__c!=null){
                contractVerIds.add(newRec.Crt_Contract_Version__c);
            }
        }

        //no related contract versions found then return back
        if(contractVerIds.isEmpty()){return;}
      
        //get Contract Versions where Crt_Contracted_Agency__c is NULL
        Map<Id,vlocity_cmt__ContractVersion__c> contractVersionWithNullAgency = Crt_Helper_ContractContactRelationship.getContractVersionsWithoutAgency(contractVerIds);
        
         if(contractVersionWithNullAgency.isEmpty()){return;}
        
       // Assign OA Type based on the contract version mapping
        for (Crt_Contract_Contact_Relationship__c newRec : newList) {
            if(contractVersionWithNullAgency.containsKey(newRec.Crt_Contract_Version__c)){
                newRec.Crt_Contract_OA_Type__c = CONTRACT_TYPE_CLIENT;
            }
        }
        
    }

    /**
    * @description : show An error message if an Agency Contact is added to a Contract without Contracted Agency for CMAX
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-23241
    * @param       : newList - new Crt_Contract_Contact_Relationship__c records
    */
    public static void verifyContactTypeOnContractContactRelationship(List<Crt_Contract_Contact_Relationship__c> newList, Map<Id, Crt_Contract_Contact_Relationship__c> oldMap) {
        //collect contract version ids based on contact type for new vs old record
       Set<Id> contractVerIds = Crt_Helper_ContractContactRelationship.collectAgencyContactTypeContactVersionIds(newList, oldMap);

        //no related contract versions found then return back
        if(contractVerIds.isEmpty()){return;}

        //get Contract Versions where Crt_Contracted_Agency__c is NULL
       Map<Id,vlocity_cmt__ContractVersion__c> contractVersionWithNullAgency = Crt_Helper_ContractContactRelationship.getContractVersionsWithoutAgency(contractVerIds);
        
        if(contractVersionWithNullAgency.isEmpty()){return;}
        
         // if Agency Contact is added to a Contract contact rel without Contracted Agency, throw an error
        for (Crt_Contract_Contact_Relationship__c newRec : newList) {
            Boolean isCmaxContactVerWithoutAgency = contractVersionWithNullAgency.containsKey(newRec.Crt_Contract_Version__c) && contractVersionWithNullAgency.get(newRec.Crt_Contract_Version__c).RecordTypeId == CONTRACT_VERSION_OPERACTIONAL_CMAX_RECORD_TYPE_ID;
            if(isCmaxContactVerWithoutAgency && newRec.Crt_Contract_OA_Type__c == CONTRACT_TYPE_AGENCY){
                newRec.Crt_Contract_OA_Type__c.addError(Label.CRT_Contact_Type_Agency_Without_Contracted_Agency);
            }
        }
        
    }


    public static void updateRoleWithClientForCyeild(){

    }



}