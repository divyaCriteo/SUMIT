import { LightningElement, track, wire, api } from 'lwc';
import { NavigationMixin,CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getPurchaseOrderDetails from '@salesforce/apex/Crt_PurchaseOrderList_Controller.getPurchaseOrderDetails';
import deletePurchaseOrder from '@salesforce/apex/Crt_PurchaseOrderList_Controller.deletePurchaseOrder';
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import JOBFUNCTION_FIELD from '@salesforce/schema/User.Crt_Job_Function__c'

const FIELDS = [JOBFUNCTION_FIELD];
const ALLOWEDJOBFUNCTIONS = [
        'CAA/VMD',
        'Data Governance', 
        'System Administration', 
        'Advanced Business Admin'
    ];
export default class CrtPurchaseOrderRelatedList extends NavigationMixin(LightningElement) {

    @api recordId;
    @track poList = [];
    @track filteredPoList = [];
    @track selectedIds = [];
    @track selectedPoId;
    @track error;
    userJobFunction;
    @track showEditModal = false;

    wiredResult;
    isCompanyPayerOnly = false;;
    isViewAll = false;
    totalFilteredCount = 0;

    //get user job function to display buttons based on that
    @wire(getRecord, { recordId: USER_ID, fields: FIELDS })
    wiredUser({ data, error }) {
        if (data) {
            this.userJobFunction = data.fields.Crt_Job_Function__c?.value;
        } else if (error) {
            console.error('Error fetching user job function', error);
        }
    }

    get hasEditAccess() {
        return this.userJobFunction && ALLOWEDJOBFUNCTIONS.includes(this.userJobFunction);
    }

    // Read URL Parameters for view all and back
    @wire(CurrentPageReference)
    setPageRef(pageRef) {
        if (!pageRef) return;

        const state = pageRef.state;

        this.recordId = state?.c__recordId || this.recordId;

        this.isViewAll = state?.c__viewAll === 'true';

        // restore toggle only if present
        if (state?.c__companyPayerOnly !== undefined) {
            this.isCompanyPayerOnly =
                state.c__companyPayerOnly === 'true';
        }

        if (this.poList?.length > 0) {
            this.applyFilter();
        }
    }
    

    // Get Purchase Orders
    @wire(getPurchaseOrderDetails, { recordId: '$recordId' })
    wiredPOs(result) {
        this.wiredResult = result;
        const { data, error } = result;

        if (data) {
            this.poList = data.map(item => {
                return {
                    Id: item.Id,
                    poName: item.Name,
                    poUrl: '/' + item.Id,
                    poNumber: item.Crt_PONumber__c,
                    accountId: item.Crt_AccountId__c,
                    accountName: item.Crt_AccountId__r?.Name,
                    accountUrl: item.Crt_AccountId__c ? '/' + item.Crt_AccountId__c : '',
                    clientLEId: item.Crt_ClientLegalEntity__c,
                    clientLEName: item.Crt_ClientLegalEntity__r?.Name,
                    clientLEUrl: item.Crt_ClientLegalEntity__c ? '/' + item.Crt_ClientLegalEntity__c : '',
                    poLevel: item.Crt_POLevel__c,
                    poScope: item.Crt_POScope__c,
                    startDate: item.Crt_StartDate__c,
                    endDate: item.Crt_EndDate__c
                };
            });

            // Apply Filter Logic
            this.applyFilter();
            this.error = undefined;

        } else if (error) {
            this.error = error;
            this.poList = [];
            this.filteredPoList = [];
        }
    }

    
    // Apply Filter Logic
    applyFilter() {
        let list = [...this.poList];

        // Company Payer Filter
        if (this.isCompanyPayerOnly) {
            list = list.filter(
                po => po.accountId === po.clientLEId
            );
        }

        this.totalFilteredCount = list.length;

        // Record Page = 10 Records and View All = All Records
        if (this.isViewAll) {
           this.filteredPoList = [...list];
        } else {
           this.filteredPoList = list.slice(0, 10);
        }
    }

    
    // Getters
    get poCount() {
        if (this.isViewAll) {
            return this.totalFilteredCount;
        }

        return this.totalFilteredCount > 10
            ? '10+'
            : this.totalFilteredCount;
    }

    get cardTitle() {
        return `PO (${this.poCount})`;
    }

    
    // Toggle Filter
    handleToggle(event) {
        this.isCompanyPayerOnly = event.target.checked;
       
        this.applyFilter();

        this.selectedIds = [];
        this.updateHeaderCheckbox();

    }

    
    // Select All
    handleSelectAll(event) {
        const checked = event.target.checked;
        this.selectedIds = checked ? this.filteredPoList.map(row => row.Id) : [];

        const rowCheckboxes = this.template.querySelectorAll(
            'tbody lightning-input'
        );

        rowCheckboxes.forEach(checkbox => {
            checkbox.checked = checked;
        });

        this.updateHeaderCheckbox();
    }

    
    // Row Selection
    handleRowSelection(event) {
        const id = event.target.dataset.id;
        const checked = event.target.checked;

        if (checked) {
            if (!this.selectedIds.includes(id)) {
                this.selectedIds = [
                    ...this.selectedIds,
                    id
                ];
            }

        } else {

            this.selectedIds = this.selectedIds.filter(
                selectedId => selectedId !== id
            );
        }

        this.updateHeaderCheckbox();
    }

    
    // Edit
    handleEdit(event) {
       this.selectedPoId = event.currentTarget.dataset.id;
       this.showEditModal = true;
    }

    
    // Delete
    async handleDelete(event) {
        const id = event.currentTarget.dataset.id;

        try {
            // Delete from Salesforce
            await deletePurchaseOrder({
                poId: id
            });

            // Refresh Data
            await refreshApex(this.wiredResult);

            // Remove from Selected List
            this.selectedIds = this.selectedIds.filter(
                selectedId => selectedId !== id
            );

            // Reapply Filters
            this.applyFilter();

            // Update Header Checkbox
            this.updateHeaderCheckbox();

            // Success Toast
            this.showToast(
                'Success',
                'Purchase Order deleted successfully',
                'success'
            );

        } catch (error) {
            console.error('Delete Error', error);
            this.showToast(
                'Error',
                error?.body?.message || 'Delete failed',
                'error'
            );
        }
    }

    
    // New
    handleNew() {
        
    }

    
    // Clone
    handleClone() {
        
    }

    
    // Refresh
    async handleRefresh() {
        await refreshApex(this.wiredResult);
        this.applyFilter();

        this.showToast(
            'Success',
            'Data refreshed successfully',
            'success'
        );
    }

 
    // View All
    handleViewAll() {
       this[NavigationMixin.Navigate]({
            type: 'standard__navItemPage',
            attributes: {
                apiName: 'PO_View_All'
            },
            state: {
                c__recordId: this.recordId,
                c__viewAll: 'true',
                c__companyPayerOnly: String(this.isCompanyPayerOnly)
            }
        });
       
         
    }

    //back to record page
    handleBack() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
            recordId: this.recordId,
            objectApiName: 'Account',
            actionName: 'view'
            },
            state: {
            c__companyPayerOnly:
                String(this.isCompanyPayerOnly)
            }
        });
    }

    
    // Header Checkbox Sync
    updateHeaderCheckbox() {
        const headerCheckbox = this.template.querySelector(
            'thead lightning-input'
        );

        if (!headerCheckbox) {
            return;
        }

        const totalRows = this.filteredPoList.length;
        const selectedRows = this.selectedIds.length;

        headerCheckbox.checked =
            totalRows > 0 &&
            totalRows === selectedRows;
    }

    
    // Toast Method
    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant
            })
        );
    }

    
    handleCancel() {
        this.showEditModal = false;
    }

    async handleSuccess() {
        this.showEditModal = false;
        await refreshApex(this.wiredResult);
        this.applyFilter();
    }
  
}