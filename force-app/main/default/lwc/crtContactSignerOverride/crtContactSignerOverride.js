import { LightningElement,wire,track,api } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';
import searchContacts from '@salesforce/apex/Crt_ContactController.searchContacts';
import getExistingContactSigner from '@salesforce/apex/Crt_ContactController.getExistingContactSigner';
import searchAccounts from '@salesforce/apex/Crt_ContactController.searchAccounts';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import { createRecord } from 'lightning/uiRecordApi';
import CONTACT_OBJECT from '@salesforce/schema/Contact';
import FIRSTNAME_FIELD from '@salesforce/schema/Contact.FirstName';
import LASTNAME_FIELD from '@salesforce/schema/Contact.LastName';
import EMAIL_FIELD from '@salesforce/schema/Contact.Email';
import PHONE_FIELD from '@salesforce/schema/Contact.Phone';
import TITLE_FIELD from '@salesforce/schema/Contact.Title';
import DESCRIPTION_FIELD from '@salesforce/schema/Contact.Description';
import SALUTATION_FIELD from '@salesforce/schema/Contact.Salutation';
import MAILINGSTREET_FIELD from '@salesforce/schema/Contact.MailingStreet';
import MAILINGCITY_FIELD from '@salesforce/schema/Contact.MailingCity';
import MAILINGSTATE_FIELD from '@salesforce/schema/Contact.MailingState';
import MAILINGPOSTALCODE_FIELD from '@salesforce/schema/Contact.MailingPostalCode';
import MAILINGCOUNTRY_FIELD from '@salesforce/schema/Contact.MailingCountry';
import ACCOUNTID_FIELD from '@salesforce/schema/Contact.AccountId';
import MAINLANGUAGE_FIELD from '@salesforce/schema/Contact.Crt_Main_language__c';
import SENIORITYLEVEL_FIELD from '@salesforce/schema/Contact.Crt_Seniority_Level__c';
import CONTACTSTATUS_FIELD from '@salesforce/schema/Contact.vlocity_cmt__Status__c';  // IITINC-6925
import { ShowToastEvent } from 'lightning/platformShowToastEvent';


export default class CrtContactSignerOverride extends OmniscriptBaseMixin(LightningElement)  {
    @api contractcontactsigner; //value coming from Omniscript 
    @api contractcontactsigneraccid; //value coming from Omniscript
    @api contractverid; //value coming from Omniscript 
    @api cpid;
    @api cvstatus;
    @api newContactSignerId;
    @track searchKey = '';
    @track accsearchKey = '';
    @track contacts = [];
    @track accounts = [];
    @track selectedEmail = '';
    @track selectedPhone = '';
    @track showCreateNew = false;
    @track isModalOpen = false;
    @track accountName ;
    @track isLoading = false;
    @track selectedContactId = '';
    @track selectedAccountId = '';
    @track salutationOptions = [];
    @track mainLanguageOptions = [];
    @track seniorityLevelOptions = [];
    @track errorMessage = '';
    @track errorMessage1 = '';
    @track newContact = {
        Salutation: '',
        FirstName: '',
        LastName: '',
        Email: '',
        Phone: '',
        JobTitle: '',
        Notes: '',
        MailingStreet: '',
        City: '',
        Country: '',
        PostalCode: '',
        State: '',
        MainLanguage: '',
        SeniorityLevel: ''
    };
    @track warningMessage = null;
    @track noResultsFound = false;    
    @api fxContactid;
    @api fxContactname;
    @api fxsearchKey;
    @api fxEmail;
    @api fxPhone; 


    @wire(getObjectInfo, { objectApiName: CONTACT_OBJECT })
    contactMetadata;

    //Salutation picklist values
    @wire(getPicklistValues, {
        recordTypeId: '$contactMetadata.data.defaultRecordTypeId',
        fieldApiName: SALUTATION_FIELD
    })
    wiredSalutationValues({ error, data }) {
        if (data) {
            this.salutationOptions = data.values.map(item => ({
                label: item.label,
                value: item.value
            }));
            this.errorMessage = '';
        } else if (error) {
            this.errorMessage = 'Error fetching salutation picklist values. Please contact support.';
        }
    }

    //main launguage picklist values
    @wire(getPicklistValues, {
        recordTypeId: '$contactMetadata.data.defaultRecordTypeId',
        fieldApiName: MAINLANGUAGE_FIELD
    })
    wiredmainLanguageOptions({ error, data }) {
        if (data) {
            this.mainLanguageOptions = data.values.map(item => ({
                label: item.label,
                value: item.value
            }));
            this.errorMessage = '';
        } else if (error) {
            this.errorMessage = 'Error fetching main launguage picklist values. Please contact support.';
        }
    }

