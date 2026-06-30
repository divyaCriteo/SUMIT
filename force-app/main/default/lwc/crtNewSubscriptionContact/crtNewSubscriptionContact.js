import { LightningElement, api, wire, track } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import CONTACT_EMAIL from '@salesforce/schema/Contact.Email';
import CONTACT_STATUS from '@salesforce/schema/Contact.vlocity_cmt__Status__c';
import CONTACT_TYPE from '@salesforce/schema/Contact.CRT_Contact_Type__c';

import searchActiveContacts from '@salesforce/apex/CrtContactLookupController.searchActiveContacts';
import getHeader from '@salesforce/apex/Crt_NewScrModalController.getHeader';
import getImpactedSubscriptions from '@salesforce/apex/Crt_NewScrModalController.getImpactedSubscriptions';
import saveFromModal from '@salesforce/apex/Crt_NewScrModalController.saveFromModal';
import createContactFromModal from '@salesforce/apex/Crt_NewScrModalController.createContactFromModal';


const CONTACT_FIELDS = [CONTACT_EMAIL, CONTACT_STATUS, CONTACT_TYPE];

export default class CrtNewSubscriptionContact extends LightningElement {
    @api recordId;

    isCreatingContact = false;

    @track isOpen = false;

    @api open() {
        this.isOpen = true;
    }

    @api close() {
        this.isOpen = false;
        this.resetAllDependentData();//Reset
        this.searchTerm = '';
        this.results = [];
        this.isCreatingContact = false;
        this.resetNewContactForm(); //RESET New contact values
        this.createdContactId = null;

        this.dispatchEvent(new CustomEvent('close'));
    }

    @track contactId;
    @track contactEmail = '';
    @track contactStatus = '';
    @track contactType = '';
    @track selectedBillContactRole = null;

    @track impactedSubs = [];
    @track impactedError;
    @track isSaving = false;


    pageSize = 50;
    currentPage = 1;

    allImpactedSubs = [];   // full data

    isLoading = false;

    subscriptionLabel = '—';
    subscriptionStatus = '';
    directOALabel = '—';
    clientLELabel = '—';
    Who = '—';
    indirectOALabel = '—';
    agencyLELabel = '—';
    validationMessage = '';

    searchTerm = '';
    results = [];
    isDropdownOpen = false;
    debounceId;

    @track isCreatingLoading = false;

    get hasResults() {
        return this.results && this.results.length > 0;
    }

    isNewlyCreatedContact = false;
    createdContactId = null;

    newContact = { firstName: '', lastName: '', email: '' };

    get newContactRow() {
        return { id: 'NEW_CONTACT', name: 'New contact' };
    }

    handleBackToSearch() {
        this.isCreatingContact = false;
        this.searchTerm = '';
        this.results = [];
        this.isDropdownOpen = false;
        this.isCreatingContact = false;
        this.isNewlyCreatedContact = false;
        this.newContact = { firstName: '', lastName: '', email: '', type: '' };

    }

    handleFirstNameChange(event) {
        this.newContact = { ...this.newContact, firstName: event.target.value };
    }
    handleLastNameChange(event) {
        this.newContact = { ...this.newContact, lastName: event.target.value };
    }
    handleEmailChange(event) {
        this.newContact = { ...this.newContact, email: event.target.value };
    }

