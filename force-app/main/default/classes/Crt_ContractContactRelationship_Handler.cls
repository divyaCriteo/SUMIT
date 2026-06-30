/**
* @File Name : Crt_ContractContactRelationship_Handler.cls
* @Description : This class is used to call service method of Contract Contact Relationship Trigger
* @Author :   Kalyani Vairagade (LTIM)
* @Last Modified By : Kalyani Vairagade (LTIM)
* @Last Modified On : August 6, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | July 28, 2025 | Kalyani Vairagade  | Initial Version method updateTechicalFieldsOnContractVersion SF1-18616
* 1.0 | August 5, 2025 | Kalyani Vairagade  | method call verifyDuplicateContractContactRelationship as part of SF1-23240
* 1.0 | August 6, 2025 | Kalyani Vairagade  | method call populateContactTypeOnContractContactRel as part of SF1-23241
**/

public without sharing class Crt_ContractContactRelationship_Handler  extends Crt_Trigger_Handler{
  
  public override void beforeInsert(Crt_TriggerContext context){
    //SF1-23240 method to verify duplicates contacts on contract contact relationship before insert
    Crt_ContractContactRelationship_Service.verifyDuplicateContractContactRelationship((List<Crt_Contract_Contact_Relationship__c>) context.newList,new Map<Id,Crt_Contract_Contact_Relationship__c>());
    //SF1-23241 show An error message if an Agency Contact is added to a Contract without Contracted Agency
    Crt_ContractContactRelationship_Service.verifyContactTypeOnContractContactRelationship((List<Crt_Contract_Contact_Relationship__c>) context.newList,new Map<Id,Crt_Contract_Contact_Relationship__c>());
    //SF1-23241 contracted agency blank on cp of contract version then populate contact type as clientbefore insert
    Crt_ContractContactRelationship_Service.populateContactTypeOnContractContactRel((List<Crt_Contract_Contact_Relationship__c>) context.newList);
  }
  
  public override void afterInsert(Crt_TriggerContext context) {
    //SF1-18616 method to update Contact version with agency or without agency fields based on contract contact relastionship
    Crt_ContractContactRelationship_Service.updateTechicalFieldsOnContractVersion((List<Crt_Contract_Contact_Relationship__c>) context.newList,new Map<Id,Crt_Contract_Contact_Relationship__c>());
  }
  
  public override void beforeUpdate(Crt_TriggerContext context) {
    //SF1-23240 method to verify duplicates contacts on contract contact relationship before update
    Crt_ContractContactRelationship_Service.verifyDuplicateContractContactRelationship((List<Crt_Contract_Contact_Relationship__c>) context.newList,(Map<Id,Crt_Contract_Contact_Relationship__c>) context.oldMap);
    //SF1-23241 show An error message if an Agency Contact is added to a Contract without Contracted Agency
    Crt_ContractContactRelationship_Service.verifyContactTypeOnContractContactRelationship((List<Crt_Contract_Contact_Relationship__c>) context.newList,(Map<Id,Crt_Contract_Contact_Relationship__c>) context.oldMap);
   
  }
  
  public override void afterUpdate(Crt_TriggerContext context) {
    //SF1-18616 method to update Contact version with agency or without agency fields based on contract contact relastionship
    Crt_ContractContactRelationship_Service.updateTechicalFieldsOnContractVersion((List<Crt_Contract_Contact_Relationship__c>) context.newList,(Map<Id,Crt_Contract_Contact_Relationship__c>) context.oldMap);
  }
  
}