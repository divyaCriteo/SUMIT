import { LightningElement, track, api, wire } from 'lwc';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import { getRecord } from 'lightning/uiRecordApi';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import contractTermination from '@salesforce/apex/Crt_ContractTerminationController.updateContractTerminationDetails';
import TERMINATION_GUIDANCE_MSG from '@salesforce/label/c.CRT_Contract_Termination_Guidance_Message';

import RECORD_TYPE_FIELD from '@salesforce/schema/Contract.RecordTypeId';
import START_DATE_FIELD from '@salesforce/schema/Contract.StartDate';
import TERMINATION_REASON_FIELD from '@salesforce/schema/Contract.vlocity_cmt__TerminationReason__c';
import WHO_INITIALTED_TERMINATION_FIELD from '@salesforce/schema/Contract.Crt_WhoInitiatedTermination__c';
import evaluateCancellation from '@salesforce/apex/Crt_ContractTerminationController.evaluateTermination';
export default class CrtTerminateContract extends NavigationMixin(LightningElement) {
    @api recordId;
    @track errorMessages = [];
    @track isError = false;
    @track isLoading = false;
    @track terminationReasonOptions;
    @track whoInitiatedTerminationOptions;
    @track objContract = {};
    recordTypeId;
    @track isRequired = true;
    @track isEndDateDisabled = false;
    startDateValue;
    terminationGuidanceMessage = '<p style="font-style: italic;padding: var(--lwc-spacingSmall, 0.75rem);">' + TERMINATION_GUIDANCE_MSG + '</p>';
    disableTerminate = false;

    get disableTerminateBtn(){
        return this.disableTerminate;
    }
    // get current record record type id
    @wire(getRecord, { recordId: '$recordId', fields: [RECORD_TYPE_FIELD, START_DATE_FIELD] })
    wiredRecord({ data }) {
        if (data) {
            this.recordTypeId = data.fields.RecordTypeId.value;
            this.startDateValue = data.fields.StartDate.value;
        }
    }

    //get termination reason values
    @wire(getPicklistValues, { recordTypeId: '$recordTypeId', fieldApiName: TERMINATION_REASON_FIELD })
    wiredTerminationReasonPicklistValues({ error, data }) {
        if (data) {
            this.terminationReasonOptions = data.values;
        } else if (error) {
            this.errorMessages.push('Error While Retrieving picklist values for Termination Reason:');
            this.isError = true;
        }
    }

    //get who initiated termination values
    @wire(getPicklistValues, { recordTypeId: '$recordTypeId', fieldApiName: WHO_INITIALTED_TERMINATION_FIELD })
    wiredWhoInitiatedTerminationPicklistValues({ error, data }) {
        if (data) {
            this.whoInitiatedTerminationOptions = data.values;
            this.objContract.whoInitiatedTermination = 'Criteo';
        } else if (error) {
            this.errorMessages.push('Error While Retrieving picklist values for Who Initiated Termination?:');
            this.isError = true;
        }
    }

    //handle field value change
    handleFieldChange(event) {
        this.objContract[event.target.name] = event.target.value;
        if (event.target.name == 'terminationReason' && event.target.value == 'Cancellation') {
            //this.objContract.endDate=this.startDateValue;
            this.fetchOrderDetails();
        } else if (event.target.name == 'terminationReason' && event.target.value != 'Cancellation') {
            this.objContract.endDate = '';
             this.isEndDateDisabled = false;
            if(this.disableTerminate){
                this.disableTerminate = false;
            }
        }
    }

    //orders to verify on cancellation
    fetchOrderDetails() {
        evaluateCancellation({
            contractId: this.recordId
        })
            .then(result => {
                if (result.isBlocked) {
                    this.disableTerminate = true;
                    this.showToast(
                        'Error',
                        result.message,
                        'error',
                        'dismissible'
                    );
                    return;
                }else{
                       this.disableTerminate = false;
                       this.objContract.endDate =  result.calculatedEndDate ? result.calculatedEndDate : this.startDateValue;
                       this.isEndDateDisabled = this.objContract.endDate ? true : false;
                 }
            })
            .catch((error) => {
                this.showToast(
                    'Error',
                    error?.body?.message || 'Unexpected error during termination.',
                    'error',
                    'dismissible'
                );
                this.disableTerminate = true;
            });
    
}
// on cancel button click
closeAction() {
    this.dispatchEvent(new CloseActionScreenEvent());
}

//validation for required field
requiredFieldValidationCheck() {
    let isValid = true;

    // select all required fields by class
    const fields = this.template.querySelectorAll('.required-field');
    fields.forEach(field => {
        if (!field.checkValidity()) {
            field.reportValidity(); // shows error below field
            isValid = false;
        }
    });

    return isValid; // stop save

}

// logic on click of termination
handleTerminateClick(){
    if (!this.requiredFieldValidationCheck()) {
        return;
    } else {
        this.objContract.contractId = this.recordId;
        this.isLoading = true;
        contractTermination({ contractObjString: JSON.stringify(this.objContract) })
            .then(() => {
                this.closeAction();
                this.showToast('Success', "Contract Termination Information Saved Successfully !!!", 'success','dismissible');
                this.isLoading = false;

                // Navigate to record page to trigger refresh
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: this.recordId,
                        objectApiName: 'Contract',
                        actionName: 'view'
                    }
                }, true); // true = force a reload

            })
            .catch((error) => {
                console.log('error in update of Contract::' + error);
                this.showToast('Error', "Error in Contract Termination !!!", 'error','dismissible');
                this.isLoading = false;
            });
    }
}

// show message
showToast(theTitle, theMessage, theVariant, theMode) {
    const event = new ShowToastEvent({
        title: theTitle,
        message: theMessage,
        variant: theVariant,
        mode : theMode
    });
    this.dispatchEvent(event);
}

   

}