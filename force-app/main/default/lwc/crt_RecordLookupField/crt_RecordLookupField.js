import { LightningElement, api, track, wire } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';
import lookupFieldQuery from '@salesforce/apex/Crt_Helper_FieldUtils.lookupFieldQuery';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import Crt_RecordCreateModal from 'c/crt_RecordCreateModal';

export default class Crt_RecordLookupField extends OmniscriptBaseMixin(LightningElement) {

    // Inputs from OmniScript
    @api objectApiName;
    @api searchField;
    @api fields = [];
    @api label;
    @api allowNew = false;
    @api initialValue;
    @api newRecordFields = [];
    @api filterField;
    @api filterValue;


    @track searchKey = '';
    @track results = [];
    @track showDropdown = false;
    @track showSelection = true;
    @track showModal = false;
    @track showSuccess = false;
    @track errorMessage = '';
    @track displayValue;

    fieldList = [];    
    
    @wire(getObjectInfo, { objectApiName: '$objectApiName' })
        objectInfo;
    
    get objectLabel() {
        return this.objectInfo?.data?.label ?? '';
    }

    get showNewButton() {
        return this.allowNew === true || this.allowNew === 'true';
    }

    connectedCallback() {
        this.searchKey = this.initialValue || '';
        this.initialValue = this.initialValue || this.label;

        if (Array.isArray(this.fields)) {
            this.fieldList = this.fields.map(f => f.trim());
        } else if (typeof this.fields === 'string') {
            this.fieldList = this.fields.split(',').map(f => f.trim());
        } else {
            this.fieldList = [];
    }
    }

    handleSearch(event) {
        this.searchKey = event.target.value;

        if (!this.searchKey || this.searchKey.trim() === '') {
            this.showDropdown = false;
            this.dispatchEvent(new CustomEvent('clearitem'));
            return;
        }

        if (this.searchKey.length < 3) {
            this.showDropdown = false;
            return;
        }

        lookupFieldQuery({
            objectApiName: this.objectApiName,
            searchField: this.searchField,
            searchKey: this.searchKey,
            fields: this.fieldList,
            filterField: this.filterField,
            filterValue: String(this.filterValue) || null
        })
            .then(data => {
                this.results = data.map(record => ({
                    ...record,
                    displayValue: record?.[this.searchField] ?? ''
                }));
                this.showDropdown = true;
            })
        .catch(error => {
            this.errorMessage = error?.body?.message || error?.message || JSON.stringify(error);
            });
    }

    selectItem(event) {
        const recordId = event.currentTarget.dataset.id;
        const record = this.results.find(r => r.Id === recordId);
        if (!record) {
            this.errorMessage = 'Selected record not found in results.';
            return;
        }

        this.searchKey = record[this.searchField];
        this.showDropdown = false;

        this.omniUpdateDataJson(record);

        this.dispatchEvent(new CustomEvent('selectitem', {
            detail: record
        }));
    }

    async openNew() {
        if (this.showNewButton) {
            this.showDropdown = false;
            this.showSelection = false;

            const result = await Crt_RecordCreateModal.open({
                size: 'full',
                objectApiName: this.objectApiName,
                fieldList: this.newRecordFields,
                objectLabel: this.objectLabel
            });

            if (result?.success && result?.recordId) {
                console.log('New record created with Id in lookup: ' + result.recordId + ' and firstName: ' + JSON.stringify(result.firstName) + ' lastName: ' + JSON.stringify(result.lastName));
                const node = { Id: result.recordId, FirstName: result.firstName, LastName: result.lastName };
                this.searchKey = result.firstName + ' ' + result.lastName;
                this.omniUpdateDataJson(node);
                this.dispatchEvent(new CustomEvent('selectitem', { detail: node }));
                this.showSuccess = true;
            }

            this.showSelection = true;
        }
    }
}