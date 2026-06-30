import { LightningElement, api } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';

export default class CrtSummaryTitle extends OmniscriptBaseMixin(LightningElement) {
    @api icon;
    @api line1;
    @api line2;
}