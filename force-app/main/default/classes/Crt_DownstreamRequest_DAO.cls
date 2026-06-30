public inherited sharing class Crt_DownstreamRequest_DAO {


    // CONSTANTS
    private static final List<String> CONTRACT_NAMES_LIST = new List<String>{
            Crt_PFEventMapper_Subscr.ACCOUNTS_PAYABLE_PAYMENT_TERMS,
            Crt_PFEventMapper_Subscr.ACCOUNTS_RECEIVABLE_PAYMENT_TERMS,
            Crt_PFEventMapper_Subscr.SEQUENTIAL_LIABILITY,
            Crt_PFEventMapper_Subscr.NETTING_OPTION,
            Crt_PFEventMapper_Subscr.SELF_INVOICING,
            Crt_PFEventMapper_Subscr.PAYMENT_METHOD,
            Crt_PFEventMapper_Subscr.CRITEO_BILLING_ENTITY,
            Crt_PFEventMapper_Subscr.BILLING_CURRENCY
    };




    
    /**
     *            _/\_
     *           ( o o )   🙏 PLEASE READ BEFORE MODIFYING THIS QUERY 🙏
     *            > ^ <
     *           /  _  \
     *          /__/ \__\
     * -----------------------------------------------------------------------------
     * This SOQL query has been deliberately structured and organized to ensure
     * readability, maintainability, and long-term supportability.
     *
     * Keep this ORGANIZED, readable, and maintainable.
     *
     * Any modification must strictly follow the existing logical grouping,
     * ordering, and formatting conventions.
     *
     * This is production-quality code and must be treated accordingly.
     * -----------------------------------------------------------------------------
     */
    public static List<Crt_Downstream_Request__c> retrieveDownstreamRequestsFromIds(Set<Id> setOfDownstreamRequestIds){
        List<Crt_Downstream_Request__c> listToReturn =
            [
                SELECT
                    /* =======================
                     Root (Base record)
                    ======================= */
                    Id,
                    Crt_Contract__c,
                    Crt_Operation__c,
                    Crt_Order__c,
                    Crt_Platform__c,
                    Crt_Previous_Downstream_Request__c,
                    Crt_RD_SA_ID__c,
                    Crt_Service_Account__c,
                    Crt_SF1_GUID__c,
                    Crt_Status_Description__c,
                    Crt_Subscription__c,
                    Crt_Type__c,
                    Crt_Multipayor__c,
                    Crt_Lead__c,
                    Crt_PurchaseOrder__c, //added as part of SF1-28627
                    Crt_Object__c,
                    Crt_Account_Relationship__c,

                    /* =======================
                        Contract
                        ======================= */
                    Crt_Contract__r.AccountId,
                    Crt_Contract__r.Crt_AP_PaymentTerm__c,
                    Crt_Contract__r.Crt_AR_PaymentTerm__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__c,
                    Crt_Contract__r.Crt_Contracted_Agency__c,
                    Crt_Contract__r.Crt_IO_Name__c,
                    Crt_Contract__r.Crt_Manual_Finance_Setup_Required__c,
                    Crt_Contract__r.Crt_Netting_Option__c,
                    Crt_Contract__r.Crt_Payor__c,
                    Crt_Contract__r.Crt_Self_Invoicing__c,
                    Crt_Contract__r.Crt_Sequential_Liability__c,
                    Crt_Contract__r.Crt_SF1_GUID__c,
                    Crt_Contract__r.Crt_Ship_To_Billing_Address__c,
                    Crt_Contract__r.Name,
                    Crt_Contract__r.vlocity_cmt__ActiveContractVersionId__c,

                    /* =======================
                        Contract > Account (related)
                        ======================= */
                    Crt_Contract__r.Account.Crt_Client_Type__c,
                    Crt_Contract__r.Account.Crt_Hybrid_Account__c,

                    /* =======================
                        Contract > Client Legal Entity (related)
                        ======================= */
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.BillingCity,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.BillingCountryCode,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.BillingPostalCode,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.BillingState,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.BillingStreet,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Qualification_Status__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Company_ID_Number__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Company_VAT_Number__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Credit_segmentation__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Current_Credit_Limit__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Custom_Credit_Limit_Change_Rationale__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_DUNS_Number__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Failure_Score__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_IRC_NA__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Italian_PEC_RecipientCertifiedEmail__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Italian_Recipient_Code__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Last_Credit_Risk_Review_Date__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Last_Modified_Date_for_BRIM__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Main_Status__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Mandatory_PO__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Name_Local__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Paydex_Score__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_SameAsBillingAddress__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_SF1_GUID__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Standard_Rating__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Name,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.ShippingCity,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.ShippingCountryCode,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.ShippingPostalCode,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.ShippingState,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.ShippingStreet,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.vlocity_cmt__TaxExemptionType__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_UCAP_Portal__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Use_AIMIE__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Exclude_Prereminders__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Exclude_from_dunning__c,
                    Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Use_Digital_Letter__c,

                    /* =======================
                        Contract > Contracted Agency (related)
                        ======================= */
                    Crt_Contract__r.Crt_Contracted_Agency__r.Crt_Qualification_Status__c,
                    Crt_Contract__r.Crt_Contracted_Agency__r.Crt_Client_Name__c,

                    /* =======================
                        Contract > Payor (related)
                        ======================= */
                    Crt_Contract__r.Crt_Payor__r.Crt_SF1_GUID__c,

                    /* =======================
                        Contract > Ship To Billing Address (related)
                        ======================= */
                    Crt_Contract__r.Crt_Ship_To_Billing_Address__r.Crt_Name_Local__c,
                    Crt_Contract__r.Crt_Ship_To_Billing_Address__r.Crt_SF1_GUID__c,
                    Crt_Contract__r.Crt_Ship_To_Billing_Address__r.Name,
                    Crt_Contract__r.Crt_Ship_To_Billing_Address__r.ShippingCity,
                    Crt_Contract__r.Crt_Ship_To_Billing_Address__r.ShippingCountryCode,
                    Crt_Contract__r.Crt_Ship_To_Billing_Address__r.ShippingPostalcode,
                    Crt_Contract__r.Crt_Ship_To_Billing_Address__r.ShippingState,
                    Crt_Contract__r.Crt_Ship_To_Billing_Address__r.ShippingStreet,

                    /* =======================
                        Contract > Active Contract Version (related)
                        ======================= */
                    Crt_Contract__r.vlocity_cmt__ActiveContractVersionId__r.Crt_Financial_Manual_Action__c,
                    Crt_Contract__r.vlocity_cmt__ActiveContractVersionId__r.Crt_Global_Contract_Reference__c,
                    Crt_Contract__r.vlocity_cmt__ActiveContractVersionId__r.Crt_PO_Number__c,
                    Crt_Contract__r.vlocity_cmt__ActiveContractVersionId__r.CRT_QuoteId__c,
                    Crt_Contract__r.vlocity_cmt__ActiveContractVersionId__r.Crt_Send_Bill_Option__c,

                    /* =======================
                        Contract > Parent Contract (related)
                        ======================= */
                    Crt_Contract__r.vlocity_cmt__ParentContractId__r.Crt_SF1_GUID__c,

                    /* =======================
                        Order
                        ======================= */
                    Crt_Order__r.ContractId,
                    Crt_Order__r.Crt_Replace_Previous_Order__c,
                    Crt_Order__r.Crt_SF1_GUID__c,
                    Crt_Order__r.Crt_TECH_Reference_Number__c,
                    Crt_Order__r.CurrencyIsoCode,
                    Crt_Order__r.EffectiveDate,
                    Crt_Order__r.EndDate,
                    Crt_Order__r.OrderNumber,
                    Crt_Order__r.Status,
                    Crt_Order__r.Crt_Sub_Status__c,
                    Crt_Order__r.Type,
                    Crt_Order__r.Crt_PO_Number__c,
                    Crt_Order__r.RecordTypeId,
                    /* =======================
                        Order > Opportunity (related)
                        ======================= */
                    Crt_Order__r.Opportunity.Crt_IO_Name__c,

                    /* =======================
                        Order > Parent Order (related)
                        ======================= */
                    Crt_Order__r.vlocity_cmt__ParentOrderId__r.id,

                    /* =======================
                        Previous Downstream Request
                        ======================= */
                    Crt_Previous_Downstream_Request__r.Crt_Status__c,

                    /* =======================
                        Service Account
                        ======================= */
                    Crt_Service_Account__r.Crt_Campaign_Currency__c,
                    Crt_Service_Account__r.Crt_Client_Segment__c,
                    Crt_Service_Account__r.Crt_Country__c,
                    Crt_Service_Account__r.Crt_Platform__c,
                    Crt_Service_Account__r.Crt_Platform_Account_Type__c,
                    Crt_Service_Account__r.Crt_Platform_Country__c,
                    Crt_Service_Account__r.Crt_Platform_ID__c,
                    Crt_Service_Account__r.Crt_SF1_GUID__c,
                    Crt_Service_Account__r.Crt_Time_Zone__c,
                    Crt_Service_Account__r.Name,
                    Crt_Service_Account__r.Crt_Hybrid_Account__c,
                    Crt_Service_Account__r.Website,

                    /* =======================
                        Service Account > Contact (related)
                        ======================= */
                    Crt_service_Account__r.vlocity_cmt__PrimaryContactId__r.Email,

                    /* =======================
                        Operations Account
                        ======================= */
                    Crt_Operations_Account__r.Crt_SF1_GUID__c,
                    Crt_Operations_Account__r.Crt_Client_Segment__c,
                    Crt_Operations_Account__r.Crt_Managed_Self_service_Account__c,

                    /* =======================
                        Legal Entity
                        ======================= */
                    Crt_LegalEntity__r.Crt_SF1_GUID__c,
                    Crt_LegalEntity__r.Name,
                    toLabel(Crt_LegalEntity__r.Crt_Company_ID_Type__c),
                    Crt_LegalEntity__r.Crt_Company_ID_Number__c,
                    Crt_LegalEntity__r.Crt_Company_VAT_Number__c,
                    Crt_LegalEntity__r.BillingStreet,
                    Crt_LegalEntity__r.BillingCountry,
                    Crt_LegalEntity__r.BillingCity,
                    Crt_LegalEntity__r.BillingPostalCode,
                    Crt_LegalEntity__r.BillingState,

                    /* =======================
                        Subscription
                        ======================= */
                    Crt_Subscription__r.Crt_BillingGroupName_Formula__c,
                    Crt_Subscription__r.Crt_Brim_Cutoff__c,
                    Crt_Subscription__r.Crt_Contract_Version__c,
                    Crt_Subscription__r.Crt_Custom_Billing_Group__c,
                    Crt_Subscription__r.Crt_Default_Criteo_Entity__c,
                    Crt_Subscription__r.Crt_Grouping_Option__c,
                    Crt_Subscription__r.Crt_Override_Criteo_Entity__c,
                    Crt_Subscription__r.Crt_Payment_Method__c,
                    Crt_Subscription__r.Crt_Send_Bill_Option__c,
                    Crt_Subscription__r.Crt_Service_Account__c,
                    Crt_Subscription__r.Crt_SF1_GUID__c,
                    Crt_Subscription__r.Crt_Split_Option__c,
                    Crt_Subscription__r.Crt_StripeID__c,
                    Crt_Subscription__r.CurrencyIsoCode,
                    Crt_Subscription__r.Name,
                    Crt_Subscription__r.vlocity_cmt__AccountId__c,
                    Crt_Subscription__r.vlocity_cmt__CurrentContractId__c,
                    Crt_Subscription__r.vlocity_cmt__EndDate__c,
                    Crt_Subscription__r.vlocity_cmt__StartDate__c,
                    Crt_Subscription__r.vlocity_cmt__Status__c,
                    Crt_Subscription__r.Crt_BillingGroupID__c,

                    /* =======================
                        Subscription > Contracted Agency (related)
                        ======================= */
                    Crt_Subscription__r.Crt_Contracted_Agency__r.BillingCity,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.BillingCountryCode,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.BillingPostalCode,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.BillingState,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.BillingStreet,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Company_ID_Number__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Company_VAT_Number__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_DUNS_Number__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Failure_Score__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_IRC_NA__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Italian_PEC_RecipientCertifiedEmail__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Italian_Recipient_Code__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Last_Modified_Date_for_BRIM__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Main_Status__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Mandatory_PO__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Name_Local__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Paydex_Score__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_SameAsBillingAddress__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_SF1_GUID__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Standard_Rating__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Name,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.ShippingCity,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.ShippingCountryCode,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.ShippingPostalCode,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.ShippingState,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.ShippingStreet,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.vlocity_cmt__TaxExemptionType__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_UCAP_Portal__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Use_AIMIE__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Exclude_Prereminders__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Exclude_from_dunning__c,
                    Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Use_Digital_Letter__c,

                    /* =======================
                        Subscription > Service Account (related)
                        ======================= */
                    Crt_Subscription__r.Crt_Service_Account__r.Crt_Country__c,
                    Crt_Subscription__r.Crt_Service_Account__r.Crt_Hybrid_Account__c,
                    Crt_Subscription__r.Crt_Service_Account__r.Crt_Last_Modified_Date_for_BRIM__c,
                    Crt_Subscription__r.Crt_Service_Account__r.Crt_Managed_Agency__c,
                    Crt_Subscription__r.Crt_Service_Account__r.Crt_Platform__c,
                    Crt_Subscription__r.Crt_Service_Account__r.Crt_Platform_ID__c,
                    Crt_Subscription__r.Crt_Service_Account__r.Crt_Revenue_Channel__c,
                    Crt_Subscription__r.Crt_Service_Account__r.Crt_SF1_GUID__c,
                    Crt_Subscription__r.Crt_Service_Account__r.Name,

                    /* =======================
                        Subscription > Account (related)
                        ======================= */
                    Crt_Subscription__r.vlocity_cmt__AccountId__r.Crt_ASEmail__c,
                    Crt_Subscription__r.vlocity_cmt__AccountId__r.Crt_Client_Segment__c,
                    Crt_Subscription__r.vlocity_cmt__AccountId__r.Crt_Country__c,
                    Crt_Subscription__r.vlocity_cmt__AccountId__r.Crt_Last_Modified_Date_for_BRIM__c,
                    Crt_Subscription__r.vlocity_cmt__AccountId__r.Crt_Revenue_Channel__c,
                    Crt_Subscription__r.vlocity_cmt__AccountId__r.Crt_SalesEmail__c,
                    Crt_Subscription__r.vlocity_cmt__AccountId__r.Crt_SF1_GUID__c,
                    Crt_Subscription__r.vlocity_cmt__AccountId__r.Name,
                    Crt_Subscription__r.vlocity_cmt__AccountId__r.Crt_Client_Status__c,

                    /* =======================
                        Subscription > Current Contract (related)
                        ======================= */
                    Crt_Subscription__r.vlocity_cmt__CurrentContractId__r.Crt_Client_Legal_Entity__c,
                    Crt_Subscription__r.vlocity_cmt__CurrentContractId__r.Crt_Client_Legal_Entity__r.Crt_SF1_GUID__c,
                    Crt_Subscription__r.vlocity_cmt__CurrentContractId__r.Crt_Client_Legal_Entity__r.Name,
                    Crt_Subscription__r.vlocity_cmt__CurrentContractId__r.Crt_Payor__r.Crt_SF1_GUID__c,
                    Crt_Subscription__r.vlocity_cmt__CurrentContractId__r.Crt_Payor__r.Name,

                    /* =======================
                        Subscription > Contract Version (related)
                        ======================= */
                    Crt_Subscription__r.Crt_Contract_Version__r.Crt_Pay_Per_Cons_PPC__c,

                    /* =======================
                        Lead (related)
                        ======================= */
                    Crt_Lead__r.Crt_SourceMigrationID__c,
                    Crt_Lead__r.Crt_MigrationPhase__c,
                    Crt_Lead__r.Crt_SF1_GUID__c,
                    Crt_Lead__r.Status,
                    Crt_Lead__r.Crt_Lead_Sub_Status__c,
                    Crt_Lead__r.Crt_No_of_Employees__c,
                    Crt_Lead__r.Address,
                    Crt_Lead__r.Street,
                    Crt_Lead__r.Country,
                    Crt_Lead__r.State,
                    Crt_Lead__r.PostalCode,
                    Crt_Lead__r.City,
                    Crt_Lead__r.Crt_Advertising_Budget__c,
                    Crt_Lead__r.Crt_AgencyProductInterest__c,
                    Crt_Lead__r.Crt_Back_to_MQL__c,
                    Crt_Lead__r.Company,
                    Crt_Lead__r.Crt_Client_Type__c,
                    Crt_Lead__r.Crt_Consent_Grounds__c,
                    Crt_Lead__r.Crt_Consent_Grounds_Date__c,
                    Crt_Lead__r.Crt_device_id__c,
                    Crt_Lead__r.Email,
                    Crt_Lead__r.Crt_Email_Last_Verification_Date__c,
                    Crt_Lead__r.Crt_Email_Status__c,
                    Crt_Lead__r.Crt_Invalid_Email_Address_Reason__c,
                    Crt_Lead__r.Crt_Seniority_Level__c,
                    Crt_Lead__r.Title,
                    Crt_Lead__r.Crt_Lead_Country__c,
                    Crt_Lead__r.OwnerId,
                    Crt_Lead__r.Owner.Name,
                    Crt_Lead__r.Owner.Email,
                    Crt_Lead__r.RecordTypeId,
                    Crt_Lead__r.Crt_Main_Language__c,
                    Crt_Lead__r.Crt_Marketing_Source__c,
                    Crt_Lead__r.MobilePhone,
                    Crt_Lead__r.Crt_MQL__c,
                    Crt_Lead__r.Crt_MQL_Most_Recent_Date__c,
                    Crt_Lead__r.Crt_MQL_Timestamp__c,
                    Crt_Lead__r.Name,
                    Crt_Lead__r.Salutation,
                    Crt_Lead__r.FirstName,
                    Crt_Lead__r.LastName,
                    Crt_Lead__r.Crt_Newsletters_aba__c,
                    Crt_Lead__r.HasOptedOutOfEmail,
                    Crt_Lead__r.Crt_Product_Interest__c,
                    Crt_Lead__r.Crt_ReEngagement__c,
                    Crt_Lead__r.Crt_ReEngagement_date__c,
                    Crt_Lead__r.Crt_Reason_For_ReEngage__c,
                    Crt_Lead__r.Crt_Region__c,
                    Crt_Lead__r.Crt_Request_Email_Opt_Out__c,
                    Crt_Lead__r.Crt_Lead_Source_Detail__c,
                    Crt_Lead__r.Crt_Sector__c,
                    Crt_Lead__r.Crt_Self_Attributed_Source__c,
                    Crt_Lead__r.Crt_Self_Attributed_Source_Normalized__c,
                    Crt_Lead__r.LeadSource,
                    Crt_Lead__r.Crt_Sub_Vertical__c,
                    Crt_Lead__r.Crt_Unique_Visitors__c,
                    Crt_Lead__r.Crt_utm_campaign__c,
                    Crt_Lead__r.Crt_utm_content__c,
                    Crt_Lead__r.Crt_utm_medium__c,
                    Crt_Lead__r.Crt_utm_Paid_Media_Detail__c,
                    Crt_Lead__r.Crt_utm_source__c,
                    Crt_Lead__r.Crt_Vertical__c,
                    Crt_Lead__r.Crt_Webinars_and_Events_aba__c,
                    Crt_Lead__r.Website,
                    /* =======================
                        Purchase Order (related) - added as part of SF1-28627
                        ======================= */
                    Crt_PurchaseOrder__r.Crt_PONumber__c,
                    Crt_PurchaseOrder__r.Crt_StartDate__c,
                    Crt_PurchaseOrder__r.Crt_EndDate__c,
                    Crt_PurchaseOrder__r.Crt_POLevel__c,
                    Crt_PurchaseOrder__r.Crt_POScope__c,
                    Crt_PurchaseOrder__r.Crt_ClientLegalEntity__r.Crt_SF1_GUID__c
                FROM
                    Crt_Downstream_Request__c
                WHERE
                    Id IN :setOfDownstreamRequestIds

        ];
        return listToReturn;
    }


    public static List<QuoteLineItem> getQuoteLineItem(Set<Id> commercialProposalIds) {
        return [
            SELECT
                Id,
                Product2Id,
                Product2.ProductCode,
                QuoteId,
                Crt_Percentage__c,
                CRT_ServiceFeeScope__c
            FROM
                QuoteLineItem
            WHERE
                QuoteId IN:commercialProposalIds
                AND
                (Product2.ProductCode = 'DSP' OR Product2.ProductCode = 'CMS')
        ];
    }

    public static List<vlocity_cmt__Subscription__c> getCMAXSubscriptionOfDownstreamRequests(Set<Id> downstreamRequestIds){
        return[
            SELECT
	            Id,
                Crt_Service_Account__c
            FROM
	            vlocity_cmt__Subscription__c
            WHERE
	            Crt_Service_Account__c IN (SELECT
                                            Crt_Service_Account__c
                                           FROM
                                            Crt_Downstream_Request__c
                                           WHERE
                                            Crt_Service_Account__r.Crt_Platform__c = :Crt_PFEventMapper_SAccount.TYPE_CMAX
                                            AND
                                            Id IN:downstreamRequestIds
                                            )
        ];
    }


    public static List<vlocity_cmt__ContractTerm__c> getContractTermsOfContracts(Set<Id> contractIds){
        return
        [
            SELECT
                Name,
                vlocity_cmt__ContractVersionId__c,
                Crt_Contract_Term_ApiName_Value__c
            FROM
                vlocity_cmt__ContractTerm__c
            WHERE
                vlocity_cmt__ContractVersionId__c in :contractIds AND Name in :CONTRACT_NAMES_LIST
        ];
    }

    public static List<Crt_Subscription_Contact_Relationship__c> getSubscriptionContactRelationshipListofSubscriptions(Set<Id> subscriptionIdSet){
        return
        [
            SELECT
                Id,
                Crt_Subscription__c,
                Crt_SF1_GUID__c,
                Crt_Integration_Status__c,
                Crt_Contact__c,
                Crt_Contact__r.Crt_SF1_GUID__c,
                Crt_Contact__r.FirstName,
                Crt_Contact__r.LastName,
                Crt_Contact__r.Email,
                Crt_Contact__r.vlocity_cmt__Status__c,
                Crt_Contact__r.Crt_Last_Modified_Date_for_BRIM__c
            FROM
                Crt_Subscription_Contact_Relationship__c
            WHERE
                Crt_Subscription__c IN:subscriptionIdSet
        ];
    }
}