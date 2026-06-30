// launchOmniScriptList.js
import { LightningElement, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class LaunchOmniScriptList extends NavigationMixin(LightningElement) {
    // This property automatically receives the array of selected row data in a list view
    @api ids = []; 

    connectedCallback() {
        if (!this.ids || this.ids.length === 0) {
            this.showToast('Error', 'Please select at least one Opportunity.', 'error');
            this.closeAction();
            return;
        }

        // Convert the array of IDs into a comma-separated string
        const selectedIdsStr = this.ids.join(',');

        // Construct the standard OmniStudio Lightning Page reference
        // Replace 'c__YourType', 'c__YourSubType', and 'c__YourLanguage' with your OmniScript details
        this[NavigationMixin.Navigate]({
            type: 'standard__component',
            attributes: {
                componentName: 'omnistudio__vlocityOMNIScriptWrapper' 
            },
            state: {
                c__target: 'c:CRT_OppProductMassUpdate', // lowercase layout name combo
                c__layout: 'lightning',
                c__selectedIds: selectedIdsStr 
            }
        });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}