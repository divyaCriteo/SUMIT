import { LightningElement, api, wire } from 'lwc';
import { getRecord, updateRecord } from 'lightning/uiRecordApi';
import AUDIENCE_TYPE_FIELD from '@salesforce/schema/OpportunityLineItem.Crt_Audience_Type__c';
import SUB_PRODUCT from '@salesforce/schema/OpportunityLineItem.Crt_Sub_Product__c';
import getOLIAudienceTypeValues from '@salesforce/apex/Crt_ConfigureAudience_LWCCtrl.getOLIAudienceTypeValues';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

export default class CrtConfigureAudience extends NavigationMixin(LightningElement) {
    @api recordId;
    isModalOpen = true;
    allAudienceTypes = [];
    filteredAudienceTypes = [];
    selectedAudienceTypes = new Set();
    searchTerm = '';
    currentAudienceTypeString = '';
    subProduct
    pageSize = 20;
    currentPage = 1;
    totalRecords = 0;


    @wire(getOLIAudienceTypeValues)
    picklistValue({ data, error }) {
        if (data) {
            console.log('data', data);
            this.allAudienceTypes = Object.entries(data).map(([label, value]) => ({
                label: label,
                value: value,
                selected: false 
            }));
            this.filterAudienceTypes();
            this.loadCurrentAudienceTypes();
        } else if (error) {
            console.error(error);
        }
    }

    @wire(getRecord, { recordId: '$recordId', fields: [AUDIENCE_TYPE_FIELD] })
    wiredOpportunityLineItem({ error, data }) {
        if (data) {
            this.currentAudienceTypeString = data.fields.Crt_Audience_Type__c.value;
            this.loadCurrentAudienceTypes();
        } else if (error) {
            console.error('Error fetching OpportunityLineItem:', error);
        }
    }

    @wire(getRecord, { recordId: '$recordId', fields: [SUB_PRODUCT] })
    wiredSubProductList({ error, data }) {
        if (data) {
            this.subProduct = data.fields.Crt_Sub_Product__c.value;
            console.log('sub products', typeof(this.subProduct));
            if (this.subProduct) { 
                const subProductArray = this.subProduct.split(';');
                if (!subProductArray.includes('In-Market Audiences') && !subProductArray.includes('Affinity Audiences')) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error saving Audience Types',
                            message: 'Your Opportunity line sub-product(s) selected does not have Audiences',
                            variant: 'error'
                        })
                    );
                    this.navigateToRecordPage(this.recordId);
                } else {
                }
            } else {
                this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error saving Audience Types',
                            message: 'Your Opportunity line sub-product(s) selected does not have Audiences',
                            variant: 'error'
                        })
                    );
                    this.navigateToRecordPage(this.recordId);
            }
            //this.loadCurrentAudienceTypes();
        } else if (error) {
            console.error('Error fetching OpportunityLineItem:', error);
        }
    }

    loadCurrentAudienceTypes() {
        if (this.currentAudienceTypeString && this.allAudienceTypes.length > 0) {
            const currentValues = this.currentAudienceTypeString.split(';');
            this.selectedAudienceTypes = new Set(currentValues);
            this.allAudienceTypes = this.allAudienceTypes.map(item => ({
                ...item,
                selected: this.selectedAudienceTypes.has(item.value)
            }));
            this.filterAudienceTypes();
        }
    }

    openModal() {
        this.isModalOpen = true;
    }

    closeModal() {
        this.isModalOpen = false;
        this.navigateToRecordPage(this.recordId)
        this.loadCurrentAudienceTypes();
    }

    handleSearch(event) {
        this.searchTerm = event.target.value.toLowerCase();
        this.filterAudienceTypes();
    }

    filterAudienceTypes() {
        if (this.searchTerm) {
            this.filteredAudienceTypes = this.allAudienceTypes.filter(type =>
                type.label.toLowerCase().includes(this.searchTerm)
            );
        } else {
            this.filteredAudienceTypes = [...this.allAudienceTypes];
        }
        this.totalRecords = this.filteredAudienceTypes.length;
    }

    handleAudienceTypeChange(event) {
        const value = event.target.dataset.value;
        if (event.target.checked) {
            this.selectedAudienceTypes.add(value);
        } else {
            this.selectedAudienceTypes.delete(value);
        }

        this.allAudienceTypes = this.allAudienceTypes.map(item => ({
            ...item,
            selected: this.selectedAudienceTypes.has(item.value)
        }));
        this.filterAudienceTypes();
    }

    saveAudienceTypes() {
        const audienceTypeString = Array.from(this.selectedAudienceTypes).join(';');
        if(audienceTypeString ===''){
            this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Warning',
                        message: 'Please select at least one Audience',
                        variant: 'warning'
                    })
                );
        }
        else{
        const fields = {
            Id: this.recordId,
            Crt_Audience_Type__c: audienceTypeString
        };
        updateRecord({ fields })
            .then(() => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'The Audiences has been added successfully',
                        variant: 'success'
                    })
                );
                this.navigateToRecordPage(this.recordId)
                this.isModalOpen = false;
            })
            .catch(error => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error saving Audience Types',
                        message: error.body.message,
                        variant: 'error'
                    })
                );
                this.navigateToRecordPage(this.recordId)
                console.error('Error saving audience types:', error);
            });
        }
        
    }

    navigateToRecordPage(recordId) {
        setTimeout(() => {
            window.location.href = '/' + recordId;
        }, 1000);
    }
    
    // Pagination Logic
    get paginatedAudienceTypes() {
        const start = (this.currentPage - 1) * this.pageSize;
        const end = start + this.pageSize;
        return this.filteredAudienceTypes.slice(start, end);
    }

    get pages() {
        return Math.ceil(this.totalRecords / this.pageSize);
    }

    get isFirstPage() {
        return this.currentPage === 1;
    }

    get isLastPage() {
        return this.currentPage === this.pages || this.pages === 0;
    }

    handlePrevious() {
        if (this.currentPage > 1) {
            this.currentPage -= 1;
        }
    }

    handleNext() {
        if (this.currentPage < this.pages) {
            this.currentPage += 1;
        }
    }
}