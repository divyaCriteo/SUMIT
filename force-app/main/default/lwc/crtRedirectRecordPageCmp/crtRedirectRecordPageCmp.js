import { api, LightningElement } from 'lwc';
import { NavigationMixin } from "lightning/navigation";
export default class LwcRedirectRecordPage extends NavigationMixin(LightningElement) {

    @api
    recordId;



    @api
    get inputRecordId() {
        return this._recordId;
        ;
    }

    set inputRecordId(value) {
        this._recordId = value;
        let finalURL = window.location.origin+'/'+value;
        console.log('The correct Url with ID ==',finalURL);
        window.location.href = finalURL;

    }


}