    handleContactTypeChange(event) {
        const selectedType = event.detail.value;

        //Validate against "Who receives the bill"
        if (!this.isContactTypeAllowed(selectedType)) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Invalid Contact Type',
                    message: 'Bill contact type not consistent with subscription Who receives the bill?',
                    variant: 'error'
                })
            );

            //Reset invalid selection
            this.newContact = { ...this.newContact, type: null };

            const combobox = this.template.querySelector('.contact-type-combobox');
            if (combobox) {
                combobox.value = null;
            }

            return;
        }
        this.newContact = { ...this.newContact, type: selectedType };
    }


    get contactTypeOptions() {
        return [
            { label: 'Direct', value: 'Direct' },
            { label: 'Indirect', value: 'Indirect' }
        ];
    }

    async handleCreateContact() {
        if (!this.validateFields()) {
            return;
        }

        this.isCreatingLoading = true;

        try {
            const result = await createContactFromModal({
                firstName: this.newContact.firstName,
                lastName: this.newContact.lastName,
                email: this.newContact.email,
                contactType: this.newContact.type
            });

            if (result) {
                this.contactId = result.contactId;
                this.searchTerm = result.fullName;

                this.contactEmail = result.email;
                this.contactStatus = result.status;
                this.contactType = result.type;

                this.createdContactId = result.contactId;

                this.isCreatingContact = false;

                //RESET New contact values
                this.resetNewContactForm();
            }

        } catch (e) {
            console.error('Create contact error', e);
            let message = 'Error creating contact';
            // Handle Duplicate Rule Errors
            if (e?.body?.pageErrors?.length) {
                const duplicateError = e.body.pageErrors.find(
                    err => err.statusCode === 'DUPLICATES_DETECTED'
                );

                if (duplicateError) {
                    message = duplicateError.message;
                }
            }
            if (e?.body?.message) {
                message = e.body.message;
            } else if (e?.message) {
                message = e.message;
            }

            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: message,
                    variant: 'error',
                })
            );
        } finally {
            this.isCreatingLoading = false;
        }
    }

    get showBillContactRoleSection() {

        // NEW CONTACT FLOW
        if (this.contactId && this.createdContactId && this.contactId === this.createdContactId) {
            return true;
        }

        // EXISTING CONTACT FLOW
        return !!this.contactId
            && !!this.contactType
            && this.isContactTypeAllowed();
    }


    get billContactRoleOptions() {
        const who = (this.Who || '').toLowerCase();
        const type = (this.contactType || '').toLowerCase();

        // EXISTING CONTACT FLOW
        const opts = [];
        if(!this.createdContactId){
            opts.push({ label: 'Subscription', value: 'Subscription' }); //added in https://criteo.atlassian.net/browse/SF1-29370
        }

        const isDirect = type === 'direct';
        const isIndirect = type === 'indirect';

        const whoClient = who === 'client only';
        const whoAgency = who === 'agency only';
        const whoBoth = who === 'client & agency';

        if (isDirect) {
            if ((whoClient || whoBoth) && this.directOALabel !== '—') {
                opts.push({ label: 'Direct OA', value: 'DirectOA' });
            }
            if ((whoClient || whoBoth) && this.clientLELabel !== '—') {
                opts.push({ label: 'Client LE', value: 'ClientLE' });
            }
        }

        if (isIndirect) {
            if ((whoAgency || whoBoth) && this.indirectOALabel !== '—') {
                opts.push({ label: 'Indirect OA', value: 'IndirectOA' });
            }
            if ((whoAgency || whoBoth) && this.agencyLELabel !== '—') {
                opts.push({ label: 'Agency LE', value: 'AgencyLE' });
            }
        }

        return opts;
    }

    get showImpactedSubscriptions() {
        return (
            this.selectedBillContactRole &&
            this.selectedBillContactRole !== 'Subscription'
        );
    }

    handleBillContactRoleChange(event) {
        this.selectedBillContactRole = event.detail.value;

        this.currentPage = 1;
        this.allImpactedSubs = [];
        this.impactedSubs = [];
        this.impactedError = null;

        if (this.effectiveRole) {
            this.loadImpactedSubscriptions();
        }
    }

    get canShowSave() {
        return !!this.selectedBillContactRole;
    }

    get hasImpactedSubs() {
        return (this.impactedSubs || []).length > 0;
    }

    handleSearchInput(event) {
        const value = event.target.value;
        this.searchTerm = value;

        if (this.contactId) {
            this.contactId = null;
            this.createdContactId = null;
            this.selectedBillContactRole = null;
            this.resetContact();
        }

        this.isCreatingContact = false;

        if (!value || value.trim() === '') {
            this.results = [];
            this.isDropdownOpen = false;
            this.resetAllDependentData();
            return;
        }

        if (value.trim().length < 2) {
            this.results = [];
            this.isDropdownOpen = false;
            return;
        }

        window.clearTimeout(this.debounceId);
        this.debounceId = window.setTimeout(() => this.runSearch(), 250);
    }

    handleFocus() {
        if ((this.searchTerm || '').trim().length >= 2 && this.results.length) {
            this.isDropdownOpen = true;
        }
    }

    handleBlur() {
        // If user is in "create contact" mode, don't close immediately
        if (this.isCreatingContact) return;

        // Delay closing to allow click events (like selecting dropdown items)
        window.setTimeout(() => {
            this.isDropdownOpen = false;
        }, 400);
    }

    handleClear(event) {
        event.preventDefault();
        event.stopPropagation();

        this.searchTerm = '';
        this.results = [];
        this.contactId = null;
        this.isDropdownOpen = false;
        this.isCreatingContact = false;

        //Reset
        this.resetAllDependentData();

        const input = this.template.querySelector('lightning-input');
        if (input) {
            input.value = '';
        }
    }

    async runSearch() {
        const term = (this.searchTerm || '').trim();
        if (term.length < 2) {
            this.results = [];
            this.isDropdownOpen = false;
            return;
        }

        try {
            this.results = await searchActiveContacts({ searchTerm: term, limitSize: 20 });
            this.isDropdownOpen = true;
        } catch (e) {
            this.results = [];
            this.isDropdownOpen = false;
        }
    }

    async handleSave() {
        if (!this.recordId || !this.contactId || !this.selectedBillContactRole) {
            this.dispatchEvent(new ShowToastEvent({
                title: 'Error',
                message: 'Missing subscription/contact/role.',
                variant: 'error'
            }));
            return;
        }

        this.isSaving = true;

        try {
            const result = await saveFromModal({
                subscriptionId: this.recordId,
                contactId: this.contactId,
                selectedBillContactRole: this.selectedBillContactRole
            });

            if (result?.success) {
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Saved',
                    message: result.message || 'Saved.',
                    variant: 'success'
                }));
                this.close();

                //Refresh the subscription record page
                window.location.reload();
                return;
            }

            this.dispatchEvent(new ShowToastEvent({
                title: 'Error',
                message: result?.message || 'Save failed.',
                variant: 'error'
            }));
        } catch (e) {
            const msg = e?.body?.message || e?.message || JSON.stringify(e);
            console.error('[SAVE] apex exception:', msg);
            this.dispatchEvent(new ShowToastEvent({
                title: 'Error',
                message: msg,
                variant: 'error'
            }));
        } finally {
            this.isSaving = false;
        }
    }

    handleSelect(event) {
        event.preventDefault();

        const selectedId = event.currentTarget?.dataset?.id;

        if (selectedId === 'NEW_CONTACT') {
            this.isCreatingContact = true;
            this.isDropdownOpen = false;
            this.results = [];
            this.searchTerm = '';

            //RESET New contact values
            this.resetNewContactForm();
            return;
        }

        const selected = (this.results || []).find(x => x.id === selectedId);
        if (selected) {
            this.contactId = selected.id;
            this.searchTerm = selected.name;
            this.contactEmail = selected.email;
            this.contactType = selected.type;
            this.contactStatus = selected.status;

            if (selected.id !== this.createdContactId) {
                this.createdContactId = null;
            }


        }

        this.results = [];
        this.isDropdownOpen = false;
    }

    resetContact() {
        this.contactEmail = '';
        this.contactStatus = '';
        this.contactType = '';
    }

    isContactTypeAllowed(typeOverride) {
        const who = (this.Who || '').toLowerCase();
        const type = (typeOverride || this.contactType || '').toLowerCase();

        const isDirect = type === 'direct';
        const isIndirect = type === 'indirect';

        if (who === 'client only') return isDirect;
        if (who === 'agency only') return isIndirect;
        if (who === 'client & agency') return isDirect || isIndirect;

        return true;
    }

    columns = [
        { label: 'Name', fieldName: 'name' },
        { label: 'Who receives the bill?', fieldName: 'whoReceivesBill' },
        { label: 'Client LE', fieldName: 'clientLEName' },
        { label: 'Agency LE', fieldName: 'agencyLEName' },
        { label: 'Status', fieldName: 'status' }
    ];

    get effectiveRole() {
        return this.selectedBillContactRole && this.selectedBillContactRole !== 'Subscription'
            ? this.selectedBillContactRole
            : null;
    }

    async loadImpactedSubscriptions() {
        this.isLoading = true;

        try {
            const data = await getImpactedSubscriptions({
                subscriptionId: this.recordId,
                selectedBillContactRole: this.effectiveRole,
                contactId: this.contactId
            });

            // Deduplicate safety
            const map = new Map();
            (data || []).forEach(x => map.set(x.id, x));

            // Always include the current subscription in the impacted list
            if (this.recordId && !map.has(this.recordId)) {
                map.set(this.recordId, {
                    id: this.recordId,
                    name: this.subscriptionLabel,
                    whoReceivesBill: this.Who,
                    clientLEName: this.clientLELabel,
                    agencyLEName: this.agencyLELabel,
                    status: this.subscriptionStatus
                });
            }

            this.allImpactedSubs = Array.from(map.values());

            this.updateVisibleRecords();

        } catch (error) {
            console.error('Error loading impacted subscriptions:', error);
            this.impactedError = error;
        }

        this.isLoading = false;
    }

    updateVisibleRecords() {
        const end = this.currentPage * this.pageSize;
        this.impactedSubs = this.allImpactedSubs.slice(0, end);
    }

    handleLoadMore() {
        if (this.impactedSubs.length >= this.allImpactedSubs.length) {
            return;
        }

        this.currentPage++;
        this.updateVisibleRecords();
    }

    get hasMoreData() {
        return this.impactedSubs.length < this.allImpactedSubs.length;
    }

    @wire(getHeader, { subscriptionId: '$recordId' })
    wiredHeader({ data, error }) {
        if (data) {
            this.subscriptionLabel = data.subscriptionName || '—';
            this.subscriptionStatus = data.subscriptionStatus || '';
            this.Who = data.whoReceivesBill || '—';
            this.directOALabel = data.directOAName || '—';
            this.indirectOALabel = data.indirectOAName || '—';
            this.clientLELabel = data.clientLEName || '—';
            this.agencyLELabel = data.agencyLEName || '—';
        } else if (error) {
            console.error('wiredHeader error', JSON.stringify(error));
        }
    }

    @wire(getRecord, { recordId: '$contactId', fields: CONTACT_FIELDS })
    wiredContact({ data, error }) {
        if (data) {
            const status = data.fields.vlocity_cmt__Status__c?.value ?? '';
            if (status !== 'Active') {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Invalid Contact',
                        message: 'User can select ACTIVE Contacts only.',
                        variant: 'error'
                    })
                );
                this.contactId = null;
                this.searchTerm = '';
                this.resetContact();
                this.selectedBillContactRole = null;


                return;
            }

            this.contactEmail = data.fields.Email?.value ?? '';
            this.contactStatus = status;
            this.contactType = data.fields.CRT_Contact_Type__c?.value ?? '';
            this.selectedBillContactRole = null;

            if (this.contactId !== this.createdContactId && !this.isContactTypeAllowed()) {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Invalid Contact',
                        message: 'Bill contact type not consistent with subscription Who receives the bill?',
                        variant: 'error'
                    })
                );

                this.selectedBillContactRole = null;
                return;
            }
        } else if (error) {
            console.error('wiredContact error', JSON.stringify(error));
            this.resetContact();
        }
    }

    resetAllDependentData() {
        this.contactId = null;
        this.resetContact();

        this.selectedBillContactRole = null;
        this.impactedSubs = [];
        this.impactedError = null;
    }

    resetNewContactForm() {
        this.newContact = {
            firstName: '',
            lastName: '',
            email: '',
            type: ''
        };
    }

    get contactEmailLink() {
        return this.contactEmail ? 'mailto:' + this.contactEmail : '';
    }

    handleEmailClick(event) {
        event.stopPropagation();
    }

    validateFields() {
        const inputs = this.template.querySelectorAll('lightning-input, lightning-combobox');
        let isValid = true;

        inputs.forEach(input => {
            if (!input.checkValidity()) {
                input.reportValidity();
                isValid = false;
            }
        });

        return isValid;
    }

}