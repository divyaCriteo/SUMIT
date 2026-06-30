//SF1-22286 this is clild lwc for email confirmation screen
import { LightningElement, api } from 'lwc';
import { updateRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import EMAIL_CONFIRMATION_STATUS_FIELD from '@salesforce/schema/Order.Email_Confirmation_Status__c';
import ORDER_ID_FIELD from '@salesforce/schema/Order.Id';
import CRT_IS_EMAIL_SENT_FIELD from '@salesforce/schema/Order.Crt_Is_Email_Sent__c';
import CRT_WHO_MARKED_AS_CONFIRMED_FIELD from '@salesforce/schema/Order.Crt_Marked_Email_as_Confirmed__c';
import USER_ID from '@salesforce/user/Id';
import { NavigationMixin } from 'lightning/navigation';

export default class CrtEmailConfirmationStatus extends NavigationMixin(LightningElement) {
    @api recordId; // Order Id
    
    @api
    invoke() {
        const fields = {};
        fields[ORDER_ID_FIELD.fieldApiName] = this.recordId;
        fields[EMAIL_CONFIRMATION_STATUS_FIELD.fieldApiName] = 'Accepted';
        fields[CRT_IS_EMAIL_SENT_FIELD.fieldApiName] = false;
        fields[CRT_WHO_MARKED_AS_CONFIRMED_FIELD.fieldApiName] = USER_ID;
        
        const recordInput = { fields };

        updateRecord(recordInput)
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