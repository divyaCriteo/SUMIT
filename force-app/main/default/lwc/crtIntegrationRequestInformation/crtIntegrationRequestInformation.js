import { LightningElement,api,track,wire } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';
import getIntegrationRequestDetails from '@salesforce/apex/CrtIntegrationRequestWidgetController.getIntegrationRequestDetails';
import { NavigationMixin } from 'lightning/navigation';
import { getDataHandler } from "vlocity_cmt/utility";

export default class CrtIntegrationRequestInformation extends OmniscriptBaseMixin(NavigationMixin(LightningElement)) {
    @track integrationRequestInformation = '';
    @track technicalOperationTeamId = '';

    @track dontHaveIntegrationInfo = true;
    @api orderId;
    @api opportunityId;
    @api contractVersionId;
    @api isLaunchedFromCVPage = false;
    handoverWizardUrl = '/lightning/n/home';
    @track orderIntegrationRequestDetails = {};
    errorMessage = '';
    showError = false;
    isPageLoading = false;
    @track wiredResult;
    @track _details   = null;
    @track _error     = null;

    formats = [
        'font',
        'size',
        'bold',
        'italic',
        'underline',
        'strike',
        'list',
        'indent',
        'align'
    ];

    // Filter to show only active users
    userFilter = {
        criteria: [
            {
                fieldPath: 'IsActive',
                operator: 'eq',
                value: true
            }
        ]
    };

    connectedCallback() {
        this.syncOmniJson();
    }

    @wire(getIntegrationRequestDetails, { contractVersionId: '$contractVersionId' })
    wiredDetails(result) {
                this.wiredResult = result;
                const { data, error } = result;
    
                this._isLoading = false;
    
                if (data) {
                    this._details = data;
                    this._error = null;
                    this.integrationRequestInformation = this._details.integrationRequestInfo;
                    this.technicalOperationTeamId = this._details.technicalOperationTeamId;
                } else if (error) {
                    this._error = error;
                    this._details = null;
                }
            }

    get showTechnicalOperationField() {
        return !!this.integrationRequestInformation?.trim();
    }

    openHandoverWizard() {
        window.open(this.handoverWizardUrl, '_blank');
    }

    handleRichTextChange(event) {
        this.integrationRequestInformation = event.detail.value;
        this.technicalOperationTeamId =   this.integrationRequestInformation == '' ? '' : this.technicalOperationTeamId;

        this.updateCheckboxState();
        this.syncOmniJson();
    }

    handleUserSelection(event) {
        this.technicalOperationTeamId = event.detail.recordId || '';

        this.updateCheckboxState();
        this.syncOmniJson();
    }

    updateCheckboxState() {
        const hasRichText =
            this.stripHtml(this.integrationRequestInformation).trim();

        const hasUser =
            !!this.technicalOperationTeamId;

        this.dontHaveIntegrationInfo =
            !(hasRichText && hasUser);
    }

    stripHtml(html) {
        const tempDiv = document.createElement('div');
        tempDiv.innerHTML = html;
        return tempDiv.textContent || tempDiv.innerText || '';
    }

    syncOmniJson() {
    this.orderIntegrationRequestDetails = {
        OrderId: this.orderId,
        integrationRequestInformation: this.integrationRequestInformation,
        technicalOperationTeamId: this.technicalOperationTeamId,
        dontHaveIntegrationRequestInformation: this.dontHaveIntegrationInfo
    };
    this.omniApplyCallResp({
        OrderIntegrationRequestDetails: this.orderIntegrationRequestDetails
    });
}

callIntegrationProcedure(onSuccess) {
    this.isPageLoading = true;
    this.syncOmniJson();
    
    let vipRes = JSON.stringify({
        "type": "integrationprocedure",
        "value": {
            "ipMethod": "CRT_UpdateIntegrationRequestOnOrder",
            "inputMap": this.orderIntegrationRequestDetails
        }
    });

    getDataHandler(vipRes)
        .then(data => {
            const responseIP = JSON.parse(data);
            if (responseIP.IPResult.success === false) {
                this.errorMessage = responseIP.IPResult.result?.[0]?.error || responseIP.IPResult.error || responseIP?.IPResult?.result?.ErrorMessage || '';
                this.showError = true;
                this.omniApplyCallResp({
                    errorMessageui: this.errorMessage
                });
            } else {
                onSuccess();
            }
            this.isPageLoading = false;
        })
        .catch(error => {
            this.errorMessage = error?.body?.message || error?.message || 'Unknown error';
            this.showError = true;
            this.isPageLoading = false;
        });
}

handleSaveClose() {

    this.callIntegrationProcedure(() => {
        console.log('Launched From CV Page:', this.isLaunchedFromCVPage);
        if(this.isLaunchedFromCVPage) {
            this.dispatchEvent(new CustomEvent('refresh'));
        }
        if (this.contractVersionId) {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.contractVersionId,
                    objectApiName: 'vlocity_cmt__ContractVersion__c',
                    actionName: 'view'
                }
            });
        }
    });
}

onPreviousClick() {
    this.omniApplyCallResp({
            ExtractOrderLines: this.omniJsonData?.oppLineItems
        });
    this.omniUpdateDataJson(true);
    this.omniPrevStep();
}

onNextClick() {
    this.callIntegrationProcedure(() => {
        this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.contractVersionId,
                    objectApiName: 'vlocity_cmt__ContractVersion__c',
                    actionName: 'view'
                }
            });
    });
}

handleCancel() {
    if(!this.isLaunchedFromCVPage) {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.opportunityId,
                objectApiName: 'Opportunity', 
                actionName: 'view'
            }
        });
    } else {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.contractVersionId,
                objectApiName: 'vlocity_cmt__ContractVersion__c',
                actionName: 'view'
            }
        });
    
    }
}
    
}