    //Seniority level picklist values
    @wire(getPicklistValues, {
        recordTypeId: '$contactMetadata.data.defaultRecordTypeId',
        fieldApiName: SENIORITYLEVEL_FIELD
    })
    wiredseniorityLevelOptions({ error, data }) {
        if (data) {
            this.seniorityLevelOptions = data.values.map(item => ({
                label: item.label,
                value: item.value
            }));
            this.errorMessage = '';
        } else if (error) {
            this.errorMessage = 'Error fetching Seniority level picklist values. Please contact support.';
        }
    }

    //get Existing Contact Signer
    @wire(getExistingContactSigner, { contractVersionId: '$contractverid' })
    wiredContactSigner({ error, data }) {
         if (this.omniJsonData?.FX_ContactId || this.fxContactid) {
            return;
        }

        if (data) {
            this.selectedContactId = data.Id;
            this.selectedContactName = data.Name;
            this.searchKey = data.Name;
            this.selectedEmail = data.Email;
            this.selectedPhone = data.Phone;
            this.showCreateNew = false;
            this.errorMessage = '';
            //contact ID is passed to Omniscript if user not selecting any contact.    
            this.omniApplyCallResp({
                FX_ContactId: data.Id,
                TABLK_ContactSigner: data.Name,
                FX_searchKey: data.Name,
                FX_selectedEmail: data.Email,
                FX_selectedPhone: data.Phone
            });

        } /*else{
            
            this.selectedContactId = null;
            this.selectedContactName = '';
            this.searchKey = '';
            this.selectedEmail = '';
            this.selectedPhone = '';
            this.showCreateNew = false;
            this.errorMessage = 'Unable to get the Existing contact signer. Please contact support.';
            this.omniApplyCallResp({
                FX_ContactId: null,
                TABLK_ContactSigner: ''
            });
        }*/
    }
    
    //Search contacts
    handleSearch(event) {
        const newSearchKey = event.target.value;

        if (this.selectedContactId && (newSearchKey === this.selectedContactName || newSearchKey === this.searchKey)) {
            return;
        }

        if (newSearchKey === this.searchKey) {
            return;
        }

        this.searchKey = newSearchKey;

        // Clear ONLY if user edits the value
        this.selectedContactId = null;
        this.selectedContactName = '';
        this.selectedEmail = '';
        this.selectedPhone = '';

        this.omniApplyCallResp({
            FX_ContactId: null,
            TABLK_ContactSigner: ''
        });

        if (!newSearchKey || newSearchKey.trim().length === 0) {
            this.contacts = [];
            this.showCreateNew = false;
            return;
        }

        /*if (newSearchKey.length > 1) {
            searchContacts({
                contractVersionId: this.contractverid,
                cpid: this.cpid,
                keyword: newSearchKey
            })
            .then(result => {
                this.contacts = result.map(c => ({
                    ...c,
                    cssClass: 'contact-item'
                }));
                console.log('Typed Contacts:', JSON.stringify(this.contacts));
                this.showCreateNew = result.length === 0;
            });
        }*/
       const lowerKey = newSearchKey.toLowerCase();

    this.contacts = (this.allContacts || []).filter(c =>
        c.Name?.toLowerCase().includes(lowerKey) ||
        c.Email?.toLowerCase().includes(lowerKey)
    ).map(c => ({
        ...c,
        cssClass: 'contact-item'
    }));

    this.showCreateNew = this.contacts.length === 0;
    }

    handleFocus() {
        console.log('handleFocus:'+this.contractverid +''+ this.cpid);
    /*if (this.searchKey && this.searchKey.length > 1) {
        return; 
    }*/
    if (!this.allContacts || this.allContacts.length === 0) {
        this.fetchContacts('', true);
    } else {
        this.contacts = this.allContacts;
    }
}
handleBlur() {
    console.log('handleBlur');
    // Delay needed so click on dropdown still works
    setTimeout(() => {
        this.contacts = [];
        this.showCreateNew = false;
    }, 200);
    
}
    connectedCallback() {
        const data = this.omniJsonData || {};
        this.selectedContactId = data?.FX_ContactId || this.fxContactid;
        this.selectedContactName = data?.TABLK_ContactSigner || this.fxContactname;
        this.searchKey = data?.FX_searchKey || this.fxsearchKey || '';
        this.selectedEmail = data?.FX_selectedEmail || this.fxEmail || '';
        this.selectedPhone = data?.FX_selectedPhone || this.fxPhone || '';
        this.showCreateNew = false;
    }
    fetchContacts(keyword = '', isInitialLoad = false) {
        console.log('-->'+this.contacts);
        console.log('key--'+keyword+'--'+isInitialLoad);
    if (isInitialLoad && this.contacts.length > 0) {
        return;
    }
    this.isLoading = true;
    searchContacts({
        contractVersionId: this.contractverid,
        cpid: this.cpid,
        keyword: keyword
    })
    .then(result => {
        this.allContacts = result; // store master list

        this.contacts = result.map(cont => ({
            ...cont,
            cssClass: 'contact-item'
        }));

        this.showCreateNew = result.length === 0;
    })
    .catch(error => {
        console.error('Error fetching contacts', error);
    })
    .finally(() => {
        this.isLoading = false;
    });
}

