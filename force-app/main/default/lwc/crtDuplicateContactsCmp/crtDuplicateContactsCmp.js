import { LightningElement,api } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';

export default class CrtDuplicateContactsCmp extends OmniscriptBaseMixin(LightningElement) {
    contacts;
    errorMessage;
    cssParagraph;
    cssDiv;
    isSoftDuplicate;
    proceedWithDuplicateCheck;
    connectedCallback(){
        this.proceedWithDuplicateCheck = this.omniJsonData.ProceedWithDuplicate;
    }
    @api  set hardDuplicateResponse(items){
        let hardResponse = items?.length>0?items[0]:undefined;
        if(hardResponse){
            this.contacts =[];
            let contacts =hardResponse?hardResponse.MatchedRecords:[];
            this.errorMessage = hardResponse?.ErrorMessage;
            this.cssParagraph = "redParagraph";
            this.cssDiv = "redDiv";
            contacts.forEach(item =>{
                let url =  '/'+item.Id;
                let contact = {...item};
                contact.url = url;
                this.contacts.push(contact);
            });
            console.log(JSON.stringify(hardResponse));
           console.log(JSON.stringify(this.contacts));
        }
       
    }
    get hardDuplicateResponse(){
        return this.contacts;
    }

    @api set softDuplicateResponse(items){
        let softResponse = items?.length>0?items[0]:undefined;
        if(softResponse){
            this.contacts =[];
            let contacts =softResponse?softResponse.MatchedRecords:[];
            this.errorMessage = softResponse?.ErrorMessage;
            this.cssParagraph = "greenParagraph";
            this.cssDiv = "greenDiv";
            this.isSoftDuplicate = true;
            contacts.forEach(item =>{
                let url =  '/'+item.Id;
                let contact = {...item};
                contact.url = url;
                this.contacts.push(contact);
            });
            console.log(JSON.stringify(softResponse));
           console.log(JSON.stringify(this.contacts));
        }
    }
    get softDuplicateResponse(){

    }
    createDuplicate(evt){
        if(evt.target.checked){
            this.omniApplyCallResp({"ProceedWithDuplicate":true});
        }
        else{
            this.omniApplyCallResp({"ProceedWithDuplicate":false});
        }
        
    }
   
   
}