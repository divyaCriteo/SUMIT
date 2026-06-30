@isTest
public class Crt_Test_Factory_Contract_Contract_Vers {
    
    public static Contract generateContract(Id accountId , String contractName){
        return generateContract(accountId, contractName, null);
    }
    
    public static Contract generateContract(Id accountId , String contractName, String legalEntityId){
        Contract contractToReturn = new Contract();
        contractToReturn.Name = contractName;
        contractToReturn.AccountId = accountId;
        if (legalEntityId != null) {
            contractToReturn.Crt_whoispayor__c = 'Client';
            contractToReturn.Crt_Client_Legal_Entity__c = legalEntityId;
        }
        return contractToReturn;
    }


    public static vlocity_cmt__ContractVersion__c generateContractVersion(String name , Id contractId){
        vlocity_cmt__ContractVersion__c contractVersion = new vlocity_cmt__ContractVersion__c();
        contractVersion.Name = name;
        contractVersion.vlocity_cmt__ContractId__c = contractId;
        return contractVersion;
    }
}