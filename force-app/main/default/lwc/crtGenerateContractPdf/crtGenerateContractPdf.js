import { api, track } from 'lwc';

import generateAndNotifyUI from '@salesforce/apex/Crt_ContractSignature_LWCCtrl.generateAndNotifyUI';
import salesforceCurrentUserId from '@salesforce/user/Id';
import { CloseActionScreenEvent } from 'lightning/actions';
import { subscribe, unsubscribe } from 'lightning/empApi';
import LightningModal from 'lightning/modal';

import { NavigationMixin } from 'lightning/navigation';


export default class CrtGenerateContractPdf extends NavigationMixin(LightningModal) {
    @api
    recordId;

    @track
    showButtons = false;

    @track
    showWait = false;

    @track errorMessage = '';


    NOTIFICTION_PLATFORM_EVENT_PATH = "/event/Crt_Document_And_Signature_Notification__e";


    async generatePDF() {
        try {
        this.displayWait();
        await generateAndNotifyUI({ recordId: this.recordId });
        this.subscription = await subscribe(
            this.NOTIFICTION_PLATFORM_EVENT_PATH,
                -1,
                (event) => this.onPdfGenerated(event)
            );
        } catch (error) {
            this.errorMessage = error.body.message;
            console.error('Error generating PDF', error);
        }
    }

    async onPdfGenerated(event) {
        const platformEvent = event.data.payload;
        const userId = platformEvent.Crt_User_Id__c;
        const recordIdFromPlatformEvent = platformEvent.Crt_Related_Object_Record_Id__c;
        if (salesforceCurrentUserId !== userId || this.recordId !== recordIdFromPlatformEvent) {
            // Not same user or same record ? do nothing
            return;
        }
        this.cancelPlatformEventListening();
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.recordId,
                objectApiName: 'vlocity_cmt__ContractVersion__c',
                actionName: 'view'
            }
        }, true);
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