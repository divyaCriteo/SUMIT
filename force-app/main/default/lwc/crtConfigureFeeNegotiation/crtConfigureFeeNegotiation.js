import { LightningElement,api,track } from 'lwc';
import customCSS from '@salesforce/resourceUrl/Crt_RadioButtonHorizontalDisplay';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';
import {loadStyle} from 'lightning/platformResourceLoader';
import { getDataHandler } from "vlocity_cmt/utility";
import standardIcon from '@salesforce/resourceUrl/Crt_Standard';
import nonStandardIcon from '@salesforce/resourceUrl/Crt_Non_Standard';
import standardDeviationIcon from '@salesforce/resourceUrl/Crt_Standard_Deviation';
import {logError} from 'c/commonLoggingUtils'
import LABEL_CRT_MANAGED_SERVICE_PRODUCT_MSG from "@salesforce/label/c.CRT_Managed_Service_Product_Msg";
const stateKey = 'STP_ConfigureCommercialProposal_Key';
const productMessage = 'You are about to add a fee that already exists in this Commercial Proposal. Adding duplicate fees is not recommended and may require additional deal desk or legal review. Please verify if this is intentional.';

export default class CrtConfigureFeeNegotiation extends OmniscriptBaseMixin(LightningElement) {
    @api cpLineItems;
    @api serviceFeeProducts;
    @api serviceLineItems;
    @api cp;
    @api currentUserProfileName;
    @api pmValue;    // SF1-23229
    @track cpLineItemData;
    @track oppLineItemData
    @track serviceOptions = [];
    @track isProductPresent= false;
    @track newProductMessage = productMessage;
    @track isErrorMessage = false;
    @track ErrorMessage = '';
    @track isDealSupportUser;
    @api shouldAutoAddFees;

    omnidata = {
        cplineConfigured : [],
        deletedCPLineList : [],
        opplineConfigured : [],
        deletedOppLineList : [],
        configureCPSaveClose : ''
    };
    productCodesList = [];
    defaultServiceData = new Map();
    cpLineIndex;
    deletedItems = [];
    deletedOppItems = [];
    label = { LABEL_CRT_MANAGED_SERVICE_PRODUCT_MSG };

    connectedCallback() {
        Promise.all([loadStyle(this,customCSS)]);
        this.initializeData();
    }

    initializeData(){
        console.log('connectedCallback: ', JSON.stringify(this.omniJsonData));

         if(this.serviceFeeProducts && this.pmValue === false){
            this.serviceFeeProducts = this.serviceFeeProducts.filter(
                record => record.ProductName !== 'DSP for Private Market'
            );
        }

        if(this.serviceFeeProducts && this.pmValue === true){
            this.serviceFeeProducts = this.serviceFeeProducts.filter(
                record => record.ProductName !== 'Demand-Side Platform fee (DSP)'
            );
        }
        const state = this.omniGetSaveState(stateKey);

        if(state){
            console.log('shouldAutoAddFees22'+this.shouldAutoAddFees);
            this.cpLineItemData = state.cplineConfigured;
            this.oppLineItemData = state.opplineConfigured;
            this.deletedItems = state.deletedCPLineList;
            this.deletedOppItems = state.deletedOppLineList;
            this.productCodesList =  state.productCodesList;
            this.cpLineIndex = state.cpLineIndex;
            this.isDealSupportUser = state.isDealSupportUser;
            this.isProductPresent = state.isProductPresent;
            /*if(this.pmValue === false){  // SF1-23229
                console.log('Here '+this.cpLineItemData);
                this.cpLineItemData = this.cpLineItemData.filter(record => record.ProductName !== 'DSP for Private Market');
            }*/

            if(this.shouldAutoAddFees || (!this.shouldAutoAddFees && this.cpLineItems.length === 0)){
                this.cpLineItemData = [];
                this.productCodesList = [];
                this.deletedItems = [];  
                this.initializeAutoAddServices();               
            }        
        }
        else{
            /*if(this.serviceFeeProducts && this.pmValue === false){  //SF1-23229
                this.serviceFeeProducts = this.serviceFeeProducts.filter(record => record.ProductName !== 'DSP for Private Market');
            }*/

            console.log('shouldAutoAddFees3'+this.shouldAutoAddFees);
            this.cpLineIndex = 0;
            this.initializeExistingCPLines();
            this.initializeExistingOppLines();
            if(this.shouldAutoAddFees || (!this.shouldAutoAddFees && this.cpLineItems.length === 0)){
                this.cpLineItemData = [];
                this.productCodesList = [];
                this.deletedItems = [];  
            this.initializeAutoAddServices();
            }           
            this.checkProfileUserName();
            this.isProductPresent =this.isAnyProductNameDuplicated();
        }
        this.initializeServiceFeeProducts();
    }

