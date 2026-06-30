// lwc for integration request widget SF1-28570
import { LightningElement, api, wire, track } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getIntegrationRequestDetails from '@salesforce/apex/CrtIntegrationRequestWidgetController.getIntegrationRequestDetails';

export default class CrtIntegrationRequestWidget extends LightningElement {
    @api recordId;
    @api message = 'Integration request missing';
    @api buttonLabel = 'Complete';

    @track _details   = null;
    @track _isLoading = true;
    @track _error     = null;
    @track _showModal = false;
    @track wiredResult;

    // ─── Wire ────────────────────────────────────────────────────────────────

    @wire(getIntegrationRequestDetails, { contractVersionId: '$recordId' })
    wiredDetails(result) {
        this.wiredResult = result;
        const { data, error } = result;

        this._isLoading = false;

        if (data) {
            this._details = data;
            this._error = null;
        } else if (error) {
            this._error = error;
            this._details = null;
        }
    }


    // ─── Computed getters ────────────────────────────────────────────────────

    /**
     * Crt_Integration_Request_Information__c is a rich-text field.
     * Strip HTML tags before checking for meaningful content.
     */
    get hasIntegrationInfo() {
        const val = this._details && this._details.integrationRequestInfo;
        if (!val) return false;
        return val.replace(/<[^>]*>/g, '').trim().length > 0;
    }

    get hasTechnicalTeam() {
        return !!(this._details && this._details.technicalOperationTeam);
    }

    /** Green: both fields are filled */
    get isGreen() {
        return this.hasIntegrationInfo && this.hasTechnicalTeam;
    }

    /** Red: data loaded but at least one field is missing */
    get isRed() {
        return !this._isLoading && this._details !== null && !this.isGreen;
    }

    get showComplete() {
        return this.isRed;
    }

    get iconBoxClass() {
        return this.isGreen ? 'icon-box icon-box-green' : 'icon-box icon-box-red';
    }

    get iconSymbol() {
        return this.isGreen ? '✓' : '✕';
    }

    get displayMessage() {
        return this.isGreen ? 'Integration request complete' : this.message;
    }

    get orderId() {
        return this._details && this._details.orderId;
    }

    // ─── Event handlers ──────────────────────────────────────────────────────

    /** Open the Integration Request Information modal */
    handleClick() {
        this._showModal = true;
    }

    /** Close button or backdrop click */
    handleModalClose() {
        this._showModal = false;
    }

    /** Prevent backdrop click from bubbling through the modal container */
    handleStopPropagation(event) {
        event.stopPropagation();
    }
    handleRefresh() {
        console.log('Refresh event received in parent component');
        refreshApex(this.wiredResult);
    }

}