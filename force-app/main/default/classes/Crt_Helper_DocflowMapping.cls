/**
 * @description       : 
 * @author            : mcave
 * @group             : 
 * @last modified on  : 07-04-2025
 * @last modified by  : mcave
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.1   29-09-2025   Kalyani Vairagade (LTIM)          SF1-23838 : added new PRODUCT_CODE_DSPPM logic and EffectiveStartDate node in IO and also change the naming conversions of class level variable
 * 1.2   11-07-2025   Kalyani Vairagade (LTIM)          SF1-25221 : changed the methods from private to public and added query parameter in contract version
 * 1.3   07/11/2025   Bartosz Jagiello                  SF1-24634 : Order Flow - Order reference new management
 * 1.4   5-Jan-2026  Udai KC                            SF1-26534 : Changed Legal entity Name to Crt_Account_Name__c and added new Field called Company Local Name
 * 1.5   16-Feb-2026 Kalyani Vairagade (LTM)            SF1-22907 : Created the method getTranslationFromDM to get translated values and send to docflow
 * 1.6   04-Jun-2026 Subhashish Sahu(LTM)               SF1-28611 : Created buildCampaingDetailsFromOrderItems which forms CampaignDetailsNode from OrderItems for cgrowth and existing runs for non cgrowth
 **/
