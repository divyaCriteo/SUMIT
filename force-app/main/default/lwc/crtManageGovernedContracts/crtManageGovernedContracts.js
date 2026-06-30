import { LightningElement,wire,track,api } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { NavigationMixin } from 'lightning/navigation';
import retrieveContracts from '@salesforce/apex/Crt_ManageGovernedContractController.retrieveContracts';
import updateOperationalContracts from '@salesforce/apex/Crt_ManageGovernedContractController.updateOperationalContracts';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import JOBFUNCTION_FIELD from '@salesforce/schema/User.Crt_Job_Function__c';


import STATUS_FIELD from '@salesforce/schema/vlocity_cmt__ContractVersion__c.vlocity_cmt__Status__c'; // Added SF1-27832

const FIELDS = [JOBFUNCTION_FIELD];
const ALLOWEDJOBFUNCTIONS = [
        'CAA/VMD',
        'Data Governance', 
        'System Administration', 
        'Advanced Business Admin',
        'Finance - OTC Credit Risk'
    ];
// ADDED
const BLOCKED_STATUSES = ['Active', 'Inactive', 'Internal Approval Ongoing'];

export default class CrtManageGovernedContracts extends NavigationMixin(LightningElement) {

    @api recordId;
    @api userId = USER_ID;
    userJobFunction;
    pCVId;
    pContractId;
    businessAccountId;
    displayedContracts = [];
    retrievedContracts = [];

    @track totalRecords = 0;
    pageSize = 15;
    @track currentPage = 1;
    isPageLoading = false;
    //userHasAccess = true;
    retrievedContractsSize;

    // ADDED SF1-27832
    contractVersionStatus;
    isBlocked = false;
    hasShownBlockedMessage = false;

    // ADDED SF1-27832
    evaluateAccess() {
        const isScopedUser =
            !!this.userJobFunction &&
            ALLOWEDJOBFUNCTIONS.includes(this.userJobFunction);

        const isBlockedStatus =
            !!this.contractVersionStatus &&
            BLOCKED_STATUSES.includes(this.contractVersionStatus);

        this.isBlocked = isScopedUser && isBlockedStatus;

        console.log('evaluateAccess isScopedUser-->' + isScopedUser);
        console.log('evaluateAccess isBlockedStatus-->' + isBlockedStatus);
        console.log('evaluateAccess isBlocked-->' + this.isBlocked);
        console.log('evaluateAccess hasShownBlockedMessage-->' + this.hasShownBlockedMessage);

        // 
        if (this.isBlocked ) { //&& !this.hasShownBlockedMessage
            this.hasShownBlockedMessage = true;
            this.showToast(
                'Error',
                'You cannot manage scope when the Principal Contract Version is in Active, Inactive, or Internal Approval Ongoing status.',
                'error'
            );
            console.log('Go to Navigate-->' + this.pCVId);
            this.navigatetoRecord();
        }
    }

    @wire(getRecord, { recordId: USER_ID, fields: FIELDS })
    wiredUser({ error, data }) {
        if (data) {
            this.userJobFunction = data?.fields?.Crt_Job_Function__c?.value;
            console.log('Wire USERID-->'+USER_ID);
            console.log('Wire this.userJobFunction-->'+this.userJobFunction);
            // // Added SF1-27832
            this.evaluateAccess();
        } else if (error) {
            console.log('Error-->'+error);
        }
    }

    // Added SF1-27832
    @wire(getRecord, { recordId: '$pCVId', fields: [STATUS_FIELD] })
    wiredContractVersion({ error, data }) {
        if (data) {
            this.contractVersionStatus = data?.fields?.vlocity_cmt__Status__c?.value;
            console.log('contractVersionStatus-->' + this.contractVersionStatus);
            this.evaluateAccess();
        } else if (error) {
            console.log('Contract Version error-->' + JSON.stringify(error));
        }
    }

    @wire(CurrentPageReference)
    setRecordIdFromUrl(currentPageReference) {
        
        this.pCVId = currentPageReference?.state?.c__pCVId;
        this.pContractId = currentPageReference?.state?.c__pCId;
        this.businessAccountId = currentPageReference?.state?.c__bAccId;
        console.log('pCVId**'+this.pCVId);
        console.log('pContractId**'+this.pContractId);
        console.log('businessAccountId**'+this.businessAccountId);
        this.evaluateAccess();
        
    }
    get userHasAccess(){
        if (!this.userJobFunction) {
            return false;
        }
        console.log('In Has Access');
        return ALLOWEDJOBFUNCTIONS.includes(this.userJobFunction);
    }
    

