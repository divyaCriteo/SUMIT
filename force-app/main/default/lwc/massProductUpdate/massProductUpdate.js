import { LightningElement, api } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class MassProductUpdate extends LightningElement {

    @api recordIds; // selected Opportunity IDs

    connectedCallback() {

        if (!this.recordIds || this.recordIds.length === 0) {
            return;
        }

        const ids = this.recordIds.join(',');

        const url =
            '/apex/vlocity_cmt__OmniScriptUniversalPage'
            + '?OmniScriptType=CRT'
            + '&OmniScriptSubType=OppProductMassUpdate'
            + '&OmniScriptLang=English'
            + '&selectedIds=' + encodeURIComponent(ids);

        window.open(url, '_blank');

        this.dispatchEvent(new CloseActionScreenEvent());
    }
}