    initializeExistingCPLines(){
        this.cpLineItemData = [];
        let ProductDetails = [];
        if(this.cpLineItems?.length > 0){
            if(this.pmValue === false){  // SF1-23229
                this.cpLineItems = this.cpLineItems.filter(record => record.ProductName !== 'DSP for Private Market');
            }
            if(this.pmValue === true){
                this.cpLineItems = this.cpLineItems.filter(record => record.ProductName !== 'Demand-Side Platform fee (DSP)');
            }
            this.cpLineItems?.forEach(cpLineItem => {
                let configuredCPLine;
                ++this.cpLineIndex;
                this.productCodesList.push(cpLineItem.ProductCode);
                configuredCPLine = this.configureCPLineItem(cpLineItem);
                this.cpLineItemData.push(configuredCPLine);
                if(cpLineItem.IsRateCard && cpLineItem.FeeType != 'Other'){ //SF1-21732
                    ProductDetails.push({
                        "ProductCode" : cpLineItem.ProductCode,
                        "ProductName" : cpLineItem.ProductName,
                        "ProductFamily" : cpLineItem.ProductFamily
                    });
                }
            });
            this.callRateCardMatrix(ProductDetails);
        }
    }

    configureCPLineItem(item){
        let isOtherValue = this.checkFeeType(item,'Other');
        const isManaged = item.ProductName === 'Professional Services - Campaign Management - Managed Services';
        let lineItem = {
            cpLineIndex : this.cpLineIndex,
            ProductName : item.ProductName,
            ProductCode : item.ProductCode,
            ProductFamily : item.ProductFamily,
            Percentage : (item.ProductName === 'DSP for Private Market' && Number(item.Percentage) > 0) ||  item.ProductName !== 'DSP for Private Market'?item.Percentage:"0",  // SF1-1207
          //  Percentage : "0",
            IsFeeStandard : isOtherValue ? 'Non-Standard' : item.IsFeeStandard,//SF1-21732
            PBEId : item.PricebookEntryId,
            OppId: this.cp.opportunityId,
            ProductScope : item.ServiceScope,
            QuoteId: this.cp.id,
            ProductFeeTypeOptions : this.getProductFeeTypeOptions(this.cpLineIndex,item.ProductFeeType, item.FeeType),
            DisplayFeeTypeOptions : item.ProductFeeType.includes(';') ? true : false,
            FeeType : item.ProductFeeType.includes(';') ? item.FeeType : item.ProductFeeType,
            TieredFeeDetails : item.TieredFeeDetails,
            OtherFeesDescription : item.OtherFeesDescription,
            isFlat : this.checkFeeType(item,'Flat') ,
            isTiered : this.checkFeeType(item,'Tiered') ,
            isOther : isOtherValue ,//SF1-21732
            isProductNameDisabled : true,
            errorClass : '',
            isErrorMessage : false,
            feeImage: isOtherValue ? nonStandardIcon : '',//SF1-21732
            showImage: isOtherValue ? true : false,//SF1-21732
            approvalForced: isOtherValue ? true : false, //SF1-21732
            approver: isOtherValue ? 'DealDesk' : '',//SF1-21732
            reasonForReducingFee: isOtherValue ?  item.OtherFeesDescription : item.ReasonForReducingFee,//SF1-21732
            IsNotStandard:false,
            ValidationDate: item.ValidationDate,
            ExistingValidationDate: item.ValidationDate,
            ExistingPercentage : item.Percentage,
            showDeleteIcon: true, //SF1-24271
            showProductScope : isManaged,
            productScopeValues : isManaged ? [
                { label: 'Sponsored Products', value: 'Sponsored Products', checked: (item.ServiceScope ? item.ServiceScope?.includes('Sponsored Products') : true) },
                { label: 'Onsite Display', value: 'Onsite Display', checked: (item.ServiceScope ? item.ServiceScope?.includes('Onsite Display') : true) },
                { label: 'Offsite', value: 'Offsite', checked: (item.ServiceScope ? item.ServiceScope?.includes('Offsite') : true) }
            ] : [],
            ServiceScope : isManaged ? 'Sponsored Products;Onsite Display;Offsite' : item.ServiceScope,
            hasScopeError : false,
            productScopeClass : 'slds-form-element slds-p-around_small'
        };
        return lineItem;
    }

