// SF1-22286 Component to create custom email template
import { LightningElement, track,api,wire } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import sendACKEmail from '@salesforce/apex/Crt_SendCustomEmail_LWCCtrl.sendEmail';
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import EMAIL_FIELD from '@salesforce/schema/User.Email';
import DEFAULT_SUBJECT from '@salesforce/label/c.CRT_Client_ACK_Email_Subject';
import getHtmlBody from '@salesforce/apex/Crt_SendCustomEmail_LWCCtrl.getHtmlBody';
import { NavigationMixin } from 'lightning/navigation';

export default class CrtSendCustomEmail extends NavigationMixin(LightningElement) {
    @api recordId;
    @track fromAddress = '';   // Current logged-in user’s email
    @track toAddresses = [];
    @track ccAddresses = [];
    @track bccAddresses = [];
    @track recipientName ='';
    @track toAddressesRec = [];
    @track ccAddressesRec = [];
    @track bccAddressesRec = [];
    @track subject = DEFAULT_SUBJECT;
    @track emailBody = '';
    @track displayCc = false;
    @track displayBcc = false;
    @track files = [];
    @track showFileModal = false;
    @track errorMessages =[];
    @track isError=false;
    @track isLoading = false;
    
    // Wire user record to get current user's Email
    @wire(getRecord, { recordId: USER_ID, fields: [EMAIL_FIELD] })
    wiredUser({ error, data }) {
        if (data) {
            this.fromAddress = data.fields.Email.value;
        } else if (error) {
            this.errorMessages.push('Error while fetching current user\'s email');
        }
    }
    //get html body from apex
    @wire(getHtmlBody, {orderId:'$recordId'})
    emailBody({data, error}){
        if(data){
            this.emailBody = data;
        }
        else if ( error){
            this.errorMessages.push('Error while fetching email body');
        }
    }
    
    //from address as drop down
    get fromAddressOptions() {
        return this.fromAddress ? [{ label: this.fromAddress, value: this.fromAddress }] : [];
    }
    
    // Lookup handlers
    handleToSelection(event) {
        this.toAddresses = event.detail.selectedEmails || []; 
        this.toAddressesRec = event.detail.selectedValues || [];
        this.updateRecipientPlaceholder();
    }
    
    handleCcSelection(event) {
        this.ccAddresses = event.detail.selectedEmails || [];
        this.ccAddressesRec = event.detail.selectedValues || [];
        this.updateRecipientPlaceholder();
    }
    
    handleBccSelection(event) {
        this.bccAddresses = event.detail.selectedEmails || [];
        this.bccAddressesRec = event.detail.selectedValues || [];
        this.updateRecipientPlaceholder();
    }
    
    //update recipient placeholder
    updateRecipientPlaceholder() {
        
        let newName = null;
        
        if (this.toAddressesRec?.length > 0 && this.toAddressesRec[0].Name) {
            newName = this.toAddressesRec[0].Name;
        } else if (this.ccAddressesRec?.length > 0 && this.ccAddressesRec[0].Name) {
            newName = this.ccAddressesRec[0].Name;
        } else if (this.bccAddressesRec?.length > 0 && this.bccAddressesRec[0].Name) {
            newName = this.bccAddressesRec[0].Name;
        }
        
        if (newName) {
            // Replace Recipient or old name with newName
            this.emailBody = this.emailBody.replace(this.recipientName || 'Recipient', newName);
            this.recipientName = newName;
        } else if (this.recipientName) {
            // No one selected anywhere → reset to Recipient
            this.emailBody = this.emailBody.replace(this.recipientName, 'Recipient');
            this.recipientName = null;
        }
    }
    
    // Show/hide CC/BCC
    showCcField() {
        this.displayCc = true;
    }
    showBccField() {
        this.displayBcc = true;
    }
    
    // Input handlers
    handleSubjectChange(event) {
        this.subject = event.target.value;
    }
    
    handleBodyChange(event) {
        this.emailBody = event.target.value;
    }
    
    toggleFileModal() {
        this.showFileModal = !this.showFileModal;
    }
    
    // --- File upload finished ---
    handleUploadFinished(event) {
        const uploadedFiles = event.detail.files.map(file => ({
            contentVersionId: file.contentVersionId,
            name: file.name,
            url: '/sfc/servlet.shepherd/document/download/' + file.contentVersionId
        }));
        this.files = [...this.files, ...uploadedFiles];
        // Hide the modal after upload
        this.showFileModal = false;
    }
    
    // --- Remove file ---
    handleRemove(event) {
        const idToRemove = event.target.dataset.id || event.detail.item.dataset.id;
        this.files = this.files.filter(f => f.contentVersionId !== idToRemove);
    }
    
    //handle file icon click
    handleIconClick() {
        const fileUpload = this.template.querySelector('lightning-file-upload');
        if (fileUpload) fileUpload.click();
    }
    
    
    // Actions
    closeAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
    
    //validate email format
    validateEmails(emailAddressList) {
        let areEmailsValid;
        if(emailAddressList.length > 1) {
            areEmailsValid = emailAddressList.reduce((accumulator, next) => {
                const isValid = this.validateEmailCheck(next);
                return accumulator && isValid;
            });
        }
        else if(emailAddressList.length > 0) {
            areEmailsValid = this.validateEmailCheck(emailAddressList[0]);
        }
        
        return areEmailsValid;
    }
    
    validateEmailCheck(email) {
        const res = /^(([^<>()[\]\\.,;:\s@"]+(\.[^<>()[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/;
        return res.test(String(email).toLowerCase());
    }
    
    //validate input fields
    validateAll() {
        // clear
        this.errorMessages = [];
        this.isError=false;
        
        if ( (!this.toAddresses || this.toAddresses.length === 0) &&(!this.ccAddresses || this.ccAddresses.length === 0) &&(!this.bccAddresses || this.bccAddresses.length === 0)) {
            this.errorMessages.push('Add a recipient (To, CC, or BCC) to send an email.');
        }
        if (!this.validateEmails([...this.toAddresses]) && this.toAddresses.length>0) {
           this.errorMessages.push('Invalid To email addreess');
        }
        
        if (!this.subject || this.subject.trim() ==='') {
            this.errorMessages.push('Subject cannot be blank.');
        }
        
        if (!this.emailBody || this.emailBody.trim() === '') {
            this.errorMessages.push('Email Body cannot be blank.');
        }
        
        
        return this.errorMessages.length === 0;
        
    }
    
    
    //send email
    handleSendEmail() {
        if (!this.validateAll()) {
            this.isError=true;
            return;
        }
        
        this.isLoading = true;
        let emailDetails = {
            toAddress: this.toAddresses,
            ccAddress: this.ccAddresses,
            bccAddress: this.bccAddresses,
            subject: this.subject,
            emailBody: this.emailBody,
            orderId:this.recordId
            
        };
        
        let contentIds = [];
        if(this.files.length>0){
            for(let i=0;i<this.files.length;i++){
                contentIds.push(this.files[i].contentVersionId);
            }
        }
        
        sendACKEmail({ emailDetailStr: JSON.stringify(emailDetails),files: contentIds })
        .then(() => {
            this.closeAction();
            this.showToast('Success', "Email Send Successfully!!", 'success');
            this.isLoading = false;
            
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
        .catch((error) => {
            this.showToast('Error',"Error in sending mail", 'error');
            this.isLoading = false;
        });
    }
    
    // show message
    showToast(theTitle, theMessage, theVariant) {
        const event = new ShowToastEvent({
            title: theTitle,
            message: theMessage,
            variant: theVariant
        });
        this.dispatchEvent(event);
    }
}