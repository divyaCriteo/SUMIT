import { LightningElement,api } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';
import pubsub from 'vlocity_cmt/pubsub';
export default class TestPublishFromLWCToOS extends OmniscriptBaseMixin(LightningElement) {
    @api text1;
    pubSubData;
    renderedCallback(){
    console.log('renderedCallback...');
   pubsub.register('omniscript_action', {
    data: this.handleOmniAction.bind(this),
});
  }
  handleOmniAction(data){
    this.pubSubData = data.pubSubData;
    console.log('pubSubData', this.pubSubData);
    if(this.pubSubData !== null && this.pubSubData !== '' && this.pubSubData !== undefined){
    this.omniApplyCallResp({
          "Checkbox1": true
        });
    }
    else{
       this.omniApplyCallResp({
          "Checkbox1": false
        }); 
    }
    
  }
    /*connectedCallback() {
        console.log('connectedCallback...'+this.text1);
        if (this.text1 !== '' && this.text1 !== null && this.text1 !== undefined) {
        this.omniApplyCallResp({
            Checkbox1: true
        });
        }
    }
    renderedCallback() {
        console.log('renderedCallback...'+this.text1);
    }*/
}