    handleScopeChange(event) {
        const id = event.target.dataset.id;
        const value = event.target.value;
        const checked = event.target.checked;
        this.cpLineItemData = this.cpLineItemData.map(item => {
            if (item.cpLineIndex == id) {
                let scopes = item.productScopeValues || [];
                scopes = scopes.map(scope => scope.value === value ? { ...scope, checked } : scope
                );
                const selected = scopes.filter(scope => scope.checked).map(scope => scope.value);

                item.productScopeValues = scopes;
                item.ServiceScope = selected.join(';');
                item.hasScopeError = selected.length === 0;
                item.productScopeClass = item.hasScopeError ? 'slds-form-element slds-has-error slds-p-around_small' : 'slds-form-element slds-p-around_small';
            }
            return item;
        });
    }

    decideRateCard(item,isCP){
        let descisionStandard;
        let rate = isCP?item.Percentage:item.Amount;
        if(rate==null || rate=='' || rate==undefined){
            if(isCP){
                item.IsServiceStandard='';
                item.reasonForReducingAmount='';
            }else{
                    item.IsFeeStandard ='';
                    item.reasonForReducingFee='';
            }
            item.approver ='';
            item.IsNotStandard=false;
            item.showImage =false;
            item.warningMessage='';
           
        }else{
            descisionStandard = rate >= item.StandardValue ? 'Standard' : 
            (rate >= (item.StandardValue-item.MaximumDeviation) && rate < item.StandardValue ? 'Standard Deviation' : 
             (rate < (item.StandardValue-item.MaximumDeviation) ? 'Non-Standard' : '')
            );
            if(isCP){
                item.IsFeeStandard=descisionStandard;
                item.reasonForReducingFee = descisionStandard!= 'Standard'?item.reasonForReducingFee:' ';
            }else
            {
                item.IsServiceStandard =descisionStandard;
                item.reasonForReducingAmount = descisionStandard!= 'Standard'?item.reasonForReducingAmount:' ';
    
            }
            if(descisionStandard!=''){
                item.IsNotStandard = descisionStandard == 'Standard'?false:true;
            }
            item.feeImage = descisionStandard== 'Standard'?standardIcon:descisionStandard== 'Standard Deviation'?standardDeviationIcon:descisionStandard== 'Non-Standard'?nonStandardIcon:'';     
            item.approver = item.approvalForced?item.EscalationApprover:descisionStandard== 'Standard Deviation'?item.DeviationApprover:descisionStandard== 'Non-Standard'?item.EscalationApprover:'';
            item.warningMessage = descisionStandard!= 'Standard'?item.WarningMessage:'';
            
            if(item.feeImage !=''){
                item.showImage =true;
            }
        }

        
    }

