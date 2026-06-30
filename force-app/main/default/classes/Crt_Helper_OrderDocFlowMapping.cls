/**
* @File Name : Crt_Helper_OrderDocFlowMapping.cls
* @Description : Helper class for order doc flow mapping
* @Author : Kalyani [LTIM]
* @Last Modified By :
* @Last Modified On : October 31, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | October 31, 2025 |   | Initial Version // SF1-25221
* 1.0 | November 25, 2025 |   | // SF1-26005 added new fields in Order Mapping
* 1.1 | June 08, 2026     | Subhashish Sahu(LTM) | SF1-28611  Created buildCampaignDetailsOrderItems which forms CampaignDetailsNode from OrderItems for cgrowth and existing runs for non cgrowth
**/

public with sharing class Crt_Helper_OrderDocFlowMapping {

    /**
    * @description : method to map orders and it related data to generate doc flow templates
    * Jira Number  : SF1-25221
    * @param       : recordId - the orderId the record ID to transform to JSON object
    * @return      : Map of String <=> Object that can be serialized to JSON to be sent to docflow
    */
    public static Map<String , Object> mapOrderToDocflowTemplate(Id orderId){
		Map<String , Object> orderDocFlowMapping = new Map<String , Object>();
        Order orderDetails = new Order();
		vlocity_cmt__ContractVersion__c contractVersion = new vlocity_cmt__ContractVersion__c();
        List<QuoteLineItem> cpLineItemList = new List<QuoteLineItem>();
        List<OpportunityLineItem> opportunityLineItemList = new List<OpportunityLineItem>();
        List<vlocity_cmt__ContractTerm__c> contractTermList = new List<vlocity_cmt__ContractTerm__c>();
        List<OrderItem> orderItemList = new List<OrderItem>();
        String cvRecordType = '';
        //get order and order items details
        if(orderId != null){
            orderDetails = queryOrderForMapping(orderId);
        }
        //get contract versions and term detail
		if(orderDetails.Crt_Contract_Version__c != null){
            contractVersion = Crt_Helper_DocflowMapping.queryContractVersionForMapping(orderDetails.Crt_Contract_Version__c);
		    contractTermList = Crt_Helper_DocflowMapping.queryContractTermForCV(orderDetails.Crt_Contract_Version__c);
            cvRecordType = Crt_Helper_DocflowMapping.RECORD_TYPE_MAP.get(contractVersion?.RecordType.DeveloperName) != null ? Crt_Helper_DocflowMapping.RECORD_TYPE_MAP.get(contractVersion?.RecordType.DeveloperName) : ''; 
            
        }
        //get cp line items 
        if(contractVersion.CRT_QuoteId__c != null) {
            cpLineItemList = Crt_Helper_DocflowMapping.queryCPLineItemForContractVersion(contractVersion.CRT_QuoteId__c);
        }
        //get opp line items
        if(cvRecordType != Crt_Helper_DocflowMapping.CV_ORDERPLATFORM_NAME_CGROWTH && (orderDetails.OpportunityId!=null || contractVersion.Crt_OpportunityId__c != null)) {// SF1-28611 
            opportunityLineItemList = Crt_Helper_DocflowMapping.queryOpportunityLineItemForCV(orderDetails.OpportunityId != null? orderDetails.OpportunityId : contractVersion.Crt_OpportunityId__c);
        }
        //get Order items // SF1-28611 
        if(cvRecordType == Crt_Helper_DocflowMapping.CV_ORDERPLATFORM_NAME_CGROWTH && orderDetails.Id !=null) {
            orderItemList = Crt_Helper_DocflowMapping.queryOrderItemsForCV(orderDetails.Id);
        }

		//Initial IO Node
        Map<String , Object> initialIO = new Map<String , Object>();
        initialIO.put('Language', contractVersion?.Crt_Language__c);
        
        // IO Node
        Map<String , Object> insertionOrder = buildInsertionOrder(contractVersion,cpLineItemList,orderDetails);
        
        //CampaignDetails Node
        // Generating Term Billing Currency
        String contractTermBillingCurrency = '';
        if(!contractTermList.isEmpty()) {
            for(vlocity_cmt__ContractTerm__c contractTerm : contractTermList){
                if(contractTerm.Crt_Contract_Term_Catalog__r.Crt_Term_Family__c == Crt_Helper_DocflowMapping.CONTRACT_TERM_FAMILY_PAYMENT && 
                        contractTerm.Crt_Contract_Term_Catalog__r.Crt_Term_Type__c == Crt_Helper_DocflowMapping.CONTRACT_TERM_TYPE_BILLING_CURRENCY){
                        contractTermBillingCurrency = contractTerm?.Crt_Contract_Term_Value__c;
                        
                    }
            }
        }
        
        InsertionOrderWrapper objIOWrapper = new InsertionOrderWrapper();
        if(cvRecordType != Crt_Helper_DocflowMapping.CV_ORDERPLATFORM_NAME_CGROWTH)
            objIOWrapper = buildCampaignDetails(opportunityLineItemList,contractVersion,orderDetails,contractTermBillingCurrency);
        else if (cvRecordType == Crt_Helper_DocflowMapping.CV_ORDERPLATFORM_NAME_CGROWTH)
            objIOWrapper = buildCampaignDetailsOrderItems(orderItemList,contractVersion,orderDetails,contractTermBillingCurrency);
        
        insertionOrder.put('StartDate', objIOWrapper.startDate);
        insertionOrder.put('EndDate', objIOWrapper.endDate);
        insertionOrder.put('PitchEffort', orderDetails.Opportunity.Crt_Pitch_Effort__c);//SF1-29920
       
        //Billing Node
        Map<String , Object> billing = new Map<String , Object>();
        String poNumber = (contractVersion?.Crt_Purchase_Order_Required__c == 'Yes' && contractVersion?.Crt_PO_Number__c != null) ? contractVersion?.Crt_PO_Number__c : null;
        billing.put('PurchaseOrder', contractVersion?.Crt_PO_Number__c);
        billing.put('Option', contractVersion?.vlocity_cmt__ContractId__r?.Crt_whoispayor__c);
        billing.put('SendBillOption', contractVersion?.Crt_Send_Bill_Option__c);

        //Company Node
        Map<String , Object> company = buildCompanyNode(contractVersion);

        //  Criteo Node
        Map<String , Object> criteo = new Map<String , Object>();
        criteo.put('CommercialContactName', contractVersion?.Crt_Criteo_Commercial_Contact__r?.Name);
        criteo.put('CommercialContactEmail', contractVersion?.Crt_Criteo_Commercial_Contact__r?.Email);
        criteo.put('CommercialContactPhone', contractVersion?.Crt_Criteo_Commercial_Contact__r?.Phone);

       // Agency and Client Node
       Map<String , Object> agencyClientMap = buildAgencyAndClientNodes(contractVersion);
      
        //Date Node
        Map<String , Object> dateMap = new Map<String , Object>();
        DateMap.put('Start',contractVersion?.Crt_Effective_Start_Date__c);
        DateMap.put('End',contractVersion?.Crt_Effective_End_Date__c);

        //Payments details
        Map<String,Object> paymentResultMap = buildPaymentNodes(contractTermList);

        //Order Node
        Map<String , Object> order = buildOrderNode(orderDetails);
        
        orderDocFlowMapping.put('InitialIO', initialIO);
        orderDocFlowMapping.put('IO', insertionOrder);
        orderDocFlowMapping.put('Billing', billing);
        orderDocFlowMapping.put('Company', company);
        orderDocFlowMapping.put('Client', agencyClientMap.get('Client'));
        orderDocFlowMapping.put('Criteo', criteo);
        orderDocFlowMapping.put('Agency', agencyClientMap.get('Agency'));
        orderDocFlowMapping.put('Order', order);
        orderDocFlowMapping.put('Date', dateMap);
        orderDocFlowMapping.put('CampaignDetails', objIOWrapper.campaignDetails);
        orderDocFlowMapping.put('PaymentMethodTranslated', paymentResultMap.get('PaymentMethodTranslated'));
        orderDocFlowMapping.put('PaymentTermsTranslated',  paymentResultMap.get('PaymentTermsTranslated'));
        orderDocFlowMapping.put('LegalConditions',  paymentResultMap.get('LegalConditions'));
        orderDocFlowMapping.put('CommercialConditions', paymentResultMap.get('CommercialConditions'));
        system.debug('orderDocFlowMapping!!!'+JSON.serializePretty(orderDocFlowMapping));
       
        return orderDocFlowMapping;
	}

    /**
    * @description : method build io node
    * Jira Number  : SF1-25221
    * @param       : contractVersion - contract version details , cpLineItems - quote lines , objOrderDetails - Order object
    * @return      : Map<String , Object> return io json map  
    */
    private static Map<String, Object> buildInsertionOrder(vlocity_cmt__ContractVersion__c contractVersion,List<QuoteLineItem> cpLineItems,Order objOrderDetails) {
        Map<String,Object> insertionOrder = new Map<String,Object>();

        insertionOrder.put('Name', objOrderDetails?.Crt_TECH_Reference_Number__c);
        insertionOrder.put('CampaignBrandName', objOrderDetails?.OpportunityId != null ? objOrderDetails?.Opportunity?.Crt_Opportunity_Name_Suffix__c : contractVersion?.Crt_OpportunityId__r?.Crt_Opportunity_Name_Suffix__c);
        insertionOrder.put('PurchaseOrderRequired', contractVersion?.Crt_Purchase_Order_Required__c);
        insertionOrder.put('DescriptionChange', objOrderDetails?.OpportunityId != null ? objOrderDetails?.Opportunity?.Description : contractVersion?.Crt_OpportunityId__r?.Description);
        insertionOrder.put('NoRetailerSplit', !contractVersion?.Crt_Retailer_Split__c);
        insertionOrder.put('PPC', contractVersion?.Crt_Pay_Per_Cons_PPC__c);
        insertionOrder.put('GlobalBudgetUpsell',objOrderDetails?.OpportunityId != null ? objOrderDetails?.Opportunity?.Amount : contractVersion?.Crt_OpportunityId__r?.Amount);
        insertionOrder.put('CurrencyIsoCode', objOrderDetails?.OpportunityId != null ? objOrderDetails?.Opportunity?.CurrencyIsoCode : contractVersion?.Crt_OpportunityId__r?.CurrencyIsoCode);
        insertionOrder.put('RecordTypeName', contractVersion?.vlocity_cmt__Type__c);
        insertionOrder.put('EffectiveStartDate', contractVersion?.Crt_Effective_Start_Date__c);
        insertionOrder.put('ContractVersionType', contractVersion?.Crt_CVSubType__c);
        insertionOrder.put('RecordType', Crt_Helper_DocflowMapping.RECORD_TYPE_MAP.get(contractVersion?.RecordType.DeveloperName));
        insertionOrder.put('ClientWebsite', contractVersion?.vlocity_cmt__ContractId__r?.Account?.Website);
        addCPFees(insertionOrder, cpLineItems);
        return insertionOrder;
   }
    
    /**
    * @description : method to add percetage in io node based pn product code 
    * Jira Number  : SF1-25221
    * @param       : insertionOrder - io map ,cpLineItemList - quote lim list
    * @return      : 
    */
   private static void addCPFees(Map<String, Object> insertionOrder, List<QuoteLineItem> cpLineItemList) {
        //Fees 
        for (QuoteLineItem cpLineItemObj : cpLineItemList) {
            String productCode = cpLineItemObj?.Product2?.ProductCode;

            if (productCode == Crt_Helper_DocflowMapping.PRODUCT_CODE_DSP || productCode == Crt_Helper_DocflowMapping.PRODUCT_CODE_DSPPM) {
                insertionOrder.put('DSPTechnologyFees', cpLineItemObj.Crt_Percentage__c);
            }
            else if (productCode == Crt_Helper_DocflowMapping.PRODUCT_CODE_CMS || productCode == Crt_Helper_DocflowMapping.PRODUCT_CODE_PCM2) {
                insertionOrder.put('ManagedFees', cpLineItemObj.Crt_Percentage__c);
            }
        }
    }

    /**
    * @description : method build campaign details node
    * Jira Number  : SF1-25221
    * @param       : opportunityLineItemList - opportunity lines
    * @return      : InsertionOrderWrapper
    */
    private static InsertionOrderWrapper buildCampaignDetails(List<OpportunityLineItem> opportunityLineItemList,vlocity_cmt__ContractVersion__c contractVersion, Order orderDetails, String contractTermBillingCurrency) {
        InsertionOrderWrapper ioWrapper = new InsertionOrderWrapper();
        if(!opportunityLineItemList.isEmpty()) {
            Date minStartDate = null;
            Date maxEndDate = null;
            for(OpportunityLineItem oppLineItem : opportunityLineItemList) {
                Map<String , Object> oliCampaignDetails = new Map<String , Object>();
                Map<String , Object> oliCampaignDetailsTranslated = new Map<String , Object>();
                Map<String , Object> oliCampaignDescriptionTranslated = new Map<String , Object>();
                oliCampaignDetails.put('StartDate', '' + String.valueOf(oppLineItem.ServiceDate));
                oliCampaignDetails.put('EndDate', '' + String.valueOf(oppLineItem.CRT_End_Date__c));
                oliCampaignDetails.put('ProductCode', oppLineItem?.ProductCode);
                oliCampaignDetailsTranslated.put('English', oppLineItem?.Product2?.Name);
                oliCampaignDescriptionTranslated.put('English', oppLineItem?.Product2?.Description);
                oliCampaignDetails.put('Retailer', oppLineItem?.Crt_RetailerName__c);
                oliCampaignDetails.put('Budget', oppLineItem?.UnitPrice);
                oliCampaignDetails.put('Description', oppLineItem?.Description);
                oliCampaignDetails.put('ProductLabelTranslated', oliCampaignDetailsTranslated);
                oliCampaignDetails.put('ProductDescriptionTranslated', oliCampaignDescriptionTranslated);
                oliCampaignDetails.put('BudgetType', contractVersion?.Crt_Uncapped__c == true ? Crt_Helper_DocflowMapping.BUDGETTYPE_UNCAPPED: Crt_Helper_DocflowMapping.BUDGETTYPE_CAPPED);
                oliCampaignDetails.put('BilledCurrency', contractTermBillingCurrency);
                minStartDate = getMinDate(minStartDate,oppLineItem.ServiceDate);
                maxEndDate =  getMaxDate(maxEndDate,oppLineItem.CRT_End_Date__c);
                ioWrapper.campaignDetails.add(oliCampaignDetails);
            }
            ioWrapper.startDate = minStartDate;
            ioWrapper.endDate = maxEndDate;
        }
        return ioWrapper;

    }

   private static InsertionOrderWrapper buildCampaignDetailsOrderItems(List<OrderItem> orderItemList, vlocity_cmt__ContractVersion__c contractVersion, Order orderDetails, String contractTermBillingCurrency) {
        InsertionOrderWrapper ioWrapper = new InsertionOrderWrapper();
        if(!orderItemList.isEmpty()) {
            Date minStartDate = null;
            Date maxEndDate = null;
            for(OrderItem oItem : orderItemList) {
                Map<String , Object> oICampaignDetails = new Map<String , Object>();
                Map<String , Object> oICampaignDetailsTranslated = new Map<String , Object>();
                Map<String , Object> oICampaignDescriptionTranslated = new Map<String , Object>();
                oICampaignDetails.put('StartDate', '' + String.valueOf(oItem.ServiceDate));
                oICampaignDetails.put('EndDate', '' + String.valueOf(oItem.EndDate));
                oICampaignDetails.put('ProductCode', oItem?.Product2?.ProductCode);
                oICampaignDetailsTranslated.put('English', oItem?.Product2?.Name);
                oICampaignDescriptionTranslated.put('English', oItem?.Product2?.Description);
                oICampaignDetails.put('Retailer', oItem?.Crt_Retailer__c);
                oICampaignDetails.put('Budget', oItem?.UnitPrice);
                oICampaignDetails.put('Description', oItem?.Description);
                oICampaignDetails.put('ProductLabelTranslated', oICampaignDetailsTranslated);
                oICampaignDetails.put('ProductDescriptionTranslated', oICampaignDescriptionTranslated);
                oICampaignDetails.put('BudgetType', contractVersion?.Crt_Uncapped__c == true ? Crt_Helper_DocflowMapping.BUDGETTYPE_UNCAPPED: Crt_Helper_DocflowMapping.BUDGETTYPE_CAPPED);
                oICampaignDetails.put('Currency', orderDetails?.Crt_Platform_Currency__c);
                oICampaignDetails.put('BilledCurrency', contractTermBillingCurrency);
                minStartDate = getMinDate(minStartDate,oItem.ServiceDate);
                maxEndDate =  getMaxDate(maxEndDate,oItem.EndDate);
                ioWrapper.campaignDetails.add(oICampaignDetails);
            }
            ioWrapper.startDate = minStartDate;
            ioWrapper.endDate = maxEndDate;
        }
        return ioWrapper;

    } 

    /**
    * @description : IO wrapper class to add IO start date, end date and campaignDetails
    * Jira Number  : SF1-25221
    */
    public class InsertionOrderWrapper{
        Date startDate;
        Date endDate;
        List<Object> campaignDetails = new List<Object>();
    }

    /**
    * @description : method build company node
    * Jira Number  : SF1-25221
    * @param       : contractVersion - contract version details
    * @return      : Map<String , Object> return company json map  
    */
    private static Map<String, Object> buildCompanyNode(vlocity_cmt__ContractVersion__c contractVersion) {
        Map<String , Object> company = new Map<String , Object>();
        String accountName =  String.isNotBlank(contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.Crt_Name_Local__c) ? contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.Crt_Name_Local__c : contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.Name;
        company.put('AccountName',accountName);
        company.put('BillingStreet', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.BillingStreet);
        company.put('BillingZipPostalCode', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.BillingPostalCode);
        company.put('BillingCity', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.BillingCity);
        company.put('StateProvince', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.BillingState);
        company.put('Country', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.BillingCountry);
        company.put('IDType', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.Crt_Company_ID_Type__c);
        company.put('IDNumber', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.Crt_Company_ID_Number__c);
        company.put('VATNumber', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.Crt_Company_VAT_Number__c);
        company.put('VATNumberType', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__r?.Crt_Company_VAT_Type__c);
        return company;
    }

    /**
    * @description : method build order node
    * Jira Number  : SF1-25221
    * @param       : orderDetails - order and order items details
    * @return      : Map<String , Object> return order json map  
    */
    private static Map<String, Object> buildOrderNode(Order orderDetails) {
        Map<String , Object> order = new Map<String , Object>();
        if(orderDetails != null && !orderDetails.OrderItems.isEmpty()) {
            Date minStartDate = null;
            Date maxEndDate = null;
            for(OrderItem objOrderItem : orderDetails.OrderItems) {
                minStartDate = getMinDate(minStartDate,objOrderItem.ServiceDate);
                maxEndDate = getMaxDate(maxEndDate,objOrderItem.EndDate ); 
            }
            order.put('StartDate', minStartDate);
            order.put('EndDate', maxEndDate);
            order.put('OriginalAmount', orderDetails?.Crt_Current_Cumulative_Amount__c);
            order.put('Budget', orderDetails?.TotalAmount);
            order.put('NewBudget', orderDetails?.Crt_Adjusted_Amount__c);
            order.put('CurrencyIsoCode', orderDetails?.CurrencyIsoCode);
            order.put('Language', orderDetails?.Crt_Contract_Version__r?.Crt_Language__c);
            order.put('Name', orderDetails?.Crt_TECH_Reference_Number__c);
        }
        return order;
    }

    /**
    * @description : method get calculate min start date
    * Jira Number  : SF1-25221
    * @param       : minStartDate - minimum start date, currentDatevalue - service date
    * @return      : calculated date
    */
    private static Date getMinDate(Date minStartDate, Date currentDatevalue){
        return (minStartDate == null || currentDatevalue < minStartDate) ? currentDatevalue : minStartDate;
    }

     /**
    * @description : method get calculate maximum end date
    * Jira Number  : SF1-25221
    * @param       : MaxEndDate - Maximum end date, currentDatevalue - end date
    * @return      : calculated date
    */
    private static Date getMaxDate(Date maxEndDate, Date currentDatevalue){
        return maxEndDate = (maxEndDate == null || currentDatevalue > maxEndDate) ? currentDatevalue : maxEndDate;
    }

    /**
    * @description : method build paymentMethod, paymentTerms, commercialConditions and legalConditions node
    * Jira Number  : SF1-25221
    * @param       : termList - contract term list
    * @return      : Map<String , Object> payment details json map  
    */
    private static Map<String,Object> buildPaymentNodes(List<vlocity_cmt__ContractTerm__c> termList){
        Map<String,Object> paymentResultMap = new Map<String,Object>();
        Map<String,Object> paymentMethod = new Map<String,Object>();
        Map<String,Object> paymentTerms = new Map<String,Object>();
        Map<String,Object> commercialConditions = new Map<String,Object>();

        for (vlocity_cmt__ContractTerm__c contractTerm : termList){
            String termFamily = contractTerm.Crt_Contract_Term_Catalog__r.Crt_Term_Family__c;
            String termType = contractTerm.Crt_Contract_Term_Catalog__r.Crt_Term_Type__c;

            if (termFamily == Crt_Helper_DocflowMapping.CONTRACT_TERM_FAMILY_PAYMENT) {
                if(termType == Crt_Helper_DocflowMapping.CONTRACT_TERM_TYPE_PAYMENT_METHOD){
                    paymentMethod.put('English', contractTerm?.Crt_Contract_Term_Value__c);
                }
                else if(termType == Crt_Helper_DocflowMapping.CONTRACT_TERM_TYPE_ACC_PAYMENT_TERMS){
                    paymentTerms.put('English', contractTerm?.Crt_Contract_Term_Value__c);
                }
            }
            else if (termFamily == Crt_Helper_DocflowMapping.CONTRACT_TERM_FAMILY_OTHER && termType == Crt_Helper_DocflowMapping.CONTRACT_TERM_TYPE_ANY_OTHER_NON_STANDARD_LEGAL_TERMS){
                commercialConditions.put('LegalConditions', contractTerm?.Crt_Reason_for_deviation__c);
            }
            else if (termFamily == Crt_Helper_DocflowMapping.CONTRACT_TERM_FAMILY_OTHER_FINANCE && termType == Crt_Helper_DocflowMapping.CONTRACT_TERM_TYPE_ANY_OTHER_NON_STANDARD_FINANCE_OR_BILLING_TERMS){
                commercialConditions.put('CommercialConditions', contractTerm?.Crt_Reason_for_deviation__c);
            }
        }

        paymentResultMap.put('PaymentMethodTranslated', paymentMethod);
        paymentResultMap.put('PaymentTermsTranslated', paymentTerms);
        paymentResultMap.put('LegalConditions', commercialConditions.get('LegalConditions'));
        paymentResultMap.put('CommercialConditions', commercialConditions.get('CommercialConditions'));

        return paymentResultMap;
    }

    /**
    * @description : method build agency and client node
    * Jira Number  : SF1-25221
    * @param       : contractVersion - contract version details
    * @return      : Map<String , Object> return agency and client json map  
    */
    private static Map<String , Object> buildAgencyAndClientNodes(vlocity_cmt__ContractVersion__c contractVersion){
        Map<String , Object> client = new Map<String , Object>();
        Map<String , Object> agency = new Map<String , Object>();
        agency.put('AccountName',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_agency__r?.Name);
        agency.put('BillingStreet',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.BillingStreet);
        agency.put('BillingZipPostalCode',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.BillingPostalCode);
        agency.put('BillingCity',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.BillingCity);
        agency.put('StateProvince',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.BillingState);
        agency.put('Country',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.BillingCountry);
        agency.put('CompanyIDType',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.Crt_Company_ID_Type__c);
        agency.put('CompanyIDNumber', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.Crt_Company_ID_Number__c);
        agency.put('CompanyVATNumber',contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.Crt_Company_VAT_Number__c);
        agency.put('CompanyVATNumberType', contractVersion?.vlocity_cmt__ContractId__r?.Crt_Contracted_Agency__r?.Crt_Company_VAT_Type__c);

        for (Crt_Contract_Contact_Relationship__c contractContactrel :contractVersion?.Contract_Contact_Relationships__r ?? new List<Crt_Contract_Contact_Relationship__c>()) {
            Boolean isClient = contractContactrel.Crt_Contract_OA_Type__c == Crt_Helper_DocflowMapping.CONTRACT_CONTACT_RELATIONSHIP_CONTRACT_OA_TYPE_CLIENT;
            Boolean isAgency = contractContactrel.Crt_Contract_OA_Type__c == Crt_Helper_DocflowMapping.CONTRACT_CONTACT_RELATIONSHIP_CONTRACT_OA_TYPE_AGENCY;
            Map<String, Object> targetMap = isClient ? client : isAgency ? agency : null;

            // Commercial
            if(contractContactrel.Crt_Contact_Role__c.contains(Crt_Helper_DocflowMapping.CONTRACT_CONTACT_RELATIONSHIP_CONTACT_ROLE_COMMERCIAL)) {
                putContactDetails(targetMap, 'Commercial', contractContactrel);
            }

            // Financial 
            if(contractContactrel.Crt_Contact_Role__c.contains(Crt_Helper_DocflowMapping.CONTRACT_CONTACT_RELATIONSHIP_CONTACT_ROLE_BILLING)) {
                putContactDetails(targetMap, 'Financial', contractContactrel);
            }
        }
        

        return new Map<String, Object>{
            'Agency' => agency,
            'Client' => client
        };
    }

    /**
    * @description : method add contact details based on role 
    * Jira Number  : SF1-25221
    * @param       : targetMap - map of client or agency ,prefix - role prefix , contractContactrel - contract contact rel
    * @return      : 
    */
    private static void putContactDetails(Map<String, Object> targetMap,String prefix,Crt_Contract_Contact_Relationship__c contractContactrel) {
        targetMap.put(prefix + 'ContactName',  contractContactrel?.Crt_Contact__r?.Name);
        targetMap.put(prefix + 'ContactEmail', contractContactrel?.Crt_Contact__r?.Email);
        targetMap.put(prefix + 'ContactPhone', contractContactrel?.Crt_Contact__r?.Phone);
    }

   /**
    * @description : method to query order and order items
    * Jira Number  : SF1-25221
    * @param       : recordId - order id passed from lwc
    * @return      : Order
    */
	public static Order queryOrderForMapping(String orderId){
		return [SELECT id,
                       Crt_Contract_Version__c,
                       Crt_TECH_Reference_Number__c,
                       TotalAmount,
                       CurrencyIsoCode,
                       Crt_Adjusted_Amount__c,
                       Crt_Current_Cumulative_Amount__c,
                       Crt_Contract_Version__r.Crt_Language__c,
                       OpportunityId,
                       Opportunity.Crt_Opportunity_Name_Suffix__c,
                       Opportunity.Crt_Pitch_Effort__c,
                       Opportunity.Amount,
                       Opportunity.Description,
                       Opportunity.CurrencyIsoCode,
                       Crt_Platform__c,
                       Crt_Platform_Currency__c,
                      (SELECT id,
                              ServiceDate,
                              EndDate 
                              FROM OrderItems) 
                FROM Order WHERE id=:orderId WITH SECURITY_ENFORCED];
	}


	}