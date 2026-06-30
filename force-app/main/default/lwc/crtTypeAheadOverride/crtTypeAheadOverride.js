import { LightningElement,api } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';
import OmniscriptTypeahead from 'vlocity_cmt/omniscriptTypeahead';
import pubsub from 'vlocity_cmt/pubsub';
export default class CrtTypeAheadOverride extends OmniscriptBaseMixin(OmniscriptTypeahead) {
  @api name;
  pubSubData;
  renderCallback(){
    console.log('renderCallback...');
    pubsub.register('omniscript_action', {
    data: this.handleOmniAction.bind(this),
});
  }
  connectedcallback(){
    console.log('Omni COntracts Data:'+JSON.stringify(this.omniJsonData));
  }
  handleOmniAction(){
    this.pubSubData = data.pubSubData;
    console.log('pubSubData', this.pubSubData);
  }
    handleSelect(event){
       super.handleClear(event);
       this.omniApplyCallResp({
        "TABLK_ClientLegalEntity-Block": {
          "TABLK_ClientLegalEntity": this.pubSubData
        }
      }); 
    }
}