    connectedCallback() {
        console.log('**connectedCallback pContractId** '+this.pContractId+' **this.businessAccountId** '+this.businessAccountId);
        
        console.log('userHasAccess-->'+this.userHasAccess);
        retrieveContracts({
            principalContractId: this.pContractId, 
            topLevelBsAccId: this.businessAccountId
        })
        .then((result) => {

            // Added SF1-27832
            console.log('isBlocked-->'+this.isBlocked);
            if (this.isBlocked) {
                return;
            }

            this.retrievedContracts = result.map(contract => ({
                ...contract,
                isSelected: false
            }));
            console.log('this.retrievedContracts-->'+JSON.stringify(this.retrievedContracts));
            this.retrievedContractsSize = this.retrievedContracts.length > 0 ? true : false;
            console.log('this.retrievedContractsSize-->'+this.retrievedContractsSize);
            this.totalRecords = this.retrievedContracts.length;
            this.updateDisplayedContracts();
        }).catch((apexError) => {
            const msg = apexError?.body?.message || apexError?.message;
            console.log('apexError-->'+msg);
            this.showToast('Error', msg, 'error');
        });
    }

    handleCancel(){       
        this.navigatetoRecord();
    }

    handleCheckboxChange(event){
        console.log('handleCheckboxChange1');
        const recordId = event.target.dataset.id;
        console.log('handleCheckboxChange2');
        const checkd = event.target.checked;
        console.log('*recordId*'+recordId);
        console.log('*checked*'+checkd);
        this.retrievedContracts = this.retrievedContracts.map(c => {
            if (c.Id === recordId) {
                return { ...c, isSelected: checkd };
            }
            return c;
        });
        this.updateDisplayedContracts();
    }

    handleSelectAllOnCurrentPage(event){
        
        const displayedContractsIds = this.displayedContracts.map(c => c.Id);
        console.log('handleSelectAllOnCurrentPage'+displayedContractsIds);
        this.retrievedContracts = this.retrievedContracts.map(c => {
            if (displayedContractsIds.includes(c.Id)) {
                return { ...c, isSelected: true };
            }
            return c;
        });
        
        this.updateDisplayedContracts();
    }

    handleSaveClose(){
         
        const selectedOpContractIds = this.retrievedContracts.filter(c => c.isSelected).map(c => c.Id);
        const selectedOpContractWrapLst = this.retrievedContracts.filter(c => c.isSelected);

        if (selectedOpContractIds.length === 0) {
            this.showToast('Warning', 'Please select at least one record.', 'warning');
            return;
        }
         this.isPageLoading = true;  
        console.log('selectedOpContractIds-->'+selectedOpContractIds);
        console.log('this.pContractId-->'+this.pContractId);
        updateOperationalContracts({opContractIds:selectedOpContractIds, principalContractId: this.pContractId}).then((result) => {
            this.showToast('Success', 'Operational Contracts updated successfully!', 'success');
            this.isPageLoading = false;  
            this.navigatetoRecord();
        }).catch((error) => {
            this.isPageLoading = false;
            this.showToast(
                    'Error',
                    error.body ? error.body.message : error.message,
                    'error'
                );
        });
    }

    navigatetoRecord(){
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.pCVId,
                objectApiName: 'vlocity_cmt__ContractVersion__c',
                actionName: 'view'
            }
        });
    }

    // Pagination
    updateDisplayedContracts(){
        console.log('updateDisplayedContracts');
        const start = (this.currentPage - 1) * this.pageSize;
        const end = start + this.pageSize;
        this.displayedContracts = this.retrievedContracts.slice(start, end);
    }

    handlePrevious() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this.updateDisplayedContracts();
        }
    }

    handleNext() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
            this.updateDisplayedContracts();
        }
    }

    get totalPages() {
        return Math.ceil(this.retrievedContracts.length / this.pageSize);
    }

    get disablePrevious() {
        return this.currentPage <= 1;
    }

    get disableNext() {
        return this.currentPage >= this.totalPages;
    }

    get showPagination() {
        return this.totalRecords > this.pageSize;
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }

}