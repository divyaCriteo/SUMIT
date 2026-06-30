import { LightningElement, api } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';
import { NavigationMixin } from 'lightning/navigation';

export default class crtOmniscriptSaveAndCloseOrderJourney extends OmniscriptBaseMixin(NavigationMixin(LightningElement)) {
    @api cancelnav;
    @api source;
    @api iscgrowth;
    showNextButton = true;
    showPreviousButton = false;
    hideCancelButton = false;

    handleSaveClose() {
        this.omniApplyCallResp({
            SaveAndCloseOrderJourney: true
        });
        this.omniUpdateDataJson(true);
        this.omniNextStep();

    }

    handleCancel() {
        if (this.cancelnav) {

            if (this.source == 'CreateOrder' || this.source == 'FastTrack' || this.iscgrowth) {
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: this.cancelnav,
                        objectApiName: 'vlocity_cmt__ContractVersion__c',
                        actionName: 'view'
                    }
                });
            } else if (this.source == 'ConfigureOrder' || this.source == 'ChangeOrder') {
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: this.cancelnav,
                        objectApiName: 'Order',
                        actionName: 'view'
                    }
                });

            }

        } else {
            console.error('cancelnav missing');
        }
    }

    onPreviousClick() {
        this.omniPrevStep();
    }


    onNextClick() {

        //console.log('FULL Data JSON of Omniscript Next Step 1-->' + JSON.stringify(this.omniJsonData));

        // Apply call response if needed
        this.omniApplyCallResp({
            SaveAndCloseOrderJourney: false
        });

        // Update omniJsonData with modified version
        this.omniUpdateDataJson(true);
        //console.log('Next Step 1 After-->' + JSON.stringify(this.omniJsonData));
        // Move to next step
        this.omniNextStep();
    }

    connectedCallback() {
        if (this.source == 'ChangeOrder' || this.omniJsonData?.STP_OrderReference?.RD_OrderReferenceNewOrExisting == 'Existing' || this.omniJsonData?.OrderTypeFromConfigure == 'Change order') {
            this.showNextButton = false;
        }
        if (this.omniJsonData?.AccountPlatform == 'CGrowth' && this.source == 'ConfigureOrder') {
            this.showNextButton = false;
            this.hideCancelButton = true;
        }
        if (this.iscgrowth || this.omniJsonData?.STP_OrderReference?.RD_OrderReferenceNewOrExisting == 'New' || this.omniJsonData?.STP_OrderReference?.RD_OrderReferenceNewOrExisting == 'Existing') {
            this.showPreviousButton = true;
        }
    }

}