/**
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
* Class Name      : Crt_PrincipalContractSyncOnOpeContract
* Author          : Kalyani Vairagade
* Created Date    : Jan 15, 2026
* Last Modified By: Kalyani Vairagade
* Last Modified On: Jan 15, 2026
* Description     : This class implements for calculated Cascading logic
*  
* Change History  :
*  Date          │   Author     │   Change
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*  Jan 15, 2026  │ Kalyani Vairagade │ Initial version
*  Feb 17, 2026  | Jyotishna Choudhury | Updated for SF1-27593
*  Feb 23, 2026  | Kalyani Vairagade | Updated for SF1-27696
*  Feb 27, 2026  | Kalyani Vairagade | Updated for SF1-27877
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*/

global class Crt_PrincipalContractSyncOnOpeContract implements vlocity_cmt.VlocityOpenInterface, Callable {
    
    private static final String FETCH_PRINCIPAL_CONTRACT_TERMS = 'fetchPrincipalContractTerms';
    private static final String BUSINESS_ACCOUNT_RECORD_TYPE  = 'Crt_RT_Account_Business_Account';
    private static final String PRINCIPAL_CONTRACT_RECORD_TYPE  = 'CRT_RT_Contract_Principal';
    private static final String APPLICATION_STATUS_APPLIED  = 'Applied';
    private static final String STATUS_ACTIVATED = 'Activated';
    private static final String CONTRACT_VERSION_TYPE = 'Initial';
    private static final String CONTRACT_VERSION_TYPE_INITIAL_CONTRACT = 'Initial Contract';
    
    public Object call(String action, Map<String, Object> args) {
        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');
        return invokeMethod(action, input, output, options);
    }
    
    global Boolean invokeMethod(String methodName,Map<String, Object> inputMap,Map<String, Object> outputMap,Map<String, Object> options) {
        if (methodName == FETCH_PRINCIPAL_CONTRACT_TERMS) {
            fetchPrincipalContractTerms(options, outputMap);
            return true;
        }
        return false;
    }
    
    public static void fetchPrincipalContractTerms(Map<String, Object> options, Map<String, Object> outputMap) {
        Id contractVersionId = (Id) options.get('recordId');
        if (contractVersionId == null) {
           return;
        }

        vlocity_cmt__ContractVersion__c objContractVersion;

        for (vlocity_cmt__ContractVersion__c contractVersion : [SELECT Id,
                                                                    vlocity_cmt__ContractId__c,
                                                                    vlocity_cmt__Type__c,
                                                                    vlocity_cmt__ContractId__r.Crt_whoispayor__c,
                                                                    CRT_QuoteId__c,
                                                                    CRT_QuoteId__r.AccountId,
                                                                    CRT_QuoteId__r.Crt_Contracted_Agency__c
                                                                FROM vlocity_cmt__ContractVersion__c
                                                                WHERE Id = :contractVersionId
                                                                AND (vlocity_cmt__Type__c =:CONTRACT_VERSION_TYPE OR 
                                                                vlocity_cmt__Type__c =:CONTRACT_VERSION_TYPE_INITIAL_CONTRACT)
                                                                LIMIT 1
        ]){
            objContractVersion = contractVersion;
        }

        // If not found OR type is not Initial → return
        if (objContractVersion == null) {
            return;
        }
         
         
        List<vlocity_cmt__ContractTerm__c> operationalContractTerms = [SELECT ID, 
                                                                       Name, 
                                                                       Crt_Contract_Term_Value__c, 
                                                                       Crt_InheritedFromMSA__c,
                                                                       Crt_Validated__c, 
                                                                       Crt_ValidatedDate__c,
                                                                       Crt_Reason_for_deviation__c,
                                                                       Crt_Contract_Term_ApiName_Value__c,
                                                                       Crt_IsStandard_term__c
                                                                       FROM vlocity_cmt__ContractTerm__c
                                                                       WHERE vlocity_cmt__ContractVersionId__c =: contractVersionId];
        Set<Id> accountIds = new Set<Id>();
        Set<Id> operationalAccountsParent = new Set<Id>();
        Set<Id> contractedAgencyParent = new Set<Id>();
        if (objContractVersion != null && objContractVersion.CRT_QuoteId__c != null) {
            
            // Add AccountId 
            if (objContractVersion.CRT_QuoteId__r.AccountId != null) {
                operationalAccountsParent= getAccountHierarchyIds(objContractVersion.CRT_QuoteId__r.AccountId);
                accountIds.addall(operationalAccountsParent);
            }
            
            // Add Contracted Agency
            if (objContractVersion.CRT_QuoteId__r.Crt_Contracted_Agency__c != null) {
                contractedAgencyParent = getAccountHierarchyIds(objContractVersion.CRT_QuoteId__r.Crt_Contracted_Agency__c);
                accountIds.addall(contractedAgencyParent);
            }
        }
       
        if(!accountIds.isEmpty()){
            List<Contract> contractList = [SELECT Id,
                                           Crt_Ranking__c,
                                           AccountId,
                                           createdDate,
                                           vlocity_cmt__ActiveContractVersionId__c,
                                           Crt_whoispayor__c
                                           FROM Contract 
                                           WHERE AccountId IN: accountIds 
                                           AND RecordType.developerName =: PRINCIPAL_CONTRACT_RECORD_TYPE
                                           AND Status =:STATUS_ACTIVATED 
                                           AND Crt_Ranking__c != null
                                           AND (Crt_whoispayor__c = null OR Crt_whoispayor__c =: objContractVersion.vlocity_cmt__ContractId__r.Crt_whoispayor__c)
                                           ORDER BY CreatedDate desc];
            
            if(!contractList.isEmpty()){
                Contract principalContract = getValidPrincipalContract(contractList,operationalAccountsParent,contractedAgencyParent,objContractVersion);
                if(principalContract != null){
                    updateContractTermAndContract(objContractVersion,principalContract,operationalContractTerms);
                }
                
            }
        }
        
    }
    
    public static Contract getValidPrincipalContract(List<Contract> principalContracts,Set<Id> operationalAccountsParent,Set<Id> contractedAgencyParent,vlocity_cmt__ContractVersion__c objContractVersion) {
        
        // Sort by Ranking (lower = higher priority)
        principalContracts.sort(new RankingComparator());
        
        Decimal bestRanking = principalContracts[0].Crt_Ranking__c;
        List<Contract> topRankedContracts = new List<Contract>();
        
        // Get all contracts with best ranking
        for (Contract objContract : principalContracts) {
            if (objContract.Crt_Ranking__c == bestRanking) {
                topRankedContracts.add(objContract);
            }
        }
        
        Set<Id> validParentAccount = (objContractVersion.vlocity_cmt__ContractId__r.Crt_whoispayor__c == 'Contracted Agency') ? contractedAgencyParent : operationalAccountsParent;
        
        // Filter based on Payor
        List<Contract> payorMatches = new List<Contract>();
        
        for (Contract objTopRankedContract : topRankedContracts) {
        	if (validParentAccount.contains(objTopRankedContract.AccountId)) {
                payorMatches.add(objTopRankedContract);
            }    
        }
        
        if (!payorMatches.isEmpty()) {
            topRankedContracts = payorMatches;
        }

        // Only one with hightest ranking
        if (topRankedContracts.size() == 1) {
            return topRankedContracts[0];
        }
        
       // If multiple → pick most recent
        topRankedContracts.sort(new CreatedDateComparator());
        return topRankedContracts[0];

    }
    
    public class RankingComparator implements Comparator<Contract> {
        
        public Integer compare(Contract a,Contract b) {
            if (a.Crt_Ranking__c == b.Crt_Ranking__c) return 0;
            return a.Crt_Ranking__c < b.Crt_Ranking__c ? -1 : 1;
        }
    }
    
    public class CreatedDateComparator implements Comparator<Contract> {
        
        public Integer compare(Contract a,Contract b) {
            if (a.CreatedDate == b.CreatedDate) {
                return 0;
            }
            return a.CreatedDate > b.CreatedDate ? -1 : 1; // most recent first
        }
    }
    
    
    public static Set<Id> getAccountHierarchyIds(Id accountIds) {
        Set<Id> parentAccountIds = new Set<Id>();
        if (accountIds == null) {
            return parentAccountIds;
        }
        
        
        Account objAccount = [
            SELECT Id,
            ParentId,
            Parent.ParentId,
            Parent.Parent.ParentId,
            Parent.Parent.Parent.ParentId
            FROM Account
            WHERE Id =: accountIds
        ];
        
        if (objAccount == null) {
            return parentAccountIds;
        }
        
        // Level 2
        if (objAccount.ParentId != null) {
            parentAccountIds.add(objAccount.ParentId);
        }
        
        // Level 3
        if (objAccount.Parent?.ParentId != null) {
            parentAccountIds.add(objAccount.Parent.ParentId);
        }
        
        // Level 4
        if (objAccount.Parent?.Parent?.ParentId != null) {
            parentAccountIds.add(objAccount.Parent.Parent.ParentId);
        }
        
        // Level 5
        if (objAccount.Parent?.Parent?.Parent?.ParentId != null) {
            parentAccountIds.add(objAccount.Parent.Parent.Parent.ParentId);
        }
        
        
        return parentAccountIds;
    }
    
    
    private static void updateContractTermAndContract(vlocity_cmt__ContractVersion__c contractVersion,Contract principalContract,List<vlocity_cmt__ContractTerm__c> operationalContractTerms) {
        
        if (operationalContractTerms == null || operationalContractTerms.isEmpty()) {
            return;
        }
        
        Id principalVersionId = principalContract.vlocity_cmt__ActiveContractVersionId__c;
        if (principalVersionId == null && Test.isRunningTest()) {
            principalVersionId = [
                SELECT Id
                FROM vlocity_cmt__ContractVersion__c
                WHERE vlocity_cmt__ContractId__c = :principalContract.Id
                LIMIT 1
            ].Id;
        }
        
        //Principal Contract Terms
        List<vlocity_cmt__ContractTerm__c> principalContractTerms = [
            SELECT Id,
            Name,
            Crt_Principal_Contract_Term_Type__c,
            Crt_Principal_Contract_Term_Value__c,
            Crt_Contract_Term_ApiName_Value__c,
            Crt_Contract_Term_Value__c,
            Crt_InheritedFromMSA__c,
            Crt_Validated__c,
            Crt_ValidatedDate__c,
            Crt_Reason_for_deviation__c,
            Crt_IsStandard_term__c
            FROM vlocity_cmt__ContractTerm__c
            WHERE vlocity_cmt__ContractVersionId__c =
            :principalVersionId
        ];
        
        
        if (principalContractTerms.isEmpty()) {
            return;
        }
        
        Map<String, vlocity_cmt__ContractTerm__c> principalTermByName = new Map<String, vlocity_cmt__ContractTerm__c>();
        
        for (vlocity_cmt__ContractTerm__c principalContractTerm : principalContractTerms) {
            if (principalContractTerm.Name != null) {
                principalTermByName.put(principalContractTerm.Name,principalContractTerm);
            }
        }
        
        //copy values to Operational Contract Terms
        List<vlocity_cmt__ContractTerm__c> termsToUpdate = new List<vlocity_cmt__ContractTerm__c>();
        
        for (vlocity_cmt__ContractTerm__c operationalContractTerm : operationalContractTerms) {
            if (operationalContractTerm.Name != null && principalTermByName.containsKey(operationalContractTerm.Name)) {
                
                vlocity_cmt__ContractTerm__c principalTerm =principalTermByName.get(operationalContractTerm.Name);
                operationalContractTerm.Crt_Contract_Term_Value__c = principalTerm.Crt_Contract_Term_Value__c;
                operationalContractTerm.Crt_InheritedFromMSA__c = true;
                operationalContractTerm.Crt_Validated__c = principalTerm.Crt_Validated__c;
                operationalContractTerm.Crt_ValidatedDate__c = principalTerm.Crt_ValidatedDate__c;
                operationalContractTerm.Crt_Reason_for_deviation__c = 'Inherited from MSA';
                operationalContractTerm.Crt_Contract_Term_ApiName_Value__c = principalTerm.Crt_Contract_Term_ApiName_Value__c;
                operationalContractTerm.Crt_IsStandard_term__c = 'Non Standard';
                termsToUpdate.add(operationalContractTerm);
            }
        }
        //terms update
        if (!termsToUpdate.isEmpty()) {
            update termsToUpdate;
        }
        //Update Contract
        Crt_OperationalContractUpdateHelper.updateParentContractandAppStatus(contractVersion.vlocity_cmt__ContractId__c,principalContract.Id);       
        
    }
    
}