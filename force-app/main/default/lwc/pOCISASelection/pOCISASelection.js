import { LightningElement, api, track, wire } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';
import getISAAccounts from '@salesforce/apex/POC_ISASelectionController.getISAAccounts';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getDataHandler } from 'vlocity_cmt/utility';
import { NavigationMixin } from 'lightning/navigation';
export default class POCISASelection extends OmniscriptBaseMixin(NavigationMixin(LightningElement)) {

    @api cvid;
    @api OrderIdPassed;

    @track serviceAccounts = [];
    @track displayedAccounts = [];

    selectedAccountId = null;

    currentPage = 1;
    pageSize = 5;
    totalRecords = 0;

    showError = false;
    errorMessage = '';

    @wire(getISAAccounts, {
        orderId: '$OrderIdPassed'
    })
    wiredAccounts({ error, data }) {

        if (data) {

            if (data.isaAccounts) {

                this.serviceAccounts = data.isaAccounts.map(acc => ({
                    ...acc,
                    isSelected: false
                }));

                this.totalRecords = this.serviceAccounts.length;

                console.log(
                    'Fetched ISA Accounts:',
                    this.serviceAccounts
                );

                this.updateDisplayedAccounts();

            } else {

                this.serviceAccounts = [];
                this.displayedAccounts = [];
                this.totalRecords = 0;
            }

        } else if (error) {

            console.error(
                'Error fetching ISA Accounts:',
                error
            );

            this.errorMessage =
                error?.body?.message ||
                'Failed to fetch ISA Accounts';

            this.showError = true;
        }
    }

    updateDisplayedAccounts() {

        const start =
            (this.currentPage - 1) * this.pageSize;

        const end =
            start + this.pageSize;

        this.displayedAccounts =
            this.serviceAccounts.slice(start, end);
    }

    handleCheckboxChange(event) {

        this.selectedAccountId =
            event.target.value;

        this.serviceAccounts =
            this.serviceAccounts.map(acc => ({
                ...acc,
                isSelected:
                    acc.Id === this.selectedAccountId
            }));

        this.updateDisplayedAccounts();
    }

    validateSelection() {

        if (!this.selectedAccountId) {

            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Validation Error',
                    message:
                        'Please select an Agency Platform Account.',
                    variant: 'error'
                })
            );

            return false;
        }

        return true;
    }

    handleISAUpdate() {

        const selectedAccount =
            this.serviceAccounts.find(
                x => x.Id === this.selectedAccountId
            );

        const inputData = {
            SAISADetails: {
                OrderId: this.OrderIdPassed,
                agencytPlatformAccountToCreate: 'NO',
                agencyplatformAccount: selectedAccount.Id,
                agencyPlatformCountry:
                    selectedAccount.Crt_Platform_Country__c,
                indirectServiceAccIntegrationStatus: 'Active',
                agencyplatformAccountName:
                    selectedAccount.Name
            }
        };

        console.log(
            'ISA DMP Input',
            JSON.stringify(inputData)
        );

        const drParams = JSON.stringify({
            type: 'dataraptor',
            value: {
                bundleName: 'pocDMPUpdateOrder',
                inputMap: JSON.stringify(inputData.SAISADetails)
            }
        });

        return getDataHandler(drParams);
    }

    processDMPResponse(result) {

    console.log(
        'ISA Update Result',
        JSON.stringify(result)
    );

    const parsedResult =
        typeof result === 'string'
            ? JSON.parse(result)
            : result;

    // Error response
    if (
        Array.isArray(parsedResult) &&
        parsedResult.length > 0 &&
        parsedResult[0].error
    ) {

        this.errorMessage =
            parsedResult[0].error;

        this.showError = true;

        return false;
    }
    return true;
}

    onNextClick() {

        if (!this.validateSelection()) {
            return;
        }

        this.handleISAUpdate()
            .then(result => {

                if (
                    !this.processDMPResponse(result)
                ) {
                    return;
                }

                this.omniNextStep();
            })
            .catch(error => {

                console.error(error);

                this.errorMessage =
                    error?.body?.message ||
                    error?.message ||
                    'Failed to update Order';

                this.showError = true;
            });
    }

    onPreviousClick() {
        this.omniPrevStep();
    }
handleSaveClose() {

    if (!this.validateSelection()) {
        return;
    }

    this.handleISAUpdate()
        .then(result => {

            if (!this.processDMPResponse(result)) {
                return;
            }

            console.log(
                'ISA update successful:'+this.cvid
            );

            this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: this.cvid,
                        objectApiName: 'vlocity_cmt__ContractVersion__c',
                        actionName: 'view'
                    }
                });
        })
        .catch(error => {

            console.error(error);

            this.errorMessage =
                error?.body?.message ||
                error?.message ||
                'Failed to update Order';

            this.showError = true;
        });
}
    handleCancel() {

        console.log(
            'Cancel ISA'
        );
    }

    handlePrevious() {

        if (this.currentPage > 1) {

            this.currentPage--;

            this.updateDisplayedAccounts();
        }
    }

    handleNextPage() {

        if (
            this.currentPage <
            this.totalPages
        ) {

            this.currentPage++;

            this.updateDisplayedAccounts();
        }
    }

    get totalPages() {

        return Math.ceil(
            this.totalRecords /
            this.pageSize
        );
    }

    get disablePrevious() {
        return this.currentPage === 1;
    }

    get disableNext() {
        return this.currentPage === this.totalPages;
    }

    get showPagination() {
        return this.totalRecords > this.pageSize;
    }
}