import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord } from 'lightning/uiRecordApi';

const FIELDS = [
    'Crt_Purchase_Order__c.Crt_POLevel__c'
];

export default class CrtPurchaseOrderEditRecord extends LightningElement {
    @api recordId;
    objectApiName = 'Crt_Purchase_Order__c';
    isLoading = true;
    errorMessage = '';
    poLevel;
   
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredRecord({ data, error }) {
        if (data) {
            this.poLevel = data.fields.Crt_POLevel__c?.value;
         } else if (error) {
            console.error('Error loading record:', JSON.stringify(error));
            this.errorMessage =
                error.body?.message ||
                error.message ||
                'Error loading record.';
        }
    }

    get isCampaign() {
        return this.poLevel === 'Campaign';
    }

    handleLoad() {
        this.isLoading = false;
    }

    handleSubmit(event) {
        event.preventDefault();

        this.isLoading = true;
        this.errorMessage = '';

        const fields = event.detail.fields;
        
        // Date validation
        if (fields.Crt_StartDate__c && fields.Crt_EndDate__c) {
            const startDate = new Date(fields.Crt_StartDate__c);
            const endDate = new Date(fields.Crt_EndDate__c);

            if (endDate < startDate) {
                this.errorMessage = 'End Date cannot be before Start Date.';
                this.isLoading = false;
                return;
            }
        }

        const form = this.template.querySelector('lightning-record-edit-form');

        if (form) {
            form.submit(fields);
        } else {
            this.errorMessage = 'Unable to submit the form.';
            this.isLoading = false;
        }
    }

    handleSuccess() {
        this.isLoading = false;
        this.errorMessage = '';

        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'Purchase Order updated successfully.',
                variant: 'success'
            })
        );

        this.dispatchEvent(new CustomEvent('success'));
    }

    handleError(event) {
        this.isLoading = false;
        this.errorMessage = event.detail?.detail || event.detail?.message || 'An error occurred while updating the record.';
        console.error('Error updating record:',JSON.stringify(event.detail) );
    }

    handleCancel() {
        this.dispatchEvent(new CustomEvent('cancel'));
    }
}