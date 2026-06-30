//SF1-22286 this is lwc for email confirmation screen
import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import updateOrderOnClickACKConfirm from '@salesforce/apex/Crt_SendCustomEmail_LWCCtrl.updateOrderOnClickConfirmAck';

export default class CrtEmailConfirmation extends NavigationMixin(LightningElement) {
    @api recordId; // Order Id
    
    @api
    invoke() {
        updateOrderOnClickACKConfirm({orderId: this.recordId})
            .then(() => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Email Confirmation updated successfully',
                        variant: 'success'
                    })
                );
                // Navigate to record page to trigger refresh
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: this.recordId,
                        objectApiName: 'Order', 
                        actionName: 'view'
                    }
                }, true); // true = force a reload
            })
            .catch(error => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error updating record',
                        message: error.body.message,
                        variant: 'error'
                    })
                );
            });
    }
   
}