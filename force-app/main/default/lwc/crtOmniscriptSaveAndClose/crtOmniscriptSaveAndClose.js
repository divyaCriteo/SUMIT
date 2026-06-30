import { LightningElement, api } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';

export default class CrtOmniscriptSaveAndClose extends OmniscriptBaseMixin(LightningElement) {
    @api isChild;
    
    handleSaveClose() {
        if (this.isChild) {
            this.dispatchEvent(new CustomEvent('saveclose'));
        }
        else {
            this.omniUpdateDataJson(true);
            this.omniNextStep();
        }
    }
}