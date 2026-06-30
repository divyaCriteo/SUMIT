import { LightningElement,api,track } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';

export default class CrtFrameContractFee extends OmniscriptBaseMixin(LightningElement) {
    @api cpLineItems;
    @api products;
    @api cp;
    @track cpLineItemData;
    omnidata = {
        configureCPSaveClose : ''
    };

    connectedCallback() {
        this.initializeCPLines();
    }

    initializeCPLines(){
        this.cpLineItemData = [];
        if(this.cpLineItems?.length > 0){
            this.cpLineItems?.forEach(cpLineItem => {
                this.cpLineItemData.push({
                    id : cpLineItem.Id,
                    ProductName : cpLineItem.ProductName,
                    Percentage : cpLineItem.Percentage,
                    PricebookEntryId : cpLineItem.PricebookEntryId,
                    ProductFeeTypeOptions : this.getProductFeeTypeOptions(cpLineItem.ProductFeeType, cpLineItem.FeeType),
                    DisplayFeeTypeOptions : cpLineItem.ProductFeeType.includes(';') ? true : false,
                    FeeType : cpLineItem.FeeType,
                    TieredFeeDetails : cpLineItem.TieredFeeDetails,
                    OtherFeesDescription : cpLineItem.OtherFeesDescription,
                    isFlat : cpLineItem.FeeType == 'Flat' ? true : false ,
                    isTiered : cpLineItem.FeeType == 'Tiered' ? true : false ,
                    isOther : cpLineItem.FeeType == 'Other' ? true : false ,
                    class : `slds-box ${cpLineItem.Id}`
                });
            })
        }
        
    }

    getProductFeeTypeOptions(productFeeType, cpFeeType){
        let feeTypeList = [];
        let feeTypeArray = productFeeType?.split(';');
        feeTypeArray?.forEach(feeType => {
            feeTypeList.push({label: feeType, value: feeType , selected : feeType === cpFeeType ? true : false})
        })
        return feeTypeList;
    }
    handleSaveClose(){
        this.omnidata.configureCPSaveClose = true;
        this.omniApplyCallResp(this.omnidata);
        this.omniNextStep();
    }
    onPreviousClick() {
        this.omniPrevStep();
    }
    onNextClick() {
        this.omniNextStep();
    }
}