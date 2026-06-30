import { api, LightningElement } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';

export default class CrtAccountContactRelationListCmps extends OmniscriptBaseMixin(LightningElement) {
    @api acRelations = [];
    @api accountId;

    paginatedRows = [];
    currentPage = 1;
    totalPages = 1;
    totalRecords = 0;
    pageSize = 5;
    first = true;
    last = false;
    showBar = false;

    rows;
    columns;

    connectedCallback() {
        try {
            this.acRelations = JSON.parse(JSON.stringify(this.acRelations)) || [];
            this.totalRecords = this.acRelations.length;
            this.rows = this.acRelations.map(acr => ({
                accountName: acr.Account?.Name,
                lastName: acr.Contact?.LastName,
                firstName: acr.Contact?.FirstName,
                email: acr.Contact?.Email,
                canReceiveInvoices: acr.Crt_CanReceiveInvoices__c,
                status: acr.Contact?.vlocity_cmt__Status__c,
                record: acr
            }));
            this.columns = this.accountId ? [
                { label: 'Last Name', fieldName: 'lastName' },
                { label: 'First Name', fieldName: 'firstName' },
                { label: 'Email', fieldName: 'email' },
                { label: 'Can Receive Invoices?', fieldName: 'canReceiveInvoices', type: 'boolean' },
                { label: 'Status', fieldName: 'status' }
            ] : [
                { label: 'Name', fieldName: 'accountName' },
                { label: 'Can Receive Invoices?', fieldName: 'canReceiveInvoices', type: 'boolean' }
            ];
            this.totalPages = Math.ceil(this.totalRecords / this.pageSize);
            this.showBar = this.totalPages > 1;
            this.updatePaginatedRows();
        } catch (error) {}
    }

    updatePaginatedRows() {
        if (this.currentPage < 1) this.currentPage = 1;
        if (this.currentPage > this.totalPages) this.currentPage = this.totalPages;

        const start = (this.currentPage - 1) * this.pageSize;
        const end = start + this.pageSize;
        this.paginatedRows = this.rows.slice(start, end);

        this.first = this.currentPage === 1;
        this.last = this.currentPage === this.totalPages;
    }

    handleFirst() {
        if (!this.first) {
            this.currentPage = 1;
            this.updatePaginatedRows();
        }
    }

    handlePrevious() {
        if (!this.first) {
            this.currentPage--;
            this.updatePaginatedRows();
        }
    }

    handleNext() {
        if (!this.last) {
            this.currentPage++;
            this.updatePaginatedRows();
        }
    }

    handleLast() {
        if (!this.last) {
            this.currentPage = this.totalPages;
            this.updatePaginatedRows();
        }
    }

    handleRowSelection(event) {
        const selectedRows = event.detail.selectedRows;
        if (selectedRows.length > 0) {
            this.omniUpdateDataJson({ selectedACR: selectedRows[0].record });
        }
    }

    get hasRecords() {
        return this.paginatedRows && this.paginatedRows.length > 0;
    }
}