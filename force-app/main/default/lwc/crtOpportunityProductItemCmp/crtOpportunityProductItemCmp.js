import { LightningElement,api,track,wire} from 'lwc';
import { getObjectInfo } from "lightning/uiObjectInfoApi";
import OPPORTUNITY_OBJECT from '@salesforce/schema/Opportunity';
const ESTIMATED_AMOUNT_REQUIRED_MESSAGE = 'Please enter an Estimated Amount.';

export default class CrtOpportunityProductItemCmp extends LightningElement {
    @api product;
    @api type;
    @api productsOptions;
    @api oppDealClosedDate;
   
    @track iscmax;
    @track errors = {}; // Field-specific error messages
    @track errorMessages = ''; // Consolidated row-level errors
    @track hasErrors = false;
    @track iscyield;
    
    @api
    checkProductData(){
        return this.validate(); // Validate all fields
    }
    
    connectedCallback(){
        this.iscmax = this.type === 'Operational CMax Opportunity';
        this.iscyield = this.type === 'Operational CYield Opportunity';
        console.log('connectcallback3-->',this.type +'check',this.product.IsReadOnlyRevenue)
    }

    validate(fieldName=null,fieldValue=null){
        
        let isValid = true;
        let errors = { ...this.errors }
       
        const mandatoryFields = ['ProductName','Retailer','EstimatedAmount', 'ExpectedLaunchDate', 'ExpectedEndDate'];
        const rules = {
            ProductName :(value)=>{
                if(value.length <= 0 ){
                    return  'Please enter Product Name.';
                    
                }
            },
            Retailer :(value)=>{                
                if(this.product.ProductName.length > 0 && this.product.ProductType === 'Product' 
                    && this.iscmax && value.length <= 0){
                    return  'Please provide Retailer for Cmax Opportunity.';
                    
                }
            },
            EstimatedAmount : (value)=>{
                if(value.length <= 0 ){
                    return  ESTIMATED_AMOUNT_REQUIRED_MESSAGE;
                }
            },
            ExpectedLaunchDate : (value)=>{
                console.log('ExpectedLaunchDate ---- value === '+value);
                if(value == null || (value!= null && value.length <= 0) ){
                    return  'Please provide an Expected Launch Date.';
                }
                
                if(value!= null && value.length >0 && this.oppDealClosedDate){
                    let convertedExpectedLaunchDate = new Date(value); 
                    let opportunityDealClosedDate = new Date(this.oppDealClosedDate);
                    let launchDateInTmestamp = convertedExpectedLaunchDate.getTime();
                    let opportunityDealClosedTimeStamp = opportunityDealClosedDate.getTime();
                    let currentDate = new Date();
                    //let currentDateInTmestamp = currentDate.getTime();
                   if(launchDateInTmestamp < opportunityDealClosedTimeStamp){
                        return'Expected Launch Date should be greater than Deal close date.';
                    } 
                }
            },
            ExpectedEndDate : (value)=>{
                if(value == null || (value != null && value.length <= 0) ){
                    return  'Please provide an Expected End Date.';
                }
                if(value != null &&  value.length > 0 && this.product.ExpectedLaunchDate != null && this.product.ExpectedLaunchDate.length >0){            
                    let convertedExpectedLaunchDate = new Date(this.product.ExpectedLaunchDate);
                    let launchDateInTmestamp = convertedExpectedLaunchDate.getTime();
                    let convertedExpectedEndDate = new Date(value);
                    let endDateInTmestamp = convertedExpectedEndDate.getTime();
                   
                    if( endDateInTmestamp   < launchDateInTmestamp){
                        return'Expected End Date should be greater than Expected Launch Date.';
                       
                    }                    
                }
            }      
        }

        if (fieldName) {            
            if (!mandatoryFields.includes(fieldName)) {
                return true; // Non-mandatory field, no validation required
            }

            const error = rules[fieldName](fieldValue);
            
            if (error) {
                errors[fieldName] = error;
                isValid = false;
            } else {
                delete errors[fieldName];
            }
        } else {
            Object.keys(rules).forEach((key) => {
                const value = this.product[key];
                const error = rules[key](value);
                if (error) {
                    errors[key] = error;
                    isValid = false;
                } else {
                    delete errors[key];
                }
            });
        }
        this.setErrors(errors);
        return isValid;    
    }

    setErrors(errors) {
        this.errors = errors || {};
        this.errorMessages = Object.values(errors); // Combine all errors into one string
        this.hasErrors = Object.keys(errors).length > 0;
    }

    get productNameClass() {
        return this.errors.ProductName ? 'slds-has-error' : '';
    }

    get retailerClass() {
        return this.errors.Retailer ? 'slds-has-error' : '';
    }
    get estimatedAmountClass(){
        return this.errors.EstimatedAmount ? 'slds-has-error' : '';
    }

    get expectedLaunchDateClass(){
        return this.errors.ExpectedLaunchDate ? 'slds-has-error' : '';
    }

    get expectedEndDateClass(){
        return this.errors.ExpectedEndDate ? 'slds-has-error' : '';
    }
    
    get billingUnitClass(){
        return this.errors.BillingUnit ? 'slds-has-error' : '';
    }

    get budgetTypeClass(){
        return this.errors.BudgetType ? 'slds-has-error' : '';
    }

    get showEstimatedAmount(){
        return this.product.IsReadOnlyRevenue || this.iscyield;
    }

    removeProduct(event) {
        if (this.products.length >= 2) {
            this.products = this.products.filter(function (element) {
                return parseInt(element.id) !== parseInt(event.target.accessKey);
            });
        }
    }

    validateField(fieldName, fieldValue) {
        return this.validate(fieldName, fieldValue); // Validate a single field
    }

    handleFieldChange(event) {
        try{
            const fieldName = event.target.name;
            const fieldValue = event.target.value;
            this.validateField(fieldName, fieldValue);
            // Dispatch a custom event to notify the parent about the change
            this.dispatchEvent(new CustomEvent('fieldchange', {
                detail: {
                    id: this.product.id,
                    fieldName: fieldName,
                    fieldValue: fieldValue
                }
            }));
        }catch(error){
            console.log('error--->'+error);
        }
    }

    handleDelete(event) {
        // Notify parent component to delete this product
        this.dispatchEvent(new CustomEvent('delete', {
            detail: { id: this.product.id, LineId: event.target.accessKey}
        }));
    }
}