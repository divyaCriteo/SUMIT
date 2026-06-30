import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

export default class RedirectToCaseCreation extends NavigationMixin(LightningElement) {
    @api recordTypeId;
    @api recordId;
    @api parentId;

    connectedCallback() {
        var url = '';
        if(this.recordId && this.recordId.startsWith('001')){
            url = `/lightning/o/Case/new?recordTypeId=${this.recordTypeId}&defaultFieldValues=AccountId=${this.recordId}`;
            if(this.parentId) {
                url = `/lightning/o/Case/new?recordTypeId=${this.recordTypeId}&defaultFieldValues=AccountId=${this.recordId},ParentId=${this.parentId}`;
            }
        } else {
            url = `/lightning/o/Case/new?recordTypeId=${this.recordTypeId}`;
        }
        window.location.href = url;
    }
}