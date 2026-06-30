/**
* @File Name : Crt_OpportunityContractController.cls
* @Description : Used in calling from LWC CrtDisplayContractsOfOpportunity and returning ContractWrapper from Order query + Contract based in OpptyId
* @Author : Subhashish [LTM]
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | February 18, 2026 |  Subhashish [LTIM]  | SF1-26522
*/

public class Crt_OpportunityContractController {

	@AuraEnabled(cacheable=true)
    public static List<ContractWrapper> getContractsByOpportunity(Id opportunityId) {

        if (opportunityId == null) {
            return new List<ContractWrapper>();
        }
        Map<Id, ContractWrapper> contractMap = new Map<Id, ContractWrapper>();
        List<Order> ordersByOppty = [
            SELECT ContractId,
                   Contract.Id,
                   Contract.ContractNumber,
                   Contract.Crt_Payor__c,
                   Contract.Crt_Payor__r.Name,
                   Contract.vlocity_cmt__ActiveContractVersionId__c,
                   Contract.vlocity_cmt__ActiveContractVersionId__r.Name,
                   Contract.Crt_Current_Contract_Version_Status__c
            FROM Order
            WHERE OpportunityId = :opportunityId
            AND ContractId != NULL
        ];

        for (Order ord : ordersByOppty) {
            Contract contr = ord.Contract;
            if (!contractMap.containsKey(contr.Id)) {
                contractMap.put(contr.Id, new ContractWrapper(contr));
            }
        }
        

        List<Contract> contractsByOppty = [
            SELECT Id,
                    ContractNumber,
                    Crt_Payor__c,
                    Crt_Payor__r.Name,
                    vlocity_cmt__ActiveContractVersionId__c,
                    vlocity_cmt__ActiveContractVersionId__r.Name,
                    Crt_Current_Contract_Version_Status__c
            FROM Contract
            WHERE vlocity_cmt__OpportunityId__c = :opportunityId
        ];

        for (Contract con : contractsByOppty) {
            if (!contractMap.containsKey(con.Id)) {
                contractMap.put(con.Id, new ContractWrapper(con));
            }
        }
        
        return contractMap.values();
    }

	public class ContractWrapper {
        @AuraEnabled public Id contractId;
        @AuraEnabled public String contractNumber;
        @AuraEnabled public Id payorId;
        @AuraEnabled public String payorName;
        @AuraEnabled public Id contractVersionId;
        @AuraEnabled public String contractVersionName;
        @AuraEnabled public String contractVersionStatus;

        public ContractWrapper(Contract contr) {
            contractId = contr.Id;
            contractNumber = contr.ContractNumber;
            payorId = contr.Crt_Payor__c;
            payorName = contr.Crt_Payor__r != null ? contr.Crt_Payor__r.Name : null;
            contractVersionId = contr.vlocity_cmt__ActiveContractVersionId__c;
            contractVersionName =
                contr.vlocity_cmt__ActiveContractVersionId__r != null
                ? contr.vlocity_cmt__ActiveContractVersionId__r.Name
                : null;
            contractVersionStatus = contr.Crt_Current_Contract_Version_Status__c;
        }
    }
}