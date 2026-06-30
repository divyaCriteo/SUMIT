public without sharing class OptContactController {
    @AuraEnabled(cacheable=true)
    public static List<ContractWrapper> getContractsByOpportunity(Id opportunityId) {

        if (opportunityId == null) {
            return new List<ContractWrapper>();
        }

        List<Order> orders = [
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

        Map<Id, ContractWrapper> contractMap = new Map<Id, ContractWrapper>();

        for (Order ord : orders) {
            Contract contr = ord.Contract;
            if (!contractMap.containsKey(contr.Id)) {
                contractMap.put(contr.Id, new ContractWrapper(contr));
            }
        }
        if (contractMap.isEmpty()) {

            List<Contract> contracts = [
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

            for (Contract con : contracts) {
                if (!contractMap.containsKey(con.Id)) {
                    contractMap.put(con.Id, new ContractWrapper(con));
                }
            }
        }
        return contractMap.values();
    }

    @AuraEnabled(cacheable=true)
    public static PpcEligibilityResponse getPpcEligibilityContext(Id opportunityId) {

        PpcEligibilityResponse res = new PpcEligibilityResponse();
        res.eligibleContracts = new List<ContractWrapper>();

        if (opportunityId == null) {
            return res;
        }

        /* -----------------------------
           1. Opportunity + Record Type
           ----------------------------- */
        List<Opportunity> oppList = [
            SELECT Id, AccountId, Crt_Private_Market__c,
                   RecordType.DeveloperName
            FROM Opportunity
            WHERE Id = :opportunityId AND RecordType.DeveloperName = 'CRT_RT_Operational_CMax_Opportunity'
            LIMIT 1
        ];

        if (oppList.isEmpty()) {
            return res;
        }
        /* -----------------------------
           2. Edit Access
           ----------------------------- */
        UserRecordAccess ura = [
            SELECT HasEditAccess,RecordId
            FROM UserRecordAccess
            WHERE UserId = :UserInfo.getUserId()
              AND RecordId = :opportunityId
            LIMIT 1
        ];
        res.hasEditAccess = ura.HasEditAccess;

        if (!res.hasEditAccess) {
            return res;
        }

        /* -----------------------------
           3. ALL OLI = Uncapped
           ----------------------------- */
        Integer totalOli = [
            SELECT COUNT()
            FROM OpportunityLineItem
            WHERE OpportunityId = :opportunityId
        ];

        if (totalOli == 0) {
            res.areAllLineItemsUncapped = false;
            return res;
        }

        Integer nonUncapped = [
            SELECT COUNT()
            FROM OpportunityLineItem
            WHERE OpportunityId = :opportunityId
            AND CRT_Budget_Type__c != 'Uncapped'
        ];

        res.areAllLineItemsUncapped = (nonUncapped == 0);

        if (!res.areAllLineItemsUncapped) {
            return res;
        }

        /* -----------------------------
           4. Fetch Eligible PPC Contracts
           ----------------------------- */
        List<vlocity_cmt__ContractVersion__c> cvs;

        if (oppList[0].Crt_Private_Market__c == true) {
            cvs = [
                SELECT Id,
                       vlocity_cmt__ContractId__r.Id,
                       vlocity_cmt__ContractId__r.ContractNumber,
                       vlocity_cmt__ContractId__r.Crt_Payor__c,
                       vlocity_cmt__ContractId__r.Crt_Payor__r.Name,
                       vlocity_cmt__ContractId__r.vlocity_cmt__ActiveContractVersionId__c,
                       vlocity_cmt__ContractId__r.vlocity_cmt__ActiveContractVersionId__r.Name,
                       vlocity_cmt__ContractId__r.Crt_Current_Contract_Version_Status__c
                FROM vlocity_cmt__ContractVersion__c
                WHERE Crt_Pay_Per_Cons_PPC__c = true
                  AND Crt_Private_Market__c = true
                  AND vlocity_cmt__Status__c IN ('Signed', 'Active')
                  AND vlocity_cmt__ContractId__r.AccountId = :oppList[0].AccountId
            ];
        } else {
            cvs = [
                SELECT Id,
                       vlocity_cmt__ContractId__r.Id,
                       vlocity_cmt__ContractId__r.ContractNumber,
                       vlocity_cmt__ContractId__r.Crt_Payor__c,
                       vlocity_cmt__ContractId__r.Crt_Payor__r.Name,
                       vlocity_cmt__ContractId__r.vlocity_cmt__ActiveContractVersionId__c,
                       vlocity_cmt__ContractId__r.vlocity_cmt__ActiveContractVersionId__r.Name,
                       vlocity_cmt__ContractId__r.Crt_Current_Contract_Version_Status__c
                FROM vlocity_cmt__ContractVersion__c
                WHERE Crt_Pay_Per_Cons_PPC__c = true
                  AND vlocity_cmt__Status__c IN ('Signed', 'Active')
                  AND vlocity_cmt__ContractId__r.AccountId = :oppList[0].AccountId
            ];
        }

        Map<Id, ContractWrapper> contractMap = new Map<Id, ContractWrapper>();

        for (vlocity_cmt__ContractVersion__c cv : cvs) {
            Contract c = cv.vlocity_cmt__ContractId__r;
            if (c != null && !contractMap.containsKey(c.Id)) {
                contractMap.put(c.Id, new ContractWrapper(c));
            }
        }

        res.eligibleContracts.addAll(contractMap.values());
        return res;
    }
    // Update Opportunity
    @AuraEnabled
public static void saveSelectedPpcContract(
    Id opportunityId,
    Id selectedContractId
) {
    if (opportunityId == null || selectedContractId == null) {
        throw new AuraHandledException('Invalid input.');
    }

    update new Opportunity(
        Id = opportunityId,
        PPC_Contract_Id__c = selectedContractId
    );
}

    /* =========================================================
       WRAPPERS
       ========================================================= */

    public class PpcEligibilityResponse {
        @AuraEnabled public Boolean hasEditAccess = false;
        @AuraEnabled public Boolean areAllLineItemsUncapped = false;
        @AuraEnabled public List<ContractWrapper> eligibleContracts;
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