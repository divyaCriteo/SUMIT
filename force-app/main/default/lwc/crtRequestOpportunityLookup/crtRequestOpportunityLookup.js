/**
 * Displays Opportunity and Retailer fields for Case records (Type = Retail Media Planning).
 * Read-only by default; click the pencil to edit. Uses typeahead search for both fields.
 */
import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue, updateRecord } from 'lightning/uiRecordApi';
import { notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import CASE_OPPORTUNITY_FIELD from '@salesforce/schema/Case.Opportunity__c';
import CASE_RETAILER_FIELD from '@salesforce/schema/Case.Crt_Retailer__c';
import OPP_NAME_FIELD from '@salesforce/schema/Opportunity.Name';
import ACCOUNT_NAME_FIELD from '@salesforce/schema/Account.Name';
import searchOpportunities from '@salesforce/apex/Crt_RequestOpportunityLookup_LWCCtrl.searchOpportunities';
import getRetailersFromOpportunity from '@salesforce/apex/Crt_RequestOpportunityLookup_LWCCtrl.getRetailersFromOpportunity';

export default class CrtRequestOpportunityLookup extends LightningElement {
    @api recordId;

    // What we're showing
    selectedOpportunityId = null;
    selectedOpportunityName = '';
    selectedRetailerId = null;
    selectedRetailerName = '';

    // Opportunity search
    oppSearchKey = '';
    oppSearchResults = [];
    oppDropdownVisible = false;
    oppIsLoading = false;

    // Retailer search
    retailerSearchKey = '';
    retailerSearchResults = [];
    retailerDropdownVisible = false;
    retailerIsLoading = false;

    // UI state
    isEditing = false;
    isSectionOpen = true;
    showLoading = false;

    _oppSearchTimeout;
    _retailerSearchTimeout;

    // Load Case fields when recordId is set
    @wire(getRecord, { recordId: '$recordId', fields: [CASE_OPPORTUNITY_FIELD, CASE_RETAILER_FIELD] })
    wiredCase({ data }) {
        if (!data) return;
        this.selectedOpportunityId = getFieldValue(data, CASE_OPPORTUNITY_FIELD);
        this.selectedRetailerId = getFieldValue(data, CASE_RETAILER_FIELD);
        if (!this.selectedOpportunityId) {
            this.selectedOpportunityName = '';
            this.oppSearchKey = '';
        }
        if (!this.selectedRetailerId) {
            this.selectedRetailerName = '';
            this.retailerSearchKey = '';
        }
    }

    // Load Opportunity name when we have an Opportunity Id
    @wire(getRecord, { recordId: '$selectedOpportunityId', fields: [OPP_NAME_FIELD] })
    wiredOppName({ data }) {
        if (data && this.selectedOpportunityId) {
            this.selectedOpportunityName = getFieldValue(data, OPP_NAME_FIELD);
            this.oppSearchKey = this.selectedOpportunityName;
        }
    }

    // Load Retailer name when we have a Retailer Id
    @wire(getRecord, { recordId: '$selectedRetailerId', fields: [ACCOUNT_NAME_FIELD] })
    wiredRetailerName({ data }) {
        if (data && this.selectedRetailerId) {
            this.selectedRetailerName = getFieldValue(data, ACCOUNT_NAME_FIELD);
            this.retailerSearchKey = this.selectedRetailerName;
        }
    }

    // Getters for the template
    get oppRecordUrl() { return this.selectedOpportunityId ? `/${this.selectedOpportunityId}` : '#'; }
    get retailerRecordUrl() { return this.selectedRetailerId ? `/${this.selectedRetailerId}` : '#'; }
    get oppDisplayText() { return this.selectedOpportunityName || ''; }
    get retailerDisplayText() { return this.selectedRetailerName || ''; }
    get showRetailerField() { return this.selectedOpportunityId != null; }

    get oppNoResults() {
        return this.oppSearchKey.trim() && !this.oppIsLoading && this.oppDropdownVisible
            && this.oppSearchResults?.length === 0;
    }
    get retailerNoResults() {
        return this.retailerDropdownVisible && !this.retailerIsLoading && this.retailerSearchResults?.length === 0;
    }

    get oppComboboxClass() {
        return this.oppDropdownVisible
            ? 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-is-open'
            : 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
    }

    get retailerComboboxClass() {
        return this.retailerDropdownVisible
            ? 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-is-open'
            : 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
    }

    get sectionChevronClass() {
        return this.isSectionOpen ? '' : 'section-chevron-collapsed';
    }

    get sectionIcon() {
        return this.isSectionOpen ? 'utility:chevrondown' : 'utility:chevronright';
    }

    // Section toggle
    handleSectionToggle() {
        this.isSectionOpen = !this.isSectionOpen;
    }

    // Enter / exit edit mode
    handleEditClick() { this.isEditing = true; }
    handleSaveAndClose() {
        this.showLoading = true;
        if(this.selectedOpportunityId){
            if(this.selectedRetailerId){
                this.updateCase({
                    [CASE_OPPORTUNITY_FIELD.fieldApiName]: this.selectedOpportunityId,
                    [CASE_RETAILER_FIELD.fieldApiName]: this.selectedRetailerId
                });
            }else{
                this.showLoading = false;
                this.showToast('Error', 'Retailer must be linked to the related Opportunity Products.' || 'Retailer not found', 'error');
            }
        }else{
            this.showLoading = true;
           // alert("save and close called: oppId not available");
           this.updateCase({
                    [CASE_OPPORTUNITY_FIELD.fieldApiName]: this.selectedOpportunityId,
                    [CASE_RETAILER_FIELD.fieldApiName]: this.selectedRetailerId
                });
        }
    }

    // lightning-record-picker handlers (for the simpler HTML version)
    handleOpportunityChange(event) {
        const recordId = event.detail?.recordId;
        this.selectedOpportunityId = recordId || null;
        if (!recordId) {
            this.selectedRetailerId = null;
        } 
    }

    handleRetailerChange(event) {
        const recordId = event.detail?.recordId;
        this.selectedRetailerId = recordId || null;
    }

    // --- Opportunity ---
    handleOppInputChange(event) {
        this.oppSearchKey = event.target.value;
        this.selectedOpportunityId = null;
        this.selectedOpportunityName = '';
        this.selectedRetailerId = null;
        this.selectedRetailerName = '';
        this.retailerSearchKey = '';
        this.retailerSearchResults = [];

        if (!this.oppSearchKey.trim()) {
            this.oppSearchResults = [];
            this.oppDropdownVisible = false;
            return;
        }

        clearTimeout(this._oppSearchTimeout);
        this._oppSearchTimeout = setTimeout(() => this.doOppSearch(), 250);
    }

    doOppSearch() {
        this.oppIsLoading = true;
        this.oppDropdownVisible = true;
        searchOpportunities({ searchString: this.oppSearchKey })
            .then((results) => { this.oppSearchResults = results || []; })
            .catch((err) => {
                this.showToast('Error', err?.body?.message || 'Search failed', 'error');
                this.oppSearchResults = [];
            })
            .finally(() => { this.oppIsLoading = false; });
    }

    handleOppFocus() {
        if (this.oppSearchKey.trim() && this.oppSearchResults.length > 0) {
            this.oppDropdownVisible = true;
        }
    }

    handleOppBlur() {
        setTimeout(() => { this.oppDropdownVisible = false; }, 200);
    }

    handleSelectOpportunity(event) {
        event.preventDefault();
        const id = event.currentTarget.dataset?.id;
        const name = event.currentTarget.dataset?.name;
        if (!id || !name) return;
        this.selectedOpportunityId = id;
        this.selectedOpportunityName = name;
        this.oppSearchKey = name;
        this.oppSearchResults = [];
        this.oppDropdownVisible = false;
    }

    handleClearOpportunity() {
        this.oppSearchKey = '';
        this.selectedOpportunityId = null;
        this.selectedOpportunityName = '';
        this.oppSearchResults = [];
        this.oppDropdownVisible = false;
        this.selectedRetailerId = null;
        this.selectedRetailerName = '';
        this.retailerSearchKey = '';
        this.retailerSearchResults = [];
    }

    // --- Retailer ---
    handleRetailerInputChange(event) {
        this.retailerSearchKey = event.target.value;
        this.selectedRetailerId = null;
        this.selectedRetailerName = '';
        if (!this.selectedOpportunityId) return;

        clearTimeout(this._retailerSearchTimeout);
        const delay = this.retailerSearchKey.length < 1 ? 0 : 300;
        this._retailerSearchTimeout = setTimeout(
            () => this.loadRetailers(this.retailerSearchKey.length < 1 ? '' : this.retailerSearchKey),
            delay
        );
    }

    loadRetailers(searchText) {
        this.retailerIsLoading = true;
        this.retailerDropdownVisible = true;
        getRetailersFromOpportunity({
            opportunityId: this.selectedOpportunityId,
            searchString: searchText || null
        })
            .then((results) => { this.retailerSearchResults = results || []; })
            .catch((err) => {
                this.showToast('Error', err?.body?.message || 'Failed to load retailers', 'error');
                this.retailerSearchResults = [];
            })
            .finally(() => { this.retailerIsLoading = false; });
    }

    handleRetailerFocus() {
        if (this.selectedOpportunityId) this.loadRetailers(this.retailerSearchKey || '');
    }

    handleRetailerBlur() {
        setTimeout(() => { this.retailerDropdownVisible = false; }, 200);
    }

    handleSelectRetailer(event) {
        event.preventDefault();
        const id = event.currentTarget.dataset?.id;
        const name = event.currentTarget.dataset?.name;
        if (!id || !name) return;
        this.selectedRetailerId = id;
        this.selectedRetailerName = name;
        this.retailerSearchKey = name;
        this.retailerSearchResults = [];
        this.retailerDropdownVisible = false;
    }

    handleClearRetailer() {
        this.selectedRetailerId = null;
        this.selectedRetailerName = '';
        this.retailerSearchKey = '';
        this.retailerSearchResults = [];
        this.retailerDropdownVisible = false;
    }

    // --- Save to Case ---
    updateCase(fieldUpdates, onSuccess) {
        if (!this.recordId) {
            this.showToast('Error', 'Record Id is missing.', 'error');
            return;
        }
        const fields = { Id: this.recordId, ...fieldUpdates };
        updateRecord({ fields })
            .then(() => {
                this.showToast('Success', 'Record updated successfully.', 'success');
                this.isEditing = false;
                this.oppDropdownVisible = false;
                this.retailerDropdownVisible = false;
                this.showLoading = false;
                notifyRecordUpdateAvailable([{ recordId: this.recordId }]);
                if (onSuccess) onSuccess();
            })
            .catch((err) => {
                const msg = err?.body?.message || err?.message || 'Update failed';
                this.showToast('Error', msg, 'error');
                this.showLoading = false;
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}