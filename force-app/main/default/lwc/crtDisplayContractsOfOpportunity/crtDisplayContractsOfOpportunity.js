import { LightningElement,api, wire } from 'lwc';
import getContractsByOpportunity from '@salesforce/apex/Crt_OpportunityContractController.getContractsByOpportunity';
import { NavigationMixin } from 'lightning/navigation';
import { deleteRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CurrentPageReference } from 'lightning/navigation';
import OPPORTUNITY_NAME from '@salesforce/schema/Opportunity.Name';
import { getRecord } from 'lightning/uiRecordApi';

const columns = [
    {
        label: 'Contract ID',
        fieldName: 'contractUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'contractNumber' },
            target: '_blank'
        }
    },
    {
        label: 'Payor',
        fieldName: 'payorUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'payorName' },
            target: '_blank'
        }
    },
    {
        label: 'Current Contract Version',
        fieldName: 'contractVersionUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'contractVersionName' },
            target: '_blank'
        }
    },
    {
        label: 'Current Contract Version Status',
        fieldName: 'contractVersionStatus',
        type: 'text'
    },
    {
            type: 'action',
            //initialWidth: 80,
            typeAttributes: {
                rowActions: [
                    { label: 'Edit', name: 'edit' },
                    { label: 'Delete', name: 'delete' }
                ],
                menuAlignment: 'auto'
            }
        }
];    
export default class CrtDisplayContractsOfOpportunity extends NavigationMixin(LightningElement) {
    isDeleteModalOpen;
    @api recordId;
    effectiveRecordId;
    columns = columns;
    contracts = [];
    showViewAll = true;
    opportunityName = 'Test without Msa - US - CMax - Q1 - 2026';


    @wire(CurrentPageReference)
    setRecordIdFromUrl(pageRef) {

        if (pageRef?.state?.c__viewAllRecord) {
            this.effectiveRecordId = pageRef.state.c__viewAllRecord;
            this.showViewAll = false;
        } else {
            this.effectiveRecordId = this.recordId;
            this.showViewAll = true;
        }
    }
    
    @wire(getContractsByOpportunity, { opportunityId: '$effectiveRecordId' }) 
    wiredContracts({ data, error }) {
        if (data) {
            console.log('data-->'+JSON.stringify(data));
            this.contracts = data.map(row => ({
                ...row,
                contractUrl: '/' + row.contractId,
                payorUrl: row.payorId ? '/' + row.payorId : null,
                contractVersionUrl: row.contractVersionId
                    ? '/' + row.contractVersionId
                    : null
            }));
        } else if (error) {
            console.error('error-->'+error);
        }
    }

    @wire(getRecord, { recordId: '$effectiveRecordId', fields: [OPPORTUNITY_NAME] })
    wiredOpp({ data }) {
        if (data) {
            this.opportunityName = data.fields.Name.value;
        }
    }

    
    get containerClass() {
        return this.showViewAll ? 'fixed-height' : '';
    } 

    get isViewAllPage() {
        return !this.showViewAll;
    }   

    get contractsCount() {
        return this.contracts.length;
    }

    get pluralLabel() {
        return this.contracts.length === 1 ? '' : 's';
    }

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        
        if (actionName === 'edit') {
            this.editRow(row.contractId);
        }

        if (actionName === 'delete') {
            
            this.recordIdToDelete = row.contractId;
            this.isDeleteModalOpen = true;
        }
    }

    editRow(recordId) {
        
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                objectApiName: 'Contract',
                actionName: 'edit'
            }
        });
    }

    closeModal() {
        this.isDeleteModalOpen = false;
        this.recordIdToDelete = null;
    }

    confirmDelete() {
        
        deleteRecord(this.recordIdToDelete)
            .then(() => {

                this.contracts = this.contracts.filter(
                    row => row.contractId !== this.recordIdToDelete
                );

                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Record deleted successfully',
                        variant: 'success'
                    })
                );

                this.closeModal();
            })
            .catch(error => {
                
                const errMsg = error.body.output.errors[0].errorCode;
                let errToastMsg;
                if(errMsg.includes('INSUFFICIENT') || errMsg.includes('INSUFFICIENT')){
                    errToastMsg = 'You do not have sufficient access to perform this operation.';
                } else {
                    errToastMsg = error.body.message;
                }

                
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error deleting record',
                        message: errToastMsg,
                        variant: 'error'
                    })
                );
            });
    }

    /*handleNew() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/lightning/o/Contract/new?count=1&nooverride=1&useRecordTypeCheck=1&navigationLocation=RELATED_LIST'
            }
        });
    
    }*/

    handleViewAll(){
        
        this[NavigationMixin.GenerateUrl]({
            type: 'standard__component',
            attributes: {
                componentName: 'c__crtDisplayContractsOfOpportunity' 
            },
            state: {
                c__viewAllRecord: this.recordId
                
            }
        }).then(url => {
            window.open(url, '_blank');
        });

    }

    navigateToOppRecord() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.effectiveRecordId,
                objectApiName: 'Opportunity',
                actionName: 'view'
            }
        });
    }

    navigateToOppList() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Opportunity',
                actionName: 'list'
            }
        });
    }

    
    
}