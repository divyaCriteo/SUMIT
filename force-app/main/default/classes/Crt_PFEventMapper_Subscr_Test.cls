@IsTest
private class Crt_PFEventMapper_Subscr_Test {

    private static final String VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST = 'VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST';
    @TestSetup
    static void makeData(){
        Crt_Downstream_Request__c dreq = Crt_Test_Factory_DownstreamRequest.generateDownstreamRequest_Subscription(VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST);
        insert dreq;
    }

    @isTest
    private static void testMapping_Agency(){
        // Get Downstream Request ID that was created in setup...
        Crt_Downstream_Request__c dreq = [SELECT Id FROM Crt_Downstream_Request__c WHERE Crt_RD_SA_ID__c = :VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST];

        // Now Get It Populated
        List<Crt_Downstream_Request__c>  populatedDReq = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dreq.Id});

        
        // Let's take any of the Create / Update mapper : the mapping code is common, only the creation of the platform event is specific
        // We cannot take the Crt_PFEventMapper_Subscription mapper because it is abstract
        Crt_PFEventMapper_Abstract mapper = Crt_PFEventMapper_SubscrUpdate.getInstance(populatedDReq);

        // Get the Object that will be transformed in PayLoad
        // Extract the only Downstream Request
        Crt_Downstream_Request__c singlePopulatedDReq = populatedDReq.get(0);
        Crt_DReq_PFEvent_Payloads_Wrap.Subscription_DTO subscriptionDTO = (Crt_DReq_PFEvent_Payloads_Wrap.Subscription_DTO) mapper.computePayload(singlePopulatedDReq, null);

        // Now GO GO GO for verifying the mappings
        
        
        // BASE
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_SF1_GUID__c, subscriptionDTO.Agency.Base.GUID, 'Error: GUID mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.Name, subscriptionDTO.Agency.Base.Name, 'Error: Base.Name mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Name_Local__c, subscriptionDTO.Agency.Base.LocalName, 'Error: Base.LocalName mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Main_Status__c, subscriptionDTO.Agency.Base.AccountValidated, 'Error: Base.AccountValidated mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Company_VAT_Number__c, subscriptionDTO.Agency.Base.VATNumber, 'Error: Base.VATNumber mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.vlocity_cmt__TaxExemptionType__c, subscriptionDTO.Agency.Base.TAXVATPolicy, 'Error: Base.TAXVATPolicy mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Company_ID_Number__c, subscriptionDTO.Agency.Base.CompanyId, 'Error: Base.CompanyId mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Mandatory_PO__c, subscriptionDTO.Agency.Base.PoMandatory, 'Error: Base.PoMandatory mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Italian_Recipient_Code__c, subscriptionDTO.Agency.Base.ItalianRecipientCode, 'Error: Base.ItalianRecipientCode mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Italian_PEC_RecipientCertifiedEmail__c, subscriptionDTO.Agency.Base.ItalianPECRecipientCertifiedEmail, 'Error: Base.ItalianPECRecipientCertifiedEmail mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_IRC_NA__c, subscriptionDTO.Agency.Base.IRCNotApplicable, 'Error: Base.IRCNotApplicable mismatch');

        // BILLING ADDRESS
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.BillingStreet, subscriptionDTO.Agency.BillingAddress.BillingStreet, 'Error: BillingAddress.BillingStreet mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.BillingPostalCode, subscriptionDTO.Agency.BillingAddress.BillingPostcode, 'Error: BillingAddress.BillingPostcode mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.BillingCity, subscriptionDTO.Agency.BillingAddress.BillingCity, 'Error: BillingAddress.BillingCity mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.BillingCountryCode, subscriptionDTO.Agency.BillingAddress.BillingCountry, 'Error: BillingAddress.BillingCountry mismatch');

        // SHIPPING ADDRESS
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_SameAsBillingAddress__c, subscriptionDTO.Agency.ShippingAddress.SameBillingAddress, 'Error: ShippingAddress.SameBillingAddress mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.ShippingStreet, subscriptionDTO.Agency.ShippingAddress.ShippingStreet, 'Error: ShippingAddress.ShippingStreet mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.ShippingPostalCode, subscriptionDTO.Agency.ShippingAddress.ShippingPostcode, 'Error: ShippingAddress.ShippingPostcode mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.ShippingCity, subscriptionDTO.Agency.ShippingAddress.ShippingCity, 'Error: ShippingAddress.ShippingCity mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Subscription__r.Crt_Contracted_Agency__r.ShippingCountryCode, subscriptionDTO.Agency.ShippingAddress.ShippingCountry, 'Error: ShippingAddress.ShippingCountry mismatch');
    }


    @isTest
    private static void testMapping_Client(){
        // Get Downstream Request ID that was created in setup...
        Crt_Downstream_Request__c dreq = [SELECT Id FROM Crt_Downstream_Request__c WHERE Crt_RD_SA_ID__c = :VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST];

        // Now Get It Populated
        List<Crt_Downstream_Request__c>  populatedDReq = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dreq.Id});

        
        // Let's take any of the Create / Update mapper : the mapping code is common, only the creation of the platform event is specific
        // We cannot take the Crt_PFEventMapper_Subscription mapper because it is abstract
        Crt_PFEventMapper_Abstract mapper = Crt_PFEventMapper_SubscrUpdate.getInstance(populatedDReq);

        // Get the Object that will be transformed in PayLoad
        // Extract the only Downstream Request
        Crt_Downstream_Request__c singlePopulatedDReq = populatedDReq.get(0);
        Crt_DReq_PFEvent_Payloads_Wrap.Subscription_DTO subscriptionDTO = (Crt_DReq_PFEvent_Payloads_Wrap.Subscription_DTO) mapper.computePayload(singlePopulatedDReq, null);

        // Now GO GO GO for verifying the mappings
        
        
        // CLIENT BASE
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_SF1_GUID__c, subscriptionDTO.Client.Base.GUID, 'Error: Client.Base.GUID mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Name, subscriptionDTO.Client.Base.Name, 'Error: Client.Base.Name mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Name_Local__c, subscriptionDTO.Client.Base.LocalName, 'Error: Client.Base.LocalName mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Main_Status__c, subscriptionDTO.Client.Base.AccountValidated, 'Error: Client.Base.AccountValidated mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Company_VAT_Number__c, subscriptionDTO.Client.Base.VATNumber, 'Error: Client.Base.VATNumber mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.vlocity_cmt__TaxExemptionType__c, subscriptionDTO.Client.Base.TAXVATPolicy, 'Error: Client.Base.TAXVATPolicy mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Company_ID_Number__c, subscriptionDTO.Client.Base.CompanyId, 'Error: Client.Base.CompanyId mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Mandatory_PO__c, subscriptionDTO.Client.Base.PoMandatory, 'Error: Client.Base.PoMandatory mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Italian_Recipient_Code__c, subscriptionDTO.Client.Base.ItalianRecipientCode, 'Error: Client.Base.ItalianRecipientCode mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Italian_PEC_RecipientCertifiedEmail__c, subscriptionDTO.Client.Base.ItalianPECRecipientCertifiedEmail, 'Error: Client.Base.ItalianPECRecipientCertifiedEmail mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_IRC_NA__c, subscriptionDTO.Client.Base.IRCNotApplicable, 'Error: Client.Base.IRCNotApplicable mismatch');

        // CLIENT BILLING ADDRESS
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.BillingStreet, subscriptionDTO.Client.BillingAddress.BillingStreet, 'Error: Client.BillingAddress.BillingStreet mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.BillingPostalCode, subscriptionDTO.Client.BillingAddress.BillingPostcode, 'Error: Client.BillingAddress.BillingPostcode mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.BillingCity, subscriptionDTO.Client.BillingAddress.BillingCity, 'Error: Client.BillingAddress.BillingCity mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.BillingCountryCode, subscriptionDTO.Client.BillingAddress.BillingCountry, 'Error: Client.BillingAddress.BillingCountry mismatch');

        // CLIENT SHIPPING ADDRESS
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_SameAsBillingAddress__c, subscriptionDTO.Client.ShippingAddress.SameBillingAddress, 'Error: Client.ShippingAddress.SameBillingAddress mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.ShippingStreet, subscriptionDTO.Client.ShippingAddress.ShippingStreet, 'Error: Client.ShippingAddress.ShippingStreet mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.ShippingPostalCode, subscriptionDTO.Client.ShippingAddress.ShippingPostcode, 'Error: Client.ShippingAddress.ShippingPostcode mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.ShippingCity, subscriptionDTO.Client.ShippingAddress.ShippingCity, 'Error: Client.ShippingAddress.ShippingCity mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.ShippingCountryCode, subscriptionDTO.Client.ShippingAddress.ShippingCountry, 'Error: Client.ShippingAddress.ShippingCountry mismatch');

        // CLIENT CREDIT
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Credit_Segmentation__c, subscriptionDTO.Client.Credit.CreditSegment, 'Error: Client.Credit.CreditSegment mismatch');
        Assert.isTrue(String.isNotBlank(subscriptionDTO.Client.Credit.LastCreditRiskReviewDate), 'Error: Client.Credit.LastCreditRiskReviewDate should not be null');

        // CLIENT DB
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_DUNS_Number__c, subscriptionDTO.Client.DB.DUNSNumber, 'Error: Client.DB.DUNSNumber mismatch');
        Assert.areEqual(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Standard_Rating__c, subscriptionDTO.Client.DB.DBStandardRating, 'Error: Client.DB.DBStandardRating mismatch');
        Assert.areEqual(String.valueOf(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Paydex_Score__c), subscriptionDTO.Client.DB.DBPaydexScore, 'Error: Client.DB.DBPaydexScore mismatch');
        Assert.areEqual(String.valueOf(singlePopulatedDReq.Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Failure_Score__c), subscriptionDTO.Client.DB.DBFailureScore, 'Error: Client.DB.DBFailureScore mismatch');

        // CLIENT TECH
        Assert.isTrue(String.isNotBlank(subscriptionDTO.Client.Tech.SalesforceLastModifiedDate), 'Error: Client.Tech.SalesforceLastModifiedDate should not be blank');

        
    }
}