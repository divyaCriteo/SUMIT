import { LightningElement,api } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';
export default class CrtOSTextArea extends OmniscriptBaseMixin(LightningElement) {
    @api isRichText;
    @api label;
    @api val;
}