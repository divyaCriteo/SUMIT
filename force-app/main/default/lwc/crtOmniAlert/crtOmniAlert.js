import { LightningElement, api } from 'lwc';

export default class CrtOmniAlert extends LightningElement {
  @api icon;
  @api text;
  @api background;
  @api color;

  connectedCallback() {
    var host = this.template.host.style;
    host.setProperty('--backgroundColor', this.background);
    if (this.color) host.setProperty('--slds-c-icon-color-foreground-default', this.color);
  }
}