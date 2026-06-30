import { api, LightningElement,track,wire } from 'lwc';
import { getObjectInfo,getPicklistValues } from "lightning/uiObjectInfoApi";
import PRODUCT_OBJECT from "@salesforce/schema/Product2";
import PRODUCT_SCOPE_FIELD from "@salesforce/schema/Product2.Crt_Product_scope__c";
import { getRecord } from "lightning/uiRecordApi";
import {logError} from 'c/commonLoggingUtils';
const fields = [PRODUCT_SCOPE_FIELD];
const CMAX_UNIFIED_INSIGHTS_FEE = 'CMax - Unified Insights fee';

export default class CrtOpportunityServiceItemCmp extends LightningElement {
   
    @api service; // variable is used to store service record
    @api serviceOptions;// variable is used to store service list for service picklist
    @api isAmount;
    @api isPercentage;
    @api type;
    @api defaultServiceData;
    @api productScopeValues;
    @api serviceRecordId;
    @api dbSelectedScope= [];
    @api oppDealClosedDate;

    @api
    checkServiceData(){
        return this.validate();
    }

    @track errors = {}; // Field-specific error messages
    @track errorMessages = ''; // Consolidated row-level errors
    @track hasErrors = false;
    @track hasProductScopeError = false; // specific to ProductScope group
    @track productScopeErrorMessage = ''; // shown within child component
    @track iscmax;
    @track iscyield;
    @track shouldAutoSelectScopes = false; // Flag to trigger auto-select after wire loads

    defaultProductRecordTypeId;    
    selectedScope = [];

    //New Added
    isManagedSvcSelected = false;

    connectedCallback(){
        console.log('Service==',JSON.stringify(service));
    }
    @wire(getRecord, {recordId: "$serviceRecordId",fields})
    serviceRecords({ error, data }){
        console.log('serviceRecordId >>',this.serviceRecordId);
        if(data){
            // Base values coming from getRecord (may be incomplete)
            let productScopeValues = data.fields.Crt_Product_scope__c.value?.split(';') || [];
            // Minimal, non-invasive fallback: if fewer than expected, use fixed canonical list
            // Requested fixed list: 'Sponsored Products', 'Onsite Display', 'Offsite'
            const expectedValues = ['Sponsored Products','Onsite Display','Offsite'];
            // normalize: trim empties
            productScopeValues = productScopeValues.filter(v => v && v.trim()).map(v => v.trim());
            if (productScopeValues.length < expectedValues.length) {
                productScopeValues = expectedValues;
            }
            this.productScopeValues = productScopeValues.map(item=>{
                return {
                    label: item,
                    value: item,
                    checked: false
                }
            }); 
            // Process deferred auto-select if needed
            if (this.shouldAutoSelectScopes) {
                this.processAutoSelectScopes();
                this.shouldAutoSelectScopes = false; // Reset flag
            }           
        }
        if(error){
            console.log(`failed at getting product data => ${JSON.stringify(error)}`);
            logError('Failed at getRecord ' + JSON.stringify(error),'CrtOpportunityServiceItemCmp','');
        }    
    }
    
    @wire(getObjectInfo, { objectApiName: PRODUCT_OBJECT })
    results({ error, data }) {
      if (data) {
        this.defaultProductRecordTypeId = data.defaultRecordTypeId;        
      }
    }