    //Contact Selection based in search
    handleSelectContact(event) {
        const contactId = event.currentTarget.dataset.id;
        const selected = this.contacts.find(c => c.Id === contactId);
        if (selected) {
            this.selectedContactId = selected.Id;
            this.selectedContactName = selected.Name;
            this.searchKey = selected.Name;
            this.selectedEmail = selected.Email;
            this.selectedPhone = selected.Phone;
            //Pass data to Omsnicript
            this.omniApplyCallResp({
                FX_ContactId: selected.Id,
                TABLK_ContactSigner: selected.Name,
                FX_searchKey : selected.Name,
                FX_selectedEmail : selected.Email,
                FX_selectedPhone : selected.Phone,
            });
        }else {
            // When selection is cleared (e.g., user removed contact)
            this.selectedContactId = null;
            this.selectedContactName = '';
            this.selectedEmail = '';
            this.selectedPhone = '';
            this.searchKey = '';

            this.omniApplyCallResp({
                FX_ContactId: null,
                TABLK_ContactSigner: ''
            });
        }

        // Clear dropdown after selection
        this.contacts = [];
        this.showCreateNew = false;
    }

    //Search Accounts on Model Popup
    handleAccountSearch(event) {
        const newSearchKey = event.target.value;
        this.accsearchKey = newSearchKey;

        // Clear previous selection
        this.selectedAccountId = '';
        this.accountName = '';

        // Hide dropdown if search is empty
        if (!newSearchKey || newSearchKey.trim().length === 0) {
            this.accounts = [];
            return;
        }

        // Fetch matching accounts
        if (newSearchKey.length > 1) {
            searchAccounts({ contractVersionId: this.contractverid, cpid :this.cpid, keyword: newSearchKey })
                .then(result => {
                     if (result && result.accounts) {

                        this.allowedAccountIds = result.allowedAccountIds;
                        this.accounts = result.accounts.map(account => ({
                            ...account,
                            cssClass: 'account-item'
                        }));
                        this.noResultsFound = (this.accounts.length === 0);
                        console.log('noResultsFound', this.noResultsFound)

                        //Clear any previous error
                        const accountInput = this.template.querySelector('[data-id="AccountName"]');
                        if (accountInput) {
                            accountInput.setCustomValidity('');
                            accountInput.reportValidity();
                        }
                    } 
                })
                .catch(() => {
                    this.accounts = [];
                    this.noResultsFound = true;
                });
        }
    }

    //Account Selection based in search    
    handleSelectAccount(event) {
        const accountId = event.currentTarget.dataset.id;
        this.selectedAccountId = accountId;

        const selected = this.accounts.find(a => a.Id === accountId);
        if (selected) {
				if (selected.Crt_Client_Status__c == 'New') {
					const accountInput = this.template.querySelector('[data-id="AccountName"]');
                    if (accountInput) {
                        accountInput.setCustomValidity('Account status should not be "New".');
                        accountInput.reportValidity();
                    }                    
                }
				this.accountName = selected.Name;
				this.accsearchKey = selected.Name;
				// Check if selected Account is NOT from allowed accounts
				/*if (this.allowedAccountIds &&!this.allowedAccountIds.includes(selected.Id)) {
					// Show warning 
					this.errorMessage = '⚠️ You are about to create a contact not related to the client or agency accounts';

				} else {
				this.errorMessage = null;
			}*/

        }

        // Clear dropdown after selection
        this.accounts = [];
    }


    openModal() {
        this.isModalOpen = true;
        this.errorMessage = '';
        
    }

    closeModal() {
        this.isModalOpen = false;
        this.errorMessage = '';
        this.newContact = {};
        this.showCreateNew = false;
        this.accsearchKey='';
    }

    //on contact creation model popup, field value will hold when input change
    handleInputChange(event) {
        const field = event.target.dataset.field;
        let value = event.target.value;

        // Clear custom validity if user is editing the LastName field
         if (field === 'LastName') {
            event.target.setCustomValidity('');
        }

        // Clear custom validity if user is editing the email field
        if (field === 'Email') {
            event.target.setCustomValidity('');
        }
        
        //Phone Rejex (Ex : (5555)-555-555)
        if (field === 'Phone') {
            const digits = value.replace(/\D/g, '');

            // Allow clearing the field
            if (digits.length === 0) {
                event.target.value = '';
                this.newContact[field] = '';
                return;
            }

            // Only format if user is adding digits
            if (digits.length > this.newContact[field]?.length) {
                const trimmed = digits.slice(0, 10);

                let formatted = trimmed;
                if (trimmed.length >= 6) {
                    formatted = `(${trimmed.slice(0, 3)}) ${trimmed.slice(3, 6)}-${trimmed.slice(6)}`;
                } else if (trimmed.length >= 3) {
                    formatted = `(${trimmed.slice(0, 3)}) ${trimmed.slice(3)}`;
                } else {
                    formatted = `(${trimmed}`;
                }

                event.target.value = formatted;
                this.newContact[field] = trimmed;
            } else {
                this.newContact[field] = digits;
            }
        } else {
            this.newContact[field] = value;
        }
    }

