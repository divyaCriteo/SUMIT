import { LightningElement, api, wire} from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import NAME_FIELD from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Name';
import STATUS_FIELD from '@salesforce/schema/vlocity_cmt__ContractVersion__c.vlocity_cmt__Status__c';
import DOCSOURCE_FIELD from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_Document_Source__c';
import CP_FIELD from '@salesforce/schema/vlocity_cmt__ContractVersion__c.CRT_QuoteId__c';
import CP_DURATION from '@salesforce/schema/Quote.Crt_Duration__c';
export default class poc extends LightningElement {
        @api paramsJson;
        @api recordId;
        @wire(getRecord, { recordId: '$recordId', fields: [NAME_FIELD, STATUS_FIELD, DOCSOURCE_FIELD, CP_FIELD] })
        cv;

        @wire(getRecord, { recordId: '$cpId', fields: [CP_DURATION] })
        cp;

        get status(){
          return getFieldValue(this.cv.data, STATUS_FIELD);
        }
        get docSource(){
            return getFieldValue(this.cv.data, DOCSOURCE_FIELD);
        }
        get docSourceBlank(){
            return this.docSource === null || this.docSource === '' || this.docSource === undefined;
        }

        get cpId(){
            return getFieldValue(this.cv.data, CP_FIELD);
        }

        get cpDuration(){
            return getFieldValue(this.cp.data, CP_DURATION);
        }

        connectedCallback(){
            console.log('connectedCallback', this.paramsJson);
            let params = JSON.parse(this.paramsJson);
            console.log('roslina:' + params.roslina);
        }

}