    get productNameClass() {
        return this.errors.ProductName ? 'slds-has-error' : '';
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
    get billingFrequencyClass(){
        return this.errors.BillingFrequency ? 'slds-has-error' : '';
    }
    // Red border container class for Product Scope checkbox group
    get productScopeClass() {
        return this.hasProductScopeError ? 'slds-form-element slds-has-error slds-p-around_small slds-border_top slds-border_bottom slds-border_left slds-border_right' : 'slds-form-element slds-p-around_small';
    }
    get checkIfDateToDisplay(){
        console.log('Inside checkDate');
        console.log('Name: ', this.service.ProductName);
        console.log('CM-->',this.iscmax,'--cy-->',this.iscyield,'--useRS--');
        console.log('CanUseRevenueSchedule-->', this.service.CanUseRevenueSchedule);
        
        // Return true if CYield (existing behavior)
        if (this.iscyield) return true;
        
        // Return true if CMax with new unified fee
        if (this.iscmax) {
            const serviceData = this.defaultServiceData?.get(this.service.ProductName);
            if (serviceData && serviceData.ProductName === CMAX_UNIFIED_INSIGHTS_FEE) {
                return true;
            }
        }
        
        // Return true if CMax with revenue schedule capability (existing condition)
        return this.iscmax && this.service.CanUseRevenueSchedule;
    }

    get showBillingFrequency(){
        // Show for CYield (existing behavior)
        if (this.iscyield) return true;
        
        // Show for CMax with the specific unified fee service
        if (this.iscmax) {
            const serviceData = this.defaultServiceData?.get(this.service.ProductName);
            if (serviceData && serviceData.ProductName === CMAX_UNIFIED_INSIGHTS_FEE) {             
                return true;
            }
        }
        return false;
    }

    get isCMaxUnifiedFeeService(){
        // Check if this is CMax opportunity with Unified View Fee service
        if (this.iscmax) {
            const serviceData = this.defaultServiceData?.get(this.service.ProductName);
            return serviceData && serviceData.ProductName === CMAX_UNIFIED_INSIGHTS_FEE;
        }
        return false;
    }

    get billingFrequencyValueForCMax(){
        return 'Monthly';
    }

    connectedCallback(){
        this.iscmax = this.type === 'Operational CMax Opportunity';
        this.iscyield = this.type === 'Operational CYield Opportunity';
        if(this.dbSelectedScope && this.dbSelectedScope.length > 0) {
            this.selectedScope = [...this.dbSelectedScope];
        }
        
        console.log('Inside connectedCallback==> dbSelectedScope -> ', this.dbSelectedScope, 'selectedScope==> ', this.selectedScope);
        // initialize product scope error state based on existing selection
        this.updateProductScopeErrorState();
    }

    validate(fieldName=null,fieldValue=null){
        
        let isValid = true;
        let errors = { ...this.errors }
        const mandatoryFields = ['ProductName', 'ExpectedLaunchDate', 'ExpectedEndDate', 'EstimatedAmount'];
        const rules = {
            ProductName : (value)=>{
                if(!value || value.length <= 0 ){
                    
                    return  'Please enter Service Name.';
                    
                }
            },
            ExpectedLaunchDate : (value) => {
                if(this.service.ProductName && this.service.ProductName.length > 0 && this.service.ProductType == 'Service' 
                    && this.service.ProductSubType == 'Amount' 
                    && (this.service.CanUseRevenueSchedule || this.isCMaxUnifiedFeeService)
                    && this.iscmax
                    && (value == null || value.length <= 0))
                {
                   
                    return 'Please provide an Expected Launch Date.';                    
                }
                
                if( value != null && value.length > 0 && this.service.ProductName.length > 0 && this.service.ProductType == 'Service' 
                    && this.service.ProductSubType == 'Amount' 
                    && (this.iscyield || (this.iscmax && (this.service.CanUseRevenueSchedule || this.isCMaxUnifiedFeeService))) && this.oppDealClosedDate) // vivek 28/01/2026 SF1-26958
                {
                    let convertedExpectedLaunchDate = new Date(value);
                    let launchDateInTmestamp = convertedExpectedLaunchDate.getTime();

                    //SF1-24072
                    let opportunityDealClosedDate = new Date(this.oppDealClosedDate); // vivek 28/01/2026 SF1-26958
                   if(launchDateInTmestamp < opportunityDealClosedDate){
                        return'Expected Launch Date should be greater than deal closed date.';
                    } 
                }
            },
            ExpectedEndDate : (value)=>{
                if( this.service.ProductName && this.service.ProductName.length > 0 && this.service.ProductType == 'Service' 
                    && this.service.ProductSubType == 'Amount' 
                    && (this.service.CanUseRevenueSchedule || this.isCMaxUnifiedFeeService)
                    && this.iscmax
                    && (value == null || value.length <= 0))
                {
                    return 'Please provide an Expected End Date.';
                }
               // if(value != null && value.length >0 && this.service.ExpectedLaunchDate != null && this.service.ExpectedLaunchDate.length >0) // old
               const hasValidLaunchDate = this.service.ExpectedLaunchDate != null && (typeof this.service.ExpectedLaunchDate === 'string' ? this.service.ExpectedLaunchDate.length > 0 : true); // vivek 28/01/2026
               if(value && hasValidLaunchDate) // vivek 28/01/2026
                {            
                    let convertedExpectedLaunchDate = new Date(this.service.ExpectedLaunchDate);
                    let launchDateInTmestamp = convertedExpectedLaunchDate.getTime();
                    let convertedExpectedEndDate = new Date(value);
                    let endDateInTmestamp = convertedExpectedEndDate.getTime();
                    if(endDateInTmestamp < launchDateInTmestamp)
                    {
                        return 'Expected End Date should be greater than Expected Launch Date.';
                    }                    
                }
            },
            EstimatedAmount: (value) => {  // SF1-24468
                if (this.isAmount && (!value || value <= 0)) {
                    return 'Please enter Estimated Amount.';
                }
            }
        }
        // Validate a specific field or all fields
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
                if (!mandatoryFields.includes(key)) {
                    return; // Skip validation for non-mandatory fields
                }
                const value = this.service[key];
                const error = rules[key](value);
                if (error) {
                    errors[key] = error;
                    isValid = false;
                } else {
                    delete errors[key];
                }
            });
        }
        // Product Scope validation for Managed Services (Percentage-based)
        // If isPercentage is true and no scopes are selected, raise error within child and row-level
        if (this.isPercentage) {
            if (!this.selectedScope || this.selectedScope.length === 0) {
                errors.ProductScope = 'At least one product must be selected for Managed Services.';
                isValid = false;
                this.hasProductScopeError = true;
                this.productScopeErrorMessage = errors.ProductScope;
            } else {
                delete errors.ProductScope;
                this.hasProductScopeError = false;
                this.productScopeErrorMessage = '';
            }
        } else {
            // reset when not in percentage mode
            delete errors.ProductScope;
            this.hasProductScopeError = false;
            this.productScopeErrorMessage = '';
        }

        this.setErrors(errors);
        return isValid;
    }
    
    validateField(fieldName, fieldValue) {
        return this.validate(fieldName, fieldValue); // Validate a single field
    }

    setErrors(errors) {
        this.errors = errors || {};
        this.errorMessages = Object.values(errors); // Combine all errors into one string
        this.hasErrors = Object.keys(errors).length > 0;
    }

    handleCheckboxChange(event){
        try{
            const fieldName = event.target.name;
            const isChecked = event.target.checked;
            const fieldValue = event.target.value;
            
            if(isChecked){
                this.selectedScope.push(fieldValue);
            }else{
                this.selectedScope = this.selectedScope.filter(
                    (value) => value !== fieldValue
                );
            }
            console.log('Inside handleCheckboxChange==> selectedScope -> ', JSON.stringify(this.selectedScope));

            // Update local error state immediately for UX
            this.updateProductScopeErrorState();

             // Dispatch a custom event to notify the parent about the change
             this.dispatchEvent(new CustomEvent('servicefieldchange', {
                detail: {
                    id: this.service.serviceId,
                    fieldName: fieldName,
                    fieldValue: this.selectedScope.join(';')
                }
            }));
        }catch(error){
            console.log(`failed at handleCheckboxChange => ${JSON.stringify(error)}`);
            logError('Failed at handleCheckboxChange ' + JSON.stringify(error),'CrtOpportunityServiceItemCmp','');
        }
    }

    // method is called to remove  record on delete and dispatch a custom event to parent component
    removeService(event) {
        this.dispatchEvent(new CustomEvent('delete', {
            detail: { id: this.service.serviceId, LineId: event.target.accessKey }
        }));
    }   

    // method is called when user changes the input of any field
    handleFieldChange(event) {
        try{
            const fieldName = event.target.name;
            const fieldValue = event.target.value;
            console.log('Service record id =',fieldValue);
            this.validateField(fieldName, fieldValue);
            if(fieldName === 'ProductName'){
                let serviceData = this.defaultServiceData.get(fieldValue);
                if(serviceData.ProductSubType === 'Amount'){
                    this.isAmount = true;
                    this.isPercentage = false;
                    // when switching away from Percentage, keep current selection state
                }
                if(serviceData.ProductSubType === 'Percentage'){
                    this.isPercentage = true;
                    this.isAmount = false;
                    this.serviceRecordId =fieldValue;
                    console.log('Service record id =',this.serviceRecordId);

                    // Auto-check ALL available Product Scope checkboxes on Percentage selection
                    // Additional explicit rule: only for the specific Managed Services product name
                    try {
                        const isManagedServicesByName = serviceData && serviceData.ProductName === 'Professional Services - Campaign Management - Managed Services';
                        if (isManagedServicesByName) {
                            // Defer auto-select until productScopeValues are populated
                            this.shouldAutoSelectScopes = true;
                        }
                    } catch (autoScopeErr) {
                        // non-blocking
                        console.log('Auto-select-all scope failed', autoScopeErr);
                    }
                }
                
            }           
            // Dispatch a custom event to notify the parent about the change
            this.dispatchEvent(new CustomEvent('servicefieldchange', {
                detail: {
                    id: this.service.serviceId,
                    fieldName: fieldName,
                    fieldValue: fieldValue,
                    serviceData: this.service
                }
            }));
        } catch(error){
            console.log('error--->'+error);
        }
    }

    // helper to keep product scope error state in sync
    updateProductScopeErrorState() {
        if (this.isPercentage) {
            const hasError = !this.selectedScope || this.selectedScope.length === 0;
            this.hasProductScopeError = hasError;
            this.productScopeErrorMessage = hasError ? 'At least one product must be selected for Managed Services.' : '';
        } else {
            this.hasProductScopeError = false;
            this.productScopeErrorMessage = '';
        }
        // also refresh consolidated error map to keep Next button validations consistent
        const errors = { ...this.errors };
        if (this.hasProductScopeError) {
            errors.ProductScope = this.productScopeErrorMessage;
        } else {
            delete errors.ProductScope;
        }
        this.setErrors(errors);
    }

    // Helper to process auto-select after productScopeValues are populated
    processAutoSelectScopes() {
        try {
            // Re-check the condition since we're in a different context now
            const serviceData = this.defaultServiceData.get(this.serviceRecordId);
            const isManagedServicesByName = serviceData && serviceData.ProductName === 'Professional Services - Campaign Management - Managed Services';
            if (!isManagedServicesByName) {
                return; // Not the target service, exit early
            }

            // Proceed with auto-select
            const allScopeValues = (this.productScopeValues || []).map(it => it.value).filter(v => !!v);
            if (allScopeValues.length > 0) {
                // set all checked flags in productScopeValues (drives UI)
                this.productScopeValues = (this.productScopeValues || []).map(it => ({ ...it, checked: true }));
                // set selectedScope to all values (drives validation and event payload)
                this.selectedScope = [...allScopeValues];

                // Clear any scope validation error since selection is now non-empty
                this.updateProductScopeErrorState();

                // Notify parent that ProductScope changed due to auto-select-all
                this.dispatchEvent(new CustomEvent('servicefieldchange', {
                    detail: {
                        id: this.service.serviceId,
                        fieldName: 'ProductScope',
                        fieldValue: this.selectedScope.join(';')
                    }
                }));
            }
        } catch (autoScopeErr) {
            // non-blocking
            console.log('Auto-select-all scope failed', autoScopeErr);
        }
    }

    // expose a public check to the parent to block Next when invalid
    @api
    isValidForNext() {
        return this.validate();
    }
}