import { LightningElement, api } from 'lwc';

export default class CrtOmniFinalTitle extends LightningElement {
    @api icon;
    @api line1;
    @api line2;
    @api backgroundColor;
    @api foregroundColor;
    @api iconSize;

    connectedCallback() {
		var host = this.template.host.style;
        if (this.backgroundColor) host.setProperty('--slds-c-icon-color-background', this.backgroundColor);
        if (this.foregroundColor) host.setProperty('--slds-c-icon-color-foreground-default', this.foregroundColor);
	}
}