import { LightningElement } from 'lwc';
import search from "@salesforce/apex/Crt_Helper_Contact.searchContactLookup";
import {OmniscriptBaseMixin} from "vlocity_cmt/omniscriptBaseMixin";

export default class testCustomLookup extends OmniscriptBaseMixin(LightningElement) {

    contactName = '';
    contactId;
    contactEmail;
    results = [];
    showDropdown = false;
    showModal = false;
    errorMessage = '';

    handleSearch(event) {
        if (event.target.value.length < 3) {
            this.showDropdown = false;
            return;
        }

        console.log(event.target.value)
        this.contactName = event.target.value;
        search({ key: this.contactName })
        .then(result => {
            this.results = result;
            this.showDropdown = true;
        })
        .catch(error => {
            console.error(error);
        });
    }

    selectItem(event){
        this.showDropdown = false;
        this.contactEmail = event.target.dataset.email;
        this.contactName = event.target.dataset.name;
        this.contactId = event.target.dataset.id;
        let recordNode = {
            contactId: this.contactId,
            contactName: this.contactName,
            contactEmail: this.contactEmail
        };

        this.omniUpdateDataJson(recordNode);
        this.dispatchEvent(new CustomEvent('selectitem', {
            detail: recordNode}));

        console.log(event.target.dataset);
    }

    openNew(){
        this.showDropdown = false;
        this.contactEmail = '';
        this.contactName = '';
        this.contactId = '';
        this.showModal = true;
    }

    handleSuccess(event){
        this.contactId = event.detail.id
        console.log(event.detail);
        console.log(event.detail.id)
        this.showModal = false;
    }

    handleError(event){
        console.error(event.detail);
        this.errorMessage = event.detail;
    }
}