/**
 * 
 * This class is responsible for mapping downstream requests of type SAccount Update / Create
 * It is abstract since the logic for create / update is the same and only Platform event are different.
 * Hence Platform event is managed in subclasses while the payload is managed here
 * 
 */
public inherited sharing abstract class Crt_PFEventMapper_SAccount extends Crt_PFEventMapper_Abstract{
    public static final string TYPE_CMAX = 'CMax';
    
    private static final String MANAGED_SERVICES_FEE_SCOPE = 'managedServicesFeesScopeValue';
    private static final String MANAGED_SERVICES_FEE = 'manageServicesFeesValue';
    private static final String DSP_FEE = 'DsPfeesValue';
    
    
    private static Crt_PFEventMapper_SAccountUpdate INSTANCE;

    private List<QuoteLineItem> commercialProposalLineItems;
    
    private List<vlocity_cmt__Subscription__c> subscriptionsRelatedToDownstreamRequests;

    private static final String SPONSORED_PRODUCTS = 'Sponsored Products';
    private static final String ONSITE_DISPLAY = 'Onsite Display';
    private static final String OFFSITE = 'OffSite';
    private static final String INDIRECT_SERVICE_ACCOUNT_CREATION = 'Indirect Service Account Creation';
    private static final String INDIRECT_SERVICE_ACCOUNT_UPDATED = 'Indirect Service Account Updated';

    public Crt_PFEventMapper_SAccount(List<Crt_Downstream_Request__c> allDownstreamRequests){
        super(allDownstreamRequests);
    }

    public override Object computePayload(Crt_Downstream_Request__c downstreamRequestToMap , String downstreamRequestOperation){
        if(downstreamRequestToMap.Crt_Type__c == INDIRECT_SERVICE_ACCOUNT_CREATION || downstreamRequestToMap.Crt_Type__c == INDIRECT_SERVICE_ACCOUNT_UPDATED){
            Crt_DReq_PFEvent_Payloads_Wrap.IndirectServiceAccount_DTO sAccount = new Crt_DReq_PFEvent_Payloads_Wrap.IndirectServiceAccount_DTO();
            sAccount.AccountName = cleanString(downstreamRequestToMap.Crt_Service_Account__r?.Name);
            sAccount.Country     = cleanString(downstreamRequestToMap.Crt_Service_Account__r?.Crt_Platform_Country__c);
            sAccount.SAGuid      = cleanString(downstreamRequestToMap.Crt_Service_Account__r?.Crt_SF1_GUID__c);
            sAccount.Type        = cleanString(downstreamRequestToMap.Crt_Type__c);
            return sAccount;
         }
        Crt_DReq_PFEvent_Payloads_Wrap.ServiceAccount_DTO sAccount = new Crt_DReq_PFEvent_Payloads_Wrap.ServiceAccount_DTO();
        sAccount.Type        = cleanString(downstreamRequestToMap.Crt_Type__c);
        sAccount.AccountName = cleanString(downstreamRequestToMap.Crt_Service_Account__r?.Name);
        sAccount.Country     = cleanString(downstreamRequestToMap.Crt_Service_Account__r?.Crt_Platform_Country__c);
        sAccount.SAGuid      = cleanString(downstreamRequestToMap.Crt_Service_Account__r?.Crt_SF1_GUID__c);
        sAccount.AccountType = cleanString(downstreamRequestToMap.Crt_Service_Account__r?.Crt_Platform_Account_Type__c);
        sAccount.Crt_Currency= cleanString(downstreamRequestToMap.Crt_Service_Account__r?.Crt_Campaign_Currency__c);
        sAccount.TimeZone    = cleanString(downstreamRequestToMap.Crt_Service_Account__r?.Crt_Time_Zone__c);
        sAccount.ClientStatus = cleanString(downstreamRequestToMap.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_Client_Status__c);

        // --------------------
        // Fees (nested object)
        // --------------------
        
        // prepare map

        List<QuoteLineItem> commercialProposalsLineItems = getCommercialProposalsLineItems();
        Map<String, String> mapDSPValues = createDSPValuesMap(downstreamRequestToMap , commercialProposalsLineItems);

        // Set to wrapper
        sAccount.Fees = new Crt_DReq_PFEvent_Payloads_Wrap.Fees();
        String managedService = cleanString(mapDSPValues.get(MANAGED_SERVICES_FEE_SCOPE));
        
        sAccount.Fees.DspFeeAmount           = cleanString(mapDSPValues.get(DSP_FEE));
        sAccount.Fees.ManageServiceFeeAmount = cleanString(mapDSPValues.get(MANAGED_SERVICES_FEE));
        sAccount.Fees.ManagedServicesFeesScope = cleanString(managedService);

        sAccount.Fees.ManageServicesFeesScopeOnsite = managedService.containsIgnoreCase(SPONSORED_PRODUCTS); // If MANAGED_SERVICES_FEE_SCOPE contains "Onsite Display" => TRUE, else FALSE
        sAccount.Fees.ManageServicesFeesScopeDisplay = managedService.containsIgnoreCase(ONSITE_DISPLAY); // If MANAGED_SERVICES_FEE_SCOPE contains "Onsite Display" => TRUE, else FALSE
        sAccount.Fees.ManageServicesFeesScopeoffsite = managedService.containsIgnoreCase(OFFSITE); // If MANAGED_SERVICES_FEE_SCOPE contains "OffSite" => TRUE, else FALSE

        sAccount.ContractGUID = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_SF1_GUID__c);
        sAccount.Platform     = cleanString(downstreamRequestToMap.Crt_Platform__c);
        sAccount.PlatformID   = cleanString(downstreamRequestToMap.Crt_Service_Account__r?.Crt_Platform_ID__c);


        sAccount.OnBehalfCompany = cleanString(downstreamRequestToMap.Crt_Subscription__r?.vlocity_cmt__CurrentContractId__r?.Crt_Client_Legal_Entity__r?.Name);
        sAccount.PayorCompany = cleanString(downstreamRequestToMap.Crt_Subscription__r?.vlocity_cmt__CurrentContractId__r?.Crt_Payor__r?.Name);
        sAccount.SubscriptionID = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_SF1_GUID__c);

        // 962: Multipayor derived
        Integer serviceAccountSubscriptions = getServiceAccountSubscriptionCount(downstreamRequestToMap);        
        Boolean isMultiPayorAndHybrid = downstreamRequestToMap.Crt_Multipayor__c && downstreamRequestToMap.Crt_Service_Account__r.Crt_Hybrid_Account__c == 'Yes';
        Boolean isNotMultiPayorButHasSeveralSubscriptions = !downstreamRequestToMap.Crt_Multipayor__c && serviceAccountSubscriptions > 1;
        Boolean multiPayorValueToSend = isMultiPayorAndHybrid || isNotMultiPayorButHasSeveralSubscriptions;
        sAccount.Multipayor = multiPayorValueToSend;
        
        sAccount.Segment = cleanString(downstreamRequestToMap.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_Client_Segment__c);

        return sAccount;
    }


    private Integer getServiceAccountSubscriptionCount(Crt_Downstream_Request__c downStreamRequest){

        List<vlocity_cmt__Subscription__c> subscriptionList = getSubscriptionList();
        Integer subsriptionCount = 0;
        for(vlocity_cmt__Subscription__c loopSubscription : subscriptionList){
            if(loopSubscription.Crt_Service_Account__c == downStreamRequest.Crt_Service_Account__c){
                subsriptionCount++;
            }
        }
        return subsriptionCount;
    }


    private List<vlocity_cmt__Subscription__c> getSubscriptionList(){
        if(subscriptionsRelatedToDownstreamRequests == null){
            Map<Id , Crt_Downstream_Request__c> dsRequestsToExtractIds = new Map<Id , Crt_Downstream_Request__c>(allDownstreamRequests);
            subscriptionsRelatedToDownstreamRequests = Crt_DownstreamRequest_DAO.getCMAXSubscriptionOfDownstreamRequests(dsRequestsToExtractIds.keySet());
        }
        return subscriptionsRelatedToDownstreamRequests;
    }

    private List<QuoteLineItem> getCommercialProposalsLineItems(){
        // must be a singleton in case of several downstream requests of same time in same transaction
        if(commercialProposalLineItems == null){
            Set<Id> commercialProposalIds = new Set<Id>();
            for(Crt_Downstream_Request__c loopDownstreamRequests : allDownstreamRequests){
                Id quoteId = loopDownstreamRequests.Crt_Contract__r.vlocity_cmt__ActiveContractVersionId__r.CRT_QuoteId__c;
                if(String.isNotBlank(quoteId)){
                    commercialProposalIds.add(quoteId);
                }
            }
            commercialProposalLineItems = Crt_DownstreamRequest_DAO.getQuoteLineItem(commercialProposalIds);
        }
        return commercialProposalLineItems;
    }


    private  Map<String, String> createDSPValuesMap(Crt_Downstream_Request__c dsReq ,List<QuoteLineItem> commercialProposalLineItems) {
        Map<String, String> mapDSPValues = new Map<String, String>();
        Id quoteId = dsReq.Crt_Contract__r?.vlocity_cmt__ActiveContractVersionId__r?.CRT_QuoteId__c;
        if(quoteId == null || Crt_Helper_CommonUtils.isEmptyList(commercialProposalLineItems)){
            return mapDSPValues;
        }
        for (QuoteLineItem cpLine : commercialProposalLineItems) {
            if (cpLine.QuoteId == quoteId && cpLine.Product2.ProductCode == 'DSP') {
                mapDSPValues.put(DSP_FEE, String.valueOf(cpLine.Crt_Percentage__c));
            }
            if (cpLine.QuoteId == quoteId && cpLine.Product2.ProductCode == 'CMS') {
                mapDSPValues.put(MANAGED_SERVICES_FEE, String.valueOf(cpLine.Crt_Percentage__c));
                mapDSPValues.put(MANAGED_SERVICES_FEE_SCOPE, cpLine.CRT_ServiceFeeScope__c);
            }
        }
        return mapDSPValues;
    }

}