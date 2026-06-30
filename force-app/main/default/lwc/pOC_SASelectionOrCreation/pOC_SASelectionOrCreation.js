import { LightningElement, track, api, wire } from 'lwc';
import getServiceAccounts from '@salesforce/apex/Poc_ClientPlatformAccountController.getServiceAccounts';
import searchContacts from '@salesforce/apex/Poc_ClientPlatformAccountController.searchContacts';
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';
import { countryOptions } from './pOC_SASelectionOrCreation_country.js';
import { getDataHandler } from "vlocity_cmt/utility";
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';


export default class POC_SASelectionOrCreation extends OmniscriptBaseMixin(NavigationMixin(LightningElement)) {
    @api cvid;
    @api platform;
    @api country;
    @api currency;
    @api timezone;
    @api isprivatemarket;
    @api primarycontact;
    @api primarycontactid;
    @api operationaccountid;
    @api accountregion;
    @api serviceaccountrtid;
    @api oaname;

    @track accountName = '';
    @track serviceAccounts = [];
    @track displayedAccounts = [];
    @track error;

    @track currentPage = 1;
    @track totalRecords = 0;
    pageSize = 5;

    useCase = '';
    @track accountType;
    @track accountTypeOptions = [];
    selectedContactId = '';
    selectedContactName = '';
    contacts = [];
    isCreatingNewAccount = false;
    retailerId;
    retailerIdValue;
    showCountryWarning = false;
    showCurrencyWarning = false
    platformId;
    @track showError = false;
    @track errorMessage = '';
    countryOptions;
    accountNameCSA;
    isPageLoading;
    accountId;
    isSingleMatchingAccount = false;
    additionalCountry;

    @api oppLineItems;
    @api STP_CampaignConfiguration;
    @api OAId;
    @api ContractId;
    @api ContractVersionId;
    @api ManagingAgency; // replaced with this.omniJsonData?.STP_CampaignConfiguration?.FX_ManagingAgency
    @api TechnicalContact;// replaced with this.omniJsonData?.STP_CampaignConfiguration?.techprimarycontactid
    @api CVOppPricebook2Id;
    @api CVOppId;
    @api CVQuoteId;
    @api CVContractPayor;
    @api CVOppLeadSource;
    @api CVName;
    @api ContractCurrencyIso;
    @api OrderIdPassed;
    OrderStatusStepSaveClose;

    @track selectedServiceAccount
    SaAccountId
    SaAccountName
    SaPlatform
    SaAccountCountry
    SaCurrency
    SaTimezone
    SaPlatformAccountId
    SaPlatformaccounttobecreated
    selectedAccountId = null;
    platformAccountName

    @api accountSuffix;
    get isNoAccounts() {
        return !this.isCreatingNewAccount && this.serviceAccounts.length === 0;
    }

    get isCyield() {
        return this.platform === 'CYield';
    }

    get isCGrowth() {
        return this.platform === 'CGrowth';
    }
    platformOptions = [
        { label: 'CMax', value: 'CMax' },
        { label: 'CYield', value: 'CYield' },
        { label: 'CGrowth', value: 'CGrowth' }
    ];


    outputJSON = {
        ServiceAccount: {},
    };


    handleAccountTypeChange(event) {
        this.accountType = event.detail.value;

        this.outputJSON.ServiceAccount.accountType = this.accountType;
        this.omniApplyCallResp(this.outputJSON)

        /* if (this.platform === 'CYield' && this.accountType === 'Retailer') {
             this.retailerIdValue = this.retailerId;
         }*/
    }

    updateAccountTypeOptions() {
        if (this.platform === 'CMax') {
            if (this.isprivatemarket) {
                this.accountTypeOptions = [
                    { label: 'Seller PM', value: 'Seller PM' },
                    { label: 'Brand PM', value: 'Brand PM' }
                ];
            } else {
                this.accountTypeOptions = [
                    { label: 'Seller', value: 'Seller' },
                    { label: 'Brand', value: 'Brand' }
                ];
            }
        } else if (this.platform === 'CYield') {
            this.accountTypeOptions = [
                { label: 'Retailer', value: 'Retailer' },
                { label: 'Seller', value: 'Seller' }
            ];
        }
        else if (this.platform === 'CGrowth') {
            this.accountTypeOptions = [
                { label: 'Commerce Growth', value: 'Commerce Growth' }
            ];
        }
        else {
            this.accountTypeOptions = [];
        }
        // Reset selected account type
        //this.accountType = null;
        this.accountType = this.platform !== 'CGrowth' ? null : 'Commerce Growth';
    }

