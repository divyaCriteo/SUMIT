public without sharing class Crt_OperationalContractUpdateHelper {
    private static final String APPLICATION_STATUS_APPLIED  = 'Applied';
    
    public static void updateParentContractandAppStatus(Id operationalContractId, Id parentContractId) {
        Contract objContract = new Contract(
            Id = operationalContractId,
            vlocity_cmt__ParentContractId__c = parentContractId,
            Crt_PrincipalContractApplicationStatus__c = APPLICATION_STATUS_APPLIED
        );
        try{
            update objContract;
        }
        catch (DmlException e) {
            System.debug('Error updating contracts: ' + e.getMessage());
        }
    }

}