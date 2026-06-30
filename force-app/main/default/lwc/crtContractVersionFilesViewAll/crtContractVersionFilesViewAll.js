import { LightningElement, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import getFilesForContractVersion from '@salesforce/apex/Crt_ContractVersionFilesController.getFilesForContractVersion';
import updateDocumentStatus from '@salesforce/apex/Crt_ContractVersionFilesController.updateDocumentStatus';
import deleteFileLink from '@salesforce/apex/Crt_ContractVersionFilesController.deleteFileLink';
import { getRecord } from 'lightning/uiRecordApi';
import SIGNATURE_DATE from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_Signature_Date__c';
import SIGNATURE_TYPE from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_Signature_Type__c';

export default class CrtContractVersionFilesViewAll extends LightningElement {
    recordId;

    rows;
    error;
    wiredResult;

    isEditOpen = false;
    isMandatoryModal = false;
    modalError;

    editContentVersionId;
    editStatus;

    uploadedContentVersionIds = [];
    showSignatureDate=false;
    signatureDate;
    signatureType;
    oldSignatureDate;

    statusOptions = [
        { label: 'Not Signed', value: 'Not Signed' },
        { label: 'Signed', value: 'Signed' }
    ];

    columns = [
        {
            label: 'Title',
            fieldName: 'fileUrl',
            type: 'url',
            typeAttributes: {
                label: { fieldName: 'title' },
                target: '_blank'
            }
        },
        { label: 'Type', fieldName: 'fileType', type: 'text' },
        { label: 'Last Modified', fieldName: 'lastModifiedDate', type: 'date' },
        { label: 'Owner', fieldName: 'ownerName', type: 'text' },
        { label: 'Document Status', fieldName: 'documentStatus', type: 'text' },
        {
            type: 'action',
            typeAttributes: {
                rowActions: [
                    { label: 'Edit Status', name: 'edit_status' },
                    { label: 'Delete', name: 'delete_file' }
                ]
            }
        }
    ];

    @wire(CurrentPageReference)
    setCurrentPageReference(pageRef) {
        const rid = pageRef?.state?.c__recordId;
        if (rid && rid !== this.recordId) {
            this.recordId = rid;
        }
    }

    @wire(getRecord, {
    recordId: '$recordId',
    fields: [SIGNATURE_DATE,SIGNATURE_TYPE]
    })
    wiredRecord({ error, data }) {
        if (data) {
            this.oldSignatureDate = data.fields.Crt_Signature_Date__c.value;
            this.signatureDate = data.fields.Crt_Signature_Date__c.value;
            this.signatureType = data.fields.Crt_Signature_Type__c.value;
        }
    }

    @wire(getFilesForContractVersion, { contractVersionId: '$recordId' })
    wiredFiles(result) {
        this.wiredResult = result;
        const { data, error } = result;

        if (data) {
            this.rows = (data || []).map(r => ({
                ...r,
                fileUrl: r.contentDocumentId
                    ? `/lightning/r/ContentDocument/${r.contentDocumentId}/view`
                    : null
            }));
            this.error = undefined;
        } else if (error) {
            this.error =
                (error?.body && error.body.message)
                    ? error.body.message
                    : 'Error loading files';
            this.rows = undefined;
        }
    }

    get hasRecordId() {
        return !!this.recordId;
    }

    async handleRefresh() {
        this.error = undefined;
        if (this.wiredResult) {
            await refreshApex(this.wiredResult);
        }
    }

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;

        if (actionName === 'edit_status') {
            this.openModal(row.contentVersionId, row.documentStatus, false);
        }
        if (actionName === 'delete_file') {
             this.handleDelete(row.contentDocumentId);
        }
    }

    async handleDelete(contentDocumentId) {
        try {
            await deleteFileLink({
                contractVersionId: this.recordId,
                contentDocumentId
            });

            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Deleted',
                    message: 'File removed from Contract Version.',
                    variant: 'success'
                })
            );

           await this.handleRefresh();
        } catch (e) {
            const msg =
                e?.body?.message ||
                'Error removing file. Please check permissions and try again.';

            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: msg,
                    variant: 'error'
                })
            );
        }
    }

    handleUploadFinished(event) {
        const uploadedFiles = event.detail.files || [];
        this.uploadedContentVersionIds = uploadedFiles
            .map(f => f.contentVersionId)
            .filter(Boolean);

        if (this.uploadedContentVersionIds.length > 0) {
            const firstId = this.uploadedContentVersionIds.shift();
            this.openModal(firstId, null, true);
        }

        this.handleRefresh();
    }

    openModal(contentVersionId, currentStatus, mandatory) {
        this.modalError = undefined;
        this.editContentVersionId = contentVersionId;
        this.editStatus = currentStatus;
        this.isMandatoryModal = !!mandatory;
        this.isEditOpen = true;
        if(this.signatureType == 'Others (Manual Signature or Via electronic Signature – 3rd Party interface)' && this.editStatus=='Signed'){
            this.showSignatureDate = true;
            this.signatureDate = this.oldSignatureDate;

        }else{
            this.showSignatureDate = false;
        }
    }

    closeModal() {
        if (this.isMandatoryModal) return;

        this.isEditOpen = false;
        this.isMandatoryModal = false;

        this.modalError = undefined;
        this.editContentVersionId = undefined;
        this.editStatus = undefined;
    }

    handleStatusChange(e) {
        this.editStatus = e.detail.value;
        if(this.signatureType=='Others (Manual Signature or Via electronic Signature – 3rd Party interface)' && this.editStatus=='Signed'){
            this.showSignatureDate=true;
            this.signatureDate = this.oldSignatureDate;
        }else{
            this.showSignatureDate=false;
        }
    }

    async saveStatus() {
        this.modalError = undefined;

        const combo = this.template.querySelector('lightning-combobox');
        if (combo && !combo.reportValidity()) {
            return;
        }

        if (this.showSignatureDate) {
            const dateInput = this.template.querySelector('lightning-input');

            if (dateInput && !dateInput.checkValidity()) {
                dateInput.reportValidity();  // shows only Salesforce error
                return;
            }
        }

        try {
            await updateDocumentStatus({
                contentVersionId: this.editContentVersionId,
                newStatus: this.editStatus,
                contractVersionId: this.recordId,
                signatureDate: this.signatureDate,
                showSignatureDate : this.showSignatureDate
            });

            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Saved',
                    message: 'Document Status updated.',
                    variant: 'success'
                })
            );

            this.isEditOpen = false;
            const wasMandatory = this.isMandatoryModal;
            this.isMandatoryModal = false;

            this.modalError = undefined;
            this.editContentVersionId = undefined;
            this.editStatus = undefined;
            this.oldSignatureDate = this.signatureDate;

            await this.handleRefresh();

            if (wasMandatory && this.uploadedContentVersionIds.length > 0) {
                const nextId = this.uploadedContentVersionIds.shift();
                this.openModal(nextId, null, true);
            }
        } catch (e) {
            const msg = (e?.body && e.body.message)
                ? e.body.message
                : 'Error saving document status';
            this.modalError = msg;
        }
    }

     handleSignatureDateChange(event){
        this.signatureDate = event.detail.value;
     }
}