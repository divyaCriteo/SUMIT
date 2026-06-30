import LightningModal from 'lightning/modal';
import { api, track, wire } from 'lwc';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';

export default class RecordCreateModal extends LightningModal {
    @api objectApiName;
    @api fieldList = [];
    @api objectLabel;

    @track recordTypeOptions = [];
    @track selectedRecordTypeId;
    @track disableButton = true;
    value = '';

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
            // eslint-disable-next-line no-console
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
            this.selectedRecordTypeId = this.value;
        }
    }

    handleSuccess(event) {
        this.close({ success: true, recordId: event.detail.id });
    }

    handleCancel() {
        this.close({ success: false });
    }
}