    //param : cvid ( cvid is contract version id receiving from CRT/SASelectionOrCreationOrderJourney omniscript )
    @wire(getServiceAccounts, { contractVersionId: '$cvid' })
    wiredServiceAccounts({ error, data }) {
        if (data) {
            console.log('Platform is: ', this.platform);
            this.accountName = data.accountName;
            if (this.platform !== 'CGrowth') {
                this.serviceAccounts = data.serviceAccounts
                    .filter(acc => acc.Crt_Campaign_Currency__c === this.currency)
                    .map(acc => ({
                        ...acc,
                        isSelected: false,
                        showCountryMessage: false
                    }));

                this.totalRecords = this.serviceAccounts.length;
                console.log('totalRecords fetched: ', this.totalRecords);
                console.log('Campaign Currency: ', this.currency);
                const retailerAccount = this.serviceAccounts.find(acc => acc.Crt_Platform_Account_Type__c === 'Retailer');
                this.retailerId = retailerAccount ? retailerAccount.Crt_Platform_ID__c : '';

                if (this.serviceAccounts.length === 0) {
                    this.isCreatingNewAccount = true;
                    this.displayedAccounts = [];
                } else if (this.serviceAccounts.length === 1 && this.serviceAccounts[0].Crt_Campaign_Currency__c !== this.currency) {
                    this.isCreatingNewAccount = true;
                    this.displayedAccounts = [];
                } else if (this.serviceAccounts.every(acc => acc.Crt_Campaign_Currency__c !== this.currency)) {
                    this.isCreatingNewAccount = true;
                    this.displayedAccounts = [];
                } else {
                    this.isCreatingNewAccount = false;
                    this.evaluateUseCases();// Evaluate use case in JS now
                    this.updateDisplayedAccounts();
                }
            }
            else if (this.platform === 'CGrowth') {

                this.serviceAccounts = data.serviceAccounts.map(acc => ({
                    ...acc,
                    isSelected: false,
                    showCountryMessage: false
                }));

                this.totalRecords = this.serviceAccounts.length;

                if (this.serviceAccounts.length > 0) {
                    this.isCreatingNewAccount = false;
                    this.updateDisplayedAccounts();
                    this.country = data.operationAccountCountry;
                    this.currency = data.platformCurrency;
                    this.accountSuffix = data.suffix;
                    this.platformAccountName = `${data.operationAccountClientName} ${data.operationAccountCountry} ${data.suffix}`;
                } else {
                    this.isCreatingNewAccount = true;
                    this.displayedAccounts = [];
                    this.country = data.operationAccountCountry;
                    this.currency = data.platformCurrency;
                    this.accountSuffix = data.suffix;
                    this.platformAccountName = `${data.operationAccountClientName} ${data.operationAccountCountry} ${data.suffix}`; // Use client name and suffix for account name
                }
            }
        } else if (error) {
            this.error = error.body.message;
        }
    }

    evaluateUseCases() {
        if (!this.platform || !this.country || !this.currency || !this.serviceAccounts) {
            return;
        }

        const matchingAll = [];
        const matchingPlatformCountry = [];
        const matchingPlatform = [];

        for (const sa of this.serviceAccounts) {


            const platformMatch = sa.Crt_Platform__c === this.platform;
            const countryMatch = sa.Crt_Country__c === this.country;
            const currencyMatch = sa.Crt_Campaign_Currency__c === this.currency;
            if (platformMatch && countryMatch && currencyMatch) {
                matchingAll.push(sa);
            }

            if (platformMatch && countryMatch && !currencyMatch) {
                matchingPlatformCountry.push(sa);
            }

            if (platformMatch) {
                matchingPlatform.push(sa);
            }
        }

        if (matchingAll.length === 1) {
            this.useCase = 'Use Case 2';
            this.isSingleMatchingAccount = true;
            return;
        }


        // Use Case 4 — Platform and country match but currency mismatch
        if (matchingPlatformCountry.length >= 1) {
            this.useCase = 'Use Case 4';
            this.isCreatingNewAccount = true;
            this.displayedAccounts = [];
            return;
        }

        // Use Case 3.1 and 3.2 — platform matches, but either country/currency doesn't
        if (matchingPlatform.length >= 1) {
            if (this.platform === 'CMax') {
                this.useCase = 'Use Case 3.1';
            } else if (this.platform === 'CYield') {
                this.useCase = 'Use Case 3.2';
            }

            // Display all accounts normally
            this.isSingleMatchingAccount = false;
            this.isCreatingNewAccount = false;
            this.displayedAccounts = [...this.serviceAccounts];
            return;
        }

        // Default fallback — show new account creation
        this.useCase = 'No Match';
        this.isCreatingNewAccount = true;
        this.displayedAccounts = [];
    }

