import { LightningElement, api } from 'lwc';

export default class CRT_TallCell extends LightningElement {
    @api value;
    @api url;
    @api isLink;
}