import { LightningElement, api, track, wire } from 'lwc';
import { createRecord, getRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getServiceAccountsForPO from '@salesforce/apex/Crt_PurchaseOrderList_Controller.getServiceAccountsForPO';
import getCountriesForPO from '@salesforce/apex/Crt_PurchaseOrderList_Controller.getCountriesForPO';

// Ticket:28593
import getClientsForAgencyPO from '@salesforce/apex/Crt_PurchaseOrderList_Controller.getClientsForAgencyPO';
import getServiceAccountsForAgencyPO from '@salesforce/apex/Crt_PurchaseOrderList_Controller.getServiceAccountsForAgencyPO';
import getCountriesForAgencyPO from '@salesforce/apex/Crt_PurchaseOrderList_Controller.getCountriesForAgencyPO';

const ACCOUNT_FIELDS = [
    'Account.Name',
    'Account.Crt_Operations_Account__c',
    'Account.Crt_Operations_Account__r.Type'
];

export default class CrtPurchaseOrderCreateRecord extends LightningElement {
    @api recordId;

    @track selectedPoLevel = '';
    @track currentStep = 'selection';

    @track poNumber = '';
    @track startDate;
    @track endDate;
    @track totalPoAmount;
    @track campaignList = '';
    @track partnerId = '';

    @track legalEntityName = '';

    @track serviceAccountData = [];
    @track selectedServiceAccounts = [];

    @track countryData = [];
    @track selectedCountries = [];

    @track operationAccountType = '';

    // Ticket:28593
    @track clientOptions = [];
    @track selectedClientId = '';
    @track agencyServiceAccountData = [];
    @track agencyCountryData = [];

    serviceAccountColumns = [
        { label: 'Service Account Name', fieldName: 'serviceAccountName', type: 'text' },
        { label: 'Platform ID', fieldName: 'platformId', type: 'text' }
    ];

    countryColumns = [
        { label: 'Country', fieldName: 'country', type: 'text' }
    ];

    poLevelOptions = [
        { label: 'Client', value: 'Client' },
        { label: 'Service Account', value: 'Service Account' },
        { label: 'Country', value: 'Country' },
        { label: 'Campaign', value: 'Campaign' },
        { label: 'Partner', value: 'Partner' }
    ];

    connectedCallback() {
        this.setDefaultEndDate();
    }

    // Ticket:28593
    @wire(getClientsForAgencyPO, { recordId: '$recordId' })
    wiredAgencyClients({ error, data }) {
        if (data) {
            this.clientOptions = data;
        }

        if (error) {
            console.error('Agency clients load error', error);
        }
    }

        @wire(getServiceAccountsForAgencyPO, { recordId: '$recordId' })
     wiredAgencyServiceAccounts({ error, data }) {
        if (data) {
            this.agencyServiceAccountData = data;
        }

        if (error) {
            console.error('Agency Service Account load error', error);
        }
    }

    @wire(getCountriesForAgencyPO, { recordId: '$recordId' })
    wiredAgencyCountries({ error, data }) {
        if (data) {
            this.agencyCountryData = data;
        }

        if (error) {
            console.error('Agency Country load error', error);
        }
    }

    //

    @wire(getRecord, { recordId: '$recordId', fields: ACCOUNT_FIELDS })
    wiredAccount({ error, data }) {
        if (data) {
            this.legalEntityName = data.fields.Name.value;

            this.operationAccountType =
            data.fields.Crt_Operations_Account__r?.value?.fields?.Type?.value;

        }

        if (error) {
            console.error('Account load error', error);
        }
    }

    @wire(getServiceAccountsForPO, { recordId: '$recordId' })
    wiredServiceAccounts({ error, data }) {
        if (data) {
            this.serviceAccountData = data;
        }

        if (error) {
            console.error('Service Account load error', error);
        }
    }

    @wire(getCountriesForPO, { recordId: '$recordId' })
    wiredCountries({ error, data }) {
        if (data) {
            this.countryData = data;
        }

        if (error) {
            console.error('Country load error', error);
        }
    }

    setDefaultEndDate() {
        const year = new Date().getFullYear();
        this.endDate = `${year}-12-31`;
    }

    getTodayDate() {
        return new Date().toISOString().split('T')[0];
    }

    getAutoPoNumber() {
        return `${this.legalEntityName} - ${this.getTodayDate()}`;
    }

    get isSelectionStep() {
        return this.currentStep === 'selection';
    }

    get isClientStep() {
        return this.currentStep === 'client';
    }

    get isServiceAccountStep() {
        return this.currentStep === 'serviceAccount';
    }

    get isCountryStep() {
        return this.currentStep === 'country';
    }

    get isCampaignStep() {
        return this.currentStep === 'campaign';
    }

    get isPartnerStep() {
        return this.currentStep === 'partner';
    }

    get isNextDisabled() {
        return !this.selectedPoLevel;
    }

    get isClientLeFlow() {
    return this.operationAccountType === 'Direct Operations Account';
    }

    get isAgencyLeFlow() {
        return this.operationAccountType === 'Indirect Operations Account';
        console.log('operationAccountType', this.operationAccountType);
    }

    // Ticket:28593
    get isAgencyClientStep() {
        return this.currentStep === 'agencyClient';
    }

    get serviceAccountRows() {
        return this.isAgencyLeFlow
            ? this.agencyServiceAccountData
            : this.serviceAccountData;
    }

    get countryRows() {
        return this.isAgencyLeFlow
            ? this.agencyCountryData
            : this.countryData;
    }

    get isAgencyCampaignStep() {
        return this.currentStep === 'agencyCampaign';
    }

    get isAgencyPartnerStep() {
        return this.currentStep === 'agencyPartner';
    }


////

    get isCreateDisabled() {
        if (this.isClientStep) {
            return !this.poNumber || !this.startDate;
        }

        if (this.isServiceAccountStep) {
            return this.selectedServiceAccounts.length === 0;
        }

        if (this.isCountryStep) {
            return this.selectedCountries.length === 0;
        }

        if (this.isCampaignStep) {
            return !this.poNumber || !this.startDate || !this.campaignList;
        }

        if (this.isPartnerStep) {
            return !this.poNumber || !this.startDate || !this.partnerId;
        }

            // Ticket:28593
        if (this.isAgencyClientStep) {
            return !this.poNumber || !this.startDate || !this.selectedClientId;
        }

        if (this.isAgencyCampaignStep) {
            return !this.poNumber || !this.startDate || !this.selectedClientId || !this.campaignList;
        }

        if (this.isAgencyPartnerStep) {
            return !this.poNumber || !this.startDate || !this.selectedClientId || !this.partnerId;
        }


        return false;
    }

    handleLevelChange(event) {
        this.selectedPoLevel = event.detail.value;
    }

    // Ticket:28593
    handleClientChange(event) {
        this.selectedClientId = event.detail.value;
    }


    handleNext() {
		// Ticket:28593

        if (this.selectedPoLevel === 'Client') {
            if (this.isClientLeFlow) {
                this.currentStep = 'client';
                return;
            }

            if (this.isAgencyLeFlow) {
                this.currentStep = 'agencyClient';
                return;
            }
        }

        if (this.selectedPoLevel === 'Service Account') {
            this.currentStep = 'serviceAccount';
            return;
        }

        if (this.selectedPoLevel === 'Country') {
            this.currentStep = 'country';
            return;
        }

        if (this.selectedPoLevel === 'Campaign') {
            if (this.isAgencyLeFlow) {
                this.currentStep = 'agencyCampaign';
                return;
            }

            this.currentStep = 'campaign';
            return;
        }

       if (this.selectedPoLevel === 'Partner') {
            if (this.isAgencyLeFlow) {
                this.currentStep = 'agencyPartner';
                return;
            }

            this.currentStep = 'partner';
        }
    }

    handlePrevious() {
        this.currentStep = 'selection';
    }

    handleCancel() {
        this.dispatchEvent(new CustomEvent('cancel'));
    }

    handlePoNumberChange(event) {
        this.poNumber = event.target.value;
    }

    handleStartDateChange(event) {
        this.startDate = event.target.value;
    }

    handleEndDateChange(event) {
        this.endDate = event.target.value;
    }

    handleTotalAmountChange(event) {
        this.totalPoAmount = event.target.value;
    }

    handleCampaignListChange(event) {
        this.campaignList = event.target.value;
    }

    handlePartnerIdChange(event) {
        this.partnerId = event.target.value;
    }

    handleServiceAccountSelection(event) {
        this.selectedServiceAccounts = event.detail.selectedRows;
    }

    handleCountrySelection(event) {
        this.selectedCountries = event.detail.selectedRows;
    }

    handleCreate() {
        if (this.isClientStep) {
            this.createPurchaseOrder('Client', this.recordId);
            return;
        }

        if (this.isServiceAccountStep) {
            const selectedPlatformIds = this.selectedServiceAccounts
                .map(row => row.platformId)
                .filter(Boolean)
                .join(',');

            this.poNumber = this.getAutoPoNumber();
            this.startDate = this.getTodayDate();

            this.createPurchaseOrder('Service Account', selectedPlatformIds);
            return;
        }

        if (this.isCountryStep) {
            const selectedCountryValues = this.selectedCountries
                .map(row => row.country)
                .filter(Boolean)
                .join(',');

            this.poNumber = this.getAutoPoNumber();
            this.startDate = this.getTodayDate();

            this.createPurchaseOrder('Country', selectedCountryValues);
            return;
        }

        if (this.isCampaignStep) {
            this.createPurchaseOrder('Campaign', this.campaignList);
            return;
        }

        if (this.isPartnerStep) {
            this.createPurchaseOrder('Partner', this.partnerId);
        }

        		// Ticket:28593
        if (this.isAgencyClientStep) {
            this.createAgencyClientPurchaseOrder();
            return;
        }

        if (this.isAgencyCampaignStep) {
            this.createAgencyCampaignPurchaseOrder();
            return;
        }
        
        if (this.isAgencyPartnerStep) {
            this.createAgencyPartnerPurchaseOrder();
            return;
        }



    }

        		// Ticket:28593

    createAgencyClientPurchaseOrder() {
        const fields = {
            Crt_PONumber__c: this.poNumber,
            Crt_AccountId__c: this.recordId,
            Crt_ClientLegalEntity__c: this.selectedClientId,
            Crt_StartDate__c: this.startDate,
            Crt_EndDate__c: this.endDate,
            Crt_TotalPOAmount__c: this.totalPoAmount,
            Crt_POLevel__c: 'Client',
            Crt_POScope__c: this.selectedClientId
        };

        createRecord({
            apiName: 'Crt_Purchase_Order__c',
            fields
        })
            .then(result => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Purchase Order created successfully',
                        variant: 'success'
                    })
                );

                this.dispatchEvent(
                    new CustomEvent('success', {
                        detail: result
                    })
                );
            })
            .catch(error => {
                console.error('Create Agency Client PO error', error);

                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: error?.body?.message || 'Purchase Order creation failed',
                        variant: 'error'
                    })
                );
            });
    }

    createAgencyCampaignPurchaseOrder() {
        const fields = {
            Crt_PONumber__c: this.poNumber,
            Crt_AccountId__c: this.recordId,
            Crt_ClientLegalEntity__c: this.selectedClientId,
            Crt_StartDate__c: this.startDate,
            Crt_EndDate__c: this.endDate,
            Crt_TotalPOAmount__c: this.totalPoAmount,
            Crt_POLevel__c: 'Campaign',
            Crt_POScope__c: this.campaignList,
            Crt_CampaignList__c: this.campaignList
        };

        createRecord({
            apiName: 'Crt_Purchase_Order__c',
            fields
        })
            .then(result => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Purchase Order created successfully',
                        variant: 'success'
                    })
                );

                this.dispatchEvent(
                    new CustomEvent('success', {
                        detail: result
                    })
                );
            })
            .catch(error => {
                console.error('Create Agency Campaign PO error', error);

                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: error?.body?.message || 'Purchase Order creation failed',
                        variant: 'error'
                    })
                );
            });
    }


        createAgencyPartnerPurchaseOrder() {
            const fields = {
                Crt_PONumber__c: this.poNumber,
                Crt_AccountId__c: this.recordId,
                Crt_ClientLegalEntity__c: this.selectedClientId,
                Crt_StartDate__c: this.startDate,
                Crt_EndDate__c: this.endDate,
                Crt_TotalPOAmount__c: this.totalPoAmount,
                Crt_POLevel__c: 'Partner',
                Crt_POScope__c: this.partnerId
            };

            createRecord({
                apiName: 'Crt_Purchase_Order__c',
                fields
            })
                .then(result => {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Success',
                            message: 'Purchase Order created successfully',
                            variant: 'success'
                        })
                    );

                    this.dispatchEvent(
                        new CustomEvent('success', {
                            detail: result
                        })
                    );
                })
                .catch(error => {
                    console.error('Create Agency Partner PO error', error);

                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: error?.body?.message || 'Purchase Order creation failed',
                            variant: 'error'
                        })
                    );
                });
        }

    createPurchaseOrder(poLevel, poScope) {
        const fields = {
            Crt_PONumber__c: this.poNumber,
            Crt_AccountId__c: this.recordId,
            Crt_ClientLegalEntity__c: this.recordId,
            Crt_StartDate__c: this.startDate,
            Crt_EndDate__c: this.endDate,
            Crt_TotalPOAmount__c: this.totalPoAmount,
            Crt_POLevel__c: poLevel,
            Crt_POScope__c: poScope
        };

        if (poLevel === 'Campaign') {
            fields.Crt_CampaignList__c = this.campaignList;
        }

        createRecord({
            apiName: 'Crt_Purchase_Order__c',
            fields
        })
            .then(result => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Purchase Order created successfully',
                        variant: 'success'
                    })
                );

                this.dispatchEvent(
                    new CustomEvent('success', {
                        detail: result
                    })
                );
            })
            .catch(error => {
                console.error('Create PO error', error);

                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: error?.body?.message || 'Purchase Order creation failed',
                        variant: 'error'
                    })
                );
            });
    }
}