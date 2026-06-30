import { LightningElement, api, track } from 'lwc';
import { FlowAttributeChangeEvent } from 'lightning/flowSupport';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import searchSubscriptions from '@salesforce/apex/Crt_SubscriptionLookupController.searchSubscriptions';

export default class CrtSubscriptionLookup extends LightningElement {

    @api label = 'Subscription';
    // Output to Flow
    @api selectedSubscriptionId;
    @api isRequired = false;
    @track searchKey = '';
    @track results = [];
    @track isLoading = false;

    get hasResults() {
        return this.results && this.results.length > 0;
    }

    // Display label with required asterisk
    get displayLabel() {
        const required = this.isRequired === true || this.isRequired === undefined;
        return required ? `* ${this.label}` : this.label;
    }

    delayTimeout;

    // Show error toast - auto dismisses after a few seconds
    showErrorToast(message) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Error',
                message: message,
                variant: 'error',
                mode: 'dismissable'
            })
        );
    }

    handleSearch(event) {
        window.clearTimeout(this.delayTimeout);
        this.searchKey = event.target.value;

        // Clear selection if user modifies the search after selection
        if (this.selectedSubscriptionId) {
            this.selectedSubscriptionId = null;
            this.dispatchEvent(new FlowAttributeChangeEvent('selectedSubscriptionId', null));
        }

        if (this.searchKey.length < 2) {
            this.results = [];
            return;
        }

        this.delayTimeout = setTimeout(() => {
            this.isLoading = true;

            searchSubscriptions({ searchKey: this.searchKey })
                .then(data => {
                    this.results = data;
                })
                .catch(error => {
                    console.error('Lookup error:', error);
                    this.results = [];
                })
                .finally(() => {
                    this.isLoading = false;
                });

        }, 300);
    }

    handleSelect(event) {
        const selectedId = event.currentTarget.dataset.id;
        const selectedName = event.currentTarget.dataset.name;
        const selectedSubAccountId = event.currentTarget.dataset.accountid;
        if (selectedSubAccountId === undefined ||  selectedSubAccountId === null || selectedSubAccountId === '') {
            this.showErrorToast(
                'The selected subscription doesn’t have an AL1 / Operations Account. Please correct the subscription before proceeding.'
            );
            return; // STOP — do not update Flow
        }

        // Update selection first
        this.selectedSubscriptionId = selectedId;
        this.searchKey = selectedName;
        this.results = [];

        // Notify Flow of the selection
        this.dispatchEvent(new FlowAttributeChangeEvent('selectedSubscriptionId', this.selectedSubscriptionId));
    }

    // Flow validation method - called when user clicks Next/Finish
    @api 
    validate() {
        const isEmpty =
            this.selectedSubscriptionId === undefined ||
            this.selectedSubscriptionId === null ||
            this.selectedSubscriptionId === '';

        // Treat undefined isRequired as TRUE when used in Flow
        const required =
            this.isRequired === true || this.isRequired === undefined;

        if (required && isEmpty) {
            this.showErrorToast('Subscription is required');
            return {
                isValid: false,
                errorMessage: ' '
            };
        }

        return { isValid: true };
    }
}