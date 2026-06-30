import { LightningElement, wire, track, api } from 'lwc';
import getManagingAgencyAccounts from '@salesforce/apex/Crt_UpdateManagingAgencyRelationship.getManagingAgencyAccounts'; 
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';

export default class CrtSASelectionForCampaignMgmt extends OmniscriptBaseMixin(LightningElement) {
    @api accountId;
    @api effectiveStartDate;
    @track error;

    @track allAccounts = []; 
    @track displayedAccounts = [];
    @track selectedAccountIds = [];

    
    @track currentPage = 1;
    @track totalRecords = 0;
    @track pageSize = 8;
    @track totalPages = 1;

    connectedCallback() {
        console.log('accountId', this.accountId);
        console.log('effectiveStartDate', this.effectiveStartDate);
    }

    @wire(getManagingAgencyAccounts, { accId: '$accountId' })
    wiredAccounts({ error, data }) {
        if (data) {
            this.allAccounts = data.map(account => ({
                ...account,
                isSelected: this.selectedAccountIds.includes(account.Id) 
            }));
            this.totalRecords = this.allAccounts.length;
            this.totalPages = Math.ceil(this.totalRecords / this.pageSize);
            this.updateDisplayedAccounts();
            this.error = undefined;
        } else if (error) {
            this.error = error.body.message;
            this.allAccounts = undefined;
            this.displayedAccounts = undefined;
            console.error('Error fetching accounts:', error);
        }
    }

    
    updateDisplayedAccounts() {
        const startIndex = (this.currentPage - 1) * this.pageSize;
        const endIndex = startIndex + this.pageSize;
        this.displayedAccounts = this.allAccounts.slice(startIndex, endIndex);

        
        this.displayedAccounts = this.displayedAccounts.map(account => ({
            ...account,
            isSelected: this.selectedAccountIds.includes(account.Id)
        }));
    }

    handleCheckboxChange(event) {
        const accountId = event.target.value;
        const isChecked = event.target.checked;

        
        if (isChecked) {
            if (!this.selectedAccountIds.includes(accountId)) {
                this.selectedAccountIds.push(accountId);
            }
        } else {
            this.selectedAccountIds = this.selectedAccountIds.filter(id => id !== accountId);
        }

        
        this.displayedAccounts = this.displayedAccounts.map(acc => {
            if (acc.Id === accountId) {
                return { ...acc, isSelected: isChecked };
            }
            return acc;
        });

        
        
        this.allAccounts = this.allAccounts.map(acc => {
            if (acc.Id === accountId) {
                return { ...acc, isSelected: isChecked };
            }
            return acc;
        });


        
        this.dispatchEvent(new CustomEvent('accountselectionchange', {
            detail: this.selectedAccountIds
        }));

        
        this.omniApplyCallResp({
            selectedAccountIdsFromLWC: this.selectedAccountIds
        });
    }

    // --- Pagination Handlers ---
    handlePrevious() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this.updateDisplayedAccounts();
        }
    }

    handleNext() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
            this.updateDisplayedAccounts();
        }
    }

    // --- Getters for Pagination UI ---
    get disablePrevious() {
        return this.currentPage === 1;
    }

    get disableNext() {
        // Disable if on the last page or if there are no records
        return this.currentPage === this.totalPages || this.totalRecords === 0;
    }

    get showPagination() {
        // Only show pagination controls if there are more records than the page size
        return this.totalRecords > this.pageSize;
    }

    get hasAccountsToDisplay() {
        return this.displayedAccounts && this.displayedAccounts.length > 0;
    }
}