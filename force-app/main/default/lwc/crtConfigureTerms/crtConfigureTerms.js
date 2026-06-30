/* eslint-disable @lwc/lwc/no-inner-html */
/* eslint-disable no-undef */
/* eslint-disable consistent-return */
/* eslint-disable no-prototype-builtins */
/* eslint-disable no-await-in-loop */
/* eslint-disable no-unsafe-optional-chaining */
/* eslint-disable vars-on-top */
// crtConfigureTerms.js
import {
    api,
    track,
    wire,
    LightningElement
}
from "lwc";
import {
    OmniscriptBaseMixin
}
from "vlocity_cmt/omniscriptBaseMixin";
import getActiveContractTerms from "@salesforce/apex/CRT_ConfigureTerms_Controller.getActiveContractTerms";
import getContractVersion from "@salesforce/apex/CRT_ConfigureTerms_Controller.getContractVersion";
import getTermTypeValueMap from "@salesforce/apex/CRT_ConfigureTerms_Controller.getTermTypeValueMap";
import saveTerms from "@salesforce/apex/CRT_ConfigureTerms_Controller.saveTerms";
import{
    callCriteoBillingEntityMatrix,
    callAccountsPayablePaymentTermsMatrix,
    callAccountsReceivablePaymentTermsMatrix,
    callBillingCurrencyMatrix,
    callOtherFinanceTermsMatrix,
    callPaymentMethodMatrix,
    callLegalTermsMatrix,
    callNumericLegalTermsMatrix
} from "./crtConfigureTermsUtils";

import LABEL_CRT_CONFIGURETERMS_CONTRACTTERMSNOTAVAILABLE from "@salesforce/label/c.crt_ConfigureTerms_contractTermsNotAvailable";
import LABEL_CRT_CONFIGURETERMS_SAVING from "@salesforce/label/c.crt_ConfigureTerms_Saving";
import LABEL_CRT_CONFIGURETERMS_LOADING from "@salesforce/label/c.crt_ConfigureTerms_Loading";
import LABEL_CRT_CONFIGURETERMS_ALLTERMSREQUIRED from "@salesforce/label/c.crt_ConfigureTerms_AllTermsRequired";
import LABEL_CRT_CONFIGURETERMS_SOMETERMSERRORED from "@salesforce/label/c.crt_ConfigureTerms_SomeTermsErrored";
import LABEL_CRT_CONFIGURETERMS_SAVE from "@salesforce/label/c.crt_ConfigureTerms_Save";
import LABEL_CRT_CONFIGURETERMS_NEXT from "@salesforce/label/c.crt_ConfigureTerms_Next";
import LABEL_CRT_CONFIGURETERMS_PREVIOUS from "@salesforce/label/c.crt_ConfigureTerms_Previous";
import LABEL_CRT_CONFIGURETERMS_SAVEANDCLOSEQUESTION from "@salesforce/label/c.crt_ConfigureTerms_SaveAndCloseQuestion";
import LABEL_CRT_CONFIGURETERMS_PLEASEPROVIDEDETAILS from "@salesforce/label/c.crt_ConfigureTerms_PleaseProvideDetails";
import LABEL_CRT_CONFIGURETERMS_YES from "@salesforce/label/c.crt_ConfigureTerms_Yes";
import LABEL_CRT_CONFIGURETERMS_NO from "@salesforce/label/c.crt_ConfigureTerms_No";
import LABEL_CRT_CONFIGURETERMS_CRITEOBILLINGENTITYCHANGE from "@salesforce/label/c.crt_ConfigureTerms_CriteoBillingEntityChange";
import LABEL_CRT_CONFIGURETERMS_BILLINGCURRENCYCHANGE from "@salesforce/label/c.crt_ConfigureTerms_BillingCurrencyChange";
import LABEL_CRT_CONFIGURETERMS_PAYMENTMETHODCHANGE from "@salesforce/label/c.crt_ConfigureTerms_PaymentMethodChange";
import LABEL_CRT_CONFIGURETERMS_TERMNOCONFIGURATIONFOUND from "@salesforce/label/c.crt_ConfigureTerms_TermNoConfigurationFound";
import LABEL_CRT_CONFIGURETERMS_WHORECEIVESTHEBILL from "@salesforce/label/c.crt_ConfigureTerms_WhoReceivesTheBill";
import LABEL_CRT_CONFIGURETERMS_WHORECEIVESTHEBILLFRMXINFO from "@salesforce/label/c.crt_ConfigureTerms_WhoReceivesTheBill_FRMX_INFO";
import LABEL_CRT_CONFIGURETERMS_PURCHASEORDERREQUIRED from "@salesforce/label/c.crt_ConfigureTerms_PurchaseOrderRequired";
import LABEL_CRT_CONFIGURETERMS_PONUMBER from "@salesforce/label/c.crt_ConfigureTerms_PONumber";
import LABEL_CRT_CONFIGURETERMS_CLIENTONLY from "@salesforce/label/c.crt_ConfigureTerms_ClientOnly";
import LABEL_CRT_CONFIGURETERMS_AGENCYONLY from "@salesforce/label/c.crt_ConfigureTerms_AgencyOnly";
import LABEL_CRT_CONFIGURETERMS_CLIENTANDAGENCY from "@salesforce/label/c.crt_ConfigureTerms_ClientNAgency";
import LABEL_CRT_CONFIGURETERMS_PAYMENTANDBILLINGCONDITIONS from "@salesforce/label/c.crt_ConfigureTerms_PaymentAndBillingConditions";

