import { LightningElement,api } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';

export default class CrtNavigateCreateContract extends OmniscriptBaseMixin(LightningElement) {

    isModalOpen = false;
    prefill;

    get prefillData(){
        return this.prefill;
    }

    handleClick() {
        //STP_Create_Contact_details: {
        this.prefill = JSON.stringify({ STP_Create_Contact_details:{  c__TXT_LastName : "test", c__TXT_FirstName: "test" }});
       // this.omniApplyCallResp(data);
        this.isModalOpen = true;
        let Jsondata = JSON.parse(JSON.stringify(this.omniJsonData));
        console.log('openmodal Jsondata===', Jsondata);
         console.log('openmodal ContractContactSigner===', Jsondata.ContractContactSigner);
        console.log('openmodal ===', Jsondata.AccountId); 
      //  window.open('/lightning/page/omnistudio/omniscript?omniscript__type=CRT&omniscript__subType=ContactScreen&omniscript__language=English&omniscript__theme=lightning&omniscript__tabIcon=custom%3Acustom18&omniscript__tabLabel=crt_contactScreen&c__TABLK_Associated_Account='+Jsondata.ContractContactSigner, "_blank");
    }
    hideModalBox(){
        this.isModalOpen = false;
    }
}