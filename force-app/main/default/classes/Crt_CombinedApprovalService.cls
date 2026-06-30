/**
 * @description       : Service to calculate and populate Combined Approval string for a Contract Version (CV) 
 *                      based on its Contract Terms (CTs) and Contract Version properties.                  
**/

public with sharing class Crt_CombinedApprovalService {
    
    private static final String NONSTANDARD_CONTRACTTERM = 'Non Standard';
    private static final String THIRD_PARTY_DOCUMENT = '3rd Party document';
    private static final String CYEALD_CONTRACT_VERSION_RECORD_TYPE = 'CRT_RT_ContractVersion_Operational_CYield';
    private static final String LEGAL_APPROVAL = 'LEGAL';
    

    @InvocableMethod(label='Calculate Combined Approval' description='Calculate and update the combined approval field for a list of Contract Versions')
    public static void calculateFromFlow(List<Id> listOfcvIds) {
        if (listOfcvIds == null || listOfcvIds.isEmpty()) return;

        Map<Id, vlocity_cmt__ContractVersion__c> mapOfContractVersion = new Map<Id, vlocity_cmt__ContractVersion__c>([
            SELECT Id, Crt_CombinedApproval__c, Crt_Document_Source__c, RecordType.DeveloperName
            FROM vlocity_cmt__ContractVersion__c
            WHERE Id IN :listOfcvIds
        ]);
        if (mapOfContractVersion.isEmpty()) return;


        Map<Id, List<vlocity_cmt__ContractTerm__c>> mapOfCvIdToTerms = new Map<Id, List<vlocity_cmt__ContractTerm__c>>();
        for (vlocity_cmt__ContractTerm__c contractTerm : [ 
            SELECT Id, Crt_Approval1__c, Crt_Approval2__c, vlocity_cmt__ContractVersionId__c
            FROM vlocity_cmt__ContractTerm__c
            WHERE vlocity_cmt__ContractVersionId__c IN :mapOfContractVersion.KeySet() 
              AND ( Crt_IsStandard_term__c = :NONSTANDARD_CONTRACTTERM OR Crt_ApprovalForced__c = true )
              AND Crt_Validated__c = false
              AND (Crt_Approval1__c != null OR Crt_Approval2__c != null)
        ]) {
            Id key = contractTerm.vlocity_cmt__ContractVersionId__c;
            if (!mapOfCvIdToTerms.containsKey(key)) {
                mapOfCvIdToTerms.put(key, new List<vlocity_cmt__ContractTerm__c>());
            }
            mapOfCvIdToTerms.get(key).add(contractTerm);
        }

        List<vlocity_cmt__ContractVersion__c> listOfContractVersionUpdate = new List<vlocity_cmt__ContractVersion__c>();
        for (Id idCv : mapOfContractVersion.keySet()) {
            vlocity_cmt__ContractVersion__c contractVersion = mapOfContractVersion.get(idCv);
            String combinedApproval = buildCombinedApproval(mapOfCvIdToTerms.get(idCv), contractVersion);

            if (contractVersion.Crt_CombinedApproval__c != combinedApproval) {
                listOfContractVersionUpdate.add(new vlocity_cmt__ContractVersion__c(
                    Id = idCv,
                    Crt_CombinedApproval__c = combinedApproval
                ));
            }
        }

        update listOfContractVersionUpdate;
    }

    private static String buildCombinedApproval(List<vlocity_cmt__ContractTerm__c> listOfContractTerms, vlocity_cmt__ContractVersion__c contractVersion) {
        Set<String> uniq = new Set<String>();

        if (listOfContractTerms != null && !listOfContractTerms.isEmpty()) {
            for (vlocity_cmt__ContractTerm__c contractTerm : listOfContractTerms) {
                addApprovalsToSet(uniq, contractTerm.Crt_Approval1__c);
                addApprovalsToSet(uniq, contractTerm.Crt_Approval2__c);
            }
        }

        if (contractVersion.RecordType.DeveloperName == CYEALD_CONTRACT_VERSION_RECORD_TYPE ||
            contractVersion.Crt_Document_Source__c == THIRD_PARTY_DOCUMENT) {
            addApprovalsToSet(uniq,LEGAL_APPROVAL);
        }

        if (uniq.isEmpty()) return '';

        List<String> listVals = new List<String>(uniq);
        listVals.sort(); // Sorting alphabetically
        return String.join(listVals, '+');
    }

    // Helper to parse approval values and normalize them to uppercase
    private static void addApprovalsToSet(Set<String> uniq, String approvals) {
        if (String.isBlank(approvals)) return;

        for (String token : approvals.split('\\+')) {
            String cleaned = token != null ? token.trim() : null;

            // Skip null, blank, or placeholder 'EMPTY_VALUE' inserted due to limitations of Omniscript tool used to generate Contract Terms
            // that had issue with processing null values in CSV imports.  
            if (!String.isBlank(cleaned) && cleaned.toUpperCase() != 'EMPTY_VALUE') {
                uniq.add(cleaned.toUpperCase()); // Normalize to uppercase
            }
        }
    }
}