    callRateCardMatrix(ProductDetails){
        let inputMap = { 
            "BillOption": this.cp.BillOption,
            "Country" : this.cp.Country,
            "ClientSegment" : this.cp.ClientSegment,
            "AccountBusinessStatus" : this.cp.ClientStatus,
            "ProductDetails" : ProductDetails
            };
        let datasourcedef = JSON.stringify({
            "type": "integrationprocedure",
            "value": {
                "ipMethod": "CRT_FetchRateCardMatrix",
                "inputMap": JSON.stringify(inputMap)
            }
        });
        getDataHandler(datasourcedef).then(data => {
            //Logic after getting response from ratecard IP
            let response = JSON.parse(data).IPResult;
            if(response){
                this.cpLineItemData?.forEach(cpLineItem => {
                    const rateCardData = response.find(item => item.ProductCode == cpLineItem.ProductCode);
                    if(rateCardData){
                        cpLineItem.StandardValue = rateCardData.StandardValue;
                        cpLineItem.MaximumDeviation = rateCardData.MaximumDeviation;
                        cpLineItem.isPrepopulated = rateCardData.isPrepopulated;
                        cpLineItem.EscalationApprover = rateCardData.EscalationApprover;
                        cpLineItem.DeviationApprover = rateCardData.DeviationApprover;
                        cpLineItem.WarningMessage =rateCardData.WarningMessage !== 'N/A' ? rateCardData.WarningMessage : '';//SF1-21096
                        cpLineItem.Percentage = cpLineItem.Percentage ? cpLineItem.Percentage : (cpLineItem.isFlat && cpLineItem.isPrepopulated ? rateCardData.StandardValue : '');
                        cpLineItem.approvalForced = rateCardData.approvalForced;
                        if(cpLineItem.FeeType == 'Tiered' && (cpLineItem.Percentage == '' || cpLineItem.Percentage==null || cpLineItem.Percentage==undefined)){
                            cpLineItem.Percentage = '0';   
                            cpLineItem.reasonForReducingFee = cpLineItem.TieredFeeDetails;
                        }
                        
                        this.decideRateCard(cpLineItem,true);
                        
                    }
                });
            this.oppLineItemData?.forEach(oppLineItem => {
                const rateCardData = response.find(item => item.ProductCode == oppLineItem.ProductCode);
                if(rateCardData){
                    oppLineItem.StandardValue = rateCardData.StandardValue;
                    oppLineItem.MaximumDeviation = rateCardData.MaximumDeviation;
                    oppLineItem.isPrepopulated = rateCardData.isPrepopulated;
                    oppLineItem.EscalationApprover = rateCardData.EscalationApprover;
                    oppLineItem.DeviationApprover = rateCardData.DeviationApprover;
                    oppLineItem.WarningMessage =rateCardData.WarningMessage !== 'N/A' ? rateCardData.WarningMessage : '';//SF1-21096
                    oppLineItem.Amount = oppLineItem.Amount ? oppLineItem.Amount : (oppLineItem.isPrepopulated ? rateCardData.StandardValue : '');
                    oppLineItem.approvalForced = rateCardData.approvalForced; 
                    this.decideRateCard(oppLineItem,false);
                    
                }
            });
         }
        }).catch(error => {
            logError('Failed to retrieve ratecard details ' + JSON.stringify(error),'CrtConfigureFeeNegotiation',this.cp.id);
        });
      
            
    }

    initializeAutoAddServices(){
        let ProductDetails = [];
        this.serviceFeeProducts?.forEach(service => {
            
            if (this.pmValue === false && service.ProductName === 'DSP for Private Market') { 
                return; 
                }
            if (this.pmValue === true && service.ProductName === 'Demand-Side Platform fee (DSP)') { 
                return; 
                }
            if(service.AutoAdd && !this.productCodesList.includes(service.ProductCode)){
                ++this.cpLineIndex;
                let configuredCPLine = this.configureCPLineItem(service);
                configuredCPLine.isAutoAdd = true;
                this.cpLineItemData.push(configuredCPLine);
                if(service.IsRateCard){
                    ProductDetails.push({
                        "ProductCode" : service.ProductCode,
                        "ProductName" : service.ProductName,
                        "ProductFamily" : service.ProductFamily
                    });
                }
            }
        });
        this.callRateCardMatrix(ProductDetails);
    }

