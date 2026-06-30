/* ―――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
* Class Name      : Crt_PFEventMapper_Account
* Test Class      : Crt_PFEventMapper_Account_Test
* Description     : Creates Platform Events for Account KYC Verification related downstream requests. 
* Change History  :
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*  Date          │ Author              │ JIRA           │ Change
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*  May 21, 2026  │ Anurag Solanki      │ SF1-28998      │ Initial implementation
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*/

public inherited sharing class Crt_PFEventMapper_Account extends Crt_PFEventMapper_Abstract {

    private static Crt_PFEventMapper_Account INSTANCE;
    private static final String CLASS_NAME = 'Crt_PFEventMapper_Account';

    /**
     * Returns a singleton instance of Crt_PFEventMapper_Account. 
     * @param allDownstreamRequests List of downstream requests to initialize the mapper with
     * @return Crt_PFEventMapper_Account The singleton instance of this mapper
     */
    public static Crt_PFEventMapper_Account getInstance(List<Crt_Downstream_Request__c> allDownstreamRequests){
        if(INSTANCE == null){
            INSTANCE = new Crt_PFEventMapper_Account(allDownstreamRequests);
        }
        return INSTANCE;
    }

    /**
     * Constructor to Initialize the mapper by calling the parent constructor with the provided downstream requests
     * @param allDownstreamRequests List of downstream requests to be processed by this Account KYC mapper
     */
    public Crt_PFEventMapper_Account(List<Crt_Downstream_Request__c> allDownstreamRequests){
        super(allDownstreamRequests);
    }

    /**
     * Computes the payload for Account KYC Verification events
     * @param dsReq The downstream request containing Account KYC verification data
     * @param operation The operation type of 
     * @return Object An AccountKYCVerification_DTO instance containing the mapped payload data
     */
    public override Object computePayload(Crt_Downstream_Request__c dsReq, String operation){

        Crt_DReq_PFEvent_Payloads_Wrap.AccountKYCVerification_DTO dto = new Crt_DReq_PFEvent_Payloads_Wrap.AccountKYCVerification_DTO();

        dto.ServiceAccountGUID = cleanString(dsReq.Crt_Service_Account__r?.Crt_SF1_GUID__c);
        dto.Website = cleanString(dsReq.Crt_Service_Account__r?.Website);
        dto.OperationalAccountGUID = cleanString(dsReq.Crt_Operations_Account__r?.Crt_SF1_GUID__c);
        dto.OperationalAccountSegment = cleanString(dsReq.Crt_Operations_Account__r?.Crt_Client_Segment__c);
        dto.OperationalAccountManagedorSelfService = cleanString(dsReq.Crt_Operations_Account__r?.Crt_Managed_Self_service_Account__c);
        dto.ServiceAccountPrimaryContact = cleanString(dsReq.Crt_Service_Account__r?.vlocity_cmt__PrimaryContactId__r?.Email);
        dto.LegalEntityName = cleanString(dsReq.Crt_LegalEntity__r?.Name);
        dto.LegalEntityGUID = cleanString(dsReq.Crt_LegalEntity__r?.Crt_SF1_GUID__c);
        dto.LegalEntityCompanyIDType = cleanString(dsReq.Crt_LegalEntity__r?.Crt_Company_ID_Type__c);
        dto.LegalEntityCompanyIDNumber = cleanString(dsReq.Crt_LegalEntity__r?.Crt_Company_ID_Number__c);
        dto.LegalEntityCompanyVATNumber = cleanString(dsReq.Crt_LegalEntity__r?.Crt_Company_VAT_Number__c);
        dto.LegalEntityStreet = cleanString(dsReq.Crt_LegalEntity__r?.BillingStreet);
        dto.LegalEntityCountryCode = cleanString(dsReq.Crt_LegalEntity__r?.BillingCountry);
        dto.LegalEntityCity = cleanString(dsReq.Crt_LegalEntity__r?.BillingCity);
        dto.LegalEntityPostalCode = cleanString(dsReq.Crt_LegalEntity__r?.BillingPostalCode);
        dto.LegalEntityStateCode = cleanString(dsReq.Crt_LegalEntity__r?.BillingState);

        return dto;
    }

    /**
     * Maps a downstream request to a Crt_Eclerx_KYC_Verification__e platform event
     * @param dsReq The downstream request to map to a KYC verification event
     * @param operation The operation type of the downstream request
     * @return SObject Crt_Eclerx_KYC_Verification__e platform event ready for publication
     */
    public override SObject mapDownstreamRequestToPlatformeEvent(Crt_Downstream_Request__c dsReq, String operation){
        Crt_Eclerx_KYC_Verification__e accKYCEvent = (Crt_Eclerx_KYC_Verification__e) Crt_Eclerx_KYC_Verification__e.sObjectType.newSObject(null, true);
        accKYCEvent.Crt_SF1_GUID__c = dsReq.Crt_SF1_GUID__c;
        accKYCEvent.Crt_Operation__c = operation;
        accKYCEvent.Crt_Account_Relationship__c = dsReq.Crt_Account_Relationship__c;
        accKYCEvent.Crt_Object__c = dsReq.Crt_Object__c;
        accKYCEvent.Crt_Payload__c = generatePayloadAsAString(dsReq, operation);
        accKYCEvent.Crt_Type__c = dsReq.Crt_Type__c;
        return accKYCEvent;
    }

    /**
     * Provides the class name for logging purposes.
     * 
     * @return String The class name 'Crt_PFEventMapper_Account' for use in log entries
     */
    public override String getClassNameForLoggin(){
        return CLASS_NAME;
    }
}