    connectedCallback() {
        //console.log('FULL Data JSON of Omniscript Next-->' + JSON.stringify(this.omniJsonData));

        this.countryOptions = countryOptions;

        // load by default picklist values based 1st step selection 
        this.updateAccountTypeOptions();
        if (this.isprivatemarket) {
            this.platformAccountName = 'CSA - ' + this.oaname + ' PM';
        } else {
            this.platformAccountName = 'CSA - ' + this.oaname;
        }

        const omniData = this.omniJsonData || {};
        this.primarycontact = omniData?.STP_CampaignConfiguration?.techprimarycontact || '';
        const techContactId = omniData?.STP_CampaignConfiguration?.techprimarycontactid || null;

        //Create order
        this.outputJSON.ServiceAccount = {
            accountName: this.platformAccountName,
            platform: this.platform,
            accountType: this.accountType,
            accountRegion: this.accountregion,
            accountCountry: this.country,
            currency: this.currency,
            timezone: this.timezone,
            platformaccounttobecreated: 'YES',
            ServiceAccRTId: this.serviceaccountrtid,
            operationaccountid: this.OAId,
            platformId: this.platformId,
            retailerValue: this.retailerIdValue
        };
        this.outputJSON.OrderPrimaryContact = techContactId
        this.omniApplyCallResp(this.outputJSON);

    }


    updateDisplayedAccounts() {
        if (this.isCreatingNewAccount) {
            this.displayedAccounts = [];
            return;
        }
        const start = (this.currentPage - 1) * this.pageSize;
        const end = start + this.pageSize;
        this.displayedAccounts = this.serviceAccounts.slice(start, end);
    }

    handleChange(event) {
        const field = event.target.dataset.field;
        const value = event.target.value;
        this[field] = value;
        if (field === 'platformAccountName') {
            this.outputJSON.ServiceAccount.accountName = value;
        } else if (field === 'country') {
            this.outputJSON.ServiceAccount.accountCountry = value;
        } else if (field === 'currency') {
            this.outputJSON.ServiceAccount.currency = value;
        } else if (field === 'timezone') {
            this.outputJSON.ServiceAccount.timezone = value;
        } if (field === 'platformId') {
            this.outputJSON.ServiceAccount.platformId = value;
        } else if (field === 'retailerIdValue') {
            this.outputJSON.ServiceAccount.retailerValue = value;
        }
        this.omniApplyCallResp(this.outputJSON)
    }

    handleCheckboxChange(event) {
        this.platformAccountName = '';
        const selectedId = event.target.value;
        this.selectedAccountId = selectedId;
        const selectedAccount = this.serviceAccounts.find(acc => acc.Id === selectedId);

        // Reset warnings
        this.showCountryWarning = false;
        this.showCurrencyWarning = false;

        const platformMatch = selectedAccount.Crt_Platform__c === this.platform;
        const countryMatch = selectedAccount.Crt_Country__c === this.country;
        const currencyMatch = selectedAccount.Crt_Campaign_Currency__c === this.currency;

        if (this.platform === 'CMax' && !countryMatch) {
            this.additionalCountry = this.country
        }

        // Use Case 3.1 — CMax
        if (this.platform === 'CMax' && !currencyMatch) {
            this.showCurrencyWarning = true;
        }

        // Use Case 3.2 — CYield
        if (this.platform === 'CYield') {
            if (!countryMatch) {
                this.showCountryWarning = true;
                return; // block selection
            }
            if (!currencyMatch) {
                this.showCurrencyWarning = true;
                return; // block selection
            }
        }

        // Use Case 4: (already handled in evaluateUseCases) 

        // Apply selection
        this.serviceAccounts = this.serviceAccounts.map(acc => ({
            ...acc,
            isSelected: acc.Id === selectedId,
            showCountryMessage: acc.Id === selectedId && acc.Crt_Country__c !== this.country
        }));

        this.updateDisplayedAccounts();

        if (selectedAccount) {
            this.selectedServiceAccount = selectedId;
            this.SaPlatformaccounttobecreated = 'NO';
            this.SaAccountId = selectedId;
            this.SaAccountName = selectedAccount.Name;
            this.SaPlatform = selectedAccount.Crt_Platform__c;
            this.SaAccountCountry = selectedAccount.Crt_Country__c;
            this.SaCurrency = selectedAccount.Crt_Campaign_Currency__c;
            this.SaTimezone = selectedAccount.Crt_Time_Zone__c;
            this.SaPlatformAccountId = selectedAccount.Crt_Platform_ID__c;
        }

        this.outputJSON.ServiceAccount = {
            selectedServiceAccount: selectedId,
            accountId: selectedId,
            accountName: selectedAccount.Name,
            platform: selectedAccount.Crt_Platform__c,
            accountType: this.accountType,
            accountRegion: this.accountregion,
            accountCountry: selectedAccount.Crt_Country__c,
            currency: selectedAccount.Crt_Campaign_Currency__c,
            timezone: selectedAccount.Crt_Time_Zone__c,
            platformaccounttobecreated: 'NO',
            platformId: selectedAccount.Crt_Platform_ID__c,
            retailerValue: this.platform === 'CYield' ? selectedAccount.Crt_Platform_ID__c : '',
            additionalCountry: this.additionalCountry
        };
        this.omniApplyCallResp(this.outputJSON);


    }


