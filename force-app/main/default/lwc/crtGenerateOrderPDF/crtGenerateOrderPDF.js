import { LightningElement,api, track,wire } from 'lwc';
import generateAndNotifyUI from '@salesforce/apex/Crt_OrderSignature_LWCCtrl.generateAndNotifyUI';
import { getRecord } from 'lightning/uiRecordApi';
import ORDER_REFERENCE_FIELD from '@salesforce/schema/Order.Crt_TECH_Reference_Number__c';
import salesforceCurrentUserId from '@salesforce/user/Id';
import { CloseActionScreenEvent } from 'lightning/actions';
import { subscribe, unsubscribe } from 'lightning/empApi';
import LightningModal from 'lightning/modal';
import { NavigationMixin } from 'lightning/navigation';
import GENERATE_PDF_MSG from '@salesforce/label/c.Crt_PdfGenerationMsg';

export default class CrtGenerateOrderPDF extends NavigationMixin(LightningModal) {
    @api recordId;
    @track showButtons = false;
    @track isLoading = false;
    @track errorMessage = '';
    @track generatePDFMsg = GENERATE_PDF_MSG;
    @track orderReference;

    NOTIFICTION_PLATFORM_EVENT_PATH = "/event/Crt_Document_And_Signature_Notification__e";

    // Wire order record to get order reference 
    @wire(getRecord, { recordId: '$recordId', fields: [ORDER_REFERENCE_FIELD] })
    wiredUser({ error, data }) {
        if (data) {
            if(data.fields.Crt_TECH_Reference_Number__c.value){
               const orderRefVal = data.fields.Crt_TECH_Reference_Number__c.value
               this.orderReference = this.withoutDashReferenceNumber(orderRefVal);
            }

        } else if (error) {
            this.errorMessages = 'Error while fetching Order reference';
        }
    }
    
    //remove - from reference number
    withoutDashReferenceNumber(orderRefValue) {
        const splitedValue = orderRefValue.split('-');
        if (splitedValue.length > 2) {
            // 2 or more dashes → slice after 2nd
            return splitedValue.slice(2).join('-');
        } else if (splitedValue.length === 2) {
            // 1 dash → after 1st
            return splitedValue[1];
        }// no dash → return original
        return splitedValue;
   }

    async generatePDF() {
        try {
        this.displaySpinner();
        await generateAndNotifyUI({ recordId: this.recordId, orderReference: this.orderReference });
        this.subscription = await subscribe(
            this.NOTIFICTION_PLATFORM_EVENT_PATH,
                -1,
                (event) => this.onPdfGenerated(event)
            );
        } catch (error) {
            this.errorMessage ='Error while generating PDF - '+ error.body.message;
            console.error('Error While generating PDF', error);
            this.displayButtons();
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
                objectApiName: 'Order',
                actionName: 'view'
            }
        }, true);
    }


    handleCancel() {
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
        this.isLoading = false;
    }

    displaySpinner() {
        this.showButtons = false;
        this.isLoading = true;
    }
}