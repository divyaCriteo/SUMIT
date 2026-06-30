import { LightningElement, api, wire } from 'lwc';
import getFilesForContractVersion from '@salesforce/apex/Crt_ContractVersionFilesController.getFilesForContractVersion';
import updateDocumentStatus from '@salesforce/apex/Crt_ContractVersionFilesController.updateDocumentStatus';
import deleteFileLink from '@salesforce/apex/Crt_ContractVersionFilesController.deleteFileLink';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

// Refresh the whole Lightning Record Page + LDS cache
import { notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
import { RefreshEvent } from 'lightning/refresh';
import { getRecord } from 'lightning/uiRecordApi';
import SIGNATURE_DATE from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_Signature_Date__c';
import SIGNATURE_TYPE from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_Signature_Type__c';



export default class ContractVersionFiles extends NavigationMixin(LightningElement) {
    @api recordId;

    rows;
    visibleRows = [];
    totalCount = 0;
    _showViewAll = false;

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

    isUploading = false;
    isSaving = false;

    // ---- Auto refresh triggers (focus/visibility + short polling) ----
    _boundOnFocus;
    _shortPollId;
    _shortPollStopId;

    statusOptions = [
        { label: 'Not Signed', value: 'Not Signed' },
        { label: 'Signed', value: 'Signed' }
    ];

    columns = [
        {
            label: 'Title',
            type: 'button',
            typeAttributes: {
                label: { fieldName: 'title' },
                name: 'open_file',
                variant: 'base'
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

    // ---------- Lifecycle ----------
    connectedCallback() {
        // Refresh when user returns to the tab / window (covers external actions like Generate PDF)
        this._boundOnFocus = this.onWindowFocus.bind(this);
        window.addEventListener('focus', this._boundOnFocus);
        document.addEventListener('visibilitychange', this._boundOnFocus);
    }

    disconnectedCallback() {
        window.removeEventListener('focus', this._boundOnFocus);
        document.removeEventListener('visibilitychange', this._boundOnFocus);
        this.stopShortPolling();
    }

    async onWindowFocus() {
        if (document.visibilityState && document.visibilityState !== 'visible') return;

        // Refresh both the table + the record page (dynamic actions etc.)
        await this.refreshAndRebuild();
        await this.refreshRecordPage();
    }
    

    // ---------- Wire ----------
    @wire(getFilesForContractVersion, { contractVersionId: '$recordId' })
    wiredFiles(result) {
        this.wiredResult = result;
        const { data, error } = result;

        if (data) {
            this.applyData(data);
            this.error = undefined;
        } else if (error) {
            this.error = (error.body && error.body.message) ? error.body.message : 'Error loading files';
            this.rows = undefined;
            this.visibleRows = [];
            this.totalCount = 0;
            this._showViewAll = false;
        }
    }

    // ---------- Helpers ----------
    applyData(data) {
        const safe = Array.isArray(data) ? data : [];
        this.totalCount = safe.length;

        this.rows = safe.map(row => ({
            ...row,
            titleUrl: `/lightning/r/ContentDocument/${row.contentDocumentId}/view`
        }));

        this.visibleRows = this.rows.slice(0, 5);
        this._showViewAll = this.totalCount > 5;
    }

    async refreshAndRebuild() {
        this.error = undefined;
        if (!this.wiredResult) return;

        await refreshApex(this.wiredResult);

        const data = this.wiredResult?.data || [];
        this.applyData(data);
    }

    async refreshRecordPage() {
        if (!this.recordId) return;
        try {
            // Refresh standard components / LDS cached record data
            await notifyRecordUpdateAvailable([{ recordId: this.recordId }]);
        } catch (e) {
            // swallow - not critical
        }

        // Refresh the Lightning record page (dynamic actions/visibility)
        this.dispatchEvent(new RefreshEvent());
    }

    // Short polling: useful after actions where backend may update asynchronously
    startShortPolling(ms = 30000, intervalMs = 3000) {
        this.stopShortPolling();

        this._shortPollId = window.setInterval(() => {
            this.refreshAndRebuild();
            this.refreshRecordPage();
        }, intervalMs);

        this._shortPollStopId = window.setTimeout(() => {
            this.stopShortPolling();
        }, ms);
    }

    stopShortPolling() {
        if (this._shortPollId) {
            window.clearInterval(this._shortPollId);
            this._shortPollId = null;
        }
        if (this._shortPollStopId) {
            window.clearTimeout(this._shortPollStopId);
            this._shortPollStopId = null;
        }
    }

    // ---------- UI getters ----------
    get countLabel() {
        return this.totalCount > 5 ? '5+' : String(this.totalCount);
    }

    get showViewAll() {
        return this._showViewAll;
    }

    // ---------- Actions ----------
    async handleRefresh() {
        await this.refreshAndRebuild();
        await this.refreshRecordPage();
    }

    viewAll() {
        this[NavigationMixin.Navigate]({
            type: 'standard__navItemPage',
            attributes: { apiName: 'CRT_Contract_Version_Files_View_All' },
            state: { c__recordId: this.recordId }
        });
    }

    async handleRowAction(event) {
        const actionName = event.detail.action?.name || event.detail.name;
        const row = event.detail.row;

        if (actionName === 'edit_status') {
            this.openModal(row.contentVersionId, row.documentStatus, false);
            return;
        }

        if (actionName === 'open_file') {
            this[NavigationMixin.Navigate]({
                type: 'standard__namedPage',
                attributes: { pageName: 'filePreview' },
                state: {
                    recordIds: row.contentDocumentId,
                    selectedRecordId: row.contentDocumentId
                }
            });
            return;
        }

        if (actionName === 'delete_file') {
            await this.handleDelete(row.contentDocumentId);
            return;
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

            await this.refreshAndRebuild();
            await this.refreshRecordPage();

            // covers async backend updates (triggers/flows)
            this.startShortPolling();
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

    handleUploadStart() {
        this.isUploading = true;
    }

    async handleUploadFinished(event) {
        this.isUploading = false;

        const uploadedFiles = event.detail.files || [];
        this.uploadedContentVersionIds = uploadedFiles
            .map(f => f.contentVersionId)
            .filter(Boolean);

        if (this.uploadedContentVersionIds.length > 0) {
            const firstId = this.uploadedContentVersionIds.shift();
            this.openModal(firstId, null, true);
        }

        await this.refreshAndRebuild();
        await this.refreshRecordPage();

        // covers delayed link creation / backend updates
        this.startShortPolling();
    }

    openModal(contentVersionId, currentStatus, mandatory) {
        this.modalError = undefined;
        this.editContentVersionId = contentVersionId;
        this.editStatus = currentStatus;
        this.isMandatoryModal = !!mandatory;
        this.isEditOpen = true;
        if(this.signatureType == 'Others (Manual Signature or Via electronic Signature – 3rd Party interface)' && this.editStatus=='Signed'){
            this.showSignatureDate=true;
            this.signatureDate = this.oldSignatureDate;
        }else{
            this.showSignatureDate=false;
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
        this.isSaving = true;

        if (!this.editStatus) {
            this.isSaving = false;
            this.modalError = 'Status is required.';
            return;
        }
        if (this.showSignatureDate) {
            const dateInput = this.template.querySelector('lightning-input');

            if (dateInput && !dateInput.checkValidity()) {
                dateInput.reportValidity();  // shows only Salesforce error
                this.isSaving = false;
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

            await this.refreshAndRebuild();
            await this.refreshRecordPage();


            // covers async recalculation of button/flags
            this.startShortPolling();  

            if (wasMandatory && this.uploadedContentVersionIds.length > 0) {
                const nextId = this.uploadedContentVersionIds.shift();
                this.openModal(nextId, null, true);
            }
        } catch (e) {
            let msg = 'Error saving status';

            if (e?.body) {
                if (e.body.message) {
                    msg = e.body.message;
                } else if (e.body.pageErrors && e.body.pageErrors.length) {
                    msg = e.body.pageErrors[0].message;
                } else if (e.body.fieldErrors) {
                    const fieldError = Object.values(e.body.fieldErrors)[0];
                    if (fieldError && fieldError.length) {
                        msg = fieldError[0].message;
                    }
                }
            }

            this.modalError = msg;
        } finally {
            this.isSaving = false;
        }
    }

     handleSignatureDateChange(event){
        this.signatureDate = event.detail.value;
     }
}