    initializeServiceFeeProducts(){
        
        this.serviceOptions = []; 

        this.serviceFeeProducts?.forEach(service => {
            this.defaultServiceData.set(service.PricebookEntryId,service);    
            this.serviceOptions.push({label: service.ProductName, value: service.PricebookEntryId})
        });
    }

    initializeExistingOppLines(){
        this.oppLineItemData = [];
        let ProductDetails = [];
        if(this.serviceLineItems?.length > 0){
            this.serviceLineItems?.forEach(oppLineItem => {
                this.oppLineItemData.push({
                    id : oppLineItem.Id,
                    ProductName : oppLineItem.ProductName,
                    ProductCode : oppLineItem.ProductCode,
                    Unit : oppLineItem.Quantity,
                    Amount : oppLineItem.UnitPrice,
                    TotalAmount : parseInt(oppLineItem.Quantity) * parseInt(oppLineItem.UnitPrice),
                    Currency : oppLineItem.OpportunityCurrency,
                    AmountLabel : 'Amount by unit (' + oppLineItem.OpportunityCurrency + ')',
                    TotalAmountLabel : 'Total amount (' + oppLineItem.OpportunityCurrency + ')',
                    errorClass : '',
                    isErrorMessage : false,
                    warningMessage : '',
                    Decision : '',
                    feeImage:'',
                    reasonForReducingAmount:oppLineItem.reasonForReducingAmount,
                    IsNotStandard:false,
                    IsServiceStandard:oppLineItem.IsServiceStandard
                });
                if(oppLineItem.IsRateCard){
                    ProductDetails.push({
                        "ProductCode" : oppLineItem.ProductCode,
                        "ProductName" : oppLineItem.ProductName,
                        "ProductFamily" : oppLineItem.ProductFamily
                    });
                } 
            })
            this.callRateCardMatrix(ProductDetails);
        }
    }

    checkFeeType(lineItem,feeType){
        if(lineItem.FeeType != null){
            return lineItem.FeeType == feeType ? true : false ; 
        }
        else{
            return lineItem.ProductFeeType.includes(';') ? false  : (lineItem.ProductFeeType == feeType ? true : false);
        }
    }

    getProductFeeTypeOptions(cpLineIndex,productFeeType, cpFeeType){
        let feeTypeList = [];
        let feeTypeArray = productFeeType?.split(';');
        feeTypeArray?.forEach(feeType => {
            feeTypeList.push({id:cpLineIndex+'-'+feeType ,label: feeType, value: feeType , selected : feeType === cpFeeType ? true : false})
        })
        return feeTypeList;
    }

    checkProfileUserName(){
        this.isDealSupportUser = this.currentUserProfileName === 'Deal Support' ? true : false;
    }

    addProduct(){
        ++this.cpLineIndex;
        this.cpLineItemData.push({
            id : '',
            cpLineIndex : this.cpLineIndex,
            Percentage : '',
            OppId: this.cp.opportunityId,
            QuoteId: this.cp.id,
            FeeType : '',
            TieredFeeDetails : '',
            OtherFeesDescription : '',
            errorClass : ''
        });
    }

