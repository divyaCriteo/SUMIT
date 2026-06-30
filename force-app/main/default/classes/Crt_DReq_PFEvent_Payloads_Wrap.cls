public class Crt_DReq_PFEvent_Payloads_Wrap {

    public class Order_DTO{
        
        public OrderWrapper Order = new OrderWrapper();
        public OrderSubscription Subscription = new OrderSubscription();
        public List<OrderProductInfo> Product = new List<OrderProductInfo>();

    }


    public class Subscription_DTO{
        public SubscriptionBase Base;

        public Contract Contract;

        public BillingSetup BillingSetup;

        public PaymentMethod PM;

        public Client Client;

        public Agency Agency;

        public BuBillingAddress BuBillingAddress;
        
        public OAInformations OA;
    }

    
    public class ServiceAccount_DTO {
        // Root-level fields
        public String AccountName;
        public String AccountType;
        public String Crt_Currency; // The real name of this field is Currency, but it's a reserved one. It will be switched to currency during serialization
        public String Country;
        public String TimeZone;

        public Fees Fees;
        public String Type;
        public String ContractGUID;
        public String ClientStatus;
        public String Platform;
        public String SAGuid;
        public String PlatformID;
        public String OnBehalfCompany;
        public String PayorCompany;
        public String SubscriptionID;
        public Boolean Multipayor;
        public String Segment;
    }
    
    public class IndirectServiceAccount_DTO {
        // Root-level fields
        public String AccountName;
        public String Type;
        public String Country;
        public String SAGuid;
    }

    public class BillingContact_DTO{
        public SubscriptionBaseForBillingContact Subscription = new SubscriptionBaseForBillingContact();
        public List<SubscriptionContactRelationship> SubscriptionContactRelationship = new List<SubscriptionContactRelationship>();
    }


    public class LeadProductInterestUpdateDTO{
        public LeadProductInterestWrapper Lead = new LeadProductInterestWrapper();
    }

    public class LeadStatusUpdateDTO{
        public LeadStatusUpdateWrapper Lead = new LeadStatusUpdateWrapper();
    }

    public class LeadStatusUpdateWrapper{
        // The fieds must match the API Name of House CRM , Salesforce 0 (the "old" Salesforce of Criteo)
        // But since it is not allowed to have a class with __c fields, we will switch the names during serialization
        public String GUID_crm_sfdc_custom_field_api_name;
        public String Product_Interest_sfdc_custom_field_api_name;
        public String Status;
        public String Id;
        public Boolean TECH_MovedToSF1_sfdc_custom_field_api_name;
        public String ReasDisq_sfdc_custom_field_api_name;
    }

    public class LeadProductInterestWrapper{
        // The fieds must match the API Name of House CRM , Salesforce 0 (the "old" Salesforce of Criteo)
        // But since it is not allowed to have a class with __c fields, we will switch the names during serialization
        public String GUID_crm_sfdc_custom_field_api_name;
        public String Product_Interest_sfdc_custom_field_api_name;
        public String Status;
        public String Id;
        public Boolean TECH_MovedToSF1_sfdc_custom_field_api_name;
    }

    public class LeadReEngagementUpdateDTO {
        public LeadReEngagementUpdateWrapper Lead = new LeadReEngagementUpdateWrapper();
    }

    public class OrderWrapper{
        public String OrderGUID;
        public String OrderNumber;
        public String POnumber;
        public String OrderStatus;
        public String StartDate;
        public String EndDate;
        public String OrderCurrency;
    }

    public class LeadReEngagementUpdateWrapper {
        // ---- Custom fields (will map to __c during serialization) ----
        public String Id;
        public String NbEmployees_sfdc_custom_field_api_name;                 // NbEmployees__c
        public String Advertising_Budget_sfdc_custom_field_api_name;          // Advertising_Budget__c
        public String AgencyProductInterest_sfdc_custom_field_api_name;       // AgencyProductInterest__c
        public Boolean BackToMQLStatus_sfdc_custom_field_api_name;            // BackToMQLStatus__c
        public String Contact_type_sfdc_custom_field_api_name;                // Contact_type__c
        public String Consent_Grounds_aba_sfdc_custom_field_api_name;         // Consent_Grounds_aba__c
        public String Consent_Grounds_Last_Update_Date_sfdc_custom_field_api_name; // Consent_Grounds_Last_Update_Date__c
        public String device_id_sfdc_custom_field_api_name;                   // device_id__c
        public String Email_Last_Verification_Date_sfdc_custom_field_api_name; // Email_Last_Verification_Date__c
        public String Email_Status_sfdc_custom_field_api_name;                // Email_Status__c
        public String Invalid_Email_Address_Status_sfdc_custom_field_api_name; // Invalid_Email_Address_Status__c
        public String JobRole_sfdc_custom_field_api_name;                     // JobRole__c
        public String Country_sfdc_custom_field_api_name;                     // Country__c
        public String ReasDisq_sfdc_custom_field_api_name;                    // ReasDisq__c
        public String MainLanguage_crm_sfdc_custom_field_api_name;            // MainLanguage_crm__c
        public String Marketing_Source_sfdc_custom_field_api_name;            // Marketing_Source__c
        public Boolean MQL_sfdc_custom_field_api_name;                        // MQL__c
        public String MQL_Most_recent_date_sfdc_custom_field_api_name;        // MQL_Most_recent_date__c
        public String MQL_Timestamp_sfdc_custom_field_api_name;               // MQL_Timestamp__c
        public Boolean Newsletters_aba_sfdc_custom_field_api_name;            // Newsletters_aba__c
        public String Product_Interest_sfdc_custom_field_api_name;            // Product_Interest__c
        public String ReEngagement_sfdc_custom_field_api_name;                // ReEngagement__c
        public String ReEngagementDate_sfdc_custom_field_api_name;            // ReEngagementDate__c
        public String ReasonsForReEngage_sfdc_custom_field_api_name;          // ReasonsForReEngage__c
        public String Region_sfdc_custom_field_api_name;                      // Region__c
        public Boolean Request_Email_Opt_out_aba_sfdc_custom_field_api_name;  // Request_Email_Opt_out_aba__c
        public String LeadSourceDetail_sfdc_custom_field_api_name;            // LeadSourceDetail__c
        public String Sector_crm_sfdc_custom_field_api_name;                  // Sector_crm__c
        public String SelfAttributedSource_sfdc_custom_field_api_name;        // SelfAttributedSource__c
        public String Self_Attributed_Source_Normalized_sfdc_custom_field_api_name; // Self_Attributed_Source_Normalized__c
        public String SeniorityLevel_crm_sfdc_custom_field_api_name;          // SeniorityLevel_crm__c
        public String SubVertical_crm_sfdc_custom_field_api_name;             // SubVertical_crm__c
        public String PardotUniqueVisitorsUV_sfdc_custom_field_api_name;      // PardotUniqueVisitorsUV__c
        public String utm_campaign_sfdc_custom_field_api_name;                // utm_campaign__c
        public String utm_content_sfdc_custom_field_api_name;                 // utm_content__c
        public String utm_medium_sfdc_custom_field_api_name;                  // utm_medium__c
        public String utm_Paid_Media_Detail_sfdc_custom_field_api_name;       // utm_Paid_Media_Detail__c
        public String utm_source_sfdc_custom_field_api_name;                  // utm_source__c
        public String utm_campaign_concat_sfdc_custom_field_api_name;         // utm_campaign_concat__c
        public String VerticalLevel1_crm_sfdc_custom_field_api_name;          // VerticalLevel1_crm__c
        public Boolean Webinars_and_Events_aba_sfdc_custom_field_api_name;    // Webinars_and_Events_aba__c
        public Boolean TECH_MovedToSF1_sfdc_custom_field_api_name = false;    // TECH_MovedToSF1__c

        // ---- Standard / non-__c (kept as-is; dotted names flattened) ----
        public String Address;
        public String Street;
        public String Country;        // standard Country (distinct from Country__c above)
        public String State;
        public String PostalCode;
        public String City;
        public String Company;
        public String Email;
        public String Title;
        public String OwnerId;
        public String Owner_Name;     // Owner.Name
        public String Owner_Email;    // Owner.Email
        public String RecordTypeId;
        public String Status;
        public String MobilePhone;
        public String Name;
        public String Salutation;
        public String FirstName;
        public String LastName;
        public Boolean HasOptedOutOfEmail;
        public String LeadSource;
        public String Website;
    }




    public class OrderSubscription{
        public String SubscriptionGUID;
    }

    
    public class OrderProductInfo {
        public String OrderProductName;
        public String BillingFrequency;
        public String StartDate;
        public String EndDate;
        public Decimal Amount;
        public Decimal Percentage;
    }


    // Nested "Fees" object
    public class Fees {
        public String DspFeeAmount;
        public String ManageServiceFeeAmount;
        public String ManagedServicesFeesScope;

        public Boolean ManageServicesFeesScopeOnsite;
        public Boolean ManageServicesFeesScopeDisplay;
        public Boolean ManageServicesFeesScopeoffsite;
    }
    
    public class SubscriptionBase {
        public String GUID;
        public String Name;
    }

    public class SubscriptionContactRelationship {
        public String ContactGUID;
        public String FirstName;
        public String LastName;
        public String Email;
        public String ContactStatus;
        public String LastModifiedDateForBRIM;
        public String SCRGUID;
    }

    public class SubscriptionBaseForBillingContact {
        public String GUID;
    }

    public class OAInformations{
        public SA SA = new SA();
        public Billing Billing = new Billing();
        public Analytics Analytics = new Analytics();
        public TechnicalInformations Tech = new TechnicalInformations();
    }

    public class Agency{
        public AgencyBase Base = new AgencyBase();
        public BillingAddress BillingAddress = new BillingAddress();
        public ShippingAddress ShippingAddress = new ShippingAddress();
        public TechnicalInformations Tech = new TechnicalInformations();
        public DnBInfo DB = new DnBInfo();
    }


    public class Client {
        public ClientBase Base = new ClientBase();
        public BillingAddress BillingAddress = new BillingAddress();
        public ShippingAddress ShippingAddress = new ShippingAddress();
        public Credit Credit = new Credit();
        public DnBInfo DB = new DnBInfo();
        public TechnicalInformations Tech = new TechnicalInformations();
    }
    
    public class Contract {
        public String StartDate;
        public String EndDate;
        public String PayorGUID;
        public String Crt_Currency; // The real name of this field is Currency, but it's a reserved one. It will be switched to currency during serialization
        public String APPaymentTerm;
        public String ARPaymentTerm;
        public String PrincipalContractRef;
        public String OperationalContractRef;
        public String HybridAccount;
        public String SequentialLiability;
        public String NettingOption;
        public String SelfInvoicing;

        public Boolean ManualFinanceSetupRequired;

        public String CriteoEntity;
        public String AccountType;
        public String POnumber;
        public String GlobalContractReference;
        public Boolean PPC;
    }


    
    public class BillingSetup {
        public String GroupingOption;
        public String SubcriptionStatus;
        public String SendBillOption;
        public String CustomBillingGroup;
        public String SplitOption;
        public String BillingGroupName;
        public String BillingGroupId;
    }

    
    public class PaymentMethod {
        public String PaymentMethod;
        public String StripeID;
    }

    public class ClientLegalEntity{
        public ClientBase Base;
    }
    
    public class ClientBase {
        public String GUID;
        public String Name;
        public String LocalName;
        public String AccountValidated;
        public String VATNumber;
        public String TAXVATPolicy;
        public String CompanyId;
        public String PoMandatory;
        public String ItalianRecipientCode;
        public String ItalianPECRecipientCertifiedEmail;
        public Boolean IRCNotApplicable;
        public Boolean UseClientAPPortal;
        public Boolean UseAIMIE;
        public Boolean ExcludePrereminders;
        public Boolean Excludefromdunning;
        public Boolean UseDigitalLetter;
    }

    public class AgencyBase {
        public String GUID;
        public String Name;
        public String LocalName;
        public String AccountValidated;
        public String VATNumber;
        public String TAXVATPolicy;
        public String CompanyId;
        public String PoMandatory;
        public String ItalianRecipientCode;
        public String ItalianPECRecipientCertifiedEmail;
        public Boolean IRCNotApplicable;
        public Boolean UseClientAPPortal;
        public Boolean UseAIMIE;
        public Boolean ExcludePrereminders;
        public Boolean Excludefromdunning;
        public Boolean UseDigitalLetter;
    }

    
    public class Credit {
        public String CreditSegment;
        public String LastCreditRiskReviewDate;
    }

    
    public class DnBInfo {
        public String DUNSNumber;
        public String DBStandardRating;
        public String DBPaydexScore;
        public String DBFailureScore;
    }

    public class TechnicalInformations {
        public String SalesforceLastModifiedDate;
    }

    
    public class BillingAddress {
        public String BillingStreet;
        public String BillingPostcode;
        public String BillingCity;
        public String BillingState;
        public String BillingCountry;
    }

    
    public class ShippingAddress {
        public Boolean SameBillingAddress;
        public String ShippingStreet;
        public String ShippingPostcode;
        public String ShippingCity;
        public String ShippingState;
        public String ShippingCountry;
    }

    
    public class BuBillingAddress {
        public String BUname;
        public String BUlocalname;
        public String AddressGUID;

        public String BillingStreet;
        public String BillingPostcode;
        public String BillingCity;
        public String BillingState;
        public String BillingCountry;
    }

    
    public class SA {
        public String GUID;
        public String RnDID;
        public String Name;
    }

    public class Billing {
        public String Platform;
        public String Country;
    }

    public class Analytics {
        public String Segment;
        public String OAGUID;
        public String OAName;
        public String Sales;
        public String AS_variable; // The real name of this field is AS, but it's a reserved one. It will be switched to AS during serialization
        public String Channel;
    }

    //SF1-28627 - Start
    public class PurchaseOrder_DTO {
        public String PoNumber;
        public String StartDate;
        public String EndDate;
        public String POLevel;
        public String POScope;
        public String Client;
    }
    //SF1-28627 - End
          
    //SF1-28998 - Start
    public class AccountKYCVerification_DTO {
        public String ServiceAccountGUID;
        public String Website;
        public String OperationalAccountGUID;
        public String OperationalAccountSegment;
        public String OperationalAccountManagedorSelfService;
        public String ServiceAccountPrimaryContact;
        public String LegalEntityName;
        public String LegalEntityGUID;
        public String LegalEntityCompanyIDType;
        public String LegalEntityCompanyIDNumber;
        public String LegalEntityCompanyVATNumber;
        public String LegalEntityStreet;
        public String LegalEntityCountryCode;
        public String LegalEntityCity;
        public String LegalEntityPostalCode;
        public String LegalEntityStateCode;
    }
    //SF1-28998 - End

}