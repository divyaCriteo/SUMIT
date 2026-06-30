@isTest
public class Crt_Test_Factory_Account {

    //
    // ---------------- RECORD TYPES ----------------
    //
    public static final Id LEGAL_ENTITY_RECORDTYPEID =  SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Crt_Helper_Account.RECTYPE_ACCLEGALENTITY).getRecordTypeId();

    public static final Id BILLING_ADDRESS_RECORDTYPEID =  SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Crt_Helper_Account.RECTYPE_BILLINGACCADD).getRecordTypeId();

    public static final Id DIRECT_OPERATION_ACCOUNT_RECORDTYPEID =  SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();

    public static final String ACCOUNTRTDIRECTSERVICE = 'Crt_RT_Account_Direct_Service_Account';

    public static final Id DIRECTSERVICEACCOUNT_RECORDTYPEID =  SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTSERVICE).getRecordTypeId();



    //
    // ---------------- LEGAL ENTITY CONSTANTS ----------------
    //
    public static final String LEGAL_ENTITY_CLIENT_NAME = 'Legal Entity Account1';
    public static final String LEGAL_ENTITY_PLATFORM = 'CGrowth';
    public static final String LEGAL_ENTITY_WEBSITE = 'www.test.com';
    public static final String LEGAL_ENTITY_SECTOR = '1';
    public static final String LEGAL_ENTITY_REGION = 'EMEA';
    public static final String LEGAL_ENTITY_COUNTRY = 'FR';
    public static final String LEGAL_ENTITY_BILLING_STREET = '32 rue Blanche';
    public static final String LEGAL_ENTITY_BILLING_POSTAL = '75009';
    public static final String LEGAL_ENTITY_BILLING_STATE = '';
    public static final String LEGAL_ENTITY_BILLING_CITY = 'Paris';
    public static final String LEGAL_ENTITY_BILLING_COUNTRY = 'France';
    public static final String LEGAL_ENTITY_INTEGRATION_STATUS = Crt_Helper_Account.CONST_ACTIVE;
    
    public static final String LEGAL_ENTITY_SHIP_STREET = '12 avenue des champs Elysés';
    public static final String LEGAL_ENTITY_SHIP_CITY = 'Paris';
    public static final String LEGAL_ENTITY_SHIP_POSTAL = '75001';
    public static final String LEGAL_ENTITY_SHIP_COUNTRY_CODE = 'FR';
    public static final String LEGAL_ENTITY_SHIP_STATE_CODE = '';
    public static final String LEGAL_ENTITY_NAME = 'Legal Entity Acc Name';

    private static final String LEGAL_ENTITY_NAME_LOCAL = 'LEGAL ENTITY NAME LOCAL';


    private static final String LEGAL_ENTITY_BILLING_READINESS_REVIEW = 'Validated';
    private static final String LEGAL_ENTITY_COMPLIANCE_REVIEW = 'Validated';
    private static final String LEGAL_ENTITY_VAT_NUMBER = '123456';
    private static final String LEGAL_ENTITY_TAX_EXEMPTION_TYPE = 'Standard';
    private static final String LEGAL_ENTITY_COMPANY_ID_NUMBER = '558899';
    private static final String LEGAL_ENTITY_MANDATORY_PO = 'Yes';
    private static final String LEGAL_ENTITY_ITALIAN_RECIPIENT_CODE = 'ITAL';
    private static final String LEGAL_ENTITY_ITALIAN_PEC_RECIPIENT_EMAIL = 'italiasalesforza@salesforza.it';
    private static final Boolean LEGAL_ENTITY_IRC_NOT_APPLICABLE = true;

    private static final String LEGAL_ENTITY_CREDIT_SEGMENTATION = 'CS1';
    private static final String LEGAL_ENTITY_DUNS_NUMBER = '987456321';
    private static final Integer LEGAL_ENTITY_PAYDEX_SCRORE = 1;
    private static final Integer LEGAL_ENTITY_FAILURE_SCORE = 2;
    private static final String LEGAL_ENTITY_STANDARD_RATING = '2';


    //
    // ---------------- BILLING ADDRESS CONSTANTS ----------------
    //
    public static final String BILLING_ADDRESS_CLIENT_NAME = 'Billing Address Account';
    public static final String BILLING_ADDRESS_PLATFORM = 'CGrowth';
    public static final String BILLING_ADDRESS_WEBSITE = 'www.test.com';
    public static final String BILLING_ADDRESS_REGION = 'APAC';
    public static final String BILLING_ADDRESS_COUNTRY = 'IN';
    public static final String BILLING_ADDRESS_STREET = 'street';
    public static final String BILLING_ADDRESS_POSTAL = '500049';
    public static final String BILLING_ADDRESS_CITY = 'Hyderabad';
    public static final String BILLING_ADDRESS_COUNTRY_CODE = 'IN';
    public static final String BILLING_ADDRESS_SHIP_STREET = 'street';
    public static final String BILLING_ADDRESS_SHIP_POSTAL = '500049';
    public static final String BILLING_ADDRESS_SHIP_STATE_CODE = 'AN';
    public static final String BILLING_ADDRESS_SHIP_CITY = 'Hyderabad';
    public static final String BILLING_ADDRESS_SHIP_COUNTRY_CODE = 'IN';
    public static final String BILLING_ADDRESS_NAME = 'Billing Account Name';



    //
    // ---------------- DIRECT OP ACCOUNT CONSTANTS ----------------
    //
    public static final String DIRECT_OPERATION_CLIENT_NAME = 'DirectOpAccount';
    public static final String DIRECT_OPERATION_PLATFORM = 'CGrowth';
    public static final String DIRECT_OPERATION_CLIENT_TYPE = 'Retailer';
    public static final String DIRECT_OPERATION_CLIENT_SUBTYPE = 'Retailer';
    public static final String DIRECT_OPERATION_CURRENCY = 'INR';
    public static final String DIRECT_OPERATION_STATUS = 'New';
    public static final String DIRECT_OPERATION_SEGMENT = 'CGrowth L';
    public static final String DIRECT_OPERATION_WEBSITE = 'www.test.com';
    public static final String DIRECT_OPERATION_SECTOR = '1';
    public static final String DIRECT_OPERATION_VERTICAL = '200009';
    public static final String DIRECT_OPERATION_SUBVERTICAL = '159';
    public static final String DIRECT_OPERATION_REGION = 'APAC';
    public static final String DIRECT_OPERATION_COUNTRY = 'IN';
    public static final String DIRECT_OPERATION_LEVEL = 'L1';
    public static final String DIRECT_OPERATION_NAME = 'Direct Operation Account';



    //
    // ---------------- SERVICE ACCOUNT CONSTANTS ----------------
    //
    public static final String SERVICE_ACCOUNT_NAME = 'Service Account';
    public static final String SERVICE_ACCOUNT_CLIENT_NAME = 'TestAccount';
    public static final String SERVICE_ACCOUNT_CLIENT_TYPE = 'Advertiser';
    public static final String SERVICE_ACCOUNT_CLIENT_SUBTYPE = 'Brand';
    public static final String SERVICE_ACCOUNT_STATUS = 'New';
    public static final String SERVICE_ACCOUNT_WEBSITE = 'www.test.com';
    public static final String SERVICE_ACCOUNT_SECTOR = '1';
    public static final String SERVICE_ACCOUNT_VERTICAL = '200009';
    public static final String SERVICE_ACCOUNT_SUBVERTICAL = '159';
    public static final String SERVICE_ACCOUNT_REGION = 'APAC';
    public static final String SERVICE_ACCOUNT_COUNTRY = 'IN';
    public static final String SERVICE_ACCOUNT_PLATFORM = 'Cmax';
    public static final String SERVICE_ACCOUNT_PLATFORM_ID = '378542025156714496';


    
   





    //
    // ---------------- GENERATION METHODS ----------------
    //

    public static Account generate_LegalEntityAccount() {
        return new Account(
            RecordTypeId = LEGAL_ENTITY_RECORDTYPEID,
            Crt_Client_Name__c = LEGAL_ENTITY_CLIENT_NAME,
            Crt_Platform__c = LEGAL_ENTITY_PLATFORM,
            Website = LEGAL_ENTITY_WEBSITE,
            Crt_Sector__c = LEGAL_ENTITY_SECTOR,
            Crt_Region__c = LEGAL_ENTITY_REGION,
            Crt_Country__c = LEGAL_ENTITY_COUNTRY,
            BillingStreet = LEGAL_ENTITY_BILLING_STREET,
            BillingPostalCode = LEGAL_ENTITY_BILLING_POSTAL,
            BillingState = LEGAL_ENTITY_BILLING_STATE,
            BillingCity = LEGAL_ENTITY_BILLING_CITY,
            BillingCountry = LEGAL_ENTITY_BILLING_COUNTRY,
            Crt_Integration_Status__c = LEGAL_ENTITY_INTEGRATION_STATUS,
            ShippingStreet = LEGAL_ENTITY_SHIP_STREET,
            ShippingCity = LEGAL_ENTITY_SHIP_CITY,
            ShippingPostalCode = LEGAL_ENTITY_SHIP_POSTAL,
            ShippingCountryCode = LEGAL_ENTITY_SHIP_COUNTRY_CODE,
            ShippingStateCode = LEGAL_ENTITY_SHIP_STATE_CODE,
            Name = LEGAL_ENTITY_NAME,
            Crt_Name_Local__c = LEGAL_ENTITY_NAME_LOCAL,
            Crt_Billing_Readiness_Review__c = LEGAL_ENTITY_BILLING_READINESS_REVIEW,
            Crt_Compliance_Review__c = LEGAL_ENTITY_COMPLIANCE_REVIEW,
            Crt_Company_VAT_Number__c = LEGAL_ENTITY_VAT_NUMBER,
            vlocity_cmt__TaxExemptionType__c = LEGAL_ENTITY_TAX_EXEMPTION_TYPE,
            Crt_Company_ID_Number__c = LEGAL_ENTITY_COMPANY_ID_NUMBER,
            Crt_Mandatory_PO__c = LEGAL_ENTITY_MANDATORY_PO,
            Crt_Italian_Recipient_Code__c = LEGAL_ENTITY_ITALIAN_RECIPIENT_CODE,
            Crt_Italian_PEC_RecipientCertifiedEmail__c = LEGAL_ENTITY_ITALIAN_PEC_RECIPIENT_EMAIL,
            Crt_IRC_NA__c = LEGAL_ENTITY_IRC_NOT_APPLICABLE,
            Crt_Credit_Segmentation__c = LEGAL_ENTITY_CREDIT_SEGMENTATION,
            Crt_Last_Credit_Risk_Review_Date__c = Date.today(),
            Crt_DUNS_Number__c = LEGAL_ENTITY_DUNS_NUMBER,
            Crt_Paydex_Score__c = LEGAL_ENTITY_PAYDEX_SCRORE,
            Crt_Failure_Score__c = LEGAL_ENTITY_FAILURE_SCORE,
            Crt_Standard_Rating__c = LEGAL_ENTITY_STANDARD_RATING,
            Crt_Last_Modified_Date_for_BRIM__c = System.Now()
        );
    }


    public static Account generate_BillingAddressAccount() {
        return new Account(
            RecordTypeId = BILLING_ADDRESS_RECORDTYPEID,
            Crt_Client_Name__c = BILLING_ADDRESS_CLIENT_NAME,
            Crt_Platform__c = BILLING_ADDRESS_PLATFORM,
            Website = BILLING_ADDRESS_WEBSITE,
            Crt_Region__c = BILLING_ADDRESS_REGION,
            Crt_Country__c = BILLING_ADDRESS_COUNTRY,
            BillingStreet = BILLING_ADDRESS_STREET,
            BillingPostalCode = BILLING_ADDRESS_POSTAL,
            BillingCity = BILLING_ADDRESS_CITY,
            BillingCountryCode = BILLING_ADDRESS_COUNTRY_CODE,
            ShippingStreet = BILLING_ADDRESS_SHIP_STREET,
            ShippingPostalCode = BILLING_ADDRESS_SHIP_POSTAL,
            ShippingStateCode = BILLING_ADDRESS_SHIP_STATE_CODE,
            ShippingCity = BILLING_ADDRESS_SHIP_CITY,
            ShippingCountryCode = BILLING_ADDRESS_SHIP_COUNTRY_CODE,
            Name = BILLING_ADDRESS_NAME
        );
    }


    public static Account generate_DirectOperationAccount() {
        return new Account(
            RecordTypeId = DIRECT_OPERATION_ACCOUNT_RECORDTYPEID,
            Crt_Client_Name__c = DIRECT_OPERATION_CLIENT_NAME,
            Crt_Platform__c = DIRECT_OPERATION_PLATFORM,
            Crt_Client_Type__c = DIRECT_OPERATION_CLIENT_TYPE,
            Crt_Client_Sub_type__c = DIRECT_OPERATION_CLIENT_SUBTYPE,
            Crt_Campaign_Currency__c = DIRECT_OPERATION_CURRENCY,
            Crt_Client_Status__c = DIRECT_OPERATION_STATUS,
            Crt_Client_Segment__c = DIRECT_OPERATION_SEGMENT,
            Website = DIRECT_OPERATION_WEBSITE,
            Crt_Sector__c = DIRECT_OPERATION_SECTOR,
            Crt_Vertical__c = DIRECT_OPERATION_VERTICAL,
            Crt_Sub_Vertical__c = DIRECT_OPERATION_SUBVERTICAL,
            Crt_Region__c = DIRECT_OPERATION_REGION,
            Crt_Country__c = DIRECT_OPERATION_COUNTRY,
            Crt_Account_Level__c = DIRECT_OPERATION_LEVEL,
            Name = DIRECT_OPERATION_NAME
        );
    }


    public static Account generate_ServiceAccount(Id operationalAccountId) {
        return new Account(
            RecordTypeId = DIRECTSERVICEACCOUNT_RECORDTYPEID,
            Name = SERVICE_ACCOUNT_NAME,
            Crt_Client_Name__c = SERVICE_ACCOUNT_CLIENT_NAME,
            Crt_Client_Type__c = SERVICE_ACCOUNT_CLIENT_TYPE,
            Crt_Client_Sub_type__c = SERVICE_ACCOUNT_CLIENT_SUBTYPE,
            Crt_Client_Status__c = SERVICE_ACCOUNT_STATUS,
            Website = SERVICE_ACCOUNT_WEBSITE,
            Crt_Sector__c = SERVICE_ACCOUNT_SECTOR,
            Crt_Vertical__c = SERVICE_ACCOUNT_VERTICAL,
            Crt_Sub_Vertical__c = SERVICE_ACCOUNT_SUBVERTICAL,
            Crt_Region__c = SERVICE_ACCOUNT_REGION,
            Crt_Country__c = SERVICE_ACCOUNT_COUNTRY,
            Crt_Platform__c = SERVICE_ACCOUNT_PLATFORM,
            Crt_Platform_ID__c = SERVICE_ACCOUNT_PLATFORM_ID,
            ParentId = operationalAccountId
        );
    }
}