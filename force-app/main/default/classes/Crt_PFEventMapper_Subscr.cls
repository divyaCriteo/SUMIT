/**
 * 
 * This class is responsible for mapping downstream requests of type Subscription Update / Create
 * It is abstract since the logic for create / update is the same and only Platform event are different.
 * Hence Platform event is managed in subclasses while the payload is managed here
 */
public inherited sharing abstract class Crt_PFEventMapper_Subscr extends Crt_PFEventMapper_Abstract{

    public Crt_PFEventMapper_Subscr(List<Crt_Downstream_Request__c> allDownstreamRequests){
        super(allDownstreamRequests);
    }

    public static final String ACCOUNTS_PAYABLE_PAYMENT_TERMS = 'Accounts Payable Payment Terms';
    public static final String ACCOUNTS_RECEIVABLE_PAYMENT_TERMS = 'Accounts Receivable Payment Terms';
    public static final String SEQUENTIAL_LIABILITY = 'Sequential Liability';
    public static final String NETTING_OPTION = 'Self-Billing?';
    public static final String SELF_INVOICING = 'Net Off?';
    public static final String PAYMENT_METHOD = 'Payment Method';
    public static final String CRITEO_BILLING_ENTITY = 'Criteo Billing Entity';
    public static final String BILLING_CURRENCY = 'Billing Currency';

    private Map<String , vlocity_cmt__ContractTerm__c> mapOfContractVersionIDAndTermSingleton;
    
    public override Object computePayload(Crt_Downstream_Request__c downstreamRequestToMap , String downstreamRequestOperation){
        Crt_DReq_PFEvent_Payloads_Wrap.Subscription_DTO subscription = new Crt_DReq_PFEvent_Payloads_Wrap.Subscription_DTO();

        subscription.Agency = computeAgency(downstreamRequestToMap);
        subscription.Base = computeSubscriptionBase(downstreamRequestToMap);
        subscription.Contract = computeContract(downstreamRequestToMap);
        subscription.BillingSetup = computeBillingSetup(downstreamRequestToMap);
        subscription.PM = computePaymentMethod(downstreamRequestToMap);
        subscription.OA = computeOAInformations(downstreamRequestToMap);
        subscription.BuBillingAddress = computeBuBillingAddress(downstreamRequestToMap);
        subscription.Client = computeClient(downstreamRequestToMap);

        return subscription;
    }

    public Crt_DReq_PFEvent_Payloads_Wrap.BuBillingAddress computeBuBillingAddress(Crt_Downstream_Request__c downstreamRequestToMap){
        Crt_DReq_PFEvent_Payloads_Wrap.BuBillingAddress buBillingAddress = new Crt_DReq_PFEvent_Payloads_Wrap.BuBillingAddress();
        buBillingAddress.BUname         = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Ship_To_Billing_Address__r?.Name); //SF1-22959
        buBillingAddress.BUlocalname    = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Ship_To_Billing_Address__r?.Crt_Name_Local__c); //SF1-22959
        buBillingAddress.AddressGUID    = cleanString(downstreamRequestToMap.Crt_Contract__r.Crt_Ship_To_Billing_Address__r.Crt_SF1_GUID__c);
        buBillingAddress.BillingStreet  = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Ship_To_Billing_Address__r?.ShippingStreet);
        buBillingAddress.BillingPostcode= cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Ship_To_Billing_Address__r?.ShippingPostalCode);
        buBillingAddress.BillingCity    = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Ship_To_Billing_Address__r?.ShippingCity);
        buBillingAddress.BillingState   = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Ship_To_Billing_Address__r?.ShippingState);
        buBillingAddress.BillingCountry = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Ship_To_Billing_Address__r?.ShippingCountryCode);        
        return buBillingAddress;
    }

    public Crt_DReq_PFEvent_Payloads_Wrap.SubscriptionBase computeSubscriptionBase(Crt_Downstream_Request__c downstreamRequestToMap){
        Crt_DReq_PFEvent_Payloads_Wrap.SubscriptionBase base = new Crt_DReq_PFEvent_Payloads_Wrap.SubscriptionBase();
        base.GUID = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_SF1_GUID__c);
        base.Name = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Name);
        return base;
    }


    private Crt_DReq_PFEvent_Payloads_Wrap.Contract computeContract(Crt_Downstream_Request__c downstreamRequestToMap){
        Id contractVersionId = downstreamRequestToMap.Crt_Subscription__r?.Crt_Contract_Version__c;
        Crt_DReq_PFEvent_Payloads_Wrap.Contract contractToReturn = new Crt_DReq_PFEvent_Payloads_Wrap.Contract();


        contractToReturn.StartDate              = cleanDateTime(downstreamRequestToMap.Crt_Subscription__r?.vlocity_cmt__StartDate__c);
        contractToReturn.EndDate                = cleanDateTime(downstreamRequestToMap.Crt_Subscription__r?.vlocity_cmt__EndDate__c);
        contractToReturn.PayorGUID              = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Payor__r?.Crt_SF1_GUID__c);
        contractToReturn.Crt_Currency           = getContractTermsFromContractVersionAndContractTermName(contractVersionId , BILLING_CURRENCY);
        contractToReturn.APPaymentTerm          = getContractTermsFromContractVersionAndContractTermName(contractVersionId , ACCOUNTS_PAYABLE_PAYMENT_TERMS);
        contractToReturn.ARPaymentTerm          = getContractTermsFromContractVersionAndContractTermName(contractVersionId , ACCOUNTS_RECEIVABLE_PAYMENT_TERMS);
        contractToReturn.PrincipalContractRef   = cleanString(downstreamRequestToMap.Crt_Contract__r?.vlocity_cmt__ParentContractId__r?.Crt_SF1_GUID__c);
        contractToReturn.OperationalContractRef = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_IO_Name__c);
        contractToReturn.HybridAccount          = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Service_Account__r?.Crt_Hybrid_Account__c);
        contractToReturn.SequentialLiability    = getContractTermsFromContractVersionAndContractTermName(contractVersionId , SEQUENTIAL_LIABILITY);
        contractToReturn.NettingOption          = getContractTermsFromContractVersionAndContractTermName(contractVersionId , NETTING_OPTION);
        contractToReturn.SelfInvoicing          = getContractTermsFromContractVersionAndContractTermName(contractVersionId , SELF_INVOICING);

        contractToReturn.ManualFinanceSetupRequired = cleanBoolean(downstreamRequestToMap?.Crt_Contract__r?.vlocity_cmt__ActiveContractVersionId__r?.Crt_Financial_Manual_Action__c);

        String overrideCE = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Override_Criteo_Entity__c);
        String defaultCE = getContractTermsFromContractVersionAndContractTermName(contractVersionId , CRITEO_BILLING_ENTITY);

        contractToReturn.CriteoEntity = String.isNotBlank(overrideCE) ? overrideCE : defaultCE;
        contractToReturn.AccountType = cleanString(downstreamRequestToMap.Crt_Contract__r?.Account?.Crt_Client_Type__c);
        contractToReturn.POnumber = cleanString(downstreamRequestToMap.Crt_Contract__r?.vlocity_cmt__ActiveContractVersionId__r?.Crt_PO_Number__c);
        contractToReturn.PPC = cleanBoolean(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contract_Version__r?.Crt_Pay_Per_Cons_PPC__c);
        contractToReturn.GlobalContractReference = cleanString(downstreamRequestToMap.Crt_Contract__r?.vlocity_cmt__ActiveContractVersionId__r?.Crt_Global_Contract_Reference__c);

        return contractToReturn;
    }

    private Crt_DReq_PFEvent_Payloads_Wrap.BillingSetup computeBillingSetup(Crt_Downstream_Request__c downstreamRequestToMap){
        Crt_DReq_PFEvent_Payloads_Wrap.BillingSetup billingSetup = new Crt_DReq_PFEvent_Payloads_Wrap.BillingSetup();

        billingSetup.GroupingOption     = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Grouping_Option__c);
        billingSetup.SubcriptionStatus  = cleanString(downstreamRequestToMap.Crt_Subscription__r?.vlocity_cmt__Status__c);
        billingSetup.SendBillOption     = cleanString(downstreamRequestToMap.Crt_Contract__r?.vlocity_cmt__ActiveContractVersionId__r?.Crt_Send_Bill_Option__c);
        billingSetup.CustomBillingGroup = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Custom_Billing_Group__c);
        billingSetup.SplitOption        = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Split_Option__c);
        billingSetup.BillingGroupName   = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_BillingGroupName_Formula__c);
        billingSetup.BillingGroupId     = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_BillingGroupID__c);

        return billingSetup;
    }


    private Crt_DReq_PFEvent_Payloads_Wrap.PaymentMethod computePaymentMethod(Crt_Downstream_Request__c downstreamRequestToMap){
        Id contractVersionId = downstreamRequestToMap.Crt_Subscription__r?.Crt_Contract_Version__c;
        Crt_DReq_PFEvent_Payloads_Wrap.PaymentMethod paymentMethod = new Crt_DReq_PFEvent_Payloads_Wrap.PaymentMethod();
        paymentMethod.PaymentMethod = getContractTermsFromContractVersionAndContractTermName(contractVersionId, PAYMENT_METHOD);
        paymentMethod.StripeID      = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_StripeID__c);
        return paymentMethod;
    }

    private Crt_DReq_PFEvent_Payloads_Wrap.Client computeClient(Crt_Downstream_Request__c downstreamRequestToMap){
        Crt_DReq_PFEvent_Payloads_Wrap.Client client = new Crt_DReq_PFEvent_Payloads_Wrap.Client();
        
        // Base
        client.Base.GUID                              = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_SF1_GUID__c);
        client.Base.Name                              = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Name);
        client.Base.LocalName                         = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Name_Local__c);
        client.Base.AccountValidated                  = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Main_Status__c);
        client.Base.VATNumber                         = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Company_VAT_Number__c);
        client.Base.TAXVATPolicy                      = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.vlocity_cmt__TaxExemptionType__c);
        client.Base.CompanyId                         = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Company_ID_Number__c);
        client.Base.PoMandatory                       = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Mandatory_PO__c);
        client.Base.ItalianRecipientCode              = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Italian_Recipient_Code__c);
        client.Base.ItalianPECRecipientCertifiedEmail = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Italian_PEC_RecipientCertifiedEmail__c);
        client.Base.IRCNotApplicable                  = cleanBoolean(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_IRC_NA__c);

        client.Base.UseClientAPPortal         = cleanBoolean(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_UCAP_Portal__c);
        client.Base.UseAIMIE                  = cleanBoolean(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Use_AIMIE__c);
        client.Base.ExcludePrereminders       = cleanBoolean(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Exclude_Prereminders__c);
        client.Base.Excludefromdunning        = cleanBoolean(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Exclude_from_dunning__c);
        client.Base.UseDigitalLetter          = cleanBoolean(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Use_Digital_Letter__c);

        // BillingAddress
        client.BillingAddress.BillingStreet   = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.BillingStreet);
        client.BillingAddress.BillingPostcode = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.BillingPostalCode);
        client.BillingAddress.BillingCity     = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.BillingCity);
        client.BillingAddress.BillingState    = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.BillingState);
        client.BillingAddress.BillingCountry  = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.BillingCountryCode);

        //Client.ShippingAddress
        client.ShippingAddress.SameBillingAddress = cleanBoolean(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_SameAsBillingAddress__c);
        client.ShippingAddress.ShippingStreet     = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.ShippingStreet);
        client.ShippingAddress.ShippingPostcode   = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.ShippingPostalCode);
        client.ShippingAddress.ShippingCity       = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.ShippingCity);
        client.ShippingAddress.ShippingState      = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.ShippingState);
        client.ShippingAddress.ShippingCountry    = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.ShippingCountryCode);


        
        //Client.prepareClientCredit
        client.Credit.CreditSegment            = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Credit_Segmentation__c);
        client.Credit.LastCreditRiskReviewDate = cleanDate(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Last_Credit_Risk_Review_Date__c);


        //Client.prepareClientDB
        client.DB.DUNSNumber       = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r.Crt_DUNS_Number__c);
        client.DB.DBStandardRating = cleanString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Standard_Rating__c);
        client.DB.DBPaydexScore    = cleanDecimalAsAString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Paydex_Score__c);
        client.DB.DBFailureScore   = cleanDecimalAsAString(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Failure_Score__c);

        //Client.prepareClientTech
        client.Tech.SalesforceLastModifiedDate = cleanDateTime(downstreamRequestToMap.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Last_Modified_Date_for_BRIM__c);
        
        return client;
    }

    private Crt_DReq_PFEvent_Payloads_Wrap.Agency computeAgency(Crt_Downstream_Request__c downstreamRequestToMap){
        Crt_DReq_PFEvent_Payloads_Wrap.Agency agency = new Crt_DReq_PFEvent_Payloads_Wrap.Agency();

        //Agency.Base
        agency.Base.GUID                              = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_SF1_GUID__c);
        agency.Base.Name                              = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Name);
        agency.Base.LocalName                         = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Name_Local__c);
        agency.Base.AccountValidated                  = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Main_Status__c);
        agency.Base.VATNumber                         = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Company_VAT_Number__c);
        agency.Base.TAXVATPolicy                      = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.vlocity_cmt__TaxExemptionType__c);
        agency.Base.CompanyId                         = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Company_ID_Number__c);
        agency.Base.PoMandatory                       = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Mandatory_PO__c);
        agency.Base.ItalianRecipientCode              = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Italian_Recipient_Code__c);
        agency.Base.ItalianPECRecipientCertifiedEmail = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Italian_PEC_RecipientCertifiedEmail__c);
        agency.Base.IRCNotApplicable                  = cleanBoolean(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_IRC_NA__c);

        agency.Base.UseClientAPPortal        = cleanBoolean(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_UCAP_Portal__c);
        agency.Base.UseAIMIE                 = cleanBoolean(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Use_AIMIE__c);
        agency.Base.ExcludePrereminders      = cleanBoolean(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Exclude_Prereminders__c);
        agency.Base.Excludefromdunning       = cleanBoolean(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Exclude_from_dunning__c);
        agency.Base.UseDigitalLetter         = cleanBoolean(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Use_Digital_Letter__c);


       //Agency.BillingAddress
        agency.BillingAddress.BillingStreet   = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.BillingStreet);
        agency.BillingAddress.BillingPostcode = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.BillingPostalCode);
        agency.BillingAddress.BillingCity     = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.BillingCity);
        agency.BillingAddress.BillingState    = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.BillingState);
        agency.BillingAddress.BillingCountry  = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.BillingCountryCode);

        //Agency.ShippingAddress
        agency.ShippingAddress.SameBillingAddress = cleanBoolean(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_SameAsBillingAddress__c);
        agency.ShippingAddress.ShippingStreet     = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.ShippingStreet);
        agency.ShippingAddress.ShippingPostcode   = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.ShippingPostalcode);
        agency.ShippingAddress.ShippingCity       = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.ShippingCity);
        agency.ShippingAddress.ShippingState      = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.ShippingState);
        agency.ShippingAddress.ShippingCountry    = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.ShippingCountryCode);

        // DB
        agency.DB.DUNSNumber       = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_DUNS_Number__c);
        agency.DB.DBStandardRating = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Standard_Rating__c);
        agency.DB.DBPaydexScore    = cleanDecimalAsAString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Paydex_Score__c);
        agency.DB.DBFailureScore   = cleanDecimalAsAString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Failure_Score__c);

        // Tech
        agency.Tech.SalesforceLastModifiedDate = cleanDateTime(downstreamRequestToMap.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Last_Modified_Date_for_BRIM__c);

        return agency;
    }


    private Crt_DReq_PFEvent_Payloads_Wrap.OAInformations computeOAInformations(Crt_Downstream_Request__c downstreamRequestToMap){
        Crt_DReq_PFEvent_Payloads_Wrap.OAInformations oaInfos = new Crt_DReq_PFEvent_Payloads_Wrap.OAInformations();
        
        // SA
        oaInfos.SA.GUID  = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Service_Account__r?.Crt_SF1_GUID__c);
        oaInfos.SA.RnDID = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Service_Account__r?.Crt_Platform_ID__c);
        oaInfos.SA.Name  = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Service_Account__r?.Name);
        
        // Billing
        oaInfos.Billing.Platform  = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_Service_Account__r?.Crt_Platform__c);
        oaInfos.Billing.Country   = cleanString(downstreamRequestToMap.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_Country__c);

        // Analytics
        oaInfos.Analytics.Segment         = cleanString(downstreamRequestToMap.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_Client_Segment__c);
        oaInfos.Analytics.OAGUID          = cleanString(downstreamRequestToMap.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_SF1_GUID__c);
        oaInfos.Analytics.OAName          = cleanString(downstreamRequestToMap.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Name);
        oaInfos.Analytics.Sales           = cleanString(downstreamRequestToMap.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_SalesEmail__c);
        oaInfos.Analytics.AS_variable     = cleanString(downstreamRequestToMap.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_ASEmail__c);
        oaInfos.Analytics.Channel         = cleanString(downstreamRequestToMap.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_Revenue_Channel__c);

        // Tech
        oaInfos.Tech.SalesforceLastModifiedDate = cleanDateTime(downstreamRequestToMap.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_Last_Modified_Date_for_BRIM__c);

        return oaInfos;
    }



    private String getContractTermsFromContractVersionAndContractTermName(Id contractVersionId , String contractTermName){
        // SINGLETON : if map not existing build it, so that it can be used in a for loop
        if(mapOfContractVersionIDAndTermSingleton == null){
            Set<Id> idsOfContractVersion = new Set<Id>();
            for(Crt_Downstream_Request__c loopDownstreamRequest : allDownstreamRequests){
                idsOfContractVersion.add(loopDownstreamRequest.Crt_Subscription__r.Crt_Contract_Version__c);
            }
            List<vlocity_cmt__ContractTerm__c> contractTerms = Crt_DownstreamRequest_DAO.getContractTermsOfContracts(idsOfContractVersion);

            mapOfContractVersionIDAndTermSingleton = new Map<String , vlocity_cmt__ContractTerm__c>();
            for(vlocity_cmt__ContractTerm__c loopContractTerm : contractTerms){
                // We fill the MAP with a KEY composed of concat(contract version ID , contract term name)
                String key = loopContractTerm.vlocity_cmt__ContractVersionId__c + loopContractTerm.Name;
                mapOfContractVersionIDAndTermSingleton.put(key , loopContractTerm);
            }
        }

        // Same as above but for retrieve process : we compute a KEY composed of concat(contract version ID , contract term name)
        String key = contractVersionId + contractTermName;
         
        vlocity_cmt__ContractTerm__c identifiedContractTerm = mapOfContractVersionIDAndTermSingleton.get(key);
        if(identifiedContractTerm != null){
            return cleanString(identifiedContractTerm.Crt_Contract_Term_ApiName_Value__c);
        }
        return '';
    }

    
}