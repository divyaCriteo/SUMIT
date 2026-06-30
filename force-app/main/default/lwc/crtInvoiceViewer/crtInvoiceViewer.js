import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';

// Importujemy pole z external object
import PDF_LINK_FIELD from '@salesforce/schema/Crt_Invoice__c.Crt_Pdf_Link__c';

export default class CrtInvoiceViewer extends LightningElement {
    @api recordId;
    pdfLink;
    error;

    @wire(getRecord, { recordId: '$recordId', fields: [PDF_LINK_FIELD] })
    wiredRecord({ error, data }) {
        if (data) {
            this.pdfLink = data.fields.Crt_Pdf_Link__c.value;
            this.error = undefined;
        } else if (error) {
            this.error = error.body?.message || 'Nie udało się pobrać rekordu';
            this.pdfLink = undefined;
        }
    }
}