import { LightningElement, api, track ,wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin, CurrentPageReference } from "lightning/navigation";

import getRemoveContext from '@salesforce/apex/Crt_RemoveBillingContactController.getRemoveContext';
import getImpactedSubscriptions from '@salesforce/apex/Crt_RemoveBillingContactController.getImpactedSubscriptions';
import removeApex from "@salesforce/apex/Crt_RemoveBillingContactController.remove";
//SF1-29401 - Start - Importing getHeader method to fetch the header value for the modal
import getHeader from '@salesforce/apex/Crt_NewScrModalController.getHeader';
//SF1-29401 - End
export default class CrtRemoveBillingContactModal extends NavigationMixin(LightningElement) {
    
    @track isOpen = false;
    @track isLoading = false;
    @track errorMessage;
    @track ctx;
    @track impactedRows = [];

     //SF1-29401 - Start - Adding Fields to be shown on the header
    @api recordId;
    subscriptionLabel = '—';
    directOALabel = '—';
    clientLELabel = '—';
    Who = '—';
    indirectOALabel = '—';
    agencyLELabel = '—';
     //SF1-29401 - End

    scrId;

    impactedColumns = [
        { label: 'Name', fieldName: 'name', type: 'text' },
        { label: 'Who Is Payor?', fieldName: 'whoIsPayor', type: 'text' },
        { label: 'Who receives the bill?', fieldName: 'whoReceivesBill', type: 'text' },
        { label: 'Client LE', fieldName: 'clientLe', type: 'text' },
        { label: 'Agency LE', fieldName: 'agencyLe', type: 'text' },
        { label: 'Status', fieldName: 'status', type: 'text' }
    ];

    @api
    open(scrId) {
        this.scrId = scrId;
        this.isOpen = true;
        this.errorMessage = null;
        this.ctx = null;
        this.impactedRows = [];
        this.loadContext();
    }

    closeModal() {
        this.isOpen = false;
    }

    handleCancel() {
        this.closeModal();
    }

    async loadContext() {
        this.isLoading = true;
        this.errorMessage = null;

        try {
            this.ctx = await getRemoveContext({ scrId: this.scrId });
            await this.loadImpacted();
        } catch (e) {
            this.errorMessage = this.normalizeError(e);
        } finally {
            this.isLoading = false;
        }
    }

    async loadImpacted() {
        try {
            const rows = await getImpactedSubscriptions({ scrId: this.scrId });
            this.impactedRows = (rows || []).map((r) => ({
                id: r.id || r.Id,
                name: r.name || r.Name,
                whoReceivesBill: r.whoReceivesBill || '',
                clientLe: r.clientLe || '',
                agencyLe: r.agencyLe || '',
                status: r.status || '',
                whoIsPayor: r.whoIsPayor || ''
            }));
        } catch (e) {
            this.errorMessage = this.normalizeError(e);
            this.impactedRows = [];
        }
    }

    async handleRemove() {
        console.log("REMOVE click, scrId=", this.scrId);

        if (!this.scrId) {
            this.errorMessage = "Missing SCR Id.";
            return;
        }

        this.isLoading = true;
        this.errorMessage = null;

        try {
            await removeApex({ scrId: this.scrId });
            console.log("REMOVE success");

            this.closeModal();

            window.location.assign(window.location.href);

        } catch (e) {
            console.error("REMOVE error", e);
            this.errorMessage = this.normalizeError(e);
        } finally {
            this.isLoading = false;
        }
    }

    normalizeError(err) {
        try {
            if (Array.isArray(err?.body)) {
                return err.body.map((e) => e.message).join(', ');
            }
            if (typeof err?.body?.message === 'string') {
                return err.body.message;
            }
            if (typeof err?.message === 'string') {
                return err.message;
            }
            return 'Unknown error.';
        } catch (e) {
            return 'Unknown error.';
        }
    }

    @wire(CurrentPageReference) pageRef;

     //SF1-29401 - Start - Adding wired method to fetch the header values for the modal
    @wire(getHeader, { subscriptionId: '$recordId' })
    wiredHeader({ data, error }) {
        if (data) {
            this.subscriptionLabel = data.subscriptionName || '—';
            this.Who = data.whoReceivesBill || '—';
            this.directOALabel = data.directOAName || '—';
            this.indirectOALabel = data.indirectOAName || '—';
            this.clientLELabel = data.clientLEName || '—';
            this.agencyLELabel = data.agencyLEName || '—';
        } else if (error) {
            console.error('wiredHeader error', JSON.stringify(error));
        }
    }
    //SF1-29401 - End
}