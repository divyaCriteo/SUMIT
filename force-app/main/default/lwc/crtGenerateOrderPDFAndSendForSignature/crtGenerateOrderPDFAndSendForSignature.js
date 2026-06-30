import { api, LightningElement, track, wire } from 'lwc';
import retrieveEnvelopeCreationURLForReview from '@salesforce/apex/Crt_OrderSignature_LWCCtrl.retrieveEnvelopeCreationURLForReview';
import generateAndNotifyUI from '@salesforce/apex/Crt_OrderSignature_LWCCtrl.generateAndNotifyUI';
import salesforceCurrentUserId from '@salesforce/user/Id';
import { CloseActionScreenEvent } from 'lightning/actions';
import { subscribe, unsubscribe } from 'lightning/empApi';

export default class CrtGenerateOrderPDFAndSendForSignature extends LightningElement  {
    @api
    recordId;

    @track
    showButtons = false;

    @track
    showWait = false;

    sendToSignatureReviewURL;

    @track
    additionnalWaitText;


    @track
    afterGenerateText;

    NOTIFICTION_PLATFORM_EVENT_PATH = "/event/Crt_Document_And_Signature_Notification__e";

    @wire(retrieveEnvelopeCreationURLForReview, { recordId: '$recordId' })
    wireData({ error, data }) {
        if (data) {
            this.sendToSignatureReviewURL = data;
        }
        if (error) {
            this.error = JSON.stringify(error);
            console.error('error', error);
        }
    }

    async generateReviewSend() {
        try {
            this.displayWait();
            await generateAndNotifyUI({ recordId: this.recordId });
            this.subscription = await subscribe(
                this.NOTIFICTION_PLATFORM_EVENT_PATH,
                -1,
                (event) => this.onPdfGenerated(event)
            );
        } catch (error) {
            console.error('error', error);
        }
    }


    async onPdfGenerated(event) {
        const platformEvent = event.data.payload;
        const userId = platformEvent.Crt_User_Id__c;
        const recordIdFromPlatformEvent = platformEvent.Crt_Related_Object_Record_Id__c;
        if (salesforceCurrentUserId !== userId || this.recordId !== recordIdFromPlatformEvent) {
            // Not same user or same record ? do nothing
            //console.log('Received a platform event for another record ' + recordIdFromPlatformEvent + ' or user ' + userId);
            return;
        }
        this.cancelPlatformEventListening();
        this.handleClose();
        window.location.href = this.sendToSignatureReviewURL;
    }


    handleCancel() {
        this.handleClose();
    }

    handleClose() {
        this.dispatchEvent(new CloseActionScreenEvent({ bubbles: true, composed: true }));
    }
	
	cancelPlatformEventListening() {
        // Unsubscribe from EMP API
        unsubscribe(this.subscription);
    }

    disconnectedCallback() {
        this.cancelPlatformEventListening();
    }

    connectedCallback() {
        this.displayButtons();
    }

    displayButtons() {
        this.showButtons = true;
        this.showWait = false;
    }

    displayWait() {
        this.showButtons = false;
        this.showWait = true;
    }

}