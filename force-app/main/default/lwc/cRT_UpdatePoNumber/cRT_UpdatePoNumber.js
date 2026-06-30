import { LightningElement, api, track, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';

// Apex methods
import updatePONumber from '@salesforce/apex/CRT_UpdatePoNumberController.updatePONumber';
import createDownstreamRequestApex from '@salesforce/apex/CRT_UpdatePoNumberController.createDownstreamRequest';

// Order fields
import ID_FIELD from '@salesforce/schema/Order.Id';
import PO_FIELD from '@salesforce/schema/Order.Crt_PO_Number__c';
import CONTRACT_FIELD from '@salesforce/schema/Order.ContractId';
import SUB_FIELD from '@salesforce/schema/Order.Crt_Subscription__c';
import PLATFORM_FIELD from '@salesforce/schema/Order.Crt_ClientPlatformAccount__r.Crt_Platform__c';

import INTEGRATION_STATUS from '@salesforce/schema/Order.Crt_Integration_Status__c';
import SA_STATUS from '@salesforce/schema/Order.Crt_SA_Integration_Status__c';
import SUB_STATUS from '@salesforce/schema/Order.Crt_Sub_Integration_Status__c';
import STATUS_FIELD from '@salesforce/schema/Order.Status';

const FIELDS = [
    ID_FIELD,
    PO_FIELD,
    CONTRACT_FIELD,
    SUB_FIELD,
    PLATFORM_FIELD,
    INTEGRATION_STATUS,
    SA_STATUS,
    SUB_STATUS,
    STATUS_FIELD
];

export default class CRT_UpdatePoNumber extends LightningElement {

    @api recordId;
    @track poNumber;

    originalPO;

    message = '';
    messageClass = '';

    wiredOrderResult;

    contractId;
    subscriptionId;
    platform;

    integrationStatus;
    saStatus;
    subStatus;
    orderStatus;

    messageTimer;

    // Fetch Order record
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredOrder(result) {

        this.wiredOrderResult = result;

        if (result.data) {

            const data = result.data.fields;

            this.poNumber = data.Crt_PO_Number__c.value;
            this.originalPO = data.Crt_PO_Number__c.value;

            this.contractId = data.ContractId.value;
            this.subscriptionId = data.Crt_Subscription__c.value;

            if (data.Crt_ClientPlatformAccount__r.value) {

                this.platform =
                    data.Crt_ClientPlatformAccount__r.value.fields.Crt_Platform__c.value;
            }

            this.integrationStatus = data.Crt_Integration_Status__c.value;
            this.saStatus = data.Crt_SA_Integration_Status__c.value;
            this.subStatus = data.Crt_Sub_Integration_Status__c.value;
            this.orderStatus = data.Status.value;

        } else if (result.error) {
            console.error(result.error);
        }
    }

    handleChange(event) {
        this.poNumber = event.target.value;
        this.message = '';
    }

    handleAction(event) {

        const action = event.target.dataset.action;

        let poValue;

        if (action === 'remove') {

            if (!this.poNumber) {

                this.message = 'Modify the PO Number to proceed';
                this.messageClass = 'errorText';
                this.hideMessageAfterDelay();
                return;
            }

            poValue = null;
        }

        if (action === 'send') {

            if (this.poNumber === this.originalPO) {

                this.message = 'Modify the PO Number to proceed';
                this.messageClass = 'errorText';
                this.hideMessageAfterDelay();
                return;
            }

            poValue = this.poNumber;
        }

        updatePONumber({
            orderId: this.recordId,
            poNumber: poValue
        })
        .then(async () => {

            this.message = 'PO Number updated successfully!';
            this.messageClass = 'successText';
            this.hideMessageAfterDelay();

            await refreshApex(this.wiredOrderResult);

            if (this.shouldCreateDownstreamRequest()) {
                this.createDownstreamRequest();
            }

        })
        .catch(error => {

            let errMsg = 'Unknown error';

            if (error.body && error.body.message) {
                errMsg = error.body.message;
            }

            this.message = 'Error while updating PO Number: ' + errMsg;
            this.messageClass = 'errorText';
            this.hideMessageAfterDelay();
        });
    }

    // Replicates SOQL WHERE condition
    shouldCreateDownstreamRequest() {

        return (
            (this.integrationStatus === 'New' ||
             this.integrationStatus === 'Active') &&
            this.saStatus === 'Active' &&
            this.subStatus === 'Active' &&
            this.orderStatus === 'Completed'
        );
    }

    // Create Downstream Request
    createDownstreamRequest() {

        createDownstreamRequestApex({
            contractId: this.contractId,
            orderId: this.recordId,
            subscriptionId: this.subscriptionId,
            platform: this.platform
        })
        .then(() => {
            console.log('Downstream Request created');
        })
        .catch(error => {

            console.error('Downstream Request creation failed', error);

            let errMsg = 'Unknown error';

            if (error.body && error.body.message) {
                errMsg = error.body.message;
            }

            this.message = 'PO updated but Downstream Request failed: ' + errMsg;
            this.messageClass = 'errorText';
            this.hideMessageAfterDelay();
        });
    }

    hideMessageAfterDelay() {

        clearTimeout(this.messageTimer);

        this.messageTimer = setTimeout(() => {
            this.message = '';
            this.messageClass = '';
        }, 5000);
    }
}