    handleProductChange(event){
        const {id} = event.target.dataset;
        const pbeId = event.target.value;
        let ProductDetails = [];
        this.cpLineItemData = this.cpLineItemData.map(item => {
            
            if(item.cpLineIndex == id){
                item.ProductName = this.defaultServiceData.get(pbeId).ProductName;
                item.ProductCode = this.defaultServiceData.get(pbeId).ProductCode;
                item.ProductFamily = this.defaultServiceData.get(pbeId).ProductFamily;
                item.PBEId = pbeId;
                item.ProductFeeTypeOptions = this.getProductFeeTypeOptions(item.cpLineIndex,this.defaultServiceData.get(pbeId).ProductFeeType);
                item.DisplayFeeTypeOptions = item.ProductFeeTypeOptions.length > 1 ? true : false,
                item.FeeType = item.ProductFeeTypeOptions.length == 1 ? this.defaultServiceData.get(pbeId).ProductFeeType : '',
                item.isFlat = item.FeeType == 'Flat' ? true : false;
                item.isTiered = item.FeeType == 'Tiered' ? true : false;
                item.isOther = item.FeeType == 'Other' ? true : false;//SF1-21732
                item.showImage = item.FeeType == 'Other' ? true : false;//SF1-21732
                item.feeImage = item.FeeType == 'Other' ? nonStandardIcon : '';//SF1-21732
                item.IsFeeStandard = item.FeeType == 'Other' ? 'Non-Standard' : '';//SF1-21732
                item.approvalForced = item.FeeType == 'Other' ? true : false; //SF1-21732
                item.approver = item.FeeType == 'Other' ? 'DealDesk' : '';//SF1-21732
                item.Percentage = '';
                item.TieredFeeDetails = '';
                item.OtherFeesDescription = '';
                item.errorClass = '';
                item.isErrorMessage = false;
                item.ErrorMessage = '';

                const isManaged = item.ProductName === 'Professional Services - Campaign Management - Managed Services';
                if(isManaged){
                    item.showProductScope = isManaged;
                    item.productScopeValues = isManaged ? [
                        { label: 'Sponsored Products', value: 'Sponsored Products', checked: (item.ServiceScope ? item.ServiceScope?.includes('Sponsored Products') : true) },
                        { label: 'Onsite Display', value: 'Onsite Display', checked: (item.ServiceScope ? item.ServiceScope?.includes('Onsite Display') : true) },
                        { label: 'Offsite', value: 'Offsite', checked: (item.ServiceScope ? item.ServiceScope?.includes('Offsite') : true) }
                    ] : [];
                    item.ServiceScope = isManaged ? 'Sponsored Products;Onsite Display;Offsite' : item.ServiceScope;
                    item.hasScopeError = false;
                    item.productScopeClass = 'slds-form-element slds-p-around_small';
                }
                
                if(item.FeeType != 'Other') {//SF1-21732
                ProductDetails.push({
                    "ProductCode" : item.ProductCode,
                    "ProductName" : item.ProductName,
                    "ProductFamily" : item.ProductFamily
                });
                }
                this.callRateCardMatrix(ProductDetails);
            }
            return item;
        });
        this.isProductPresent =this.isAnyProductNameDuplicated();
    }

    handleSelectedRadio(event){
        const {id} = event.target.dataset;
        const selectedValue = event.target.value;
        this.cpLineItemData = this.cpLineItemData.map(item => {
            if(item.cpLineIndex == id){
                item.FeeType = selectedValue;
                item.isFlat = selectedValue == 'Flat' ? true : false ;
                item.isTiered = selectedValue == 'Tiered' ? true : false ;
                item.isOther = selectedValue == 'Other' ? true : false ;
                item.Percentage = '' ;
                item.TieredFeeDetails = '' ;
                item.OtherFeesDescription = '' ;
                item.errorClass = '';
                item.isErrorMessage = false;
                item.ErrorMessage = '';
                if(item.isFlat){
                    item.Percentage = item.isPrepopulated ? item.StandardValue : '' ;
                    this.decideRateCard(item,true);
                }else{
                    //item.approvalForced =false;
                    item.approver ='';
                    item.IsNotStandard=false;
                    item.showImage =false;
                    item.warningMessage='';
                    item.IsFeeStandard ='';
                    item.reasonForReducingFee='';
                }
            }
            return item;
        });
    }

    handlePercentageChange(event){
        const {id} = event.target.dataset;
        const percentage = event.target.value;
        this.cpLineItemData = this.cpLineItemData.map(item => {
            if(item.cpLineIndex == id){
                item.ValidationDate = item.ExistingPercentage != percentage ? null : item.ExistingValidationDate;
                item.Percentage = percentage;
                item.TieredFeeDetails = '';
                item.OtherFeesDescription = '';
                item.errorClass = '';
                item.isErrorMessage = false;
                item.ErrorMessage = '';
                this.decideRateCard(item,true);
                
            }
            return item;
        });
    }

