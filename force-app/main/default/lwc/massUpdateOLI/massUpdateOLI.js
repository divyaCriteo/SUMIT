import { LightningElement, track, api } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';


export default class MassUpdateOLI extends OmniscriptBaseMixin(LightningElement) {
    @track isDataReady = false;
    
    columns = [
        { label: 'Product', fieldName: 'ProdName' },
        { label: 'Expected End Date', fieldName: 'ServiceDate', type: 'currency', editable: true },
        { label: 'Unit Price', fieldName: 'UnitPrice', type: 'currency', editable: true }
    ];

    connectedCallback() {
        console.log(
            'Full OmniScript JSON:',
            JSON.stringify(this.omniJsonData, null, 2)
        );
        console.log('omniJsonData available?', !!this.omniJsonData);
        console.log('Opportunities array:', this.omniJsonData?.Opportunities);
        
        // Mark data as ready after a brief delay to ensure OmniScript has populated it
        setTimeout(() => {
            this.isDataReady = true;
        }, 100);
    }

    get opportunities() {
        return (this.omniJsonData && this.omniJsonData["Opportunities"]) || [];
    }
    
    get hasOpportunities() {
        return this.isDataReady && this.opportunities && this.opportunities.length > 0;
    }
   
    handleSave(event) {
        const drafts = event.detail.draftValues;
        
        if (!drafts || drafts.length === 0) {
            return;
        }

        const opps = this.opportunities;
        if (!opps || opps.length === 0) {
            console.warn('No opportunities available to update');
            return;
        }

        drafts.forEach(draft => {
            opps.forEach(opp => {
                if (opp.OpportunityLineItem && Array.isArray(opp.OpportunityLineItem)) {
                    opp.OpportunityLineItem.forEach(item => {
                        if (item.ProdName === draft.ProdName) {
                            Object.assign(item, draft);
                        }
                    });
                }
            });
        });
        this.updateOmniJson();
    }
 
updateOmniJson() {
    console.log('Sending updated opportunities back to OmniScript:', this.opportunities);
    this.omniApplyCallResp({
        Opportunities: this.opportunities
    });
}
}