    handlePrevious() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this.updateDisplayedAccounts();
        }
    }

    handleNext() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
            this.updateDisplayedAccounts();
        }
    }

    get totalPages() {
        return Math.ceil(this.serviceAccounts.length / this.pageSize);
    }

    get disablePrevious() {
        return this.currentPage <= 1;
    }

    get disableNext() {
        return this.currentPage >= this.totalPages;
    }

    get showPagination() {
        return this.totalRecords > this.pageSize;
    }

    handleNewAccount() {
        this.isCreatingNewAccount = true;
        this.selectedAccountId = null;
        this.displayedAccounts = [];

        const omniData = this.omniJsonData || {};
        this.primarycontact = omniData?.STP_CampaignConfiguration?.techprimarycontact || '';
        const techContactId = omniData?.STP_CampaignConfiguration?.techprimarycontactid || null;

        // Configure the service account
        this.outputJSON.ServiceAccount = {
            accountName: this.platformAccountName,
            platform: this.platform,
            accountType: this.accountType,
            accountRegion: this.accountregion,
            accountCountry: this.country,
            currency: this.currency,
            timezone: this.timezone,
            platformaccounttobecreated: 'YES',
            ServiceAccRTId: this.serviceaccountrtid,
            operationaccountid: this.OAId,
            platformId: this.platformId,
            retailerValue: this.retailerIdValue
        };

        this.outputJSON.OrderPrimaryContact = techContactId;

        this.omniApplyCallResp(this.outputJSON);

    }

    validateRequiredFields() {
        let isValid = true;
        let selectSABeforeProceeding = false;

        // List of required fields with class and custom error message
        const requiredFields = [
            { className: 'accountName', message: 'Account Name is required' },
            { className: 'primarycon', message: 'Primary Contact is required' },
            { className: 'platformAcctype', message: 'Platform Account Type is required' },
            { className: 'currencyInput', message: 'Platform Currency is required' },
            { className: 'timezoneInput', message: 'Timezone is required' },
            { className: 'platformCountry', message: 'Platform Country is required' },
            { className: 'platformIdInput', message: 'Platform Id is required' },
            { className: 'retailerIdInput', message: 'Retailer Id is required' },
        ];

        requiredFields.forEach(field => {
            const input = this.template.querySelector(`.${field.className}`);
            if (input) {
                const value = input.value;
                if (!value) {
                    input.setCustomValidity(field.message);
                    input.reportValidity();
                    isValid = false;
                } else {
                    input.setCustomValidity('');
                    input.reportValidity();
                }
            }
        });

        //Validate if an account (radio) is selected, NOT creating a new account
        console.log('isCreatingNewAccount: ', this.isCreatingNewAccount, 'selectedAccountId: ', this.selectedAccountId);
        if (!this.isCreatingNewAccount && !this.selectedAccountId) {
            console.log('Validation failed: No Service Account selected');
            selectSABeforeProceeding = true;
            console.log('Platform details: ', this.platform);
            if (this.platform !== 'CGrowth') {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Validation Error',
                        message: 'Please select a Service Account before proceeding.',
                        variant: 'error'
                    })
                );
            }
            else {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Validation Error',
                        message: 'Please select at least one campaign.',
                        variant: 'error'
                    })
                );
            }
            isValid = false;
        }

        if (this.showCountryWarning) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Validation Error',
                    message: 'The selected Platform Account has a different country. Please create a new Platform Account by clicking on "New Client Platform Account" button.',
                    variant: 'error'
                })
            );
            isValid = false;
        }

        if (this.showCurrencyWarning) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Validation Error',
                    message: 'The selected Platform Account has a different currency. Please create a new Platform Account by clicking on "New Client Platform Account" button.',
                    variant: 'error'
                })
            );
            isValid = false;
        }

        if (this.serviceAccounts != null && this.serviceAccounts.find(acc => acc.Name === this.platformAccountName) && !selectSABeforeProceeding) {

            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Validation Error',
                    message: 'Service Account Name already exist',
                    variant: 'error'
                })
            );
            isValid = false;
        }

        return isValid;
    }


    handleSaveClose() {
        if (!this.validateRequiredFields()) return;
        if (this.platform === 'CGrowth') {
            this.handleCGrowthUpdate();
            return;
        }
        this.calculateOrderStatus(); //SF1-25095
        if (this.selectedServiceAccount) {
            this.isPageLoading = true;
            let accName;

            if (this.isprivatemarket) {
                accName = 'CSA - ' + this.SaAccountName + ' PM';
            } else {
                accName = 'CSA - ' + this.SaAccountName;
            }

            let inputData = {
                "oppLineItems": this.oppLineItems,
                "STP_CampaignConfiguration": this.STP_CampaignConfiguration,
                "OAId": this.OAId,
                "ContractId": this.ContractId,
                "ContractVersionId": this.ContractVersionId,
                "ManagingAgency": this.omniJsonData?.STP_CampaignConfiguration?.FX_ManagingAgency,
                "TechnicalContact": this.omniJsonData?.STP_CampaignConfiguration?.techprimarycontactid,
                "CVOppPricebook2Id": this.CVOppPricebook2Id,
                "CVOppId": this.CVOppId,
                "CVQuoteId": this.CVQuoteId,
                "CVContractPayor": this.CVContractPayor,
                "CVOppLeadSource": this.CVOppLeadSource,
                "CVName": this.CVName,
                "ContractCurrencyIso": this.ContractCurrencyIso,
                "OrderIdPassed": this.OrderIdPassed,
                "SaPlatformaccounttobecreated": this.SaPlatformaccounttobecreated,
                "SaAccountId": this.SaAccountId,
                "SaAccountName": accName,
                "SaPlatform": this.SaPlatform,
                "SaAccountCountry": this.SaAccountCountry,
                "SaCurrency": this.SaCurrency,
                "SaTimezone": this.SaTimezone,
                "SaRetailerId": this.SaPlatformAccountId,
                "SaadditionalCountry": this.additionalCountry,
                "OrderStatusFinal": this.OrderStatusStepSaveClose,
                "OrderTypeFromConfigure": this.omniJsonData?.OrderTypeFromConfigure,
                "ParentOrderIdForConfigure": this.omniJsonData?.ParentOrderIdForConfigure,
                "Source": this.omniJsonData?.Source,
                "SubscriptionIdForConfigure": this.omniJsonData?.SubscriptionIdForConfigure,
                "OrderReferenceNewOrExisting": this.omniJsonData?.STP_OrderReference?.RD_OrderReferenceNewOrExisting,
                "OrderIncrementalNumber": this.omniJsonData?.OrderIncrementalNumber,
                "ContractVersionNumber": this.omniJsonData?.ContractVersionNumber,
                "OpportunityReference": this.omniJsonData?.OpportunityReference,
                "SelectedExistingOrder": this.omniJsonData?.SelectedExistingOrder,
                "ReplacePrevOrderforConfigure": this.omniJsonData?.STP_CampaignConfiguration?.SLT_ReplacePreviousOrder,
                "ReplacedByOrderforConfigure": this.omniJsonData?.ReplacedByOrderforConfigure,
                "TechRefForConfigure": this.omniJsonData?.TechRefForConfigure,
                "SubsequentOrderForConfigure": this.omniJsonData?.SubsequentOrderForConfigure,
                "SAIntStatusForConfigure": this.omniJsonData?.SAIntStatusForConfigure,
                "SubIntStatusForConfigure": this.omniJsonData?.SubIntStatusForConfigure,
                "Default_OrderEndDate": this.omniJsonData?.Default_OrderEndDate

            };

            let vipRes = JSON.stringify({
                "type": "integrationprocedure",
                "value": {
                    "ipMethod": "CRT_CreateOrderAndOrderProducts",
                    "inputMap": JSON.stringify(inputData)
                }
            });

            getDataHandler(vipRes)
                .then(data => {
                    const responseIP = JSON.parse(data);

                    if (responseIP.IPResult.success === false) {
                        this.errorMessage = responseIP.IPResult.result?.[0]?.error || responseIP.IPResult.error || responseIP?.IPResult?.result?.ErrorMessage || '';
                        this.showError = true;
                        this.isPageLoading = false;
                        this.omniApplyCallResp({
                            errorMessageui: this.errorMessage
                        });
                    } else {
                        const orderId = responseIP.IPResult.OrderId;
                        if (orderId) {
                            this[NavigationMixin.Navigate]({
                                type: 'standard__recordPage',
                                attributes: {
                                    recordId: orderId,
                                    objectApiName: 'Order',
                                    actionName: 'view'
                                }
                            });
                        } else {
                            console.log('Order Id not found in responseIP');
                        }
                    }

                    this.isPageLoading = false;
                })
                .catch(error => {
                    console.error('Error:', error);
                    this.errorMessage = error?.body?.message || error?.message || 'Unknown error';
                    this.showError = true;
                    this.isPageLoading = false;
                });

            return;
        } else {
            this.handleInvokeIP();
        }
    }
    handleCGrowthUpdate() {
        console.log('CGrowth Update Triggered:');
        const inputData = {
            SAISADetails: {
                OrderId: this.OrderIdPassed,
                clientplatformAccount: this.selectedAccountId || null,
                clientPlatformAccountToCreate: this.isCreatingNewAccount === true ? 'YES' : 'NO',

                platformCountry: this.country,

                platformTimezone: this.timezone,

                serviceAccIntegrationStatus:
                    this.isCreatingNewAccount === true ? 'New' : 'Active',
                platformAccountType: this.accountType,
                platformCurrency: this.currency,
                clientplatformAccountName: this.platformAccountName,
                accountSuffix: this.accountSuffix
            }
        };

        console.log(
            'CGrowth DMP Input',
            JSON.stringify(inputData)
        );

        // DMP invocation 
        let drParams = JSON.stringify({
            type: "dataraptor",
            value: {
                bundleName: "pocDMPUpdateOrder",
                inputMap: JSON.stringify(inputData.SAISADetails)
            }
        });

        getDataHandler(drParams)
            .then(result => {
                console.log('Result is:' + JSON.stringify(result));
                let parsedResult = JSON.parse(result);
                if (parsedResult[0].error) {
                    console.log('Set an error...');
                    this.errorMessage = parsedResult[0].error;
                    this.showError = true;

                    this.omniApplyCallResp({
                        errorMessageui: this.errorMessage
                    });

                    return;
                }
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: this.cvid,
                        objectApiName: 'vlocity_cmt__ContractVersion__c',
                        actionName: 'view'
                    }
                });
            })
            .catch(error => {
                console.error(error);
            });

    }

    handleInvokeIP() {
        this.isPageLoading = true;

        /*let oaAccName;
        if (this.isprivatemarket) {
            oaAccName = 'CSA - ' + this.oaname + ' PM'; 
        } else {
            oaAccName = 'CSA - ' + this.oaname;
        }*/

        // Prepare the input for the Integration Procedure.
        let inputData = {
            "oppLineItems": this.oppLineItems,
            "STP_CampaignConfiguration": this.STP_CampaignConfiguration,
            "OAId": this.OAId,
            "ContractId": this.ContractId,
            "ContractVersionId": this.ContractVersionId,
            "ManagingAgency": this.omniJsonData?.STP_CampaignConfiguration?.FX_ManagingAgency,
            "TechnicalContact": this.omniJsonData?.STP_CampaignConfiguration?.techprimarycontactid,
            "CVOppPricebook2Id": this.CVOppPricebook2Id,
            "CVOppId": this.CVOppId,
            "CVQuoteId": this.CVQuoteId,
            "CVContractPayor": this.CVContractPayor,
            "CVOppLeadSource": this.CVOppLeadSource,
            "CVName": this.CVName,
            "ContractCurrencyIso": this.ContractCurrencyIso,
            "OrderIdPassed": this.OrderIdPassed,
            "SaPlatformaccounttobecreated": 'YES',
            "SaAccountType": this.accountType,
            "SaPlatform": this.platform,
            "SaAccountRegion": this.accountRegion,
            "SaAccountCountry": this.country,
            "SaCurrency": this.currency,
            "SaTimezone": this.timezone,
            "SaAccountName": this.platformAccountName,
            "SaPrimaryContact": this.primarycontactid ? this.primarycontactid : null,
            "SaPlatformId": this.platformId,
            "SaRetailerId": this.retailerIdValue,
            "OrderStatusFinal": this.OrderStatusStepSaveClose,
            "OrderTypeFromConfigure": this.omniJsonData?.OrderTypeFromConfigure,
            "ParentOrderIdForConfigure": this.omniJsonData?.ParentOrderIdForConfigure,
            "Source": this.omniJsonData?.Source,
            "SubscriptionIdForConfigure": this.omniJsonData?.SubscriptionIdForConfigure,
            "OrderReferenceNewOrExisting": this.omniJsonData?.STP_OrderReference?.RD_OrderReferenceNewOrExisting,
            "OrderIncrementalNumber": this.omniJsonData?.OrderIncrementalNumber,
            "ContractVersionNumber": this.omniJsonData?.ContractVersionNumber,
            "OpportunityReference": this.omniJsonData?.OpportunityReference,
            "SelectedExistingOrder": this.omniJsonData?.SelectedExistingOrder,
            "ReplacePrevOrderforConfigure": this.omniJsonData?.STP_CampaignConfiguration?.SLT_ReplacePreviousOrder,
            "ReplacedByOrderforConfigure": this.omniJsonData?.ReplacedByOrderforConfigure,
            "TechRefForConfigure": this.omniJsonData?.TechRefForConfigure,
            "SubsequentOrderForConfigure": this.omniJsonData?.SubsequentOrderForConfigure,
            "SAIntStatusForConfigure": this.omniJsonData?.SAIntStatusForConfigure,
            "SubIntStatusForConfigure": this.omniJsonData?.SubIntStatusForConfigure,
            "Default_OrderEndDate": this.omniJsonData?.Default_OrderEndDate

        };
        let responseIP;
        let vipRes = JSON.stringify({
            "type": "integrationprocedure",
            "value": {
                "ipMethod": "CRT_CreateOrderAndOrderProducts",
                "inputMap": JSON.stringify(inputData)
            }
        });
        getDataHandler(vipRes)
            .then(data => {
                responseIP = JSON.parse(data);
                if (responseIP.IPResult.success === false) {
                    this.errorMessage = responseIP.IPResult.result?.[0]?.error || responseIP.IPResult.error || responseIP?.IPResult?.result?.ErrorMessage || '';
                    this.showError = true;
                    this.isPageLoading = false;
                    this.omniApplyCallResp({
                        errorMessageui: this.errorMessage
                    });
                } else {
                    const orderId = responseIP.IPResult.OrderId;
                    if (orderId) {
                        this[NavigationMixin.Navigate]({
                            type: 'standard__recordPage',
                            attributes: {
                                recordId: orderId,
                                objectApiName: 'Order',  //API name of the Order object
                                actionName: 'view'
                            }
                        });
                        this.isPageLoading = false;
                    } else {
                        this.isPageLoading = false;
                    }
                }

            })
            .catch(error => {
                console.error('getDataHandler error:', error);
                this.errorMessage = error?.body?.message || error?.message || 'Unknown error occurred while calling Integration Procedure.';
                this.showError = true;
                this.isPageLoading = false;
            });
    }

    handleCancel() {
        if (this.omniJsonData?.Source == 'CreateOrder' || this.omniJsonData?.Source == 'FastTrack') {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.cvid, //Contract version ID
                    objectApiName: 'vlocity_cmt__ContractVersion__c',
                    actionName: 'view'
                }
            });
        } else if (this.omniJsonData?.Source == 'ConfigureOrder') {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.omniJsonData?.OrderId,
                    objectApiName: 'Order',
                    actionName: 'view'
                }
            });
        } else {
            console.error('Contract Version ID (cvid) is missing.');
        }
    }

    onPreviousClick() {
        console.log('Omni JSON data details:'+JSON.stringify(this.omniJsonData));
        console.log('ExtractOrderITems:'+JSON.stringify(this.omniJsonData?.ExtractOrderLines));
        if (this.omniJsonData?.Source == 'ConfigureOrder') {
            this.omniApplyCallResp({
                FX_TechnicalContactId: this.omniJsonData?.STP_CampaignConfiguration?.FX_TechnicalContactForPrevious,
                FX_ManagingAgencyId: this.omniJsonData?.STP_CampaignConfiguration?.FX_ManagingAgencyForPrevious,
                ExtractOrderLines: this.omniJsonData?.oppLineItems
                
            });
        } else {
            console.log('ExtractOppLines:'+JSON.stringify(this.omniJsonData?.oppLineItems));
            this.omniApplyCallResp({
                FX_TechnicalContactId: this.omniJsonData?.STP_CampaignConfiguration?.FX_TechnicalContactForPrevious,
                FX_ManagingAgencyId: this.omniJsonData?.STP_CampaignConfiguration?.FX_ManagingAgencyForPrevious,
                //ExtractOppLines: this.omniJsonData?.oppLineItems
                ExtractOrderLines: this.omniJsonData?.oppLineItems
            });
        }

        this.omniUpdateDataJson(true);
        //console.log('FULL Data JSON of Omniscript PREV Step 2-->' + JSON.stringify(this.omniJsonData));
        this.omniPrevStep();
    }

    onNextClick() {
        //console.log('FULL Data JSON of Omniscript ste2-->' + JSON.stringify(this.omniJsonData));
        if (!this.validateRequiredFields()) {
            return;
        }
        if (this.platform === 'CGrowth') {
            this.handleCGrowthUpdate();
            //return;
        }
        this.calculateOrderStatus(); //SF1-25095
        this.omniNextStep();
    }

    //Search contacts
    handleSearch(event) {
        const newSearchKey = event.target.value;

        // Clear previous selection
        this.selectedContactId = '';
        this.selectedContactName = '';

        // Hide dropdown if search is empty
        if (!newSearchKey || newSearchKey.trim().length === 0) {
            this.contacts = [];
            return;
        }

        // Fetch matching contacts
        if (newSearchKey.length > 1) {
            searchContacts({ keyword: newSearchKey })
                .then(result => {
                    this.contacts = result.map(contact => ({
                        ...contact,
                        cssClass: 'contact-item'
                    }));
                })
                .catch(() => {
                    this.contacts = [];
                });
        }
    }

    handleSelectContact(event) {
        const contactId = event.currentTarget.dataset.id;

        const selected = this.contacts.find(c => c.Id === contactId);
        if (selected) {
            this.primarycontact = selected.Name;
            this.primarycontactid = contactId;

            this.outputJSON.OrderPrimaryContact = contactId
            this.omniApplyCallResp(this.outputJSON);
        }

        // Clear dropdown after selection
        this.contacts = [];
    }

    calculateOrderStatus() { //SF1-25095 //SF1-28112 removed  this.omniJsonData?.STP_CampaignConfiguration?.CH_ReplacePreviousContract check for cmax

        if (this.outputJSON.ServiceAccount.platformaccounttobecreated == 'YES' || this.outputJSON.ServiceAccount.platformaccounttobecreated == 'NO') {
            if (this.platform === 'CMax' && (this.omniJsonData?.STP_CampaignConfiguration?.FX_ManagingAgency == '' || this.omniJsonData?.STP_CampaignConfiguration?.RD_WhoManagesCampaign == 'Client')) {

                this.OrderStatusStepSaveClose = 'In Progress';
                this.omniApplyCallResp({
                    OrderStatusFinal: 'In Progress'
                });

            } else if (this.platform === 'CMax' && (this.omniJsonData?.STP_CampaignConfiguration?.FX_ManagingAgency != null || this.omniJsonData?.STP_CampaignConfiguration?.RD_WhoManagesCampaign == 'Agency')) {
                //console.log('Status Pending Review');
                this.OrderStatusStepSaveClose = 'Pending Review';
                this.omniApplyCallResp({
                    OrderStatusFinal: 'Pending Review'
                });
            } else if (this.platform === 'CYield') {
                this.OrderStatusStepSaveClose = 'In Progress';
                this.omniApplyCallResp({
                    OrderStatusFinal: 'In Progress'
                });
            }
            this.omniUpdateDataJson(true);
        }
    }

}