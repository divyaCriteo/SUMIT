import { api, LightningElement, track, wire } from 'lwc';
import retrieveEnvelopeCreationURLForReview from '@salesforce/apex/Crt_ContractSignature_LWCCtrl.retrieveEnvelopeCreationURLForReview';
import hasAttachedFiles from '@salesforce/apex/Crt_ContractSignature_LWCCtrl.hasAttachedFiles';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
const TOAST_ERROR='Error';
const TOAST_MESSAGE='A file must be attached to mark the contract as awaiting signature.';
const TOAST_SIGNATURE_MSG='E-signature URL not available.';

export default class CrtSendToElectronicSignatureModal extends LightningElement {
    @api
    recordId;

    @track
    showButtons = false;

    @track
    showWait = false;

    sendToSignatureReviewURL;

    @wire(retrieveEnvelopeCreationURLForReview, { recordId: '$recordId' })
    wireData({ error, data }) {
        if (data) {
            this.sendToSignatureReviewURL = data;
            this.displayButtons();
        }
        if (error) {
            this.error = JSON.stringify(error);
            this.handleClose();
        }
    }

    async sendForSignature() {
        const filesAttached = await hasAttachedFiles({ recordId: this.recordId });

        if (!filesAttached) {
                
                this.showToast(TOAST_ERROR, TOAST_MESSAGE, TOAST_ERROR);
                this.displayButtons();
                return;
        }

        if (this.sendToSignatureReviewURL) {
            this.displayWait();
            window.location.href = this.sendToSignatureReviewURL;
            this.handleClose();
        } else {
            this.showToast(TOAST_ERROR, TOAST_SIGNATURE_MSG, TOAST_ERROR);
        }
    }

    handleCancel() {
        this.handleClose();
    }

    handleClose() {
        this.dispatchEvent(new CloseActionScreenEvent({ bubbles: true, composed: true }));
    }

    displayButtons() {
        this.showButtons = true;
        this.showWait = false;
    }

    displayWait() {
        this.showButtons = false;
        this.showWait = true;
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }
}