    handleTieredFeeChange(event){
        const {id} = event.target.dataset;
        const tieredFee = event.target.value;
        this.cpLineItemData = this.cpLineItemData.map(item => {
            if(item.cpLineIndex == id){
                item.TieredFeeDetails = tieredFee;
                item.Percentage = '0';
                item.OtherFeesDescription = '';
                item.errorClass = '';
                item.isErrorMessage = false;
                item.ErrorMessage = '';
                item.IsFeeStandard ='';
                item.reasonForReducingFee=tieredFee;
                //item.approvalForced =false;
                item.approver ='';
                item.IsNotStandard=false;
                item.showImage =false;
                item.warningMessage='';
                this.decideRateCard(item,true);
            }
            return item;
        });
    }

    handleOtherFeeChange(event){
        const {id} = event.target.dataset;
        const otherFee = event.target.value;
        this.cpLineItemData = this.cpLineItemData.map(item => {
           if(item.cpLineIndex == id){
                item.OtherFeesDescription = otherFee;
                item.TieredFeeDetails = '';
                item.Percentage = '';
                item.errorClass = '';
                item.isErrorMessage = false;
                item.ErrorMessage = '';
                item.IsFeeStandard = 'Non-Standard'; //SF1-21732
                item.reasonForReducingFee=otherFee;//SF1-21732
                item.approvalForced =true;
                item.approver ='DealDesk';//SF1-21732
                item.IsNotStandard=false;
                item.showImage =true; //SF1-21732
                item.feeImage = nonStandardIcon;//SF1-21732
                item.warningMessage='';
            }
            return item;
        });
    }

    handleReasonForReducingFee(event){
        const {id} = event.target.dataset;
        const reducingReason = event.target.value;
        this.cpLineItemData = this.cpLineItemData.map(item => {
            if(item.cpLineIndex == id){
                item.reasonForReducingFee = reducingReason;
            }
            return item;
        });
    }

    handleReasonForReducingAmount(event){
        const {id} = event.target.dataset;
        const reducingReason = event.target.value;
        this.oppLineItemData = this.oppLineItemData.map(item => {
            if(item.id == id){
                item.reasonForReducingAmount = reducingReason;
            }
            return item;
        });
    }


    handleUnitChange(event){
        const {id} = event.target.dataset;
        const unit = event.target.value;
        this.oppLineItemData = this.oppLineItemData.map(item => {
            if(item.id == id){
                item.Unit = unit;
                item.TotalAmount = parseInt(item.Unit)*parseFloat(item.Amount);
                item.errorClass = '';
                item.isErrorMessage = false;
                item.ErrorMessage = '';
            }
            return item;
        });
    }

    handleAmountChange(event){
        const {id} = event.target.dataset;
        const amount = event.target.value;
        this.oppLineItemData = this.oppLineItemData.map(item => {
            if(item.id == id && amount != ''){
                //Call RateCard 
                //check isStandard or not
                item.Amount = amount;
                item.TotalAmount = parseInt(item.Unit)*parseFloat(item.Amount);
                item.errorClass = '';
                item.isErrorMessage = false;
                item.ErrorMessage = '';
                this.decideRateCard(item,false);
            }
            return item;
        });
    }


    removeService(event){
        const {id} = event.target.dataset;
        this.cpLineItemData?.forEach(item => {
            if(item.cpLineIndex == id && item.id !== ''){
                this.deletedItems.push(item.id);
            }
        })
        this.cpLineItemData = this.cpLineItemData.filter(item => item.cpLineIndex != id);
        this.isProductPresent = this.isAnyProductNameDuplicated();
    }

    removeOppLine(event){
        const {id} = event.target.dataset;
        this.deletedOppItems.push(id);
        this.oppLineItemData = this.oppLineItemData.filter(item => item.id !== id);
    }

