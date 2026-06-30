/**
 * @description       : Handler Class for Crt_ContractVersion_Trigger
 * @author            : Priyanka Gupta
 * @group             : 
 * @last modified on  : 05-06-2025
 * @last modified by  : 
**/
public without sharing class Crt_ContractVersion_Handler extends Crt_Trigger_Handler {
    
    //Added for SF1-24710
    public override void beforeInsert(Crt_TriggerContext context) {
        Crt_ContractVersion_Service.handleInitialPrincipalContractVersions((List<vlocity_cmt__ContractVersion__c>)context.newList);
        //Added For SF1-26998 
        Crt_ContractVersion_Service.populateDocumentSourceOnCyield((List<vlocity_cmt__ContractVersion__c>)context.newList);
        
    }
    
    public override void afterUpdate(Crt_TriggerContext context) {

        //Added for SF1-9623 
        Crt_ContractVersion_Service.handleSignedContracts((List<vlocity_cmt__ContractVersion__c>)context.newList, (Map<Id, vlocity_cmt__ContractVersion__c>) context.oldMap);
    
        /***
         * Note- For status = 'Signed' and type = 'Amendment', Please refer to already created Record triggered flow.
         * ***/
       Crt_ContractVersion_Service.createUpdateACRforSignedCV((Map<Id, vlocity_cmt__ContractVersion__c>) context.oldMap, (List<vlocity_cmt__ContractVersion__c>) context.newList);
        Crt_ContractVersion_Service.updateStatus((Map<Id, vlocity_cmt__ContractVersion__c>) context.oldMap, (List<vlocity_cmt__ContractVersion__c>) context.newList);
        //Added for SF1-481
        Crt_ContractVersion_Service.handleSignedContractsForClientOA((List<vlocity_cmt__ContractVersion__c>)context.newList, (Map<Id, vlocity_cmt__ContractVersion__c>) context.oldMap);
        //Added for SF1-22960
        Crt_ContractVersion_Service.handleSendBillOptionChange((List<vlocity_cmt__ContractVersion__c>)context.newList,(Map<Id, vlocity_cmt__ContractVersion__c>) context.oldMap);
        //Added for SF1-28603
        Crt_ContractVersion_Service.autoSubmitCGrowthOrders((List<vlocity_cmt__ContractVersion__c>)context.newList,(Map<Id, vlocity_cmt__ContractVersion__c>) context.oldMap);
    }

    public override void beforeUpdate(Crt_TriggerContext context) {
        Crt_ContractVersion_Service.restoreCvCoreFieldsClearedByContractJourney(
            (List<vlocity_cmt__ContractVersion__c>) context.newList,
            (Map<Id, vlocity_cmt__ContractVersion__c>) context.oldMap
        );
        /***
        *SF1-22581 : update the Status to override OOTB functionality
        * ***/
        Crt_ContractVersion_Service.overrideStatus((Map<Id, vlocity_cmt__ContractVersion__c>) context.oldMap, (List<vlocity_cmt__ContractVersion__c>) context.newList);
        //Added for SF1-465 SF1-22890 
        Crt_ContractVersion_Service.setPayorTechnicalFieldsBasedOnPayorCountry((List<vlocity_cmt__ContractVersion__c>)context.newList);
        //Added for SF1-465 SF1-22890 
        Crt_ContractVersion_Service.setPayorTechnicalFieldsBasedOnOperationalAccountCountry((List<vlocity_cmt__ContractVersion__c>)context.newList);
        //Added for SF1-22913
        Crt_ContractVersion_Service.handleEffectiveEndDateUpdate((Map<Id, vlocity_cmt__ContractVersion__c>) context.oldMap, (List<vlocity_cmt__ContractVersion__c>) context.newList);
		        
    }
    public override void afterInsert(Crt_TriggerContext context){
        //Added for SF1-481
        Crt_ContractVersion_Service.accountLinkCreation((List<vlocity_cmt__ContractVersion__c>)context.newList);
    }
}