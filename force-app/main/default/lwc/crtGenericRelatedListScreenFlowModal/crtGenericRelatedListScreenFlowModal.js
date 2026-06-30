import { api, LightningElement } from 'lwc';

export default class CrtGenericRelatedListScreenFlowModal extends LightningElement {
    @api flowApiName;
    @api inputVariables;
    @api showModal = false;

    handleClose() {
        this.dispatchEvent(new CustomEvent('close'));
    }

    handleStatusChange(event) {
        if (event.detail.status === 'FINISHED' || event.detail.status === 'FINISHED_SCREEN') {
            this.dispatchEvent(new CustomEvent('finish'));
        }
    }
}