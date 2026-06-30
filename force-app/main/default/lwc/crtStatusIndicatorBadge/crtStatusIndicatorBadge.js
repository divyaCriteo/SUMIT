import { LightningElement, api } from 'lwc';

export default class CrtStatusIndicatorBadge extends LightningElement {

    @api label;
    @api variant;
    @api title;

    get computedContainerClass() {
        return `badge-container ${this.variant || ''}`;
    }
}