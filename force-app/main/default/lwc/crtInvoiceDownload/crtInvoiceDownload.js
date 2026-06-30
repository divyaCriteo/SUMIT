import { LightningElement, api, track } from 'lwc';
import { FlowNavigationFinishEvent} from 'lightning/flowSupport';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import downloadInvoicePdf from '@salesforce/apex/Crt_InvoiceDownload_WS.downloadInvoicePdf';

import crt_invoicedownload_success from '@salesforce/label/c.crt_invoicedownload_success';
import crt_invoicedownload_success_text from '@salesforce/label/c.crt_invoicedownload_success_text';
import crt_invoicedownload_error from '@salesforce/label/c.crt_invoicedownload_error';
import crt_invoicedownload_error_text from '@salesforce/label/c.crt_invoicedownload_error_text';
import crt_invoicedownload_error_text_no_invoice from '@salesforce/label/c.crt_invoicedownload_error_text_no_invoice';

export default class crtInvoiceDownload extends LightningElement {
    labels = {
        success: crt_invoicedownload_success,
        success_text: crt_invoicedownload_success_text,
        error: crt_invoicedownload_error,
        error_text: crt_invoicedownload_error_text,
        error_text_no_invoice: crt_invoicedownload_error_text_no_invoice
    };

    _recordId;

    @api recordId;

    @api documentUrl;

    _initialized = false;

    connectedCallback() {
        if (this._initialized) return;
        if (this.documentUrl != null) {
            this._initialized = true;
            this.downloadPdf();
        } else {
            this.showToast(this.labels.error, this.labels.error_text_no_invoice, 'error');
            this.closeQuickAction();
        }
    }

    @track isLoading = false;

    async downloadPdf() {
        this.isLoading = true;
        
        try {
            const result = await downloadInvoicePdf({ invoiceUri: this.documentUrl });

            if (result.success) {
                const byteCharacters = atob(result.base64Data);
                const byteArrayBuffer = new ArrayBuffer(byteCharacters.length);
                const byteArray = new Uint8Array(byteArrayBuffer);
                
                for (let i = 0; i < byteCharacters.length; i++) {
                    byteArray[i] = byteCharacters.charCodeAt(i);
                }
                
                const blob = new Blob([byteArrayBuffer], { type: result.contentType });
                
                const url = window.URL.createObjectURL(blob);
                const a = document.createElement('a');
                a.href = url;
                a.download = result.fileName;
                a.style.display = 'none';
                document.body.appendChild(a);
                a.click();
                
                window.URL.revokeObjectURL(url);
                document.body.removeChild(a);

                this.showToast(this.labels.success, this.labels.success_text, 'success');
                this.closeQuickAction();
            } else {
                throw new Error(result.errorMessage);
            }
        } catch (err) {
            console.error(this.labels.error_text, err);
            this.showToast(this.labels.error, this.labels.error_text, 'error');
            this.closeQuickAction();
        } finally {
            this.isLoading = false;
        }
    }

    closeQuickAction() {
        this.dispatchEvent(new FlowNavigationFinishEvent());
    }
    
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title,
            message,
            variant,
            mode: 'dismissable'
        }));
    }
}