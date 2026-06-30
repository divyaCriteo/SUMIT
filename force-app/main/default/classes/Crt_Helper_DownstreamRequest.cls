/*
    Class Name : Crt_Helper_DownstreamRequest
    Description : This class is used to call Helper layer of DownStream Request Trigger
    Author : Dinesh Kumar Voonna 
    Updated date : 28-Oct-2024
* Modifications Log
* Ver   Date         Author       Modification
* 1.1  07/29/2025   Subhashish   SF1-22959 Added POnumber to Contract Node & added BUname/BUlocalname to BuBillingAddress Node and queried corresponding fields in DOWNSTREAM_REQUEST_FIELDS
* 1.2  09/24/2025   Subhashish   SF1-23133 : Operational Contract Grouping Foundations 
* 1.3  09/30/2025   Kalyani      SF1-24887 : in OperationalContractRef replace the value from Crt_SF1_GUID__c to Crt_Contract__r.Crt_IO_Name__c
* 1.4  07/11/2025   Bartosz Jagiello     SF1-24634 : Order Flow - Order reference new management
* 1.5  07/11/2025   Jyotishna       SF1-25039 : Change Order submission payload
* 1.6  10/11/2025   Kalyani           SF1-25932 : Change Order submission payload Change
* 1.7  11/21/2025   Kalyani              SF1-26007 : add IO type check for Order Number type in reduceNode
* 1.8  25/11/2025   Norbert Kuczera(QTC) SF1-25376  : New field In Subscription event & Legal Entity event for Collection SideTrade usage
* 1.8  25/11/2025   Norbert Kuczera(QTC) SF1-25388  : [SF1] Order Init Event modification 
* 1.9  08/01/2026   Ayushman(QTC) SF1-22969  : [SF1] Added New field In Subscription event - Crt_BillingGroupID__c
* 1.10 28/01/2026   Mallesh(RUN) SF1-25217: Multipayor(Crt_Multipayor__c) set based on the selected Hybrid Account screen value for SA accounts.
* 1.11 18/02/206    Ratnakar Mahajan    SF1-27190 : SF1-SF0 Sync - Disqualification
* 1.12 18/02/206    Anurag Solanki      SF1-27189 : SF1-SF0 Sync - Lead Re-Engagement
*/
public inherited sharing class Crt_Helper_DownstreamRequest {

    private static Map<String, Object> queryBinds;
    private static JsonGenerator generator;
    private static final String CLASS_NAME = 'Crt_Helper_DownstreamRequest';
    private static final String ATM_ROLE_SALES = 'Sales';
    private static final String ATM_ROLE_AS = 'Account Strategist';
    private static final String TYPE_STRING = 'String';
    private static final String TYPE_BOOLEAN = 'Boolean';
    private static final String TYPE_NUMBER = 'Number'; 
    private static final String TYPE_ORDER_NUMBER = 'OrderNumber'; 
    private static final String DSP_FEE = 'DsPfeesValue'; 
    private static final String MANAGED_SERVICES_FEE_SCOPE = 'managedServicesFeesScopeValue';
    private static final String MANAGED_SERVICES_FEE = 'manageServicesFeesValue';
    private static Map<Id,Map<String,String>> accTeamMembershipEmailMap = new Map<Id,Map<String,String>>();
    public static Map<QuoteLineItem, string> mapCommercialProposalLineToProductCode = new Map<QuoteLineItem, string>();
    public static Map<Id, Integer> mapSAToSubscriptions = new Map<Id, Integer>();
    public static List<QuoteLineItem> commercialProposalLineItems = new List<QuoteLineItem>();
    public static List<vlocity_cmt__Subscription__c> serviceAccSubscriptions = new List<vlocity_cmt__Subscription__c>();
    private static final String DOWNSTREAM_REQUEST_FIELDS = 'Id,Crt_Status_Description__c,Crt_Type__c,Crt_SF1_GUID__c,Crt_RD_SA_ID__c,Crt_Platform__c,Crt_Previous_Downstream_Request__c,Crt_Previous_Downstream_Request__r.Crt_Status__c,' +
    'Crt_Contract__c,Crt_Contract__r.vlocity_cmt__ActiveContractVersionId__c,Crt_Contract__r.vlocity_cmt__ActiveContractVersionId__r.Crt_Send_Bill_Option__c,Crt_Contract__r.vlocity_cmt__ActiveContractVersionId__r.Crt_Financial_Manual_Action__c,Crt_Contract__r.vlocity_cmt__ActiveContractVersionId__r.CRT_QuoteId__c,Crt_Contract__r.Name,Crt_Contract__r.Crt_AP_PaymentTerm__c,Crt_Contract__r.Crt_AR_PaymentTerm__c,Crt_Contract__r.vlocity_cmt__ParentContractId__r.Crt_SF1_GUID__c,Crt_Contract__r.Crt_SF1_GUID__c,Crt_Contract__r.AccountId,Crt_Contract__r.Account.Crt_Hybrid_Account__c,Crt_Contract__r.Account.Crt_Client_Type__c,Crt_Contract__r.Crt_Sequential_Liability__c,Crt_Contract__r.Crt_Netting_Option__c,Crt_Contract__r.Crt_Self_Invoicing__c,Crt_Contract__r.Crt_Manual_Finance_Setup_Required__c,' +
    'Crt_Contract__r.Crt_Ship_To_Billing_Address__c,Crt_Contract__r.Crt_Ship_To_Billing_Address__r.Crt_SF1_GUID__c,Crt_Contract__r.Crt_Ship_To_Billing_Address__r.ShippingStreet,Crt_Contract__r.Crt_Ship_To_Billing_Address__r.ShippingPostalcode,Crt_Contract__r.Crt_Ship_To_Billing_Address__r.ShippingCity,Crt_Contract__r.Crt_Ship_To_Billing_Address__r.ShippingState,Crt_Contract__r.Crt_Ship_To_Billing_Address__r.ShippingCountryCode,Crt_Contract__r.Crt_Payor__c,Crt_Contract__r.Crt_Payor__r.Crt_SF1_GUID__c,'+
    'Crt_Contract__r.Crt_Client_Legal_Entity__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_SF1_GUID__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Name,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Name_Local__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Qualification_Status__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.vlocity_cmt__TaxExemptionType__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Company_VAT_Number__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Company_ID_Number__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Mandatory_PO__c,'+
    'Crt_Contract__r.Crt_Client_Legal_Entity__r.BillingStreet,Crt_Contract__r.Crt_Client_Legal_Entity__r.BillingPostalCode,Crt_Contract__r.Crt_Client_Legal_Entity__r.BillingCity,Crt_Contract__r.Crt_Client_Legal_Entity__r.BillingState,Crt_Contract__r.Crt_Client_Legal_Entity__r.BillingCountryCode,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Last_Modified_Date_for_BRIM__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Main_Status__c,'+
    'Crt_Contract__r.Crt_Client_Legal_Entity__r.ShippingStreet,Crt_Contract__r.Crt_Client_Legal_Entity__r.ShippingPostalCode,Crt_Contract__r.Crt_Client_Legal_Entity__r.ShippingCity,Crt_Contract__r.Crt_Client_Legal_Entity__r.ShippingState,Crt_Contract__r.Crt_Client_Legal_Entity__r.ShippingCountryCode,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_DUNS_Number__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Standard_Rating__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Paydex_Score__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Failure_Score__c,'+
    'Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_SameAsBillingAddress__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Credit_segmentation__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Current_Credit_Limit__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Custom_Credit_Limit_Change_Rationale__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Last_Credit_Risk_Review_Date__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Italian_Recipient_Code__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Italian_PEC_RecipientCertifiedEmail__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_IRC_NA__c,' +
    'Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_UCAP_Portal__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Use_AIMIE__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Exclude_Prereminders__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Exclude_from_dunning__c,Crt_Contract__r.Crt_Client_Legal_Entity__r.Crt_Use_Digital_Letter__c,'+
    'Crt_Contract__r.Crt_Contracted_Agency__c,Crt_Subscription__r.Crt_Contracted_Agency__r.vlocity_cmt__TaxExemptionType__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_DUNS_Number__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_SF1_GUID__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Standard_Rating__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Paydex_Score__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Failure_Score__c,Crt_Contract__r.Crt_Contracted_Agency__r.Crt_Client_Name__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Name_Local__c,Crt_Contract__r.Crt_Contracted_Agency__r.Crt_Qualification_Status__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Company_VAT_Number__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Company_ID_Number__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Mandatory_PO__c,'+
    'Crt_Subscription__r.Crt_Contract_Version__c,Crt_Subscription__r.Crt_Contracted_Agency__r.BillingStreet,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Main_Status__c,Crt_Subscription__r.Crt_Contracted_Agency__r.BillingPostalCode,Crt_Subscription__r.Crt_Contracted_Agency__r.BillingCity,Crt_Subscription__r.Crt_Contracted_Agency__r.BillingState,Crt_Subscription__r.Crt_Contracted_Agency__r.BillingCountryCode,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Last_Modified_Date_for_BRIM__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Name,'+
    'Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_SameAsBillingAddress__c,Crt_Subscription__r.Crt_Contracted_Agency__r.ShippingStreet,Crt_Subscription__r.Crt_Contracted_Agency__r.ShippingPostalCode,Crt_Subscription__r.Crt_Contracted_Agency__r.ShippingCity,Crt_Subscription__r.Crt_Contracted_Agency__r.ShippingState,Crt_Subscription__r.Crt_Contracted_Agency__r.ShippingCountryCode,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Italian_Recipient_Code__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Italian_PEC_RecipientCertifiedEmail__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_IRC_NA__c,'+
    'Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_UCAP_Portal__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Use_AIMIE__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Exclude_Prereminders__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Exclude_from_dunning__c,Crt_Subscription__r.Crt_Contracted_Agency__r.Crt_Use_Digital_Letter__c,'+
    'Crt_Subscription__r.Crt_Contract_Version__r.Crt_Pay_Per_Cons_PPC__c,'+
    'Crt_Service_Account__c,Crt_Service_Account__r.Crt_SF1_GUID__c,Crt_Service_Account__r.Crt_Platform_ID__c,Crt_Service_Account__r.Crt_Platform__c,Crt_Service_Account__r.Crt_Campaign_Currency__c,Crt_Service_Account__r.Crt_Client_Segment__c,Crt_Service_Account__r.Name,Crt_Service_Account__r.Crt_Platform_Country__c,Crt_Service_Account__r.Crt_Country__c,Crt_Service_Account__r.Crt_Time_Zone__c,Crt_Service_Account__r.Crt_Platform_Account_Type__c,' +                            
    'Crt_Subscription__c,Crt_Subscription__r.Crt_SF1_GUID__c,Crt_Subscription__r.Name,Crt_Subscription__r.vlocity_cmt__StartDate__c,Crt_Subscription__r.vlocity_cmt__EndDate__c,Crt_Subscription__r.CurrencyIsoCode,Crt_Subscription__r.Crt_Grouping_Option__c,Crt_Subscription__r.vlocity_cmt__Status__c,Crt_Subscription__r.vlocity_cmt__AccountId__r.Name,Crt_Subscription__r.vlocity_cmt__AccountId__r.Crt_Last_Modified_Date_for_BRIM__c,'+
    'Crt_Subscription__r.Crt_Send_Bill_Option__c,Crt_Subscription__r.Crt_Custom_Billing_Group__c,Crt_Subscription__r.Crt_Split_Option__c,Crt_Subscription__r.Crt_BillingGroupName_Formula__c,Crt_Subscription__r.Crt_Payment_Method__c,Crt_Subscription__r.Crt_StripeID__c,Crt_Subscription__r.Crt_Brim_Cutoff__c,Crt_Subscription__r.Crt_Override_Criteo_Entity__c,Crt_Subscription__r.Crt_Default_Criteo_Entity__c,'+
    'Crt_Subscription__r.Crt_Service_Account__c,Crt_Subscription__r.Crt_Service_Account__r.Crt_SF1_GUID__c,Crt_Subscription__r.Crt_Service_Account__r.Crt_Managed_Agency__c,Crt_Subscription__r.Crt_Service_Account__r.Crt_Platform_ID__c,Crt_Subscription__r.Crt_Service_Account__r.Crt_Platform__c,Crt_Subscription__r.Crt_Service_Account__r.Name,Crt_Subscription__r.Crt_Service_Account__r.Crt_Country__c,Crt_Subscription__r.Crt_Service_Account__r.Crt_Revenue_Channel__c,Crt_Subscription__r.Crt_Service_Account__r.Crt_Last_Modified_Date_for_BRIM__c,Crt_Subscription__r.vlocity_cmt__AccountId__r.Crt_SalesEmail__c,Crt_Subscription__r.vlocity_cmt__AccountId__r.Crt_ASEmail__c,Crt_Subscription__r.vlocity_cmt__AccountId__r.Crt_Revenue_Channel__c,' +
    'Crt_Subscription__r.vlocity_cmt__AccountId__c,Crt_Subscription__r.vlocity_cmt__CurrentContractId__c,Crt_Subscription__r.Crt_BillingGroupID__c, Crt_Subscription__r.Crt_Service_Account__r.Crt_Hybrid_Account__c,Crt_Subscription__r.vlocity_cmt__CurrentContractId__r.Crt_Client_Legal_Entity__c,Crt_Subscription__r.vlocity_cmt__CurrentContractId__r.Crt_Client_Legal_Entity__r.Crt_SF1_GUID__c,Crt_Subscription__r.vlocity_cmt__CurrentContractId__r.Crt_Client_Legal_Entity__r.Name, Crt_Subscription__r.vlocity_cmt__CurrentContractId__r.Crt_Payor__r.Crt_SF1_GUID__c, Crt_Subscription__r.vlocity_cmt__CurrentContractId__r.Crt_Payor__r.Name,Crt_Subscription__r.vlocity_cmt__AccountId__r.Crt_Country__c,Crt_Subscription__r.vlocity_cmt__AccountId__r.Crt_Client_Segment__c,Crt_Subscription__r.vlocity_cmt__AccountId__r.Crt_SF1_GUID__c,' +
    'Crt_Order__c,Crt_Order__r.Crt_SF1_GUID__c,Crt_Order__r.OrderNumber,Crt_Order__r.Status,Crt_Order__r.Crt_Sub_Status__c,Crt_Order__r.Crt_TECH_Reference_Number__c,Crt_Order__r.Crt_PO_Number__c,' +
    'Crt_Order__r.vlocity_cmt__ParentOrderId__r.id, Crt_Order__r.Type, Crt_Order__r.Crt_Replace_Previous_Order__c, Crt_Order__r.ContractId,'+
    'Crt_Order__r.EffectiveDate,Crt_Order__r.EndDate,Crt_Order__r.CurrencyIsoCode,Crt_Order__r.Opportunity.Crt_IO_Name__c,Crt_Operation__c,' +
    'Crt_Contract__r.Crt_Ship_To_Billing_Address__r.Crt_Name_Local__c,Crt_Contract__r.Crt_Ship_To_Billing_Address__r.Name,Crt_Contract__r.vlocity_cmt__ActiveContractVersionId__r.Crt_PO_Number__c,'+
    'Crt_Contract__r.vlocity_cmt__ActiveContractVersionId__r.Crt_Global_Contract_Reference__c,Crt_Contract__r.Crt_IO_Name__c,Crt_Service_Account__r.Crt_Hybrid_Account__c,Crt_Multipayor__c, ' +
    'Crt_Lead__c,Crt_Lead__r.Crt_SourceMigrationID__c,Crt_Lead__r.Crt_MigrationPhase__c,Crt_Lead__r.Crt_SF1_GUID__c,Crt_Lead__r.Status,Crt_Lead__r.Crt_Lead_Sub_Status__c, ' +
    'Crt_Lead__r.Crt_No_of_Employees__c, Crt_Lead__r.Address, Crt_Lead__r.Street, Crt_Lead__r.Country, Crt_Lead__r.State, Crt_Lead__r.PostalCode, Crt_Lead__r.City, Crt_Lead__r.Crt_Advertising_Budget__c, Crt_Lead__r.Crt_AgencyProductInterest__c, Crt_Lead__r.Crt_Back_to_MQL__c, Crt_Lead__r.Company, Crt_Lead__r.Crt_Client_Type__c, Crt_Lead__r.Crt_Consent_Grounds__c,' +
    'Crt_Lead__r.Crt_Consent_Grounds_Date__c, Crt_Lead__r.Crt_device_id__c, Crt_Lead__r.Email, Crt_Lead__r.Crt_Email_Last_Verification_Date__c, Crt_Lead__r.Crt_Email_Status__c, Crt_Lead__r.Crt_Invalid_Email_Address_Reason__c, Crt_Lead__r.Crt_Seniority_Level__c, Crt_Lead__r.Title, Crt_Lead__r.Crt_Lead_Country__c, Crt_Lead__r.OwnerId, Crt_Lead__r.Owner.Name,' + 
    'Crt_Lead__r.Owner.Email, Crt_Lead__r.RecordTypeId, Crt_Lead__r.Crt_Main_Language__c, Crt_Lead__r.Crt_Marketing_Source__c, Crt_Lead__r.MobilePhone, Crt_Lead__r.Crt_MQL__c, Crt_Lead__r.Crt_MQL_Most_Recent_Date__c, Crt_Lead__r.Crt_MQL_Timestamp__c, Crt_Lead__r.Name, Crt_Lead__r.Salutation, Crt_Lead__r.FirstName,' + 
    'Crt_Lead__r.LastName, Crt_Lead__r.Crt_Newsletters_aba__c, Crt_Lead__r.HasOptedOutOfEmail, Crt_Lead__r.Crt_Product_Interest__c, Crt_Lead__r.Crt_ReEngagement__c, Crt_Lead__r.Crt_ReEngagement_date__c, Crt_Lead__r.Crt_Reason_For_ReEngage__c, Crt_Lead__r.Crt_Region__c, Crt_Lead__r.Crt_Request_Email_Opt_Out__c, Crt_Lead__r.Crt_Lead_Source_Detail__c, Crt_Lead__r.Crt_Sector__c,' + 
    'Crt_Lead__r.Crt_Self_Attributed_Source__c, Crt_Lead__r.Crt_Self_Attributed_Source_Normalized__c, Crt_Lead__r.LeadSource, Crt_Lead__r.Crt_Sub_Vertical__c, Crt_Lead__r.Crt_Unique_Visitors__c, Crt_Lead__r.Crt_utm_campaign__c, Crt_Lead__r.Crt_utm_content__c, Crt_Lead__r.Crt_utm_medium__c, Crt_Lead__r.Crt_utm_Paid_Media_Detail__c, Crt_Lead__r.Crt_utm_source__c, Crt_Lead__r.Crt_Vertical__c, Crt_Lead__r.Crt_Webinars_and_Events_aba__c, Crt_Lead__r.Website ';
    private static final String ACCOUNT_TEAM_MEMBERSHIP_FIELDS = 'Id,Crt_Team_Role__c, Crt_Account__c, Crt_User__c, Crt_User__r.Email';
    private static final String ORDERITEM_FIELDS = 'Id,OrderId,Product2.Crt_SendtoBRIM__c , Product2.Name, vlocity_cmt__RecurringUOM__c, ServiceDate,EndDate, vlocity_cmt__FinancedAmountTotal__c, vlocity_cmt__OneTimeMargin__c';
    private static final String SUBSCRIPTION_CONTACT_RELATIONSHIP_FIELDS = 'Id, Crt_Subscription__c, Crt_SF1_GUID__c, Crt_Integration_Status__c, Crt_Contact__c, Crt_Contact__r.Crt_SF1_GUID__c, Crt_Contact__r.FirstName, Crt_Contact__r.LastName, Crt_Contact__r.Email, Crt_Contact__r.vlocity_cmt__Status__c, Crt_Contact__r.Crt_Last_Modified_Date_for_BRIM__c';
  private static final String COMMERCIAL_PROPOSAL_LINE_FIELDS = 'Id, Product2Id, Product2.ProductCode, QuoteId, Crt_Percentage__c,CRT_ServiceFeeScope__c';
    private static final String SUBSCRIPTION_FIELDS = 'Id, Crt_Service_Account__c';
    private static Map<String, vlocity_cmt__ContractTerm__c> contractTermMap = new Map<String, vlocity_cmt__ContractTerm__c>();
    private static final String ACCOUNTS_PAYABLE_PAYMENT_TERMS = 'Accounts Payable Payment Terms';
    private static final String ACCOUNTS_RECEIVABLE_PAYMENT_TERMS = 'Accounts Receivable Payment Terms';
    private static final String SEQUENTIAL_LIABILITY = 'Sequential Liability';
    private static final String NETTING_OPTION = 'Self-Billing?';
    private static final String SELF_INVOICING = 'Net Off?';
    private static final String PAYMENT_METHOD = 'Payment Method';
    private static final String CRITEO_BILLING_ENTITY = 'Criteo Billing Entity';
    private static final String BILLING_CURRENCY = 'Billing Currency';
    private static final String ONSITE_DISPLAY = 'Onsite Display';
    private static final String OFFSITE = 'OffSite';
    private static final String SPONSORED_PRODUCTS = 'Sponsored Products'; 
    private static final String STATUS_SUBMITTED = 'Submitted';
    private static final String STATUS_COMPLETED = 'Completed';
    private static final String STATUS_DRAFT = 'Draft';
    private static final String CHANGE_ORDER = 'Change order';
    private static final String STATUS_REPLACED = 'Replaced';
    
    /**
     * @description : Method to query list of DownStream Request 
     * @param : List of DownStream Request 
     * @return : void
    */
    public static list<Crt_Downstream_Request__c> getDSReqListBasedOnId(List<Id> dsReqIdList) {
        String queryFields = getQueryFields('Crt_Downstream_Request__c');
        queryBinds = new Map<String,Object>{'dsReqIdList' => dsReqIdList};
        return (list<Crt_Downstream_Request__c>)getSObjectList(queryFields,'Crt_Downstream_Request__c','Id=:dsReqIdList');
    }

    public static void getAccountTeamMembers(Set<Id> managedAgencySet) {
        Map<Id,Crt_Account_Team_Membership__c> teamMembershipMap;
        String queryFields = getQueryFields('Crt_Account_Team_Membership__c');
        queryBinds = new Map<String,Object>{'managedAgencySet' => managedAgencySet, 'roleNames' => new list<String>{ATM_ROLE_SALES,ATM_ROLE_AS}};
        
        for(Crt_Account_Team_Membership__c accTeamMember : (list<Crt_Account_Team_Membership__c>)getSObjectList(queryFields,'Crt_Account_Team_Membership__c','Crt_Account__c=:managedAgencySet AND Crt_Team_Role__c IN : roleNames AND Crt_User__c != null AND Crt_User__r.Email != null')) {
            accTeamMembershipEmailMap.put(accTeamMember.Crt_Account__c,accTeamEmailMap(accTeamMember));
        }
    }
    
    //SF1-463
    public static Map<Id, list<OrderItem>> getOrderVsOrderItemsMap(Set<Id> orderIdSet) {
        Map<Id, list<OrderItem>> orderIdVsOrderItemsMap = new Map<Id, list<OrderItem>>();
        list<OrderItem> orderItemList = getOrderItemListForOrderId(orderIdSet);
        for(OrderItem ordItem : orderItemList){
            if (!orderIdVsOrderItemsMap.containsKey(ordItem.OrderId )) {
                orderIdVsOrderItemsMap.put(ordItem.OrderId , new List<OrderItem>());
            }
            orderIdVsOrderItemsMap.get(ordItem.OrderId).add(ordItem);
        }
        
        return orderIdVsOrderItemsMap;
    }
    //SF1-463
    public static list<OrderItem> getOrderItemListForOrderId(Set<Id> orderIdSet) {
        String queryFields = getQueryFields('OrderItem');
        queryBinds = new Map<String,Object>{'orderIdSet' => orderIdSet};
        return (list<OrderItem>)getSObjectList(queryFields,'OrderItem','OrderId IN:orderIdSet and Product2.Crt_SendtoBRIM__c = \'Yes\'');
    }
    
    //SF1-383
    public static Map<Id, list<Crt_Subscription_Contact_Relationship__c>> getSubscriptionIdVsContactsMap(Set<Id> subscriptionIdSet) {
        Map<Id, list<Crt_Subscription_Contact_Relationship__c>> subscriptionIdVsSCRMap = new Map<Id, list<Crt_Subscription_Contact_Relationship__c>>();
        list<Crt_Subscription_Contact_Relationship__c> sCRList = getSCRListForSubscriptionId(subscriptionIdSet);
        for(Crt_Subscription_Contact_Relationship__c scr : sCRList){
            if (!subscriptionIdVsSCRMap.containsKey(scr.Crt_Subscription__c )) {
                subscriptionIdVsSCRMap.put(scr.Crt_Subscription__c , new List<Crt_Subscription_Contact_Relationship__c>());
            }
            subscriptionIdVsSCRMap.get(scr.Crt_Subscription__c).add(scr);
        }
        
        return subscriptionIdVsSCRMap;
    }
    
    //SF1-383
    public static list<Crt_Subscription_Contact_Relationship__c> getSCRListForSubscriptionId(Set<Id> subscriptionIdSet) {
        String queryFields = getQueryFields('Crt_Subscription_Contact_Relationship__c');
        queryBinds = new Map<String,Object>{'SubscriptionIdSet' => subscriptionIdSet};
        return (list<Crt_Subscription_Contact_Relationship__c>)getSObjectList(queryFields,'Crt_Subscription_Contact_Relationship__c','Crt_Subscription__c IN:subscriptionIdSet');
    }
    
  //SF1-962
    public static List<QuoteLineItem> getCPLines(Set<Id> commercialProposalIds) {
        String queryFields = getQueryFields('QuoteLineItem');
        queryBinds = new Map<String,Object>{'commercialProposalIds' => commercialProposalIds};
        return (list<QuoteLineItem>)getSObjectList(queryFields,'QuoteLineItem','QuoteId IN:commercialProposalIds and (Product2.ProductCode = \'DSP\' OR Product2.ProductCode = \'CMS\')');
    }

    //SF1-962
    public static List<vlocity_cmt__Subscription__c> getServiceAccountSubscriptions(Set<Id> serviceAccountIds) {
        String queryFields = getQueryFields('vlocity_cmt__Subscription__c');
        queryBinds = new Map<String,Object>{'serviceAccountIds' => serviceAccountIds};
        return (list<vlocity_cmt__Subscription__c>)getSObjectList(queryFields,'vlocity_cmt__Subscription__c','Crt_Service_Account__c IN:serviceAccountIds');
    }    

    public static void getContractTermsByName(Set<Id> contractIds) {
        String queryFields = 'Name,vlocity_cmt__ContractVersionId__c,Crt_Contract_Term_ApiName_Value__c';
        queryBinds = new Map<String,Object>{'contractIds' => contractIds, 'names' => new list<String>{ ACCOUNTS_PAYABLE_PAYMENT_TERMS, ACCOUNTS_RECEIVABLE_PAYMENT_TERMS, SEQUENTIAL_LIABILITY, NETTING_OPTION, SELF_INVOICING, PAYMENT_METHOD, CRITEO_BILLING_ENTITY, BILLING_CURRENCY}};
        
        for(vlocity_cmt__ContractTerm__c term : (list<vlocity_cmt__ContractTerm__c>)getSObjectList(queryFields,'vlocity_cmt__ContractTerm__c','vlocity_cmt__ContractVersionId__c in :contractIds AND Name in :names')) {
            contractTermMap.put(term.vlocity_cmt__ContractVersionId__c + term.name, term);
        }
    }

    private static Map<String,String> accTeamEmailMap(Crt_Account_Team_Membership__c accTeamMember) {
        Map<String,String> emailMap = new Map<String,String>();
        switch on accTeamMember.Crt_Team_Role__c {
            when 'Sales' {
                emailMap.put(ATM_ROLE_SALES,accTeamMember.Crt_User__r.Email);
            } 
            when 'Account Strategist' {
                emailMap.put(ATM_ROLE_AS,accTeamMember.Crt_User__r.Email);
            }
        }
        return emailMap;
    }

    private static list<SObject> getSObjectList(String fields, String objectName, String whereClause) {
        String strFieldsQuery = 'select ' + fields + ' from ' + objectName;
        String strWhereQuery =  whereClause != null ?  ' where '+ whereClause : '';
        String strFinalQuery = strFieldsQuery + strWhereQuery;
        
        return Database.queryWithBinds(strFinalQuery,queryBinds,AccessLevel.SYSTEM_MODE);
    }

    private static String getQueryFields(String objectName) {
        String fields;

        switch on objectName { 
            when 'Crt_Downstream_Request__c' {
                fields = DOWNSTREAM_REQUEST_FIELDS;
            }
            when 'Crt_Account_Team_Membership__c' {
                fields = ACCOUNT_TEAM_MEMBERSHIP_FIELDS;
            }
            when 'OrderItem' { //SF1-463
                fields = ORDERITEM_FIELDS;
            }
            when 'Crt_Subscription_Contact_Relationship__c' { //SF1-383
                fields = SUBSCRIPTION_CONTACT_RELATIONSHIP_FIELDS;
            }
            when 'QuoteLineItem' { //SF1-962
                fields = COMMERCIAL_PROPOSAL_LINE_FIELDS;
            }
            when 'vlocity_cmt__Subscription__c' { //SF1-962
                fields = SUBSCRIPTION_FIELDS;
            }
        }
        return fields;
    }

    public static string preparePayloadForServiceAccount(Crt_Downstream_Request__c dsReq) {
        string payload = '';
        generator = Json.createGenerator(true);
        try {
            generator.writeStartObject();

            generator.writeStringField('AccountName', (String)reduceNode(TYPE_STRING,dsReq.Crt_Service_Account__r?.Name ));
            generator.writeStringField('AccountType', (String)reduceNode(TYPE_STRING,dsReq.Crt_Service_Account__r?.Crt_Platform_Account_Type__c));
            generator.writeStringField('Currency', (String)reduceNode(TYPE_STRING,dsReq.Crt_Service_Account__r?.Crt_Campaign_Currency__c));
            generator.writeStringField('Country', (String)reduceNode(TYPE_STRING,dsReq.Crt_Service_Account__r?.Crt_Platform_Country__c));
            generator.writeStringField('TimeZone', (String)reduceNode(TYPE_STRING,dsReq.Crt_Service_Account__r?.Crt_Time_Zone__c));
            
            generator.writeFieldName('Fees');
            generator.writeStartObject();
            //962
            Map<String, String> mapDSPValues = createDSPValuesMap(dsReq);
            String managedService = (String)reduceNode(TYPE_STRING,mapDSPValues.get(MANAGED_SERVICES_FEE_SCOPE));
            generator.writeStringField('DspFeeAmount', (String)reduceNode(TYPE_STRING,mapDSPValues.get(DSP_FEE)));
            generator.writeStringField('ManageServiceFeeAmount', (String)reduceNode(TYPE_STRING,mapDSPValues.get(MANAGED_SERVICES_FEE)));
            generator.writeStringField('ManagedServicesFeesScope', managedService);
            generator.writeBooleanField('ManageServicesFeesScopeOnsite', managedService.containsIgnoreCase(SPONSORED_PRODUCTS)); // If MANAGED_SERVICES_FEE_SCOPE contains "Onsite Display" => TRUE, else FALSE
            generator.writeBooleanField('ManageServicesFeesScopeDisplay', managedService.containsIgnoreCase(ONSITE_DISPLAY)); // If MANAGED_SERVICES_FEE_SCOPE contains "Onsite Display" => TRUE, else FALSE
            generator.writeBooleanField('ManageServicesFeesScopeoffsite', managedService.containsIgnoreCase(OFFSITE)); // If MANAGED_SERVICES_FEE_SCOPE contains "OffSite" => TRUE, else FALSE
            //962 end
            //generator.writeNumberField('ManageServiceFeeAmount', 0);//temp
            //generator.writeNumberField('DspFeeAmount', 0);//temp
            generator.writeEndObject();

            generator.writeStringField('ContractGUID', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_SF1_GUID__c));
            generator.writeStringField('Platform', (String)reduceNode(TYPE_STRING,dsReq.Crt_Platform__c));
            generator.writeStringField('SAGuid', (String)reduceNode(TYPE_STRING,dsReq.Crt_Service_Account__r?.Crt_SF1_GUID__c));
            generator.writeStringField('PlatformID', (String)reduceNode(TYPE_STRING,dsReq.Crt_Service_Account__r?.Crt_Platform_ID__c));
            generator.writeStringField('OnBehalfCompany', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.vlocity_cmt__CurrentContractId__r?.Crt_Client_Legal_Entity__r?.Name)); 
            generator.writeStringField('PayorCompany', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.vlocity_cmt__CurrentContractId__r?.Crt_Payor__r?.Name)); 
            generator.writeStringField('SubscriptionID', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_SF1_GUID__c)); 
            generator.writeStringField('Type', (String)reduceNode(TYPE_STRING,dsReq.Crt_Type__c));
            //962
            Boolean multipayorVal = false;
            if((dsReq.Crt_Multipayor__c && dsReq.Crt_Service_Account__r.Crt_Hybrid_Account__c == 'Yes') || (!dsReq.Crt_Multipayor__c && serviceAccSubscriptions.size() > 1)) {
                multipayorVal = true;
            }
            generator.writeBooleanField('Multipayor', (Boolean)reduceNode(TYPE_BOOLEAN,multipayorVal)); 
            //962 end
            generator.writeStringField('Segment', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.vlocity_cmt__AccountId__r.Crt_Client_Segment__c)); 
            generator.writeEndObject();
            payload = generator.getAsString();
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,dsReq.Crt_SF1_GUID__c);
        } finally {
            generator.close();
        }
        return payload;
    }

    public static void processResults(list<Database.SaveResult> results, String className, String entityId) {
        for (Database.SaveResult sr : results) {
            if(!sr.isSuccess()) {
                for(Database.Error err : sr.getErrors()) {
                    Crt_Helper_LogManager.pushError('Status Code :'+err.getStatusCode() +'; Error Fields : '+err.getFields() +'; Error Message : '+err.getMessage(), className, entityId);
                }
            }   
        }
    }

    public static string preparePayloadForSubscription(Crt_Downstream_Request__c dsReq) {
        String payload = '';
        generator = Json.createGenerator(true);
        try{  
            generator.writeStartObject();
            prepareSubscriptionBaseNode(dsReq);//base
            prepareContractNode(dsReq); //Contract
            prepareBillingSetupNode(dsReq);//BillingSetup
            preparePMNode(dsReq); //PM
            prepareClientNode(dsReq); //Client
            prepareAgencyNode(dsReq, generator); //Agency 
            prepareShipToBillingAddressNode(dsReq, generator);//ShipToBillingAddress
            prepareOANode(dsReq, generator, accTeamMembershipEmailMap); //OA
            generator.writeEndObject();
            payload = generator.getAsString();            
        } catch (Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,dsReq.Crt_SF1_GUID__c);
        } finally {
            generator.close();
        }

        return payload;
    }

    private static void prepareSubscriptionBaseNode(Crt_Downstream_Request__c dsReq){
        generator.writeFieldName('Base');
        generator.writeStartObject();
        generator.writeStringField('GUID', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_SF1_GUID__c));
        generator.writeStringField('Name',(String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Name));
        generator.writeEndObject();
    }

    private static void prepareContractNode(Crt_Downstream_Request__c dsReq){
        generator.writeFieldName('Contract');
        generator.writeStartObject();
        generator.writeStringField('StartDate', String.valueof(reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.vlocity_cmt__StartDate__c)));
        generator.writeStringField('EndDate', String.valueof(reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.vlocity_cmt__EndDate__c)));
        generator.writeStringField('PayorGUID', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Payor__r?.Crt_SF1_GUID__c));
        generator.writeStringField('Currency', (String)reduceNode(TYPE_STRING,contractTermMap.get(dsReq.Crt_Subscription__r?.Crt_Contract_Version__c + BILLING_CURRENCY)?.Crt_Contract_Term_ApiName_Value__c));
        generator.writeStringField('APPaymentTerm', (String)reduceNode(TYPE_STRING, contractTermMap.get(dsReq.Crt_Subscription__r?.Crt_Contract_Version__c + ACCOUNTS_PAYABLE_PAYMENT_TERMS)?.Crt_Contract_Term_ApiName_Value__c));
        generator.writeStringField('ARPaymentTerm', (String)reduceNode(TYPE_STRING, contractTermMap.get(dsReq.Crt_Subscription__r?.Crt_Contract_Version__c + ACCOUNTS_RECEIVABLE_PAYMENT_TERMS)?.Crt_Contract_Term_ApiName_Value__c));
        generator.writeStringField('PrincipalContractRef', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.vlocity_cmt__ParentContractId__r?.Crt_SF1_GUID__c));
        generator.writeStringField('OperationalContractRef', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_IO_Name__c));
        //generator.writeStringField('HybridAccount', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Account?.Crt_Hybrid_Account__c));
        generator.writeStringField('HybridAccount', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Service_Account__r?.Crt_Hybrid_Account__c));
        generator.writeStringField('SequentialLiability', (String)reduceNode(TYPE_STRING, contractTermMap.get(dsReq.Crt_Subscription__r?.Crt_Contract_Version__c + SEQUENTIAL_LIABILITY)?.Crt_Contract_Term_ApiName_Value__c));
        generator.writeStringField('NettingOption', (String)reduceNode(TYPE_STRING, contractTermMap.get(dsReq.Crt_Subscription__r?.Crt_Contract_Version__c + NETTING_OPTION)?.Crt_Contract_Term_ApiName_Value__c));
        generator.writeStringField('SelfInvoicing', (String)reduceNode(TYPE_STRING, contractTermMap.get(dsReq.Crt_Subscription__r?.Crt_Contract_Version__c + SELF_INVOICING)?.Crt_Contract_Term_ApiName_Value__c));
        generator.writeBooleanField('ManualFinanceSetupRequired', (Boolean)reduceNode(TYPE_BOOLEAN,dsReq.Crt_Contract__r?.vlocity_cmt__ActiveContractVersionId__r?.Crt_Financial_Manual_Action__c));
        //generator.writeStringField('CriteoEntity', dsReq.Crt_Subscription__r?.Crt_Override_Criteo_Entity__c != null ? dsReq.Crt_Subscription__r.Crt_Override_Criteo_Entity__c : dsReq.Crt_Subscription__r?.Crt_Default_Criteo_Entity__c != null ? dsReq.Crt_Subscription__r.Crt_Default_Criteo_Entity__c : '');
        final String overrideCE = (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Override_Criteo_Entity__c);
        final String defaultCE = (String)reduceNode(TYPE_STRING, contractTermMap.get(dsReq.Crt_Subscription__r?.Crt_Contract_Version__c + CRITEO_BILLING_ENTITY)?.Crt_Contract_Term_ApiName_Value__c);
        
        generator.writeStringField('CriteoEntity', overrideCE != '' ? overrideCE : defaultCE);
        generator.writeStringField('AccountType', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Account?.Crt_Client_Type__c));
        generator.writeStringField('POnumber', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.vlocity_cmt__ActiveContractVersionId__r?.Crt_PO_Number__c));//SF1-22959
        generator.writeBooleanField('PPC', (Boolean)reduceNode(TYPE_BOOLEAN,dsReq.Crt_Subscription__r?.Crt_Contract_Version__r?.Crt_Pay_Per_Cons_PPC__c));
        generator.writeStringField('GlobalContractReference', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.vlocity_cmt__ActiveContractVersionId__r?.Crt_Global_Contract_Reference__c));//SF1-23133  
        generator.writeEndObject();
    }

    private static void prepareBillingSetupNode(Crt_Downstream_Request__c dsReq){
        generator.writeFieldName('BillingSetup');
        generator.writeStartObject();
        generator.writeStringField('GroupingOption', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Grouping_Option__c ));
        generator.writeStringField('SubcriptionStatus', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.vlocity_cmt__Status__c ));
        generator.writeStringField('SendBillOption', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.vlocity_cmt__ActiveContractVersionId__r?.Crt_Send_Bill_Option__c));
        generator.writeStringField('CustomBillingGroup', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Custom_Billing_Group__c ));
        generator.writeStringField('SplitOption', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Split_Option__c));
        generator.writeStringField('BillingGroupName', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_BillingGroupName_Formula__c));
        //SF1-22969 - Added Billing Group Id Field - Start
        generator.writeStringField('BillingGroupId', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_BillingGroupID__c));
        ////SF1-22969 - Added Billing Group Id Field - End
        generator.writeEndObject();
    }

    private static void preparePMNode(Crt_Downstream_Request__c dsReq){
        generator.writeFieldName('PM');
        generator.writeStartObject();
        generator.writeStringField('PaymentMethod', (String)reduceNode(TYPE_STRING, contractTermMap.get(dsReq.Crt_Subscription__r?.Crt_Contract_Version__c + PAYMENT_METHOD)?.Crt_Contract_Term_ApiName_Value__c));
        generator.writeStringField('StripeID', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_StripeID__c));
        generator.writeEndObject();
    }

    private static void prepareClientNode(Crt_Downstream_Request__c dsReq){
        generator.writeFieldName('Client');
        generator.writeStartObject();
        //Client.Base
        prepareClientBase(dsReq, generator);
        //Client.BillingAddress
        prepareBillingAddressForPayor(dsReq, generator);
        //Client.ShippingAddress
        prepareShippingAddressForPayor(dsReq, generator);
        //Client.prepareClientCredit
        prepareClientCredit(dsReq, generator);
        //Client.prepareClientDB
        prepareClientDB(dsReq, generator);
        //Client.prepareClientTech
        prepareClientTech(dsReq, generator);
        generator.writeEndObject();
    }

    private static void prepareClientBase(Crt_Downstream_Request__c dsReq, JSONGenerator generator){
        generator.writeFieldName('Base');
        generator.writeStartObject();
        generator.writeStringField('GUID', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_SF1_GUID__c));
        generator.writeStringField('Name', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Name));
        generator.writeStringField('LocalName', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Name_Local__c ));
        generator.writeStringField('AccountValidated', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Main_Status__c));
        generator.writeStringField('VATNumber', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Company_VAT_Number__c));
        generator.writeStringField('TAXVATPolicy', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.vlocity_cmt__TaxExemptionType__c ));
        generator.writeStringField('CompanyId', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Company_ID_Number__c));
        generator.writeStringField('PoMandatory', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Mandatory_PO__c));
        generator.writeStringField('ItalianRecipientCode', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Italian_Recipient_Code__c));
        generator.writeStringField('ItalianPECRecipientCertifiedEmail', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Italian_PEC_RecipientCertifiedEmail__c));
        generator.writeBooleanField('IRCNotApplicable', (Boolean)reduceNode(TYPE_BOOLEAN,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_IRC_NA__c));
        generator.writeBooleanField('UseClientAPPortal', (Boolean)reduceNode(TYPE_BOOLEAN,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_UCAP_Portal__c));
        generator.writeBooleanField('UseAIMIE', (Boolean)reduceNode(TYPE_BOOLEAN,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Use_AIMIE__c));
        generator.writeBooleanField('ExcludePrereminders', (Boolean)reduceNode(TYPE_BOOLEAN,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Exclude_Prereminders__c));
        generator.writeBooleanField('Excludefromdunning', (Boolean)reduceNode(TYPE_BOOLEAN,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Exclude_from_dunning__c));
        generator.writeBooleanField('UseDigitalLetter', (Boolean)reduceNode(TYPE_BOOLEAN,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Use_Digital_Letter__c));
        generator.writeEndObject();
    }

    private static void prepareClientCredit(Crt_Downstream_Request__c dsReq, JSONGenerator generator){
        generator.writeFieldName('Credit');
        generator.writeStartObject();
        generator.writeStringField('CreditSegment', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Credit_Segmentation__c));
        generator.writeStringField('LastCreditRiskReviewDate', String.valueof(reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Last_Credit_Risk_Review_Date__c)));
        generator.writeEndObject();
    }

    private static void prepareClientDB(Crt_Downstream_Request__c dsReq, JSONGenerator generator){
        generator.writeFieldName('DB');
        generator.writeStartObject();
        generator.writeStringField('DUNSNumber', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r.Crt_DUNS_Number__c));
        generator.writeStringField('DBStandardRating', String.valueof(reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Standard_Rating__c)));
        generator.writeStringField('DBPaydexScore', String.valueof(reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Paydex_Score__c)));
        generator.writeStringField('DBFailureScore', String.valueof(reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Failure_Score__c)));
        generator.writeEndObject();
    }

    private static void prepareClientTech(Crt_Downstream_Request__c dsReq, JSONGenerator generator){
        generator.writeFieldName('Tech');
        generator.writeStartObject();
        generator.writeStringField('SalesforceLastModifiedDate', String.valueof(reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_Last_Modified_Date_for_BRIM__c)));
        generator.writeEndObject();
    }

    private static void prepareBillingAddressForPayor(Crt_Downstream_Request__c dsReq, JSONGenerator generator){
        generator.writeFieldName('BillingAddress');
        generator.writeStartObject();
        generator.writeStringField('BillingStreet',(String)reduceNode(TYPE_STRING, dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.BillingStreet));
        generator.writeStringField('BillingPostcode', (String)reduceNode(TYPE_STRING, dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.BillingPostalCode));
        generator.writeStringField('BillingCity', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.BillingCity));
        generator.writeStringField('BillingState', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.BillingState));
        generator.writeStringField('BillingCountry', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.BillingCountryCode));
        generator.writeEndObject();
    }

    private static void prepareShippingAddressForPayor(Crt_Downstream_Request__c dsReq, JSONGenerator generator){
        generator.writeFieldName('ShippingAddress');
        generator.writeStartObject();
        generator.writeBooleanField('SameBillingAddress', (Boolean)reduceNode(TYPE_BOOLEAN,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.Crt_SameAsBillingAddress__c));
        generator.writeStringField('ShippingStreet', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.ShippingStreet));
        generator.writeStringField('ShippingPostcode', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.ShippingPostalCode));
        generator.writeStringField('ShippingCity', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.ShippingCity));
        generator.writeStringField('ShippingState', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.ShippingState));
        generator.writeStringField('ShippingCountry', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Client_Legal_Entity__r?.ShippingCountryCode));
        generator.writeEndObject();
    }

    // The Subscription passed is either the new subscription just created for a Create scenario (Subscription Init) 
    // or either the old subscription just Terminated (which has been fetched in the Flow Orchestrator and passed to the Downstream Request). 
    // By doing that, the values related tot he Agency are always the correct ones.
    private static void prepareAgencyNode(Crt_Downstream_Request__c dsReq, JSONGenerator generator){
        generator.writeFieldName('Agency');
        generator.writeStartObject();        
        prepareAgencyBase(dsReq, generator);//Agency.Base    
        prepareAgencyBillingAddress(dsReq, generator);//Agency.BillingAddress        
        prepareAgencyShippingAddress(dsReq, generator);//Agency.ShippingAddress
        
        //Agency.Tech
        generator.writeFieldName('Tech');
        generator.writeStartObject();
        generator.writeStringField('SalesforceLastModifiedDate', String.valueof(reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Last_Modified_Date_for_BRIM__c)));
        generator.writeEndObject();
        //Agency.DB
        //prepareClientDB(dsReq, generator); not the correct one. It should be agency and not Client
        generator.writeFieldName('DB');
        generator.writeStartObject();
        generator.writeStringField('DUNSNumber', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_DUNS_Number__c));
        generator.writeStringField('DBStandardRating', String.valueof(reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Standard_Rating__c)));
        generator.writeStringField('DBPaydexScore', String.valueof(reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Paydex_Score__c)));
        generator.writeStringField('DBFailureScore', String.valueof(reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Failure_Score__c)));
        generator.writeEndObject();
        
        generator.writeEndObject();
    }

    private static void prepareAgencyBase(Crt_Downstream_Request__c dsReq, JSONGenerator generator){
        generator.writeFieldName('Base');
        generator.writeStartObject();
        generator.writeStringField('GUID', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_SF1_GUID__c));
        generator.writeStringField('Name', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Name));
        generator.writeStringField('LocalName', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Name_Local__c));
        generator.writeStringField('AccountValidated', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Main_Status__c));
        generator.writeStringField('VATNumber', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Company_VAT_Number__c));
        generator.writeStringField('TAXVATPolicy', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.vlocity_cmt__TaxExemptionType__c));
        generator.writeStringField('CompanyId', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Company_ID_Number__c));
        generator.writeStringField('PoMandatory', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Mandatory_PO__c));
        generator.writeStringField('ItalianRecipientCode', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Italian_Recipient_Code__c));
        generator.writeStringField('ItalianPECRecipientCertifiedEmail', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Italian_PEC_RecipientCertifiedEmail__c));
        generator.writeBooleanField('IRCNotApplicable', (Boolean)reduceNode(TYPE_BOOLEAN,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_IRC_NA__c));
        generator.writeBooleanField('UseClientAPPortal', (Boolean)reduceNode(TYPE_BOOLEAN,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_UCAP_Portal__c));
        generator.writeBooleanField('UseAIMIE', (Boolean)reduceNode(TYPE_BOOLEAN,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Use_AIMIE__c));
        generator.writeBooleanField('ExcludePrereminders', (Boolean)reduceNode(TYPE_BOOLEAN,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Exclude_Prereminders__c));
        generator.writeBooleanField('Excludefromdunning', (Boolean)reduceNode(TYPE_BOOLEAN,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Exclude_from_dunning__c));
        generator.writeBooleanField('UseDigitalLetter', (Boolean)reduceNode(TYPE_BOOLEAN,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_Use_Digital_Letter__c));
        generator.writeEndObject();
    }

    private static void prepareAgencyBillingAddress(Crt_Downstream_Request__c dsReq, JSONGenerator generator){
        generator.writeFieldName('BillingAddress');
        generator.writeStartObject();
        generator.writeStringField('BillingStreet', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.BillingStreet));
        generator.writeStringField('BillingPostcode', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.BillingPostalCode));
        generator.writeStringField('BillingCity', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.BillingCity));
        generator.writeStringField('BillingState', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.BillingState));
        generator.writeStringField('BillingCountry', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.BillingCountryCode));
        generator.writeEndObject();
    }

    private static void prepareAgencyShippingAddress(Crt_Downstream_Request__c dsReq, JSONGenerator generator){
        generator.writeFieldName('ShippingAddress');
        generator.writeStartObject();
        generator.writeBooleanField('SameBillingAddress', (Boolean)reduceNode(TYPE_BOOLEAN, dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.Crt_SameAsBillingAddress__c));
        generator.writeStringField('ShippingStreet', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.ShippingStreet));
        generator.writeStringField('ShippingPostcode', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.ShippingPostalcode));
        generator.writeStringField('ShippingCity', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.ShippingCity));
        generator.writeStringField('ShippingState', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.ShippingState));
        generator.writeStringField('ShippingCountry', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Contracted_Agency__r?.ShippingCountryCode));
        generator.writeEndObject();
    }

    private static void prepareShipToBillingAddressNode(Crt_Downstream_Request__c dsReq, JSONGenerator generator){
        generator.writeFieldName('BuBillingAddress');
        generator.writeStartObject();
        generator.writeStringField('BUname',(String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Ship_To_Billing_Address__r?.Name));//SF1-22959
        generator.writeStringField('BUlocalname',(String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Ship_To_Billing_Address__r?.Crt_Name_Local__c));//SF1-22959
        generator.writeStringField('AddressGUID', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r.Crt_Ship_To_Billing_Address__r.Crt_SF1_GUID__c));
        generator.writeStringField('BillingStreet', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Ship_To_Billing_Address__r?.ShippingStreet));
        generator.writeStringField('BillingPostcode', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Ship_To_Billing_Address__r?.ShippingPostalCode));
        generator.writeStringField('BillingCity', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Ship_To_Billing_Address__r?.ShippingCity));
        generator.writeStringField('BillingState', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Ship_To_Billing_Address__r?.ShippingState));
        generator.writeStringField('BillingCountry', (String)reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.Crt_Ship_To_Billing_Address__r?.ShippingCountryCode));
        generator.writeEndObject();
    }

    private static void prepareOANode(Crt_Downstream_Request__c dsReq, JSONGenerator generator,Map<Id,Map<String,String>> accTeamMembershipEmailMap){
        generator.writeFieldName('OA');
        generator.writeStartObject();

        //OA.SA
        generator.writeFieldName('SA');
        generator.writeStartObject();
        generator.writeStringField('GUID', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Service_Account__r?.Crt_SF1_GUID__c));
        generator.writeStringField('RnDID', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Service_Account__r?.Crt_Platform_ID__c));
        generator.writeStringField('Name', (String)reduceNode(TYPE_STRING, dsReq.Crt_Subscription__r?.Crt_Service_Account__r?.Name));
        generator.writeEndObject();

        //OA.billing
        generator.writeFieldName('Billing');
        generator.writeStartObject();
        generator.writeStringField('Platform', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.Crt_Service_Account__r?.Crt_Platform__c));
        generator.writeStringField('Country', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_Country__c));
        generator.writeEndObject();

        //OA.Analytics
        generator.writeFieldName('Analytics');
        generator.writeStartObject();
        generator.writeStringField('Segment', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_Client_Segment__c));
        generator.writeStringField('OAGUID', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_SF1_GUID__c));
        generator.writeStringField('OAName', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Name));
        /*final Id managedAgencyId = dsReq.Crt_Subscription__r?.Crt_Service_Account__r?.Crt_Managed_Agency__c;
        final String sales = Crt_Helper_DownstreamRequest.ATM_ROLE_SALES;
        final String accStrategist = Crt_Helper_DownstreamRequest.ATM_ROLE_AS;
        final Boolean ismanagedAgency = accTeamMembershipEmailMap != null && accTeamMembershipEmailMap.containsKey(managedAgencyId); 
        final Boolean isSales = ismanagedAgency && accTeamMembershipEmailMap.get(managedAgencyId).containsKey(sales);
        final Boolean isAS = ismanagedAgency && accTeamMembershipEmailMap.get(managedAgencyId).containsKey(accStrategist);
        generator.writeStringField('Sales', isSales ? accTeamMembershipEmailMap.get(managedAgencyId).get(sales) : '');
        generator.writeStringField('AS', isAS ? accTeamMembershipEmailMap.get(managedAgencyId).get(accStrategist) : '');*/

        generator.writeStringField('Sales',(String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_SalesEmail__c));
        generator.writeStringField('AS', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_ASEmail__c));
        
        generator.writeStringField('Channel', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_Revenue_Channel__c));
        generator.writeEndObject();

        //OA.tech 
        generator.writeFieldName('Tech');
        generator.writeStartObject();
        generator.writeStringField('SalesforceLastModifiedDate', String.valueof(reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r?.vlocity_cmt__AccountId__r?.Crt_Last_Modified_Date_for_BRIM__c)));
        generator.writeEndObject();

        generator.writeEndObject();
    }
    
    private static Object reduceNode(String type, Object value) {
        Object returnValue;
        if(type == TYPE_STRING) {
            returnValue = (value != null ? value : '');
        } else if(type == TYPE_BOOLEAN) {
            returnValue = (value != null ? value : false);
        } else if(type == TYPE_NUMBER) {
            returnValue = (value != null ? value : 0);
        } else if(type == TYPE_ORDER_NUMBER) {
            String strValue = (String)(value != null ? value : '');
            if (String.isNotBlank(strValue)) {
                if (strValue.startsWith('C')) {
                    // format: C-xxx-yyy  -> we want yyy
                    List<String> parts = strValue.split('-');
                    if (parts.size() >= 3) {
                        returnValue = parts[2];
                    }else{
                        returnValue = '';
                    }
                } else if (strValue.startsWith('O')) {
                    // format: O-yyy -> we want yyy
                    Integer idx = strValue.indexOf('-');
                    if (idx > 0) {
                        returnValue = strValue.substring(idx + 1);
                    }else{
                        returnValue = '';
                    }
                }else if (strValue.startsWith('IO')) {
                    // format: IO-yyy -> we want yyy
                    Integer idx = strValue.indexOf('-');
                    if (idx > 0) {
                        returnValue = strValue.substring(idx + 1);
                    }else{
                        returnValue = '';
                    }
                }else{
                   returnValue = strValue; 
                }
            }else{
                returnValue = '';
            }
        } 
        return returnValue;
    }
    
    //SF1-463    
    public static String preparePayloadForOrderCreation(Crt_Downstream_Request__c dsReq, List<OrderItem> orderItemList) {
      
        Date startDate;
        Date endDate;
        if(dsReq.Crt_Order__r.Type == CHANGE_ORDER && dsReq.Crt_Order__r.Crt_Replace_Previous_Order__c != null && dsReq.Crt_Order__r.ContractID != null && dsReq.Crt_Order__r.Crt_TECH_Reference_Number__c != null){
            Crt_OrderDetailWrapper orderDetails = retrieveOrderDateSpan(dsReq);
            startDate = orderDetails.earliestStartDate;
            endDate = orderDetails.latestEndDate;
        }
        else{
            startDate = dsReq.Crt_Order__r.EffectiveDate;
            endDate = dsReq.Crt_Order__r.EndDate;
        }
        
      String payload = '';
      generator = Json.createGenerator(true);
        try {
            generator.writeStartObject();
            
            // Add Order data to the JSON
            generator.writeFieldName('Order');
            generator.writeStartObject();
            generator.writeStringField('OrderGUID', (String)reduceNode(TYPE_STRING,dsReq.Crt_Order__r.Crt_SF1_GUID__c));
          generator.writeStringField('OrderNumber', (String)reduceNode(TYPE_ORDER_NUMBER,dsReq.Crt_Order__r.Crt_TECH_Reference_Number__c));
          generator.writeStringField('POnumber', (String)reduceNode(TYPE_STRING,dsReq.Crt_Order__r.Crt_PO_Number__c));
           //SF1-27407 - Start
            String subStatus = (String)reduceNode(TYPE_STRING,dsReq.Crt_Order__r.Crt_Sub_Status__c);
            if(subStatus == 'Cancelled - Termination')
            {
                generator.writeStringField('OrderStatus', 'Terminated');
            }else if(subStatus == 'Cancelled - Error')
            {
                generator.writeStringField('OrderStatus', 'Cancelled');
            }else
            {
            generator.writeStringField('OrderStatus', (String)reduceNode(TYPE_STRING,dsReq.Crt_Order__r.Status));
            }
            //SF1-27407 - end
            generator.writeStringField('StartDate', String.valueof(reduceNode(TYPE_STRING,startDate)));
            generator.writeStringField('EndDate', String.valueof(reduceNode(TYPE_STRING,endDate)));
            generator.writeStringField('OrderCurrency', (String)reduceNode(TYPE_STRING,dsReq.Crt_Order__r.CurrencyIsoCode));
            generator.writeEndObject();
            
            // Add subscription data to the JSON
            generator.writeFieldName('Subscription');
            generator.writeStartObject();
            generator.writeStringField('SubscriptionGUID', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r.Crt_SF1_GUID__c));
            generator.writeEndObject();
            
            // Add order item data to the JSON
            generator.writeFieldName('Product');
            generator.writeStartArray();
            
            for (OrderItem ordItem : orderItemList) {
                generator.writeStartObject();
                generator.writeStringField('OrderProductName', (String)reduceNode(TYPE_STRING,ordItem.Product2.Name));
                generator.writeStringField('BillingFrequency', (String)reduceNode(TYPE_STRING,ordItem.vlocity_cmt__RecurringUOM__c));
                generator.writeStringField('StartDate', String.valueof(reduceNode(TYPE_STRING,ordItem.ServiceDate)));
              generator.writeStringField('EndDate', String.valueof(reduceNode(TYPE_STRING,ordItem.EndDate)));
                generator.writeNumberField('Amount',  ordItem.vlocity_cmt__FinancedAmountTotal__c != null ? ordItem.vlocity_cmt__FinancedAmountTotal__c : 0);
              generator.writeNumberField('Percentage',  ordItem.vlocity_cmt__OneTimeMargin__c != null ? ordItem.vlocity_cmt__OneTimeMargin__c : 0);
                generator.writeEndObject();
            }
            
            generator.writeEndArray();            
            generator.writeEndObject();            
            payload = generator.getAsString();
        } catch (Exception ex) {
            Crt_Helper_LogManager.pushError(ex, CLASS_NAME, dsReq.Crt_SF1_GUID__c);
        }
        
        return payload;
    }
    
    //SF1-27190 02/16/2026
    public static String preparePayloadForLeadStatusUpdate(Crt_Downstream_Request__c dsReq) {
        String payload = '';
        generator = Json.createGenerator(true);
        try {
            Lead ld = dsReq.Crt_Lead__r;
            generator.writeStartObject();
            generator.writeFieldName('Lead');
            generator.writeStartObject();
            
            // Keys match SF0 API Names
            generator.writeStringField('GUID_crm__c', (String)reduceNode(TYPE_STRING, ld.Crt_SF1_GUID__c));
            generator.writeStringField('ReasDisq__c', (String)reduceNode(TYPE_STRING, ld.Crt_Lead_Sub_Status__c));
            generator.writeStringField('Status', (String)reduceNode(TYPE_STRING, ld.Status));
            // generator.writeStringField('Crt_SourceMigrationID__c', (String)reduceNode(TYPE_STRING, ld.Crt_SourceMigrationID__c));
            // generator.writeStringField('Crt_MigrationPhase__c', (String)reduceNode(TYPE_STRING, ld.Crt_MigrationPhase__c));
            // generator.writeStringField('Crt_SF1_ID__c', (String)reduceNode(TYPE_STRING, ld.Id));
            // New field to reset the flag in SF0
            generator.writeBooleanField('TECH_MovedToSF1__c', false);
            generator.writeEndObject();
            payload = generator.getAsString();
        } catch (Exception ex) {
            Crt_Helper_LogManager.pushError(ex, CLASS_NAME, dsReq.Crt_SF1_GUID__c);
        } finally {
            generator.close();
        }
        return payload;
  }
    
    
    //SF1-27191 02/25/2026
    public static String preparePayloadForLeadProductInterestUpdate(Crt_Downstream_Request__c dsReq) {
        String payload = '';
        generator = Json.createGenerator(true);
        try {
            Lead ld = dsReq.Crt_Lead__r;
            generator.writeStartObject();
            generator.writeFieldName('Lead');
            generator.writeStartObject();
            
            // Keys match SF0 API Names
            generator.writeStringField('GUID_crm__c', (String)reduceNode(TYPE_STRING, ld.Crt_SF1_GUID__c));
            generator.writeStringField('Product_Interest__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Product_Interest__c));
            generator.writeStringField('Status', (String)reduceNode(TYPE_STRING, ld.Status));
            generator.writeBooleanField('TECH_MovedToSF1__c', false);
            generator.writeEndObject();
            payload = generator.getAsString();
        } catch (Exception ex) {
            Crt_Helper_LogManager.pushError(ex, CLASS_NAME, dsReq.Crt_SF1_GUID__c);
        } finally {
            generator.close();
        }
        return payload;
  }
  // End    
    //SF1-383    
    public static String preparePayloadForBillingContactRelationshipEvent(Crt_Downstream_Request__c dsReq, List<Crt_Subscription_Contact_Relationship__c> scrList) {
      String payload = '';
      generator = Json.createGenerator(true);
        try {
            generator.writeStartObject();
            
            // Add subscription data to the JSON
            generator.writeFieldName('Subscription');
            generator.writeStartObject();
            generator.writeStringField('GUID', (String)reduceNode(TYPE_STRING,dsReq.Crt_Subscription__r.Crt_SF1_GUID__c));
            generator.writeEndObject();
            
            // Add order item data to the JSON
            generator.writeFieldName('SubscriptionContactRelationship');
            generator.writeStartArray();
            
            for (Crt_Subscription_Contact_Relationship__c scr : scrList) {
                generator.writeStartObject();
                generator.writeStringField('ContactGUID', (String)reduceNode(TYPE_STRING,scr.Crt_Contact__r.Crt_SF1_GUID__c));
                generator.writeStringField('FirstName', (String)reduceNode(TYPE_STRING,scr.Crt_Contact__r.FirstName));
                generator.writeStringField('LastName', (String)reduceNode(TYPE_STRING,scr.Crt_Contact__r.LastName));
                generator.writeStringField('Email', (String)reduceNode(TYPE_STRING,scr.Crt_Contact__r.Email));
                generator.writeStringField('ContactStatus', (String)reduceNode(TYPE_STRING,scr.Crt_Contact__r.vlocity_cmt__Status__c));
                generator.writeStringField('LastModifiedDateForBRIM', String.valueof(reduceNode(TYPE_STRING,scr.Crt_Contact__r.Crt_Last_Modified_Date_for_BRIM__c)));
              generator.writeStringField('SCRGUID', (String)reduceNode(TYPE_STRING,scr.Crt_SF1_GUID__c));
                generator.writeEndObject();
            }
            
            generator.writeEndArray();            
            generator.writeEndObject();
            
            payload = generator.getAsString();            
        } catch (Exception ex) {
            Crt_Helper_LogManager.pushError(ex, CLASS_NAME, dsReq.Crt_SF1_GUID__c);
        }
        
        return payload;
    }
    
    //SF1-962
    public static Map<String, String> createDSPValuesMap(Crt_Downstream_Request__c dsReq) {
        Map<String, String> mapDSPValues = new Map<String, String>();
        String quoteId = String.valueof(reduceNode(TYPE_STRING,dsReq.Crt_Contract__r?.vlocity_cmt__ActiveContractVersionId__r?.CRT_QuoteId__c));
        if(!commercialProposalLineItems.isEmpty() && !String.isEmpty(quoteId)) {
            for(QuoteLineItem cpLine : commercialProposalLineItems){
                if(cpLine.QuoteId == quoteId && cpLine.Product2.ProductCode == 'DSP') {
                    mapDSPValues.put(DSP_FEE,String.valueOf(cpLine.Crt_Percentage__c));
                }
                if(cpLine.QuoteId == quoteId && cpLine.Product2.ProductCode == 'CMS') {
                    mapDSPValues.put(MANAGED_SERVICES_FEE,String.valueOf(cpLine.Crt_Percentage__c));
                    mapDSPValues.put(MANAGED_SERVICES_FEE_SCOPE,cpLine.CRT_ServiceFeeScope__c);
                }
            }
        }
        return mapDSPValues;
    }

    //Wrapper class to store order details
    public class Crt_OrderDetailWrapper{
    public Date earliestStartDate;
    public Date latestEndDate;
  }
    
    /*
     * SF1-25039 ,SF1-25932
     * Method to retrieve the earliest start date and latest end date of all the related orders 
     * Param : dSRequest
     * Return Type: Crt_OrderDetailWrapper
  */
    public static Crt_OrderDetailWrapper retrieveOrderDateSpan(Crt_Downstream_Request__c dSRequest){
    List<Order> listOfRelatedOrders = new List<Order>();
        Date earliestStartDate;
        Date latestEndDate;
        if(dSRequest.Crt_Order__r.Crt_Replace_Previous_Order__c == 'Yes'){
              listOfRelatedOrders = [SELECT Id, Type, EffectiveDate, EndDate FROM Order
                   WHERE Crt_TECH_Reference_Number__c =: dSRequest.Crt_Order__r.Crt_TECH_Reference_Number__c
                                     AND ContractId =: dSRequest.Crt_Order__r.ContractId
                   AND (Status =: STATUS_REPLACED
                                        OR Status =: STATUS_COMPLETED OR Status =:STATUS_SUBMITTED)];

        }else if(dSRequest.Crt_Order__r.Crt_Replace_Previous_Order__c == 'No'){
               listOfRelatedOrders = [SELECT Id, Type, EffectiveDate, EndDate FROM Order
                   WHERE Crt_TECH_Reference_Number__c =: dSRequest.Crt_Order__r.Crt_TECH_Reference_Number__c
                                     AND ContractId =: dSRequest.Crt_Order__r.ContractId
                   AND (Status =: STATUS_COMPLETED OR Status =:STATUS_SUBMITTED)];
        }
         
        if(!listOfRelatedOrders.isEmpty()){
             earliestStartDate = listOfRelatedOrders[0].EffectiveDate;
             latestEndDate = listOfRelatedOrders[0].EndDate;
        
    for(Order ord : listOfRelatedOrders){
            if(ord.EffectiveDate!=null && (earliestStartDate ==null || ord.EffectiveDate < earliestStartDate)){
                earliestStartDate = ord.EffectiveDate;
            }
            if(ord.EndDate!=null && (latestEndDate ==null || ord.EndDate > latestEndDate)){
                latestEndDate = ord.EndDate;
            }
    }
        }
        Crt_OrderDetailWrapper orderDetails = new Crt_OrderDetailWrapper();
        orderDetails.earliestStartDate = earliestStartDate;
        orderDetails.latestEndDate = latestEndDate;
        return orderDetails;
  } 

    // SF1-27189
    public static String preparePayloadForLeadReEngagement(Crt_Downstream_Request__c dsReq) {
        String payload = '';
        generator = Json.createGenerator(true);
        try {
            //Lead leadRec = dsReq.Crt_Lead__r;            
            generator.writeStartObject();
            generator.writeFieldName('Lead');

            generator.writeStartObject();
            generator.writeStringField('NbEmployees__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_No_of_Employees__c));
            generator.writeStringField('Address', String.valueOf(reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Address)));
            generator.writeStringField('Street', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Street));
            generator.writeStringField('Country', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Country));
            generator.writeStringField('State', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.State));
            generator.writeStringField('PostalCode', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.PostalCode));
            generator.writeStringField('City', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.City));
            generator.writeStringField('Advertising_Budget__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Advertising_Budget__c));
            generator.writeStringField('AgencyProductInterest__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_AgencyProductInterest__c));
            generator.writeBooleanField('BackToMQLStatus__c', (Boolean)reduceNode(TYPE_BOOLEAN, dsReq.Crt_Lead__r.Crt_Back_to_MQL__c));
            generator.writeStringField('Company', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Company));
            generator.writeStringField('Contact_type__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Client_Type__c));
            generator.writeStringField('Consent_Grounds_aba__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Consent_Grounds__c));
            generator.writeStringField('Consent_Grounds_Last_Update_Date__c', String.valueOf(reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Consent_Grounds_Date__c)));
            generator.writeStringField('device_id__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_device_id__c));
            generator.writeStringField('Email', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Email));
            generator.writeStringField('Email_Last_Verification_Date__c', String.valueOf(reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Email_Last_Verification_Date__c)));
            generator.writeStringField('Email_Status__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Email_Status__c));
            generator.writeStringField('Invalid_Email_Address_Status__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Invalid_Email_Address_Reason__c));
            generator.writeStringField('JobRole__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Seniority_Level__c));
            generator.writeStringField('Title', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Title));
            generator.writeStringField('Country__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Lead_Country__c));
            generator.writeStringField('OwnerId', String.valueOf(reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.OwnerId)));
            generator.writeStringField('Owner.Name', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Owner.Name));
            generator.writeStringField('Owner.Email', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Owner.Email));
            generator.writeStringField('RecordTypeId', String.valueOf(reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.RecordTypeId)));
            generator.writeStringField('Status', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Status));
            generator.writeStringField('ReasDisq__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Lead_Sub_Status__c));
            generator.writeStringField('MainLanguage_crm__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Main_Language__c));
            generator.writeStringField('Marketing_Source__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Marketing_Source__c));
            generator.writeStringField('MobilePhone', String.valueOf(reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.MobilePhone)));
            generator.writeBooleanField('MQL__c', (Boolean)reduceNode(TYPE_BOOLEAN, dsReq.Crt_Lead__r.Crt_MQL__c));
            generator.writeStringField('MQL_Most_recent_date__c', String.valueOf(reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_MQL_Most_Recent_Date__c)));
            generator.writeStringField('MQL_Timestamp__c', String.valueOf(reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_MQL_Timestamp__c)));
            generator.writeStringField('Name', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Name));
            generator.writeStringField('Salutation', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Salutation));
            generator.writeStringField('FirstName', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.FirstName));
            generator.writeStringField('LastName', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.LastName));
            generator.writeBooleanField('Newsletters_aba__c', (Boolean)reduceNode(TYPE_BOOLEAN, dsReq.Crt_Lead__r.Crt_Newsletters_aba__c));
            generator.writeBooleanField('HasOptedOutOfEmail', (Boolean)reduceNode(TYPE_BOOLEAN, dsReq.Crt_Lead__r.HasOptedOutOfEmail));
            generator.writeStringField('Product_Interest__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Product_Interest__c));
            generator.writeStringField('ReEngagement__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_ReEngagement__c));
            generator.writeStringField('ReEngagementDate__c', String.valueOf(reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_ReEngagement_date__c)));
            generator.writeStringField('ReasonsForReEngage__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Reason_For_ReEngage__c));
            generator.writeStringField('Region__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Region__c));
            generator.writeBooleanField('Request_Email_Opt_out_aba__c', (Boolean)reduceNode(TYPE_BOOLEAN, dsReq.Crt_Lead__r.Crt_Request_Email_Opt_Out__c));
            generator.writeStringField('LeadSourceDetail__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Lead_Source_Detail__c));
            generator.writeStringField('Sector_crm__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Sector__c));
            generator.writeStringField('SelfAttributedSource__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Self_Attributed_Source__c));
            generator.writeStringField('Self_Attributed_Source_Normalized__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Self_Attributed_Source_Normalized__c));
            generator.writeStringField('SeniorityLevel_crm__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Seniority_Level__c));
            generator.writeStringField('LeadSource', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.LeadSource));
            generator.writeStringField('SubVertical_crm__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Sub_Vertical__c));
            generator.writeStringField('PardotUniqueVisitorsUV__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Unique_Visitors__c));
            generator.writeStringField('utm_campaign__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_utm_campaign__c));
            generator.writeStringField('utm_content__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_utm_content__c));
            generator.writeStringField('utm_medium__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_utm_medium__c));
            generator.writeStringField('utm_Paid_Media_Detail__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_utm_Paid_Media_Detail__c));
            generator.writeStringField('utm_source__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_utm_source__c));
            generator.writeStringField('utm_campaign_concat__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_utm_campaign__c));
            generator.writeStringField('VerticalLevel1_crm__c', (String)reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Crt_Vertical__c));
            generator.writeBooleanField('Webinars_and_Events_aba__c', (Boolean)reduceNode(TYPE_BOOLEAN, dsReq.Crt_Lead__r.Crt_Webinars_and_Events_aba__c));
            generator.writeStringField('Website', String.valueOf(reduceNode(TYPE_STRING, dsReq.Crt_Lead__r.Website)));
            generator.writeBooleanField('TECH_MovedToSF1__c', false);
            generator.writeEndObject();

            generator.writeEndObject();
            payload = generator.getAsString();
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,dsReq.Crt_SF1_GUID__c);
        } finally {
            generator.close();
        }
        return payload;
    }

}