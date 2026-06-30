import { LightningElement, api} from 'lwc';
import { notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import {logError} from 'c/commonLoggingUtils';
import updateDBRiskData from '@salesforce/apex/Crt_UpdateRiskIndicator_LWCCtrl.updateDBRiskData';

export default class CrtUpdateRiskIndicatorCmp extends LightningElement {
    @api recordId;
    @api invoke() {
        updateDBRiskData({ accId: this.recordId })
            .then(result => {
                if (result.status === 'OK') {
                    this.showToast('Success', result.message, 'success');
                    notifyRecordUpdateAvailable([{ recordId: this.recordId }]);
                    
                } else if (result.status === 'KO') {
                    this.showToast('Error', result.message, 'error');
                    notifyRecordUpdateAvailable([{ recordId: this.recordId }]);
                }
                
            })
            .catch(error => {
                logError(error,'CrtUpdateRiskIndicatorCmp',this.recordId);
            });
    }
    
    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(event);
    }
}