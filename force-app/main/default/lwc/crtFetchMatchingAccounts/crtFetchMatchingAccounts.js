import { api, track, wire, LightningElement } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';
import { getRecord,getFieldValue } from 'lightning/uiRecordApi';

import NAME_FIELD from "@salesforce/schema/Account.Name";
import CURRENCYISOCODE_FIELD from "@salesforce/schema/Account.CurrencyIsoCode";
import CLIENTSTATUS_FIELDS from "@salesforce/schema/Account.Crt_Client_Status__c";

const FIELDS = [
    NAME_FIELD,CURRENCYISOCODE_FIELD,CLIENTSTATUS_FIELDS
 ];

export default class CrtFetchMatchingAccounts extends OmniscriptBaseMixin(LightningElement) {
    @api accounts;
    @api accountType;
    @api existingAccountId;
    @api showMatchingCmp;
    
    @track outerCardTitle;
    @track disabled = false;
    @track buttonLabel = "Select";
    @track accountId;
    @track selectedExistingAccount = {};
    @track accountRecordPickerTitle = "Choose from existing Accounts";

    filter = {};

    @track selectedAccountNames = [];

    @wire(getRecord, { recordId: '$accountId', fields: FIELDS })
    account({error, data}){
        if(data){
            this.selectedExistingAccount = {};
            this.selectedExistingAccount.Name = getFieldValue(data, NAME_FIELD);
            this.selectedExistingAccount.CurrencyIsoCode = getFieldValue(data, CURRENCYISOCODE_FIELD);
            this.selectedExistingAccount.ClientStatus =  getFieldValue(data,CLIENTSTATUS_FIELDS);
            this.omniApplyCallResp({"selectedExistingAccount": this.selectedExistingAccount});
        }
    }

    connectedCallback() {
        if(this.showMatchingCmp) {
            this.accountRecordPickerTitle = "(OR) " + this.accountRecordPickerTitle;
        }
        let accountsLength = this.accounts ? this.accounts?.length : 0;
        this.outerCardTitle = "We've found " + accountsLength + " Accounts matching your lead information.";

        this.filter = {
            criteria: [
                {
                    fieldPath: 'Type',
                    operator: 'eq',
                    value: this.accountType
                }            
            ]
        };
    }

    selectAccount(event) {
        let currentAccId = event.currentTarget.dataset.id;
        
        this.accounts.forEach((acc) => {
            let element = this.template.querySelector("[data-id='"+acc.Id+"']");
            if(acc.Id !== currentAccId) {
                element.disabled = !element.disabled;
            } else {
                element.label = element.label === "Selected" ? "Select" : "Selected";
            }
            if(acc.Id === currentAccId) {
                if(element.label === "Selected") {
                    this.existingAccountId = currentAccId;
                    element.variant = "brand";
                    this.selectedExistingAccount = acc;
                } else {
                    this.existingAccountId = null;
                    element.variant = "brand-outline";
                    this.selectedExistingAccount = null;
                }
            } 
        });

        let existingAccElement = this.template.querySelector("[data-id='existingAccount']");
        existingAccElement.disabled = !existingAccElement.disabled;

        this.omniApplyCallResp({"ExistingAccountId":this.existingAccountId});
        this.omniApplyCallResp({"selectedExistingAccount": this.selectedExistingAccount});        
    }

    handleRecordChange(event) {
        this.accountId = event.detail.recordId;
       
        if(this.accountId) {
            this.existingAccountId = this.accountId;
        } else {
            this.existingAccountId = null;
            this.selectedExistingAccount = null;        
        }

        if(this.accounts) {
            this.accounts.forEach((acc) => {
                let element = this.template.querySelector("[data-id='"+acc.Id+"']");
                element.disabled = !element.disabled;
            });
        }

        this.omniApplyCallResp({"ExistingAccountId":this.existingAccountId});
        this.omniApplyCallResp({"selectedExistingAccount": this.selectedExistingAccount});
    }
}