export default class CrtConfigureTerms extends OmniscriptBaseMixin(
    LightningElement
) {
    @api contractVersionId;
    @api isLaunchedInContainer;
    @track activeContractTerms;
    @track contractVersion;
    @track groupedTerms = [];
    @track billingEntityValues = [];
    @track termTypeValueMap = [];
    @track reloadOptions = [];
    @track currentBillingEntity;
    @track currentBillingCurrency;
    @track currentPaymentMethod;
    @track isLoading = false;
    @track isSaving = false;
    @track showSavingError = false;
    @track showApexError = false;
    @track apexErrorMessage = '';
    @track showSavingErrors = false;
    @track showAdminSavingError = false;
    @track lockEditDueToConfigError = false;
    @track originalBillOption;
    @track showReadOnly = false;

    @track billOptionOptions = [
        {
            label: LABEL_CRT_CONFIGURETERMS_CLIENTONLY,
            value: LABEL_CRT_CONFIGURETERMS_CLIENTONLY
        },
        {
            label: LABEL_CRT_CONFIGURETERMS_AGENCYONLY,
            value: LABEL_CRT_CONFIGURETERMS_AGENCYONLY
        },
        {
            label: LABEL_CRT_CONFIGURETERMS_CLIENTANDAGENCY,
            value: LABEL_CRT_CONFIGURETERMS_CLIENTANDAGENCY
        },
    ];

    @track purchaseOrderRequiredOptions = [
        {
            label: LABEL_CRT_CONFIGURETERMS_YES,
            value: LABEL_CRT_CONFIGURETERMS_YES
        },
        {
            label: LABEL_CRT_CONFIGURETERMS_NO,
            value: LABEL_CRT_CONFIGURETERMS_NO
        }
    ];

    connectedCallback() {
        this.isLoading = true;
        this.loadContractVersion();
        this.loadActiveContractTerms();
    }

    label = {
        LABEL_CRT_CONFIGURETERMS_CONTRACTTERMSNOTAVAILABLE,
        LABEL_CRT_CONFIGURETERMS_SAVING,
        LABEL_CRT_CONFIGURETERMS_LOADING,
        LABEL_CRT_CONFIGURETERMS_ALLTERMSREQUIRED,
        LABEL_CRT_CONFIGURETERMS_SOMETERMSERRORED,
        LABEL_CRT_CONFIGURETERMS_SAVE,
        LABEL_CRT_CONFIGURETERMS_NEXT,
        LABEL_CRT_CONFIGURETERMS_PREVIOUS,
        LABEL_CRT_CONFIGURETERMS_SAVEANDCLOSEQUESTION,
        LABEL_CRT_CONFIGURETERMS_PLEASEPROVIDEDETAILS,
        LABEL_CRT_CONFIGURETERMS_YES,
        LABEL_CRT_CONFIGURETERMS_NO,
        LABEL_CRT_CONFIGURETERMS_CRITEOBILLINGENTITYCHANGE,
        LABEL_CRT_CONFIGURETERMS_BILLINGCURRENCYCHANGE,
        LABEL_CRT_CONFIGURETERMS_PAYMENTMETHODCHANGE,
        LABEL_CRT_CONFIGURETERMS_TERMNOCONFIGURATIONFOUND,
        LABEL_CRT_CONFIGURETERMS_WHORECEIVESTHEBILL,
        LABEL_CRT_CONFIGURETERMS_WHORECEIVESTHEBILLFRMXINFO,
        LABEL_CRT_CONFIGURETERMS_PURCHASEORDERREQUIRED,
        LABEL_CRT_CONFIGURETERMS_PONUMBER
    };

    @wire(getTermTypeValueMap)
    wiredValues({
        error,
        data
    }) {
        if (data) {
            this.termTypeValueMap = data;
        }
        else if (error) {
            console.error(error);
        }
    }

    loadContractVersion() {
        console.log('[DEBUG] loadContractVersion - START', 'contractVersionId: ' + JSON.stringify(this.contractVersionId));
        try {
            getContractVersion({
                contractVersionId: this.contractVersionId
            })
            .then((result) => {
                console.log('[DEBUG] loadContractVersion - result received, Crt_Send_Bill_Option__c: ' + JSON.stringify(result.Crt_Send_Bill_Option__c));
                this.contractVersion = result;
                this.originalBillOption = this.contractVersion.Crt_Send_Bill_Option__c;
                console.log('[DEBUG] loadContractVersion - vlocity_cmt__Status__c: ' + JSON.stringify(this.contractVersion.vlocity_cmt__Status__c));
                if (this.contractVersion.vlocity_cmt__Status__c === 'Validated Internally') 
                    { 
                        this.showReadOnly = true; 
                    } 
                else 
                    { 
                        this.showReadOnly = false; 
                    }
                console.log('[DEBUG] loadContractVersion - calling manageBillOptionFieldVisibilityAndEditability');
                this.manageBillOptionFieldVisibilityAndEditability();
                console.log('[DEBUG] loadContractVersion - calling managePoNumberFieldVisibility');
                this.managePoNumberFieldVisibility();
                console.log('[DEBUG] loadContractVersion - END');
            })
            .catch((error) => console.error('[DEBUG] loadContractVersion - Apex error:', JSON.stringify(error)));
        }
        catch (e) {
            console.error("JS try/catch error:", e);
        }
    }

    loadActiveContractTerms() {
        try {
            getActiveContractTerms({
                    contractVersionId: this.contractVersionId
                })
                .then((result) => {
                    this.activeContractTerms = result;
                    this.groupTerms(this.activeContractTerms, ["ALL"]);
                })
                .catch((error) => console.error("Apex error:", error));
        }
        catch (e) {
            console.error("JS try/catch error:", e);
        }
    }

    async groupTerms(terms, mode) {
        const map = {};

        for (const term of terms) {
            if (
                term.vlocity_cmt__ContractVersionId__r.Crt_Payor_Country_Group__c === "" ||
                term.vlocity_cmt__ContractVersionId__r.Crt_Payor_Country_Group__c === undefined ||
                term.vlocity_cmt__ContractVersionId__r.Crt_OA_Country_Group__c === "" ||
                term.vlocity_cmt__ContractVersionId__r.Crt_OA_Country_Group__c === undefined
            ) {
                this.lockEditDueToConfigError = true;
            }
            const family = term.Crt_Contract_Term_Catalog__r?.Crt_Term_Family__c || "Other";

            if (!map[family]) {
                map[family] = [];
            }

            var dmOptions = [];
            if (
                mode.includes("ALL") ||
                mode.includes(term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r.UniqueName)
            ) {
				term.TermTypeTrim = term.Crt_Contract_Term_Catalog__r?.Crt_Term_Type__c.replace(/\s+/g, '');
                dmOptions = await this.getOptions(term, mode);
            }
            else {
                const group = this.groupedTerms.find((g) => g.family === family);
                const foundTerm = group?.terms.find((t) => t.Id === term.Id);
                dmOptions = foundTerm?.options || [];
            }

            map[family].push({
                ...term,
                isPicklist: term.Crt_Contract_Term_Catalog__r?.Crt_Term_Value_Type__c === "Picklist",
                isRadio: term.Crt_Contract_Term_Catalog__r?.Crt_Term_Value_Type__c === "Radio",
                isNumeric: term.Crt_Contract_Term_Catalog__r?.Crt_Term_Value_Type__c === "Numeric",
                options: dmOptions,
                isDisabled: term.Crt_Contract_Term_Catalog__r.Crt_ReadOnly__c || term.Crt_InheritedFromMSA__c    
            });
        }

        this.groupedTerms = Object.keys(map).map((family) => ({
            family,
            terms: map[family].sort(
                (a, b) =>
                (a.Crt_Contract_Term_Catalog__r?.Crt_Term_DisplayOrder__c || 0) -
                (b.Crt_Contract_Term_Catalog__r?.Crt_Term_DisplayOrder__c || 0)
            ),
            isPaymentAndBilling: family === LABEL_CRT_CONFIGURETERMS_PAYMENTANDBILLINGCONDITIONS
        }));
       console.log('[DEBUG] groupTerms - groupedTerms', JSON.stringify(this.groupedTerms));
        if (this.reloadOptions.length > 0) {
            this.groupTerms(this.activeContractTerms, this.reloadOptions);
            this.reloadOptions = [];
        }
        else {
            this.isLoading = false;
        }
    }

    async getOptions(term, mode) {
        await this.getValuesForTerm(term);
        const termName = term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r.UniqueName;
        const isBillingCurrency = termName === "BillingCurrency";
        const recordType = term.vlocity_cmt__ContractVersionId__r.CRT_QuoteId__r?.Opportunity?.RecordType?.DeveloperName;
        const isCGrowth = recordType === "CRT_RT_Operational_CGrowth_Opportunity"; 

        if(term.decisionMatrixResponse?.Default === "Not Found"){
            term.NoConfigFound = true;
            term.IsErrored = true;
        }else{
            term.NoConfigFound = false;
            term.IsErrored = false;
        }

        if (
            term.decisionMatrixResponse?.Validation2Values?.split(";").includes(
                term.Crt_Contract_Term_Value__c
            ) && term.Crt_Contract_Term_Catalog__r.Crt_ShowDetailsOnContractTermValidation__c === true
        ) {
            term.ShowPleaseProvideDetails = true;
        }
        else {
            term.ShowPleaseProvideDetails = false;
        }

        if (
            term.decisionMatrixResponse?.HelpText &&
            term.decisionMatrixResponse?.HelpText !== "EMPTY_VALUE"
        ) {
            term.HelpText = term.decisionMatrixResponse?.HelpText;
            term.ShowHelpText = true;
        }
        else {
            term.HelpText = null;
            term.ShowHelpText = false;
        }

        if (
            term.Crt_Contract_Term_Catalog__r?.Crt_Term_Value_Type__c === "Picklist"
        ) {
            var options = [];
            var valueSetPicklist = {
                ...(this.termTypeValueMap[term.TermTypeTrim] || {})
            };


            if (!(isBillingCurrency && isCGrowth)) { // For CGrowth opportunities, currency is not overriden by decision matrix
                if (mode.includes("ALL")) {
                    term.Crt_Contract_Term_Value__c =
                        valueSetPicklist[term.Crt_Contract_Term_Value__c] || term.decisionMatrixResponse.DefaultValue;
                }
                else {
                    if (!valueSetPicklist.hasOwnProperty(term.Crt_Contract_Term_Value__c)) {
                        term.Crt_Contract_Term_Value__c = term.decisionMatrixResponse.DefaultValue; //set value to null since last selected value does not exist in current configuration
                    }
                }
            }else{
                if(term.decisionMatrixResponse.DefaultValue !== term.Crt_Contract_Term_Value__c &&
                    !term.decisionMatrixResponse.AvailableValues?.split(";").includes(term.Crt_Contract_Term_Value__c) &&
                    !term.decisionMatrixResponse.BlockedValues?.split(";").includes(term.Crt_Contract_Term_Value__c) &&
                    !valueSetPicklist.hasOwnProperty(term.Crt_Contract_Term_Value__c)
                ){
                    term.decisionMatrixResponse.BlockedValues += ';' + term.Crt_Contract_Term_Value__c; //add non existing value to blocked values to avoid having a value not in sync with the configuration and not being able to save the term. This is a workaround for CGrowth opportunities when currency is not overridden by decision matrix and can have values not in sync with the configuration.
                    valueSetPicklist[term.Crt_Contract_Term_Value__c] = term.Crt_Contract_Term_Value__c; //add non existing value to picklist to avoid having an empty value in the UI. This is a workaround for CGrowth opportunities when currency is not overridden by decision matrix and can have values not in sync with the configuration and not being able to save the term.
                }
            }

            if (
                term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r.UniqueName ===
                "CriteoBillingEntity"
            ) {
                if (mode.includes("ALL") || mode.includes("CriteoBillingEntity")) {
                    this.currentBillingEntity = term.Crt_Contract_Term_Value__c;
                }
                this.reloadOptions.push("BillingCurrency");
                this.reloadOptions.push("PaymentMethod");
            }
            if (
                term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r.UniqueName ===
                "BillingCurrency"
            ) {
                if (mode.includes("ALL") || mode.includes("BillingCurrency")) {
                    this.currentBillingCurrency = term.Crt_Contract_Term_Value__c;
                }
                this.reloadOptions.push("PaymentMethod");
            }
            if (
                term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r.UniqueName ===
                "PaymentMethod"
            ) {
                if (mode.includes("ALL") || mode.includes("PaymentMethod")) {
                    this.currentPaymentMethod = term.Crt_Contract_Term_Value__c;
                }
                this.reloadOptions.push("AccountsReceivablePaymentTerms");
            }

            if (term.decisionMatrixResponse.AvailableValues) {
                for (const option of term.decisionMatrixResponse.AvailableValues?.split(
                        ";"
                    )) {
                    if (valueSetPicklist[option]) {
                        options.push({
                            label: valueSetPicklist[option],
                            value: option
                        });
                    }
                }
            }
            if (term.decisionMatrixResponse.BlockedValues) {
                for (const option of term.decisionMatrixResponse.BlockedValues?.split(
                        ";"
                    )) {
                    if (valueSetPicklist[option]) {
                        options.push({
                            label: valueSetPicklist[option],
                            value: option
                        });
                    }
                }
            }
            return options;
        }
        if (term.Crt_Contract_Term_Catalog__r?.Crt_Term_Value_Type__c === "Numeric") {
                    const standardValue = term.decisionMatrixResponse?.StandardValue;
                    const isPrepopulated =
                        term.decisionMatrixResponse?.IsPrepopulated === true ||
                        String(term.decisionMatrixResponse?.IsPrepopulated).toLowerCase() === "true";

                    const hasExistingValue =
                        term.Crt_Contract_Term_Value__c !== null &&
                        term.Crt_Contract_Term_Value__c !== undefined &&
                        term.Crt_Contract_Term_Value__c !== "";

                    if (!hasExistingValue) {
                        if (
                            isPrepopulated &&
                            standardValue !== null &&
                            standardValue !== undefined &&
                            standardValue !== ""
                        ) {
                            term.Crt_Contract_Term_Value__c = standardValue;
                        } else {
                            term.Crt_Contract_Term_Value__c = null;
                        }
                    }

                    return [];
                }
        if (term.Crt_Contract_Term_Catalog__r?.Crt_Term_Value_Type__c === "Radio") {
            return [{
                    label: LABEL_CRT_CONFIGURETERMS_YES,
                    value: "Yes"
                },
                {
                    label: LABEL_CRT_CONFIGURETERMS_NO,
                    value: "No"
                }
            ];
        }
        return [];
    }

    async getValuesForTerm(term) {
        var contractRecordType =
            term.vlocity_cmt__ContractVersionId__r.RecordType.DeveloperName;
        var payorCG =
            term.vlocity_cmt__ContractVersionId__r.Crt_Payor_Country_Group__c;
        var oACG = term.vlocity_cmt__ContractVersionId__r.Crt_OA_Country_Group__c;
        var payorSEPA = String(
            term.vlocity_cmt__ContractVersionId__r.Crt_Payor_SEPA__c
        ).toUpperCase();
        var payorRegion =
            term.vlocity_cmt__ContractVersionId__r.vlocity_cmt__ContractId__r
            .Crt_Payor__r.Crt_Region__c;
        var termType = term.Crt_Contract_Term_Catalog__r.Crt_Term_Type__c;
        var payorSegment = term.vlocity_cmt__ContractVersionId__r.vlocity_cmt__ContractId__r
            .Crt_Client_Legal_Entity__r?.Crt_Credit_Segmentation__c || "EMPTY_VALUE";
        var billOption =
            term.vlocity_cmt__ContractVersionId__r.vlocity_cmt__ContractId__r
            .Crt_whoispayor__c;
        var selfRegistration = String(
            term.vlocity_cmt__ContractVersionId__r.Crt_Self_Registration__c
        ).toUpperCase();

        if (
            term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r.UniqueName ===
            "CriteoBillingEntity"
        ) {
            term.decisionMatrixResponse = await callCriteoBillingEntityMatrix(
                payorCG,
                oACG,
                contractRecordType
            );
        }

        if (
            term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r.UniqueName ===
            "BillingCurrency"
        ) {
            term.decisionMatrixResponse = await callBillingCurrencyMatrix(
                contractRecordType,
                this.currentBillingEntity
            );
        }

        if (
            term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r.UniqueName ===
            "PaymentMethod"
        ) {
            term.decisionMatrixResponse = await callPaymentMethodMatrix(
                payorSEPA,
                contractRecordType,
                this.currentBillingEntity,
                this.currentBillingCurrency,
                payorSegment,
                billOption,
                selfRegistration
            );
        }

        if (
            term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r.UniqueName ===
            "AccountsReceivablePaymentTerms"
        ) {
            term.decisionMatrixResponse = await callAccountsReceivablePaymentTermsMatrix(
                    contractRecordType,
                    payorSegment,
                    billOption,
                    payorRegion,
                    this.currentPaymentMethod
                );
        }

        if (
            term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r.UniqueName ===
            "AccountsPayablePaymentTerms"
        ) {
            term.decisionMatrixResponse = await callAccountsPayablePaymentTermsMatrix(
                    contractRecordType,
                    payorRegion
                );
        }

        if (
            term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r.UniqueName ===
            "OtherFinanceTerms"
        ) {
            term.decisionMatrixResponse = await callOtherFinanceTermsMatrix(
                contractRecordType,
                payorRegion,
                termType
            );
        }

        if (
            term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r.UniqueName ===
            "LegalTerms"
        ) {
            term.decisionMatrixResponse = await callLegalTermsMatrix(
                termType,
                contractRecordType,
                payorRegion
            );
        }

        if (
            term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r.UniqueName ===
            "NumericLegalTerms"
        ) {
            term.decisionMatrixResponse = await callNumericLegalTermsMatrix(
                termType,
                contractRecordType,
                payorRegion
            );
        }
        term.decisionMatrixResponseRequested = true;
    }

    handleBillOptionChange(event) {
        this.contractVersion.Crt_Send_Bill_Option__c = event.detail.value;
    }

    handlePurchaseOrderRequiredChange(event) {
        this.contractVersion.Crt_Purchase_Order_Required__c = event.detail.value;
        this.managePoNumberFieldVisibility();
    }

    handlePONumberChange(event) {
        this.contractVersion.Crt_PO_Number__c = event.detail.value;
    }

    manageBillOptionFieldVisibilityAndEditability() {
        console.log('[DEBUG] manageBillOptionFieldVisibilityAndEditability - START');
        const platform = this.contractVersion?.CRT_QuoteId__r?.Account?.Crt_Platform__c;
        const contractedAgency = this.contractVersion?.CRT_QuoteId__r?.Crt_Contracted_Agency__c;
        console.log('[DEBUG] manageBillOptionFieldVisibilityAndEditability - platform: ' + JSON.stringify(platform) + ', contractedAgency: ' + JSON.stringify(contractedAgency));
        
        if(
            this.contractVersion.CRT_QuoteId__r?.Crt_Contracted_Agency__c != null && 
            this.contractVersion.CRT_QuoteId__r?.Crt_Contracted_Agency__c !== '' && 
            this.contractVersion.CRT_QuoteId__r?.Crt_Contracted_Agency__c !== undefined &&
            (this.contractVersion.CRT_QuoteId__r?.Account.Crt_Platform__c === 'CMax' ||
            this.contractVersion.CRT_QuoteId__r?.Account.Crt_Platform__c === 'CGrowth')
        ) {
            this.contractVersion.showBillOptionField = true;
        }else{
            this.contractVersion.showBillOptionField = false;
        }

        if( 
            (
                this.contractVersion.CRT_QuoteId__r?.Crt_Contracted_Agency__c != null && 
                this.contractVersion.CRT_QuoteId__r?.Crt_Contracted_Agency__c !== '' && 
                this.contractVersion.CRT_QuoteId__r?.Crt_Contracted_Agency__c !== undefined
            ) && (
            this.contractVersion.vlocity_cmt__ContractId__r.Crt_Contracted_Agency__r?.Crt_Country__c === 'FR' || 
            this.contractVersion.vlocity_cmt__ContractId__r.Crt_Contracted_Agency__r?.Crt_Country__c === 'MX' ||
            this.contractVersion.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r?.Crt_Country__c === 'FR' || 
            this.contractVersion.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__r?.Crt_Country__c === 'MX'
            )
        ) {
            this.contractVersion.readOnlyBillOptionField = true;
            this.contractVersion.Crt_Send_Bill_Option__c = LABEL_CRT_CONFIGURETERMS_CLIENTANDAGENCY;
        }else{
            this.contractVersion.readOnlyBillOptionField = false;
        }
        console.log('[DEBUG] manageBillOptionFieldVisibilityAndEditability - END, showBillOptionField: ' + JSON.stringify(this.contractVersion.showBillOptionField) + ', readOnlyBillOptionField: ' + JSON.stringify(this.contractVersion.readOnlyBillOptionField));
    }

    managePoNumberFieldVisibility() {
        console.log('[DEBUG] managePoNumberFieldVisibility - START, Crt_Purchase_Order_Required__c: ' + JSON.stringify(this.contractVersion?.Crt_Purchase_Order_Required__c));
        if(this.contractVersion.Crt_Purchase_Order_Required__c === 'Yes'){
            this.contractVersion.showPoNumberField = true;
        }else{
            this.contractVersion.showPoNumberField = false;
            this.contractVersion.Crt_PO_Number__c = null;
        }
        console.log('[DEBUG] managePoNumberFieldVisibility - END, showPoNumberField: ' + JSON.stringify(this.contractVersion.showPoNumberField));
    }

    handleTermChange(event) {
        const termId = event.target.dataset.id;
        const value = event.detail.value;

        const activeContractTerm = this.activeContractTerms.find(
            (t) => t.Id === termId
        );
        for (const group of this.groupedTerms) {
            const term = group.terms.find((t) => t.Id === termId);
            if (term) {
                term.Crt_Contract_Term_Value__c = value;
                activeContractTerm.Crt_Contract_Term_Value__c = value;

                if (
                    term.decisionMatrixResponse?.Validation2Values?.split(";").includes(
                        value
                    ) && term.Crt_Contract_Term_Catalog__r.Crt_ShowDetailsOnContractTermValidation__c === true
                ) {
                    term.ShowPleaseProvideDetails = true;
                    activeContractTerm.ShowPleaseProvideDetails = true;
                }
                else {
                    term.ShowPleaseProvideDetails = false;
                    term.Crt_Reason_for_deviation__c = null;
                    activeContractTerm.ShowPleaseProvideDetails = false;
                    activeContractTerm.Crt_Reason_for_deviation__c = null;
                }

                if (
                    term.decisionMatrixResponse?.AvailableValues?.split(";").includes(
                        value
                    )
                ) {
                    term.Crt_IsStandard_term__c = "Standard";
                }
                else {
                    term.Crt_IsStandard_term__c = "Non Standard";
                }
                if (
                    term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r
                    .UniqueName === "CriteoBillingEntity"
                ) {
                    //term.ShowDataReloadMessage = true;
                    term.DataReloadMessage = LABEL_CRT_CONFIGURETERMS_CRITEOBILLINGENTITYCHANGE;
                    this.currentBillingEntity = value;
                    this.reloadOptions.push("BillingCurrency");
                    this.reloadOptions.push("PaymentMethod");
                }
                if (
                    term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r
                    .UniqueName === "BillingCurrency"
                ) {
                    //term.ShowDataReloadMessage = true;
                    term.DataReloadMessage = LABEL_CRT_CONFIGURETERMS_BILLINGCURRENCYCHANGE;
                    this.currentBillingCurrency = value;
                    this.reloadOptions.push("PaymentMethod");
                }
                if (
                    term.Crt_Contract_Term_Catalog__r?.Crt_Term_Card_Name__r
                    .UniqueName === "PaymentMethod"
                ) {
                    //term.ShowDataReloadMessage = true;
                    term.DataReloadMessage = LABEL_CRT_CONFIGURETERMS_PAYMENTMETHODCHANGE;
                    this.currentPaymentMethod = value;
                    this.reloadOptions.push("AccountsReceivablePaymentTerms");
                }
                activeContractTerm.ShowDataReloadMessage = term.ShowDataReloadMessage;
                activeContractTerm.DataReloadMessage = term.DataReloadMessage;
                break;
            }
        }

        if (this.reloadOptions.length > 0) {
            this.groupTerms(this.activeContractTerms, this.reloadOptions);
            this.reloadOptions = [];
        }
    }

    handleTermDetailsChange(event) {
        const termId = event.target.dataset.id;
        const value = event.detail.value;

        const activeContractTerm = this.activeContractTerms.find(
            (t) => t.Id === termId
        );
        if (activeContractTerm) {
            activeContractTerm.Crt_Reason_for_deviation__c = value;
        }

        this.groupTerms(this.activeContractTerms, []);
    }

    handleSaveClose() {
        this.handleSave(true);
    }

    handleNext() {
        this.handleSave(false);
    }

    handlePrevious() {
        this.omniPrevStep();
        this.isSaving = false;
    }

    handleSave(isSaveAndClose) {
        this.isSaving = true;
        this.showSavingErrors = false;
        this.showSavingError = false;
        this.showApexError = false;
        this.showAdminSavingError = false;
        this.apexErrorMessage = '';
        var finalTerms = [];

        var errorFound = false;
        for (const term of this.activeContractTerms) {
            if (
                term.Crt_Contract_Term_Value__c === null ||
                term.Crt_Contract_Term_Value__c === undefined ||
                term.Crt_Contract_Term_Value__c === "" ||
                (term.ShowPleaseProvideDetails && (
                    term.Crt_Reason_for_deviation__c === null ||
                    term.Crt_Reason_for_deviation__c === undefined ||
                    term.Crt_Reason_for_deviation__c === ""))
            ) {
                    this.showSavingError = true;
                    errorFound = true;
            }
            if (term.IsErrored) {
                errorFound = true;
                this.showAdminSavingError = true;
            }
        }
        if (errorFound) {
            this.isSaving = false;
            this.showSavingErrors = true;
            return;
        }

        for (const term of this.activeContractTerms) {
            var termValue = "";
            var termValueTech = term.Crt_Contract_Term_Value__c;
            if (
                term.Crt_Contract_Term_Catalog__r?.Crt_Term_Value_Type__c === "Picklist"
            ) {
                var valueSetPicklist =
                    this.termTypeValueMap[
                        term.TermTypeTrim
                    ] || [];
                if (valueSetPicklist[term.Crt_Contract_Term_Value__c]) {
                    termValue = valueSetPicklist[term.Crt_Contract_Term_Value__c];
                }
            }
            else {
                termValue = term.Crt_Contract_Term_Value__c;
            }

            var termDeviation = "";
            if (term.Crt_Reason_for_deviation__c && (term.ShowPleaseProvideDetails || term.Crt_InheritedFromMSA__c)) {
                termDeviation = term.Crt_Reason_for_deviation__c;
            }

            var isStandard = '';
            if (term.IsBlocked) {
                isStandard = 'Blocked';
            }
            if (term.IsNonStandard) {
                isStandard = 'Non Standard';
            }
            if (term.IsStandard) {
                isStandard = 'Standard';
            }

            finalTerms.push({
                Id: term.Id,
                Crt_Contract_Term_Value__c: termValue,
                Crt_Contract_Term_ApiName_Value__c: termValueTech,
                Crt_Reason_for_deviation__c: termDeviation,
                Crt_IsStandard_term__c: isStandard,
                Crt_Approval1__c: term.decisionMatrixResponse?.Approval1,
                Crt_Approval2__c: term.decisionMatrixResponse?.Approval2,
                Crt_ApprovalForced__c: term.decisionMatrixResponse?.ApprovalForced
            });
        }
        
        var contractContactRelationsToDelete = '';
        if (this.originalBillOption !== this.contractVersion.Crt_Send_Bill_Option__c) {
            if ((this.originalBillOption === LABEL_CRT_CONFIGURETERMS_CLIENTANDAGENCY ||
                 this.originalBillOption === LABEL_CRT_CONFIGURETERMS_AGENCYONLY) &&
                this.contractVersion.Crt_Send_Bill_Option__c === LABEL_CRT_CONFIGURETERMS_CLIENTONLY) {
                contractContactRelationsToDelete = 'Agency';
            }
            if ((this.originalBillOption === LABEL_CRT_CONFIGURETERMS_CLIENTANDAGENCY ||
                 this.originalBillOption === LABEL_CRT_CONFIGURETERMS_CLIENTONLY) &&
                this.contractVersion.Crt_Send_Bill_Option__c === LABEL_CRT_CONFIGURETERMS_AGENCYONLY) {
                contractContactRelationsToDelete = 'Client';
            }
        }
        var contractVersionToUpdate = {
            Id: this.contractVersionId,
            Crt_Send_Bill_Option__c: this.contractVersion.Crt_Send_Bill_Option__c,
            Crt_PO_Number__c: this.contractVersion.Crt_PO_Number__c
        };

        var payorToUpdate;
        if(this.contractVersion.vlocity_cmt__ContractId__r?.Crt_Payor__c != null &&
           this.contractVersion.vlocity_cmt__ContractId__r?.Crt_Payor__c !== '' &&
           this.contractVersion.vlocity_cmt__ContractId__r?.Crt_Payor__c !== undefined) {
            payorToUpdate = {
                Id: this.contractVersion.vlocity_cmt__ContractId__r.Crt_Payor__c,
                Crt_Mandatory_PO__c: this.contractVersion.Crt_Purchase_Order_Required__c
            };
        }

        saveTerms({
            toUpdate: finalTerms,
            contractVersionToUpdate: contractVersionToUpdate,
            payorToUpdate: payorToUpdate,
            contractContactRelationsToDelete: contractContactRelationsToDelete        
        })
        .then(() => {
            this.omniUpdateDataJson({
                isSaveAndClose: isSaveAndClose
            });
            this.omniNextStep();
            this.isSaving = false;
        })
        .catch((error) => {
            console.error("Apex error:", error);
            this.isSaving = false;
            this.showSavingErrors = true;
            this.showApexError = true;
            this.apexErrorMessage = error.body ? error.body.message : error.message;
        });
    }

    handleStatusChange(event) {
        const activeContractTerm = this.activeContractTerms.find(
            (t) => t.Id === event.detail.termid
        );
        if (event.detail.status.label === "Error") {
            activeContractTerm.IsErrored = true;
            activeContractTerm.IsBlocked = false;
            activeContractTerm.ShowErrorMessage = false;
            activeContractTerm.ErrorMessage = event.detail.status.message;
            if (activeContractTerm.ErrorMessage) {
                activeContractTerm.ShowErrorMessage = true;
            }
            activeContractTerm.ShowWarningMessage = false;
        }
        if (event.detail.status.label === "Blocked") {
            activeContractTerm.IsErrored = false;
            activeContractTerm.IsWarning = false;

            activeContractTerm.IsBlocked = true;
            activeContractTerm.IsNonStandard = false;
            activeContractTerm.IsStandard = false;

            activeContractTerm.ErrorMessage = event.detail.status.message;
            activeContractTerm.ShowErrorMessage = false;
            if (activeContractTerm.ErrorMessage) {
                activeContractTerm.ShowErrorMessage = true;
            }
            activeContractTerm.ShowWarningMessage = false;
        }
        if (event.detail.status.label === "Non-Standard") {
            activeContractTerm.IsErrored = false;
            activeContractTerm.IsWarning = true;

            activeContractTerm.IsBlocked = false;
            activeContractTerm.IsNonStandard = true;
            activeContractTerm.IsStandard = false;

            activeContractTerm.ErrorMessage = event.detail.status.message;
            activeContractTerm.ShowWarningMessage = false;
            if (activeContractTerm.ErrorMessage) {
                //activeContractTerm.ShowWarningMessage = true;
            }
            activeContractTerm.ShowErrorMessage = false;
        }
        if (event.detail.status.label === "Standard") {
            activeContractTerm.IsErrored = false;
            activeContractTerm.IsWarning = false;

            activeContractTerm.IsBlocked = false;
            activeContractTerm.IsNonStandard = false;
            activeContractTerm.IsStandard = true;

            activeContractTerm.ErrorMessage = "";
            activeContractTerm.ShowWarningMessage = false;
            activeContractTerm.ShowErrorMessage = false;
        }
        if (event.detail.status === "None") {
            activeContractTerm.IsErrored = false;
            activeContractTerm.IsWarning = false;
            activeContractTerm.IsBlocked = false;
            activeContractTerm.IsNonStandard = false;
            activeContractTerm.IsStandard = false;
            activeContractTerm.ErrorMessage = "";
            activeContractTerm.ShowWarningMessage = false;
            activeContractTerm.ShowErrorMessage = false;
        }

        this.groupTerms(this.activeContractTerms, []);
    }
}