public with sharing class Crt_Helper_DocflowMapping {

    public static final String CONTRACT_CONTACT_RELATIONSHIP_CONTACT_ROLE_BILLING = 'Receives Invoice';
    public static final String CONTRACT_CONTACT_RELATIONSHIP_CONTACT_ROLE_COMMERCIAL = 'Commercial';
    public static final String CONTRACT_CONTACT_RELATIONSHIP_CONTACT_ROLE_CASH_COLLECTION = 'Cash Collection';

    public static final String CONTRACT_CONTACT_RELATIONSHIP_CONTRACT_OA_TYPE_CLIENT = 'Client';
    public static final String CONTRACT_CONTACT_RELATIONSHIP_CONTRACT_OA_TYPE_AGENCY = 'Agency';
    public static final String PRODUCT_CODE_DSP = 'DSP';
    public static final String PRODUCT_CODE_CMS = 'CMS';
    public static final String PRODUCT_CODE_PCM2 = 'PCM2';
    public static final String PRODUCT_CODE_MAXOTHF = 'MAXOTHF';
    public static final String CONTRACT_TERM_FAMILY_PAYMENT = 'Payment and Billing Conditions';
    public static final String CONTRACT_TERM_FAMILY_OTHER = 'Other Legal Terms and Conditions';
    public static final String CONTRACT_TERM_FAMILY_OTHER_FINANCE = 'Other Finance Conditions';
    public static final String CONTRACT_TERM_TYPE_PAYMENT_METHOD = 'Payment Method';
    public static final String CONTRACT_TERM_TYPE_ACC_PAYMENT_TERMS = 'Accounts Receivable Payment Terms';
    public static final String CONTRACT_TERM_TYPE_ANY_OTHER_NON_STANDARD_LEGAL_TERMS = 'Any Other Non-Standard Legal Terms?';
    public static final String CONTRACT_TERM_TYPE_ANY_OTHER_NON_STANDARD_FINANCE_OR_BILLING_TERMS = 'Any Other Non-Standard Finance Or Billing Terms?';
    public static final String PRODUCT_CODE_DSPPM = 'DSPPM';//SF1-23838
    public static final String TRANSLATION_MATRIX_NAME = 'Contract_Translations';
    public static List<CalculationMatrixRow> mockRows;
    public static final Map<String, String> RECORD_TYPE_MAP = new Map<String, String>{
        'CRT_RT_ContractVersion_Operational_CGrowth' => 'CGrowth',
        'CRT_RT_ContractVersion_Operational_CMax' => 'CMax',
        'CRT_RT_ContractVersion_Operational_CYield' => 'CYield',
        'CRT_RT_ContractVersion_Operational_CGrid' => 'CGrid'
    };
    public static final String CONTRACT_TERM_TYPE_BILLING_CURRENCY = 'Billing Currency';
    public static final String CV_ORDERPLATFORM_NAME_CGROWTH = 'CGrowth';
    public static final String BUDGETTYPE_CAPPED = 'Capped';
    public static final String BUDGETTYPE_UNCAPPED = 'Uncapped';
    

    /**
     * @return a Map of String <=> Object that can be serialized to JSON to be sent to docflow
     * @param the aContractVersionDocflowID the record ID to transform to JSON object
     */
    public static Map<String , Object> mapContractVersionToDocflowTemplate(Id aContractVersionDocflowID){
        vlocity_cmt__ContractVersion__c contractVersion = queryContractVersionForMapping(aContractVersionDocflowID);
        List<QuoteLineItem> cpLineItemList = new List<QuoteLineItem>();
        List<OpportunityLineItem> opportunityLineItemList = new List<OpportunityLineItem>();
        List<vlocity_cmt__ContractTerm__c> contractTermList = new List<vlocity_cmt__ContractTerm__c>();
        List<OrderItem> orderItemList = new List<OrderItem>();

        contractTermList = queryContractTermForCV(aContractVersionDocflowID);

        if(contractVersion.CRT_QuoteId__c != null) {
            cpLineItemList = queryCPLineItemForContractVersion(contractVersion.CRT_QuoteId__c);
        }
        
        String cvRecordType = RECORD_TYPE_MAP.get(contractVersion?.RecordType.DeveloperName) != null ? RECORD_TYPE_MAP.get(contractVersion?.RecordType.DeveloperName) : ''; 
        
        if(cvRecordType != CV_ORDERPLATFORM_NAME_CGROWTH && contractVersion.Crt_OpportunityId__c != null) {
            opportunityLineItemList = queryOpportunityLineItemForCV(contractVersion.Crt_OpportunityId__c);
        }
        
        if(cvRecordType == CV_ORDERPLATFORM_NAME_CGROWTH && !contractVersion.Orders__r.isEmpty() && contractVersion.Orders__r[0].Id != null){//SF1-28611
            
            orderItemList = queryOrderItemsForCV(contractVersion.Orders__r[0].Id);
        }
        
        //SF1-22907 get transalted values from Decision matrix
        String contractLanguage = contractVersion?.Crt_Language__c;
        Map<String, String> translationMap = getTranslationFromDM(contractLanguage);
        //Initial IO Part
        Map<String , Object> InitialIO = new Map<String , Object>();
        InitialIO.put('Language', contractVersion?.Crt_Language__c);
        
        // IO Part
        Map<String , Object> IO = new Map<String , Object>();
        IO.put('Name', contractVersion.Crt_TECH_Reference_Number__c);
        IO.put('CampaignBrandName', contractVersion?.Crt_OpportunityId__r?.Crt_Opportunity_Name_Suffix__c);
        IO.put('PurchaseOrderRequired', contractVersion?.Crt_Purchase_Order_Required__c);
        IO.put('DescriptionChange', contractVersion?.Crt_OpportunityId__r?.Description);
        IO.put('NoRetailerSplit', !contractVersion?.Crt_Retailer_Split__c);
        IO.put('PPC', contractVersion?.Crt_Pay_Per_Cons_PPC__c);
        IO.put('GlobalBudgetUpsell', contractVersion?.Crt_OpportunityId__r?.Amount);
        IO.put('CurrencyIsoCode', contractVersion?.Crt_OpportunityId__r?.CurrencyIsoCode);
        IO.put('RecordTypeName', contractVersion?.vlocity_cmt__Type__c);
        IO.put('EffectiveStartDate', contractVersion?.Crt_Effective_Start_Date__c);//SF1-23838
        IO.put('ContractVersionType', contractVersion?.Crt_CVSubType__c);
        IO.put('RecordType', RECORD_TYPE_MAP.get(contractVersion?.RecordType.DeveloperName));
        IO.put('ClientWebsite', contractVersion?.vlocity_cmt__ContractId__r?.Account?.Website);
        

        Map<String, Object> CommercialConditions = new Map<String, Object>();
        
        //Fees part & CommercialConditions part
        if(!cpLineItemList.isEmpty()) {
            for(QuoteLineItem cpLineItemObj : cpLineItemList) {
                //SF1-23838 added condition as cpLineItemObj.Product2.ProductCode == PRODUCT_CODE_DSPPM
                if(cpLineItemObj.Product2.ProductCode == PRODUCT_CODE_DSP || cpLineItemObj.Product2.ProductCode == PRODUCT_CODE_DSPPM) {
                    IO.put('DSPTechnologyFees', cpLineItemObj.Crt_Percentage__c);
                } else if(cpLineItemObj.Product2.ProductCode == PRODUCT_CODE_CMS || cpLineItemObj.Product2.ProductCode == PRODUCT_CODE_PCM2) {
                    IO.put('ManagedFees', cpLineItemObj.Crt_Percentage__c);
                }
            }
        }

        //  Billing Part
        Map<String , Object> Billing = new Map<String , Object>();
        Billing.put('PurchaseOrder', contractVersion?.Crt_PO_Number__c);
        Billing.put('Option', contractVersion?.vlocity_cmt__ContractId__r?.Crt_whoispayor__c);
        Billing.put('SendBillOption', contractVersion?.Crt_Send_Bill_Option__c);

        //  Company Part
        Map<String , Object> Company = new Map<String , Object>();

        Company.put('AccountName', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.Crt_Account_Name__c);
        Company.put('NameLocal', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.Crt_Name_Local__c);
        Company.put('BillingStreet', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.BillingStreet);
        Company.put('BillingZipPostalCode', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.BillingPostalCode);
        Company.put('BillingCity', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.BillingCity);
        Company.put('StateProvince', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.BillingState);
        Company.put('Country', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.BillingCountry);
        Company.put('IDType', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.Crt_Company_ID_Type__c);
        Company.put('IDNumber', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.Crt_Company_ID_Number__c);
        Company.put('VATNumber', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.Crt_Company_VAT_Number__c);
        Company.put('VATNumberType', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.Crt_Company_VAT_Type__c);
        
        //  Client Part
        Map<String , Object> Client = new Map<String , Object>();
        if(!contractVersion?.Contract_Contact_Relationships__r.isEmpty()) {
            for(Crt_Contract_Contact_Relationship__c contractcontactRel : contractVersion?.Contract_Contact_Relationships__r) {
                if(contractcontactRel.Crt_Contract_OA_Type__c != CONTRACT_CONTACT_RELATIONSHIP_CONTRACT_OA_TYPE_CLIENT){
                    continue;
                }
                //Commercial
                if(contractcontactRel.Crt_Contact_Role__c.contains(CONTRACT_CONTACT_RELATIONSHIP_CONTACT_ROLE_COMMERCIAL)) {
                    Client.put('CommercialContactName', contractcontactRel?.Crt_Contact__r?.Name);
                    Client.put('CommercialContactEmail', contractcontactRel?.Crt_Contact__r?.Email);
                    Client.put('CommercialContactPhone', contractcontactRel?.Crt_Contact__r?.Phone);
                }
                //Financial
                if(contractcontactRel.Crt_Contact_Role__c.contains(CONTRACT_CONTACT_RELATIONSHIP_CONTACT_ROLE_BILLING)) {
                    Client.put('FinancialContactName', contractcontactRel?.Crt_Contact__r?.Name);
                    Client.put('FinancialContactEmail', contractcontactRel?.Crt_Contact__r?.Email);
                    Client.put('FinancialContactPhone', contractcontactRel?.Crt_Contact__r?.Phone);
                }   
            }
        }

        //Client.put('FinancialContactName', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.Crt_Company_VAT_Number__c);

        //  Criteo Part
        Map<String , Object> Criteo = new Map<String , Object>();
        Criteo.put('CommercialContactName', contractVersion?.Crt_Criteo_Commercial_Contact__r?.Name);
        Criteo.put('CommercialContactEmail', contractVersion?.Crt_Criteo_Commercial_Contact__r?.Email);
        Criteo.put('CommercialContactPhone', contractVersion?.Crt_Criteo_Commercial_Contact__r?.Phone);

        //Financial Part
        Map<String , Object> Financial = new Map<String , Object>();
        //Financial.put('CommercialContactPhone', contractVersion?.Crt_Criteo_Signer__r?.Phone);

        //  Agency Part
        Map<String , Object> Agency = new Map<String , Object>();
        Agency.put('AccountName',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.Name);
        Agency.put('BillingStreet',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.BillingStreet);
        Agency.put('BillingZipPostalCode',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.BillingPostalCode);
        Agency.put('BillingCity',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.BillingCity);
        Agency.put('StateProvince',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.BillingState);
        Agency.put('Country',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.BillingCountry);
        Agency.put('CompanyIDType',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.Crt_Company_ID_Type__c);
        Agency.put('CompanyIDNumber', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.Crt_Company_ID_Number__c);
        Agency.put('CompanyVATNumber',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.Crt_Company_VAT_Number__c);
        Agency.put('CompanyVATNumberType', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.Crt_Company_VAT_Type__c);

        //Agency Contact
        for(Crt_Contract_Contact_Relationship__c contractconRel : contractVersion?.Contract_Contact_Relationships__r) {
            if(contractconRel.Crt_Contract_OA_Type__c != CONTRACT_CONTACT_RELATIONSHIP_CONTRACT_OA_TYPE_AGENCY){
                continue;
            }
            //Commercial
            if(contractconRel.Crt_Contact_Role__c.contains(CONTRACT_CONTACT_RELATIONSHIP_CONTACT_ROLE_COMMERCIAL)) {
                Agency.put('CommercialContactName', contractconRel?.Crt_Contact__r?.Name);
                Agency.put('CommercialContactEmail', contractconRel?.Crt_Contact__r?.Email);
                Agency.put('CommercialContactPhone', contractconRel?.Crt_Contact__r?.Phone);
            }
            //Financial
            if(contractconRel.Crt_Contact_Role__c.contains(CONTRACT_CONTACT_RELATIONSHIP_CONTACT_ROLE_BILLING)) {
                Agency.put('FinancialContactName', contractconRel?.Crt_Contact__r?.Name);
                Agency.put('FinancialContactEmail', contractconRel?.Crt_Contact__r?.Email);
                Agency.put('FinancialContactPhone', contractconRel?.Crt_Contact__r?.Phone);
            }   
        }

        //Date Part - Node name Date
        Map<String , Object> DateMap = new Map<String , Object>();
        DateMap.put('Start',contractVersion?.Crt_Effective_Start_Date__c);
        DateMap.put('End',contractVersion?.Crt_Effective_End_Date__c);

        //CampaignDetails Part
        //List<Map<String , Object>> CampaignDetails = new List<Map<String , Object>>();
        //CampaignDetails.put('ProductCode', '');
        List<Object> CampaignDetails = new List<Object>();
        
        Date serviceDateValue = null;
        Date endDateValue = null;
        String pitchEffort = null;//SF1-29920
        //if contract language is having label in space remove while sending in tralasted field mapping
         String contractLanguageWithoutSpace =  contractLanguage == 'Portuguese (PT)' ? 'PortuguesePT' :
                                                contractLanguage == 'Portuguese (BR)' ? 'PortugueseBR' :
                                                contractLanguage;

        //Payments Part
        String contractTermBillingCurrency = '';
        Map<String , Object> PaymentMethodTranslated = new Map<String , Object>();
        Map<String , Object> PaymentTermsTranslated = new Map<String , Object>();
        if(!contractTermList.isEmpty()) {
            for(vlocity_cmt__ContractTerm__c contractTerm : contractTermList) {
                if(contractTerm.Crt_Contract_Term_Catalog__r.Crt_Term_Family__c == CONTRACT_TERM_FAMILY_PAYMENT){
                    if(contractTerm.Crt_Contract_Term_Catalog__r.Crt_Term_Type__c == CONTRACT_TERM_TYPE_PAYMENT_METHOD) {
                        PaymentMethodTranslated.put(contractLanguageWithoutSpace, contractTerm?.Crt_Contract_Term_Value__c);
                        // if Translation available then add translated value
                        String paymentMethodKey = contractTerm?.Crt_Contract_Term_Value__c + '-' + 'PaymentMethod' + '-' + contractLanguage;
                        if (translationMap.containsKey(paymentMethodKey)) {
                            PaymentMethodTranslated.put(contractLanguageWithoutSpace, translationMap.get(paymentMethodKey));
                        }
                    } else if(contractTerm.Crt_Contract_Term_Catalog__r.Crt_Term_Type__c == CONTRACT_TERM_TYPE_ACC_PAYMENT_TERMS) {
                        PaymentTermsTranslated.put(contractLanguageWithoutSpace, contractTerm?.Crt_Contract_Term_Value__c);

                        // if Translation available then add translated value
                        String PaymentTermsKey = contractTerm?.Crt_Contract_Term_Value__c + '-'+'PaymentTerms' + '-' + contractLanguage;
                        if (translationMap.containsKey(PaymentTermsKey)) {
                            PaymentTermsTranslated.put(contractLanguageWithoutSpace, translationMap.get(PaymentTermsKey));
                        }
                    } else if(contractTerm.Crt_Contract_Term_Catalog__r.Crt_Term_Type__c == CONTRACT_TERM_TYPE_BILLING_CURRENCY){
                        contractTermBillingCurrency = contractTerm?.Crt_Contract_Term_Value__c;
                        
                    }

                } else if(contractTerm.Crt_Contract_Term_Catalog__r.Crt_Term_Family__c == CONTRACT_TERM_FAMILY_OTHER && contractTerm.Crt_Contract_Term_Catalog__r.Crt_Term_Type__c == CONTRACT_TERM_TYPE_ANY_OTHER_NON_STANDARD_LEGAL_TERMS){
                    CommercialConditions.put('LegalConditions', contractTerm?.Crt_Reason_for_deviation__c);
                } else if(contractTerm.Crt_Contract_Term_Catalog__r.Crt_Term_Family__c == CONTRACT_TERM_FAMILY_OTHER_FINANCE && contractTerm.Crt_Contract_Term_Catalog__r.Crt_Term_Type__c == CONTRACT_TERM_TYPE_ANY_OTHER_NON_STANDARD_FINANCE_OR_BILLING_TERMS){
                    CommercialConditions.put('CommercialConditions', contractTerm?.Crt_Reason_for_deviation__c);
                }
            }
        }


        if(cvRecordType != CV_ORDERPLATFORM_NAME_CGROWTH && !opportunityLineItemList.isEmpty()) {
            CampaignDetailsWrapper objIOWrapper = buildCampaingDetailsFromOppLineItems(opportunityLineItemList,contractLanguageWithoutSpace,translationMap,contractLanguage,contractVersion,contractTermBillingCurrency);
            CampaignDetails = objIOWrapper.campaignDetails;
            IO.put('BillingFrequency',opportunityLineItemList[0].Crt_Billing_Frequency__c);
            IO.put('StartDate', objIOWrapper.minStartDate);
            IO.put('EndDate', objIOWrapper.maxEndDate);
            IO.put('pitchEffort', contractVersion?.Crt_OpportunityId__r?.Crt_Pitch_Effort__c);////SF1-29920
        }

        if(cvRecordType == CV_ORDERPLATFORM_NAME_CGROWTH  && !orderItemList.isEmpty()) {

            CampaignDetailsWrapper objIOWrapper = buildCampaingDetailsFromOrderItems(orderItemList,contractLanguageWithoutSpace,translationMap,contractLanguage,contractVersion,contractTermBillingCurrency);
            CampaignDetails = objIOWrapper.campaignDetails;
            IO.put('BillingFrequency',orderItemList[0].Crt_Billing_Frequency__c);
            IO.put('StartDate', objIOWrapper.minStartDate);
            IO.put('EndDate', objIOWrapper.maxEndDate);
            IO.put('pitchEffort', contractVersion?.Crt_OpportunityId__r?.Crt_Pitch_Effort__c);////SF1-29920
        }

        
        Map<String , Object> fullMapToReturn = new Map<String , Object>();
        fullMapToReturn.put('InitialIO', InitialIO);
        fullMapToReturn.put('IO', IO);
        fullMapToReturn.put('Billing', Billing);
        fullMapToReturn.put('Company', Company);
        fullMapToReturn.put('Client', Client);
        fullMapToReturn.put('Criteo', Criteo);
        fullMapToReturn.put('Agency', Agency);
        fullMapToReturn.put('Date', DateMap);
        fullMapToReturn.put('CampaignDetails', CampaignDetails);
        fullMapToReturn.put('PaymentMethodTranslated', PaymentMethodTranslated);
        fullMapToReturn.put('PaymentTermsTranslated', PaymentTermsTranslated);
        fullMapToReturn.put('LegalConditions', CommercialConditions.get('LegalConditions'));
        fullMapToReturn.put('CommercialConditions', CommercialConditions.get('CommercialConditions'));
        System.debug('fullMapToReturn'+IO);
        return fullMapToReturn;
    }

    public static vlocity_cmt__ContractVersion__c queryContractVersionForMapping(id aContractVersionDocflowID){
        vlocity_cmt__ContractVersion__c contractVersionToSign = [
            SELECT
                Id,
                vlocity_cmt__ContractId__c,
                Crt_Retailer_Split__c,
                Crt_Pay_Per_Cons_PPC__c,
                Crt_IO_Name__c,
                Crt_TECH_Reference_Number__c,
                CRT_QuoteId__c,
                // language
                toLabel(Crt_Language__c),
                // General details
                Name,
                vlocity_cmt__ContractId__r.Crt_whoispayor__c,
                vlocity_cmt__Type__c,
                Crt_PO_Number__c,
                Crt_Send_Bill_Option__c,
                Crt_Purchase_Order_Required__c,
                Crt_QuoteId__r.vlocity_cmt__PoNumber__c,
                Crt_CVSubType__c,
                RecordType.DeveloperName,
                Crt_Uncapped__c,
                //Date 
                Crt_Effective_Start_Date__c,
                Crt_Effective_End_Date__c,
                // Client
                vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.Name,
                vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.Crt_Account_Name__c,
                vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.Crt_Name_Local__c,
                vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.BillingStreet,
                vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.BillingPostalCode,
                vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.BillingState,
                vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.BillingCity,
                vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.BillingCountry,
                toLabel(vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.Crt_Company_ID_Type__c),
                vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.Crt_Company_VAT_Number__c,
                vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.Crt_Company_ID_Number__c,
                toLabel(vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r.Crt_Company_VAT_Type__c),

                // Commercial
                Crt_Criteo_Signer__r.Name,
                Crt_Criteo_Signer__r.Email,
                Crt_Criteo_Signer__r.Phone,

                Crt_Criteo_Commercial_Contact__r.Name,
                Crt_Criteo_Commercial_Contact__r.Email,
                Crt_Criteo_Commercial_Contact__r.Phone,

                // Agency
                vlocity_cmt__ContractId__r.Crt_Contracted_Agency__r.Name,
                vlocity_cmt__ContractId__r.Crt_Contracted_Agency__r.BillingStreet,
                vlocity_cmt__ContractId__r.Crt_Contracted_Agency__r.BillingPostalCode,
                vlocity_cmt__ContractId__r.Crt_Contracted_Agency__r.BillingState,
                vlocity_cmt__ContractId__r.Crt_Contracted_Agency__r.BillingCity,
                vlocity_cmt__ContractId__r.Crt_Contracted_Agency__r.BillingCountry,
                toLabel(vlocity_cmt__ContractId__r.Crt_Contracted_Agency__r.Crt_Company_ID_Type__c),
                vlocity_cmt__ContractId__r.Crt_Contracted_Agency__r.Crt_Company_VAT_Number__c,
                vlocity_cmt__ContractId__r.Crt_Contracted_Agency__r.Crt_Company_ID_Number__c,
                toLabel(vlocity_cmt__ContractId__r.Crt_Contracted_Agency__r.Crt_Company_VAT_Type__c),

                vlocity_cmt__ContractId__r.Account.Website,

                // Change order details
                Crt_OpportunityId__r.Amount,
                Crt_OpportunityId__r.Description,
                Crt_OpportunityId__r.Crt_Pitch_Effort__c,
                Crt_OpportunityId__r.Crt_Opportunity_Name_Suffix__c,
                Crt_OpportunityId__r.CurrencyIsoCode,
                // Contacts related to contractversion
                (
                    SELECT
                        Id,
                        Crt_Contact__r.Name,
                        Crt_Contact__r.Email,
                        Crt_Contact__r.Phone,
                        Crt_Contact_Role__c,
                        Crt_Contract_OA_Type__c
                    FROM
                        Contract_Contact_Relationships__r
                    WHERE
                        // Client Contact Commercial: Orange in Rewan's file
                        (
                            Crt_Contact_Role__c INCLUDES (:CONTRACT_CONTACT_RELATIONSHIP_CONTACT_ROLE_COMMERCIAL)
                            AND
                            Crt_Contract_OA_Type__c = :CONTRACT_CONTACT_RELATIONSHIP_CONTRACT_OA_TYPE_CLIENT
                        )
                        // Client Contact Billing : Blue in Rewan's file
                        OR
                        (
                            Crt_Contact_Role__c INCLUDES (:CONTRACT_CONTACT_RELATIONSHIP_CONTACT_ROLE_BILLING)
                            AND
                            Crt_Contract_OA_Type__c = :CONTRACT_CONTACT_RELATIONSHIP_CONTRACT_OA_TYPE_CLIENT
                        )
                        // Agency financial : Grey in Rewan's file
                        OR
                        (
                            Crt_Contact_Role__c INCLUDES (:CONTRACT_CONTACT_RELATIONSHIP_CONTACT_ROLE_COMMERCIAL)
                            AND
                            Crt_Contract_OA_Type__c = :CONTRACT_CONTACT_RELATIONSHIP_CONTRACT_OA_TYPE_AGENCY
                        )
                        // Agency financial : Blue in Rewan's file
                        OR
                        (
                            Crt_Contact_Role__c INCLUDES (:CONTRACT_CONTACT_RELATIONSHIP_CONTACT_ROLE_BILLING)
                            AND
                            Crt_Contract_OA_Type__c = :CONTRACT_CONTACT_RELATIONSHIP_CONTRACT_OA_TYPE_AGENCY
                        )
                ),
                (
                    Select 
                        Id,
                        Crt_Platform_Currency__c 
                    FROM 
                        Orders__r
                    Order by CreatedDate
                )
            FROM
                vlocity_cmt__ContractVersion__c
            WHERE
                Id = :aContractVersionDocflowID
        ];
        return contractVersionToSign;
    }

    public static List<QuoteLineItem> queryCPLineItemForContractVersion(Id contractVersionQuoteId) {
        List<QuoteLineItem> cpLineItemList = new List<QuoteLineItem>([
            SELECT 
                Id,
                QuoteId,
                Crt_Percentage__c,
                Product2Id,
                Product2.ProductCode
            FROM
                QuoteLineItem
            WHERE
                QuoteId = :contractVersionQuoteId
        ]);
        return cpLineItemList;
    }

    public static List<OpportunityLineItem> queryOpportunityLineItemForCV(Id opportunityId) {
        List<OpportunityLineItem> oppLineItemList = new List<OpportunityLineItem>([
            SELECT
                Id,
                ProductCode,
                UnitPrice,
                Product2.Name,
                Product2.Description,
                Description,
                Crt_RetailerName__c,
                ServiceDate,
                CRT_End_Date__c,
                Crt_Billing_Frequency__c 
            FROM
                OpportunityLineItem
            WHERE
                OpportunityId = :opportunityId
        ]);
        return oppLineItemList;
    }

    public static List<vlocity_cmt__ContractTerm__c> queryContractTermForCV(Id contractVersionQuoteId) {
        List<vlocity_cmt__ContractTerm__c> contractTermList = new List<vlocity_cmt__ContractTerm__c>([
            SELECT
                Id,
                Crt_Contract_Term_Value__c,
                Crt_Contract_Term_Catalog__c,
                vlocity_cmt__ContractVersionId__c,
                Crt_Contract_Term_Catalog__r.Crt_Term_Family__c,
                Crt_Contract_Term_Catalog__r.Crt_Term_Type__c,
                Crt_Reason_for_deviation__c
            FROM
                vlocity_cmt__ContractTerm__c
            WHERE
                vlocity_cmt__ContractVersionId__c = : contractVersionQuoteId 
                AND (Crt_Contract_Term_Catalog__r.Crt_Term_Family__c =: CONTRACT_TERM_FAMILY_PAYMENT 
                    OR Crt_Contract_Term_Catalog__r.Crt_Term_Family__c =: CONTRACT_TERM_FAMILY_OTHER 
                    OR Crt_Contract_Term_Catalog__r.Crt_Term_Family__c =: CONTRACT_TERM_FAMILY_OTHER_FINANCE)
        ]);
        return contractTermList;            
    }
    
    /**
    * @description : method get translated values from decision matrix 
    * Jira Number  : SF1-22907
    * @param       : language - the contract language
    * @return      : Map<String, String> return map of input as a fieldname,source and value selected as a key and translated value
    */

    public static Map<String, String> getTranslationFromDM(String language) {

        Map<String, String> translationMap = new Map<String, String>();
        List<CalculationMatrixRow> calMatrixRows = new List<CalculationMatrixRow>();

        if (Test.isRunningTest() && mockRows != null) {
            calMatrixRows = mockRows;
        } else {
            calMatrixRows = [
                SELECT InputData, OutputData
                FROM CalculationMatrixRow
                WHERE CalculationMatrixVersion.CalculationMatrix.UniqueName = :TRANSLATION_MATRIX_NAME
                AND CalculationMatrixVersion.IsEnabled = true
            ];
        }

        for (CalculationMatrixRow calMatrixRow : calMatrixRows) {

            if (String.isBlank(calMatrixRow.InputData) || String.isBlank(calMatrixRow.OutputData)) {
                continue;
            }
            
            Map<String, Object> inputMap = (Map<String, Object>) JSON.deserializeUntyped(calMatrixRow.InputData);
            Map<String, Object> outputMap = (Map<String, Object>) JSON.deserializeUntyped(calMatrixRow.OutputData);

            String calMatrixLanguage = (String) inputMap.get('Language');
            if (calMatrixLanguage != language) continue;

            String source = (String) inputMap.get('Source');
            String fieldName   = (String) inputMap.get('TranslateFieldName');
            String value       = (String) outputMap.get('TranslatedValue');

            if (source != null && fieldName != null) {
                String key = source + '-' + fieldName + '-' + language;
                translationMap.put(key, value);
            }
        }

        return translationMap;
    }

    public static List<OrderItem> queryOrderItemsForCV(Id orderId) {//SF1-28611
        List<OrderItem> orderItemList = new List<OrderItem>([
            SELECT
                Id, 
                crt_total_budget__c, 
                crt_billing_unit__c, 
                product2id, 
                quantity, 
                crt_order_amount__c, 
                orderid, 
                crt_productname__c, 
                crt_months__c, 
                pricebookentryid, 
                UnitPrice, 
                crt_always_on__c, 
                crt_monthly_budget__c, 
                crt_previous_amount__c, 
                crt_budget_type__c,
                Product2.Name, 
                Product2.Description,
                Product2.ProductCode, 
                EndDate, 
                ServiceDate, 
                Crt_Retailer__c, 
                Crt_Billing_Frequency__c,
                Description
            FROM
                OrderItem
            WHERE
                OrderId = :orderId
        ]);
        return orderItemList;
    }

    
   /**
    * @description : method build campaign details node
    * Jira Number  : SF1-28611
    * @param       : orderItemList - OrderItems 
    * @return      : CampaignDetailsWrapper
    */
    private static CampaignDetailsWrapper buildCampaingDetailsFromOrderItems(List<OrderItem> orderItemList, String contractLanguageWithoutSpace, Map<String,String> translationMap,String contractLanguage,vlocity_cmt__ContractVersion__c contractVersion,String contractTermBillingCurrency){
            
            CampaignDetailsWrapper resultWrapper = new CampaignDetailsWrapper();
            List<Object> CampaignDetails = new List<Object>();
            
            Date minStartDate = null;
            Date maxEndDate = null;
            for(OrderItem oItem : orderItemList) {
                Map<String , Object> oICampaignDetails = new Map<String , Object>();
                Map<String , Object> oliCampaignDetailsTranslated = new Map<String , Object>();
                Map<String , Object> oliCampaignDescriptionTranslated = new Map<String , Object>();
                oICampaignDetails.put('StartDate', '' + String.valueOf(oItem.ServiceDate));
                oICampaignDetails.put('EndDate', '' + String.valueOf(oItem.EndDate));
                oICampaignDetails.put('ProductCode', oItem?.Product2?.ProductCode);
                oICampaignDetails.put('ProductName', oItem?.Product2?.Name);
                //default translation value 
                oliCampaignDetailsTranslated.put(contractLanguageWithoutSpace, oItem?.Product2?.Name);
                oliCampaignDescriptionTranslated.put(contractLanguageWithoutSpace, oItem?.Product2?.Description);

                oICampaignDetails.put('Retailer', oItem?.Crt_Retailer__c);
                oICampaignDetails.put('Budget', oItem?.UnitPrice);
                oICampaignDetails.put('Description', oItem?.Description);
                
                

                // Translated values (from Decision matrix)
                String labelKey = oItem?.Product2.ProductCode +'-' +'ProductLabel'+'-'+ contractLanguage;
                String descKey  = oItem?.Product2.ProductCode +'-'+'ProductDescription'+'-'+contractLanguage;
               
                 // Add translated values if available
                if (translationMap.containsKey(labelKey)) {
                    oliCampaignDetailsTranslated.put(contractLanguageWithoutSpace,translationMap.get(labelKey));
                }

                if (translationMap.containsKey(descKey)) {
                    oliCampaignDescriptionTranslated.put(contractLanguageWithoutSpace,translationMap.get(descKey));
                }

                oICampaignDetails.put('ProductLabelTranslated', oliCampaignDetailsTranslated);
                oICampaignDetails.put('ProductDescriptionTranslated', oliCampaignDescriptionTranslated);
                oICampaignDetails.put('BudgetType', contractVersion?.Crt_Uncapped__c == true ? BUDGETTYPE_UNCAPPED: BUDGETTYPE_CAPPED);
                oICampaignDetails.put('Currency', contractVersion?.Orders__r[0]?.Crt_Platform_Currency__c);
                oICampaignDetails.put('BilledCurrency', contractTermBillingCurrency);
                minStartDate = minStartDate == null ? oItem.ServiceDate : minStartDate < oItem.ServiceDate ? minStartDate : oItem.ServiceDate;
                maxEndDate = maxEndDate == null ? oItem.EndDate : maxEndDate > oItem.EndDate ? maxEndDate : oItem.EndDate;
                CampaignDetails.add(oICampaignDetails);
            }



            resultWrapper.campaignDetails = CampaignDetails;
            resultWrapper.minStartDate = minStartDate;
            resultWrapper.maxEndDate = maxEndDate;

            return resultWrapper;
    }

    /**
    * @description : method build campaign details node
    * Jira Number  : SF1-28611
    * @param       : opportunityLineItemList - opportunity lines
    * @return      : CampaignDetailsWrapper
    */
    private static CampaignDetailsWrapper buildCampaingDetailsFromOppLineItems(List<OpportunityLineItem> opportunityLineItemList, String contractLanguageWithoutSpace, Map<String,String> translationMap,String contractLanguage,vlocity_cmt__ContractVersion__c contractVersion,String contractTermBillingCurrency){
            
            CampaignDetailsWrapper resultWrapper = new CampaignDetailsWrapper();
            List<Object> CampaignDetails = new List<Object>();
            
            Date minStartDate = null;
            Date maxEndDate = null;
            for(OpportunityLineItem oppLineItem : opportunityLineItemList) {
                Map<String , Object> oliCampaignDetails = new Map<String , Object>();
                Map<String , Object> oliCampaignDetailsTranslated = new Map<String , Object>();
                Map<String , Object> oliCampaignDescriptionTranslated = new Map<String , Object>();
                oliCampaignDetails.put('StartDate', '' + String.valueOf(oppLineItem.ServiceDate));
                oliCampaignDetails.put('EndDate', '' + String.valueOf(oppLineItem.CRT_End_Date__c));
                oliCampaignDetails.put('ProductCode', oppLineItem?.ProductCode);
                oliCampaignDetails.put('ProductName', oppLineItem?.Product2?.Name);
                
                //default translation value 
                oliCampaignDetailsTranslated.put(contractLanguageWithoutSpace, oppLineItem?.Product2?.Name);
                oliCampaignDescriptionTranslated.put(contractLanguageWithoutSpace, oppLineItem?.Product2?.Description);

                oliCampaignDetails.put('Retailer', oppLineItem?.Crt_RetailerName__c);
                oliCampaignDetails.put('Budget', oppLineItem?.UnitPrice);
                oliCampaignDetails.put('Description', oppLineItem?.Description);
                
                
                
                //pitchEffort = oppLineItem?.Opportunity?.Crt_Pitch_Effort__c;//SF1-29920

                // Translated values (from Decision matrix)
                String labelKey = oppLineItem?.ProductCode +'-' +'ProductLabel'+'-'+ contractLanguage;
                String descKey  = oppLineItem?.ProductCode +'-'+'ProductDescription'+'-'+contractLanguage;
               
                 // Add translated values if available
                if (translationMap.containsKey(labelKey)) {
                    oliCampaignDetailsTranslated.put(contractLanguageWithoutSpace,translationMap.get(labelKey));
                }

                if (translationMap.containsKey(descKey)) {
                    oliCampaignDescriptionTranslated.put(contractLanguageWithoutSpace,translationMap.get(descKey));
                }

                oliCampaignDetails.put('ProductLabelTranslated', oliCampaignDetailsTranslated);
                oliCampaignDetails.put('ProductDescriptionTranslated', oliCampaignDescriptionTranslated);
                oliCampaignDetails.put('BudgetType', contractVersion?.Crt_Uncapped__c == true ? BUDGETTYPE_UNCAPPED: BUDGETTYPE_CAPPED);
                oliCampaignDetails.put('BilledCurrency', contractTermBillingCurrency);
                minStartDate = minStartDate == null ? oppLineItem.ServiceDate : minStartDate < oppLineItem.ServiceDate ? minStartDate : oppLineItem.ServiceDate;
                maxEndDate = maxEndDate == null ? oppLineItem.CRT_End_Date__c : maxEndDate > oppLineItem.CRT_End_Date__c ? maxEndDate : oppLineItem.CRT_End_Date__c;
                CampaignDetails.add(oliCampaignDetails);
                //IO.put('BillingFrequency',opportunityLineItemList[0].Crt_Billing_Frequency__c);
            }



            resultWrapper.campaignDetails = CampaignDetails;
            resultWrapper.minStartDate = minStartDate;
            resultWrapper.maxEndDate = maxEndDate;

            return resultWrapper;
    }

    private class CampaignDetailsWrapper {//SF1-28611

        public List<Object> campaignDetails { get; set; }
        public Date minStartDate { get; set; }
        public Date maxEndDate { get; set; }

    }

}