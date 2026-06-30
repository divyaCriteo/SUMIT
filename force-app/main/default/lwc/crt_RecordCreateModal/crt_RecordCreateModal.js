import LightningModal from 'lightning/modal';
import { api, track, wire } from 'lwc';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import COUNTRY_OPTIONS from '@salesforce/i18n/country';

export default class Crt_RecordCreateModal extends LightningModal {
    countryOptions = COUNTRY_OPTIONS;

    @api objectApiName;

    @api fieldList = [
        { fieldName: 'Salutation', required: true },
        { fieldName: 'LastName', required: true },
        { fieldName: 'FirstName', required: true },
        { fieldName: 'Email', required: true },
        { fieldName: 'Phone', required: false },
        { fieldName: 'Title', required: true },
        { fieldName: 'Crt_Notes__c', required: false },
        { fieldName: 'AccountId', required: true },
        { fieldName: 'Crt_Main_language__c', required: false },
        { fieldName: 'Crt_Seniority_Level__c', required: true }
    ];

    @api objectLabel;

    @track recordTypeOptions = [];
    @track selectedRecordTypeId;
    @track disableButton = true;
    value = '';
    @track isLoading = false;

    handleLoad() {
        this.isLoading = false;
    }

    @wire(getObjectInfo, { objectApiName: '$objectApiName' })
    wiredObjectInfo({ error, data }) {
        if (data) {
            const rtInfos = data.recordTypeInfos;
            const options = [];
            let defaultRecordTypeId;

            for (const rtId in rtInfos) {
                if (rtInfos.hasOwnProperty(rtId)) {
                    const rtInfo = rtInfos[rtId];
                    if (!rtInfo.master && rtInfo.available) {
                        options.push({ label: rtInfo.name, value: rtInfo.recordTypeId });
                    } else {
                        defaultRecordTypeId = rtInfo.recordTypeId;
                    }
                }
            }

            this.recordTypeOptions = options;

            if (options.length === 0 && defaultRecordTypeId) {
                this.selectedRecordTypeId = defaultRecordTypeId;
            }

            if (options.length === 1) {
                this.selectedRecordTypeId = options[0].value;
            }
        } else if (error) {
            console.error('Error retrieving object info:', error);
        }
    }

    get headerLabel() {
        return `New ${this.objectLabel} Record`;
    }

    handleRecordTypeChange(event) {
        this.value = event.detail.value;
        this.disableButton = false;
    }

    handleNextClick() {
        if (this.value) {
            this.isLoading = true;
            this.selectedRecordTypeId = this.value;
        }
    }

    handleSuccess(event) {
        this.isLoading = false;
        this.close({ success: true, recordId: event.detail.id, firstName: event.detail.fields.FirstName.value, lastName: event.detail.fields.LastName.value });
    }

    handleError(event) {
        this.isLoading = false;
        const error = event.detail;
        console.error('Save error', error);
    }

    handleCancel() {
        this.close({ success: false });
    }

    handleSubmit(event) {
        event.preventDefault();
        this.isLoading = true;

        const fields = event.detail.fields;
        this.template
            .querySelector('lightning-record-edit-form')
            .submit(fields);
    }
}