    //Create contact When no Contact available on search 
    createContact() {
        if (this.noResultsFound) {
            const accountInput = this.template.querySelector('[data-id="AccountName"]');
            if (accountInput) {
                accountInput.setCustomValidity('Please select a valid Account from the list.');
                accountInput.reportValidity();
            }
            return; 
        }
        const inputs = this.template.querySelectorAll('lightning-input, lightning-combobox');
        let isValid = true;

        inputs.forEach(input => {
            if (!input.checkValidity()) {
                input.reportValidity();
                isValid = false;
            }
        });

        if (!isValid) {
            return;
        }

        this.isLoading = true;

        const fields = {};
        fields[SALUTATION_FIELD.fieldApiName] = this.newContact.Salutation;
        fields[FIRSTNAME_FIELD.fieldApiName] = this.newContact.FirstName;
        fields[LASTNAME_FIELD.fieldApiName] = this.newContact.LastName;
        fields[EMAIL_FIELD.fieldApiName] = this.newContact.Email;
        fields[PHONE_FIELD.fieldApiName] = this.newContact.Phone;
        fields[TITLE_FIELD.fieldApiName] = this.newContact.JobTitle;
        fields[DESCRIPTION_FIELD.fieldApiName] = this.newContact.Notes;
        fields[MAILINGSTREET_FIELD.fieldApiName] = this.newContact.MailingStreet;
        fields[MAILINGCITY_FIELD.fieldApiName] = this.newContact.City;
        fields[MAILINGSTATE_FIELD.fieldApiName] = this.newContact.State;
        fields[MAILINGPOSTALCODE_FIELD.fieldApiName] = this.newContact.PostalCode;
        fields[MAILINGCOUNTRY_FIELD.fieldApiName] = this.newContact.Country;
        fields[ACCOUNTID_FIELD.fieldApiName] = this.selectedAccountId;
        fields[MAINLANGUAGE_FIELD.fieldApiName] = this.newContact.MainLanguage;
        fields[SENIORITYLEVEL_FIELD.fieldApiName] = this.newContact.SeniorityLevel;
        fields[CONTACTSTATUS_FIELD.fieldApiName] = 'Active'; // IITINC-6925 (adding Contact Status = Active)

        const recordInput = {
            apiName: CONTACT_OBJECT.objectApiName,
            fields
        };

        createRecord(recordInput)
            .then(contact => {
                this.isLoading = false;
                this.closeModal();
                this.searchKey = contact.fields.FirstName.value + ' ' + contact.fields.LastName.value;
                this.selectedEmail = contact.fields.Email.value;
                this.selectedPhone = contact.fields.Phone.value;
                this.newContactSignerId = contact.id;
                this.omniApplyCallResp({
                    FX_ContactId: this.newContactSignerId,
                    TABLK_ContactSigner: this.searchKey,
                });
                this.contacts = [];
                this.showCreateNew = false;
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Contact created successfully!',
                        variant: 'success'
                    })
                );
            })
            .catch(error => {
                console.log('Error Contact -->'+JSON.stringify(error));
                this.isLoading = false;
                let errorMessage = 'Please check the fields and try again.';
                let handled = false;

                if (error?.body?.output?.errors?.[0]?.message) {
                    const duplicateMessage = error.body.output.errors[0].message;

                    if (duplicateMessage.includes('same Email Address')) {
                        const emailInput = this.template.querySelector('[data-field="Email"]');
                        if (emailInput) {
                            emailInput.setCustomValidity("We’ve found an existing Contact or Lead with the same Email Address. Please use the existing one instead.");
                            emailInput.reportValidity();
                            handled = true;
                        }
                    } else if (duplicateMessage.toLowerCase().includes('duplicate')) {
                        const lastNameInput = this.template.querySelector('[data-field="LastName"]');
                        if (lastNameInput) {
                            lastNameInput.setCustomValidity("We’ve found an existing Contact or Lead with the same Last Name Address. Please use the existing one instead.");
                            lastNameInput.reportValidity();
                            handled = true;
                        }
                    }else {
                        errorMessage = duplicateMessage;
                    }
                }

                if (!handled) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: errorMessage,
                            variant: 'error'
                        })
                    );
                }
            });

        }
 
}