    isAnyProductNameDuplicated() {
        const allProductNames = [
            ...this.cpLineItemData.map(item => item.PBEId),
        ];
        // Create a Set to track already checked product names
        const productNameCountMap = new Map();

        for (const productName of allProductNames) {
            const count = productNameCountMap.get(productName) || 0;
            productNameCountMap.set(productName,count +1);
        }

        for(const count of productNameCountMap.values()){
            if(count > 1){
                return true;
            }
        }
        return false; // No duplicates found
    }

    handleSaveClose(){
        this.omnidata.configureCPSaveClose = true;
        this.validateData();
    }
    
    onPreviousClick() {
        this.onSaveState();
        this.omniPrevStep();
    }

    validateData(){
        let isFeeValid = false;
        let validateInputData = [...this.cpLineItemData];
        isFeeValid = validateInputData.every(item=>{
            if(item.ProductName.length <=0) {
                item.errorClass = 'slds-has-error';
                item.isErrorMessage = true;
                item.ErrorMessage = 'Please select the Product';
                return false;
            }else if(item.isFlat && (!item.Percentage || item.Percentage < 0 || item.Percentage > 100)){
                item.errorClass = 'slds-has-error';
                item.isErrorMessage = true;
                item.ErrorMessage = !item.Percentage ? 'Percentage is required' : 'Please enter percentage between 0 and 100';
                return false;
             }else if(item.isTiered && !item.TieredFeeDetails){
                item.errorClass = 'slds-has-error';
                item.isErrorMessage = true;
                item.ErrorMessage = 'Tiered Fee Details is required';
                return false;
            }else if(item.isOther && !item.OtherFeesDescription){
                item.errorClass = 'slds-has-error';
                item.isErrorMessage = true;
                item.ErrorMessage = 'Other Fees Description is required';
                return false;
            }else if(!item.FeeType) {
                item.errorClass = 'slds-has-error';
                item.isErrorMessage = true;
                item.ErrorMessage = 'Please select fee type';
                return false;
            }else if(item.showProductScope && (!item.ServiceScope || item.ServiceScope.length === 0)) {
                item.hasScopeError = true;
                return false;
            }else{
                item.errorClass = '';
                item.isErrorMessage = false;
                item.ErrorMessage = '';
                return  true;
            }
        })

        let isOppValid = false;
        let validateOppLineData = [...this.oppLineItemData];
        isOppValid = validateOppLineData.every(item=>{
            if(!item.Unit) {
                item.errorClass = 'slds-has-error';
                item.isErrorMessage = true;
                item.ErrorMessage = 'Please enter quantity';
                return false;
            }else if(!item.Amount){
                item.errorClass = 'slds-has-error';
                item.isErrorMessage = true;
                item.ErrorMessage = 'Please enter amount';
                return false;
            }else{
                item.errorClass = '';
                item.isErrorMessage = false;
                item.ErrorMessage = '';
                return  true;
            }
        })
        if(isFeeValid && isOppValid){
            this.cpLineItemData = this.cpLineItemData.map(({errorClass,isErrorMessage,ErrorMessage, ...rest }) => rest)
            this.oppLineItemData = this.oppLineItemData.map(({errorClass,isErrorMessage,ErrorMessage, ...rest }) => rest)
            this.omnidata.cplineConfigured = this.cpLineItemData;
            this.omnidata.deletedCPLineList = this.deletedItems;
            this.omnidata.opplineConfigured = this.oppLineItemData;
            this.omnidata.deletedOppLineList = this.deletedOppItems;
            this.omniApplyCallResp(this.omnidata);
            this.onSaveState();
            this.omniNextStep();
        }
    }

    onSaveState(){
        let mySaveState = {
            'cplineConfigured' : this.cpLineItemData,
            'opplineConfigured' : this.oppLineItemData,
            'deletedCPLineList' : this.deletedItems,
            'deletedOppLineList' : this.deletedOppItems,
            'productCodesList' :  this.productCodesList,
            'isDealSupportUser' : this.isDealSupportUser,
            'isProductPresent' : this.isProductPresent,
            'cpLineIndex' : this.cpLineIndex
        }
        let usePubSub = true;
        this.omniSaveState(mySaveState,stateKey,usePubSub);
    }
    
}