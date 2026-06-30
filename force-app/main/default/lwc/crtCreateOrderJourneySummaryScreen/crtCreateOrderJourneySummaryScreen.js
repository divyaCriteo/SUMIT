import { LightningElement,api } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';
import { NavigationMixin } from 'lightning/navigation';

export default class CrtCreateOrderJourneySummaryScreen extends OmniscriptBaseMixin(NavigationMixin(LightningElement)) {

    @api status ;
    message;
    @api resultError;
    backgroundColor = '#45C65A';
    showButtons = false;
    icon;
    iconsize;
    iconVariant;
    errorOnScreen;
    @api cancelNavigation;
    @api source;
    

    connectedCallback() {
        console.log('source-->'+this.source);
        console.log('status-->'+this.status);
        
        var host = this.template.host.style;
        if(this.status == 'successFinal'){
            console.log('success');
            this.message = 'Your Order is saved successfully !';
           
            this.icon = 'action:approval';
            //this.showButtons = true;
            // host.setProperty('--slds-c-icon-color-background', this.backgroundColor);
            

        }else if(this.status == 'errorFinal'){
            console.log('error');
            this.displayError();
            this.message = 'Oops ! Something went wrong...';    
            
            this.icon = 'utility:warning';
            this.iconVariant = 'error';
            this.showButtons = true;
            
        }

        
        
    }

    displayError(){
        console.log('this.resultError-->'+JSON.stringify(this.resultError));
        let errRecord;
        if(!Array.isArray(this.resultError)){
            this.errorOnScreen = this.resultError.ErrorMessage;
            console.log('not array'+this.errorOnScreen);
        } else{
            errRecord = this.resultError.find(item => item.error);
            console.log('errRecord-->'+errRecord);
            this.errorOnScreen = errRecord.error;
            console.log('Is array'+this.errorOnScreen);
        } 
        if (this.errorOnScreen) {
            this.errorOnScreen = this.errorOnScreen.replace(
                "An order product's Start Date can't be earlier than Order Start Date.: Start Date",
                "An Order Product's Start Date cannot be earlier than the Contract Start Date"
            );
        }

        console.log('Final UI Error -->', this.errorOnScreen); 
    }

    handleCancel() {
        console.log('source-->'+this.source);
        if (this.cancelNavigation) {
            if(this.source == 'CreateOrder'){
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: this.cancelNavigation,
                        objectApiName: 'vlocity_cmt__ContractVersion__c',
                        actionName: 'view'
                    }
                });
            }else if(this.source == 'ConfigureOrder'){
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: this.cancelNavigation,
                        objectApiName: 'Order',
                        actionName: 'view'
                    }
                });

            }
                
        } else {
            console.error('cancelNavigation missing');
        }
    }

    onPreviousClick() {
       
        
        //console.log('FULL Data JSON of Omniscript PREV-->' + JSON.stringify(this.omniJsonData));
        /*this.omniApplyCallResp({
            FX_TechnicalContactId: this.omniJsonData?.STP_CampaignConfiguration?.FX_TechnicalContactForPrevious,
            FX_ManagingAgencyId: this.omniJsonData?.STP_CampaignConfiguration?.FX_ManagingAgencyForPrevious
        });*/
        this.omniUpdateDataJson(true);

        this.omniPrevStep();
    }    
}