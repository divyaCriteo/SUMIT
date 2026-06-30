import { LightningElement,api,track,wire } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';


export default class CrtOpportunityProductServiceConfigurationCmp extends OmniscriptBaseMixin(LightningElement) {
    
    @api showSaveAndClose;
    // variable is used to store the Selected Product inputs coming from omniscript
    @api productJsonInput = {};    

    // variable is used to store Products inputs coming from omniscript
    @api rowProducts = {};    
    
    @api oppLines;
    @api cpLines;

    @api oppRecordTypeName;
    @api oppDealClosedDate;

    // variables used to manage index
    prodIndex = 0;
    serviceIndex = 0;

    // CGrowth configuration
    isCGrowthOpp = false;
    
    // variable store the values for default values as per product id map 
    defaultProductData = new Map();
    defaultServiceData = new Map();
    
    objectMap = new Map();

    // variables used to manages list as per the type
    @track products = [];
    @track services = [];
    
    // Store original state of products/services loaded from DB to track changes
    originalProducts = new Map();
    originalServices = new Map();
    
    
    @track serviceOptions = [];//variables used to manage list for service picklist
    @track productsOptions = [];//variables used to manage list for product picklist
    @track skipValidityonLoad;
    
    // variables used to manage output to pass data to omniscript
    @track omnidata = {
        productsConfigured : [],
        serviceConfigured : [],
        feeConfigured :[],
        oppLinesDeleted:[],
        cpLinesDeleted:[],
        isPPC: false      
    };
    dataFromDb=false;

    connectedCallback() {
        let key = 'customLwcKey';       
        let state = this.omniGetSaveState(key);
        console.log('inside connectedCallback1')
        this.showSaveAndClose = true;
        this.determineCGrowthOpp();
        if(state){
            this.products = state.productsConfigured;
            this.services = [...state.serviceConfigured];
            console.log('products', JSON.stringify(this.products));
            console.log('services', JSON.stringify(this.services));
        }else{
            this.skipValidityonLoad = true;
            this.initializeProductsFromJSON();
            this.initializeProductsFromDB();//Dinesh
            this.initializeServicesFromDB();//Dinesh
            console.log('products', JSON.stringify(this.products));
        }
        if((this.dataFromDb && this.omniJsonData?.isclone)){
                this.showSaveAndClose = !this.products.every(
                    prod => prod.BudgetType === 'Uncapped'
                );
                this.omnidata.isPPC = !this.showSaveAndClose;
        }
        this.initializeProductServiceOptions();
    }

    // Determine if this is a CGrowth opportunity
    determineCGrowthOpp() {
        this.isCGrowthOpp = this.oppRecordTypeName === 'Operational CGrowth Opportunity';
        console.log('isCGrowthOpp:', this.isCGrowthOpp);
    }

    // Getter to control service section visibility
    get showServices() {
        return !this.isCGrowthOpp;
    }
   
    disconnectedCallback(){
        try{
            let key = 'customLwcKey';
            let productSaveState = {
                "productsConfigured" : this.products,
                "serviceConfigured" : this.services                        
            }
            let usePubSub = true;
            this.omniSaveState(productSaveState,key, usePubSub);
        } catch(error){
            console.log('error--->'+error);
        }       
    }    
    
    // method get call on next button on Omniscrip
    checkValidityData(){        
        let isValid = false;
        let hasProduct = false;
        let hasService = false;
        let errorMsg = null;
        //New added for SF1-22746
       // let isManagedServicesScopeMissing = false;
       let hasChildScopeError = false;


        // Query for both legacy and CGrowth product components
        const legacyProdComponents = this.template.querySelectorAll(
            'c-crt-opportunity-product-item-cmp'
        );
        const cgrowthProdComponents = this.template.querySelectorAll(
            'c-crt-opportunity-c-growth-product-item-cmp'
        );
        
        // Combine both component lists
        const prodComponents = [...(legacyProdComponents || []), ...(cgrowthProdComponents || [])];
        
        console.log('prodComponents found:', prodComponents.length, '| this.products.length:', this.products.length);
       
        prodComponents?.forEach((childCmp) => {            
            const childIsValid = childCmp.checkProductData(); 
            console.log('Product validation result:', childIsValid);
            if (!childIsValid) {
                isValid = false; // If any child is invalid, mark the entire process as invalid
            }else{
                isValid = true;
                hasProduct = true;
            }
        }); 
        
        const serviceComponents = this.template.querySelectorAll(
            'c-crt-opportunity-service-item-cmp'
        );

        if((this.oppRecordTypeName == 'Operational CYield Opportunity' || this.oppRecordTypeName == 'Operational CMax Opportunity') && 
        prodComponents.length == 0 && serviceComponents.length > 0){
            isValid = true;
        }

        serviceComponents.forEach((childCmp) => {
            // Validate general service fields (existing)
            const isserviceValid = typeof childCmp.checkServiceData === 'function' ? childCmp.checkServiceData() : true;
            if (!isserviceValid) {
                isValid = false;
            } else {
                hasService = true;
            }

            // Enforce Managed Services scope validation using child's API
            // Prefer isValidForNext if available; fallback to checkServiceData for older versions.
            const isScopeValid = typeof childCmp.isValidForNext === 'function'
                ? childCmp.isValidForNext()
                : (typeof childCmp.checkServiceData === 'function' ? childCmp.checkServiceData() : true);

            console.log('[PARENT] isScopeValid returned ==> ', isScopeValid, 'for', childCmp?.tagName);

            if (!isScopeValid) {
                isValid = false;
                hasChildScopeError = true;
            }

            console.log('[PARENT] hasChildScopeError current =>', hasChildScopeError);
        }); 

        //Fina decision AFTER the loop
        console.log('hasChildScopeError=', hasChildScopeError,
            '| isValid=', isValid,
            '| hasService=', hasService,
            '| hasProduct=', hasProduct
        );

        // SF1-25614 CMAX BudgetType validation
        if (this.oppRecordTypeName === 'Operational CMax Opportunity') {
            const hasAnyProduct = this.products && this.products.length > 0;
            if (hasAnyProduct) {
                const isBlank = (v) => v === null || v === undefined || (typeof v === 'string' && v.trim().length === 0);
                const missingBudgetTypeInProducts = (this.products || []).some(p => isBlank(p?.BudgetType));
                if (missingBudgetTypeInProducts) {
                    isValid = false;
                    errorMsg = 'Please provide a Budget Type.';
                }
            }
        }

        // handle Validation
        if(!hasProduct && !hasService){
            isValid = false;
            errorMsg = 'Please select at least one Product or one Service';
        } else if(!isValid && !errorMsg){
            // keep existing generic message only if a specific message was not already set
            errorMsg = 'Please Correct the Product/Service details';
        }

        // NEW ADDED  
        if(hasChildScopeError){
            // Child already shows inline error; do not duplicate banner message
            // Keep the user on the current step by returning early without setting FailureMessageOnOppLineItem
            return;
        }
        //END

        if(!isValid){
            this.omniApplyCallResp({
                FailureMessageOnOppLineItem: errorMsg
            });
            console.log('Validation failed -> ', errorMsg);
            return;
        }

        

        //if everything is OK, clear old error, send data, go next
        this.omniApplyCallResp({
            FailureMessageOnOppLineItem: null
        });

            this.createResultData();
            console.log('products to insert1: ',JSON.stringify(this.omnidata));
            this.omniApplyCallResp(this.omnidata);
            this.omniNextStep();
       
    }

    handleSaveClose(){
        this.omnidata.SaveAndCloseConfigureProducts = true;
        this.checkValidityData();
    }

    clearSaveState() {
        try {
            let key = 'customLwcKey';
            let emptySaveState = {
                "productsConfigured": [],
                "serviceConfigured": []
            };
            let usePubSub = true;
            this.omniSaveState(emptySaveState, key, usePubSub);
        } catch(error) {
            console.log('error clearing save state:', error);
        }
    }

    // Helper method to calculate Total Budget for CGrowth products
    calculateTotalBudget(product) {
        if (product.AlwaysOn && product.MonthlyBudget) {
            return parseFloat(product.MonthlyBudget);
        } else if (!product.AlwaysOn && product.MonthlyBudget && product.Months) {
            return parseFloat(product.MonthlyBudget) * parseInt(product.Months);
        }
        return 0;
    }

    // Helper method to check if a product has been modified
    isProductModified(product) {
        const original = this.originalProducts.get(product.id);
        if (!original) {
            console.log('Product', product.id, 'is new (no original found)');
            return true; // New product
        }
        
        // Compare key fields that can be modified
        let fieldsToCompare = ['ProductName', 'Retailer', 'EstimatedAmount', 'ExpectedLaunchDate', 'ExpectedEndDate', 'BillingUnit', 'BudgetType', 'RevenueUnitPrice'];
        
        // Use CGrowth fields if applicable
        if (this.isCGrowthOpp) {
            fieldsToCompare = ['ProductName', 'MonthlyBudget', 'AlwaysOn', 'ExpectedLaunchDate', 'Months', 'ExpectedEndDate', 'TotalBudget'];
        }
        
        const hasChanged = fieldsToCompare.some(field => {
            const originalValue = original[field];
            const currentValue = product[field];
            const changed = originalValue !== currentValue;
            if (changed) {
                console.log(`Product ${product.id} field ${field} changed: "${originalValue}" -> "${currentValue}"`);
            }
            return changed;
        });
        
        console.log('Product', product.id, 'modified:', hasChanged);
        return hasChanged;
    }

    // Helper method to check if a service has been modified
    isServiceModified(service) {
        const original = this.originalServices.get(service.serviceId);
        if (!original) {
            console.log('Service', service.serviceId, 'is new (no original found)');
            return true; // New service
        }
        
        // Compare key fields that can be modified
        const fieldsToCompare = ['ProductName', 'FeeAmount', 'EstimatedAmount', 'BillingUnit', 'BillingFrequency', 'ExpectedLaunchDate', 'ExpectedEndDate', 'ProductScope'];
        const hasChanged = fieldsToCompare.some(field => {
            const originalValue = original[field];
            const currentValue = service[field];
            const changed = originalValue !== currentValue;
            if (changed) {
                console.log(`Service ${service.serviceId} field ${field} changed: "${originalValue}" -> "${currentValue}"`);
            }
            return changed;
        });
        
        return hasChanged;
    }

    createResultData(){
        // Set isClone to false to indicate we want to update existing records, not create clones
       // this.omnidata.isClone = false;
      if(this.omniJsonData?.isclone === true){
            let ClonedProducts = [];
            this.products.forEach(clonedProductObj => {
                clonedProductObj.LineId = null;
                ClonedProducts.push(clonedProductObj);
            });
            // Send new products (no LineId) or modified existing products (have LineId but changed)
            this.omnidata.productsConfigured = ClonedProducts;

            console.log('Total products configured clone:', this.omnidata.productsConfigured.length);

        }else{
            // Send new products (no LineId) or modified existing products (have LineId but changed)
            this.omnidata.productsConfigured = this.products.filter(product =>
                !product.LineId || this.isProductModified(product)
            ).map(product => {
                // For updates, keep LineId. For inserts, ensure LineId is null
                const result = { ...product };
                if (!product.LineId) {
                    result.LineId = null; // Explicitly set to null for new products
                }
                 return result;
            });

           
        }
        
       
        if(this.omniJsonData?.isclone === true){
                this.services.forEach(clonedServiceObj => {
                    clonedServiceObj.LineId = null;
                if(clonedServiceObj.ProductSubType === 'Amount') {
                    this.omnidata.serviceConfigured.push(clonedServiceObj);
                } else if(clonedServiceObj.ProductSubType ===  'Percentage') {
                    this.omnidata.feeConfigured.push(clonedServiceObj);
                }
                });
          }else{
            this.services.forEach(serviceObj => {
                // Send new services (no LineId) or modified existing services (have LineId but changed)
                if(!serviceObj.LineId || this.isServiceModified(serviceObj)) {
                    const result = { ...serviceObj };
                    if (!serviceObj.LineId) {
                        result.LineId = null; // Explicitly set to null for new services
                    }
                    const billingFrequencyValue = 'Monthly'; // Default value for Monthly
                    if (this.defaultServiceData?.get(serviceObj?.ProductName)?.ProductName === 'CMax - Unified Insights fee') {
                        result.BillingFrequency = billingFrequencyValue;
                    }
                    if(serviceObj.ProductSubType === 'Amount') {
                        this.omnidata.serviceConfigured.push(result);
                    } else if(serviceObj.ProductSubType ===  'Percentage') {
                        this.omnidata.feeConfigured.push(result);
                    }
                }
                });
            
        }
       
       console.log('this.omnidata9 after->', JSON.stringify(this.omnidata));
        // Clear the save state after successfully creating result data
        this.clearSaveState();
    }

    // Method is uesd to initialize the product and service options
    initializeProductServiceOptions(data = this.rowProducts) {
        data.forEach(productData => {           
            if(productData.ProductType === 'Product') {
                this.defaultProductData.set(productData.ProductId,productData);
                this.productsOptions.push({label: productData.ProductName, value: productData.ProductId})
            } else if(productData.ProductType === 'Service') {
                console.log('productData:', JSON.stringify(productData));
                this.defaultServiceData.set(productData.ProductId,productData);    
                this.serviceOptions.push({label: productData.ProductName, value: productData.ProductId})
            }
        })
        console.log('productsOptions->', JSON.stringify(this.productsOptions));
    }
  
    initializeProductsFromJSON(data = this.productJsonInput) {   
        console.log('productJsonInput->', JSON.stringify(this.productJsonInput));   
        console.log('data->', JSON.stringify(data));    
        this.products = [];
        data?.forEach(productData => {
            
            if(productData.ProductType === 'Product'){
                const numberOfRetailers = productData.numberOfRetailers;
                for (let i = 0; i < numberOfRetailers; i++) {
                    if(productData.isSelectedProduct){
                        this.products.push({
                            id : this.prodIndex,
                            PBEId: productData.PBEId,
                            ProductType: productData.ProductType,
                            ProductSubType: productData.ProductSubType,
                            ProductName: productData.ProductId,
                            ProductScope: productData.ProductScope,
                            Retailer: '',
                            EstimatedAmount: '',
                            ExpectedLaunchDate: '',
                            ExpectedEndDate: '',
                            BillingUnit: '',
                            BudgetType: '',
                            RevenueUnitPrice:'',
                            IsReadOnly :true,
                            IsReadOnlyRevenue: true,
                            CanUseRevenueSchedule : productData.CanUseRevenueSchedule,
                            HasRevenueSchedule : productData.HasRevenueSchedule,
                            isCGrowth: this.isCGrowthOpp,
                            MonthlyBudget: '',
                            AlwaysOn: false,
                            Months: '',
                            TotalBudget: 0
                        });
                        ++this.prodIndex;
                    }
                }
            }
        });
         console.log('products->', JSON.stringify(this.products));
    }

    //Dinesh
    initializeProductsFromDB(data = this.oppLines) {
    console.log('this.omniJsonData111->', JSON.stringify(this.omniJsonData));
        if(data != null && data.length > 0) {
            this.dataFromDb = true;
            data?.forEach(productData => {
                this.objectMap.set(productData.Id,'OpportunityLineItem');
                if(productData.ProductType === 'Product' && productData.ProductSubType === 'Amount'){
                    let product = {
                        id : this.prodIndex,
                        LineId : productData.Id,
                        PBEId: productData.PBEId,
                        ProductType: productData.ProductType,
                        ProductSubType: productData.ProductSubType,
                        ProductName: productData.ProductId,
                        ProductScope: productData.ProductScope,
                        Retailer: productData.Retailer,
                        EstimatedAmount: productData.EstimatedAmount,
                        ExpectedLaunchDate: productData.ExpectedLaunchDate,
                        ExpectedEndDate: productData.ExpectedEndDate,
                        BillingUnit: productData.BillingUnit,
                        BudgetType: productData.BudgetType,
                        RevenueUnitPrice: this.omniJsonData?.isclone === true? '' : productData.RevenueUnitPrice,
                        IsReadOnly :true,
                        IsReadOnlyRevenue: this.omniJsonData?.isclone === true? true: false,
                        CanUseRevenueSchedule : productData.CanUseRevenueSchedule,
                        HasRevenueSchedule : this.omniJsonData?.isclone === true? false: productData.HasRevenueSchedule,
                        isCGrowth: this.isCGrowthOpp,
                        AlwaysOn: productData.AlwaysOn,
                        Months: productData.Months,
                        MonthlyBudget: productData.MonthlyBudget,
                        TotalBudget: productData.TotalBudget
                    };
                    this.products.push(product);
                    console.log('Initialized product from DB:', JSON.stringify(product));
                    // Store original state for change tracking
                    this.originalProducts.set(product.id, JSON.parse(JSON.stringify(product)));
                    ++this.prodIndex;
                } else if(productData.ProductType === 'Service' && productData.ProductSubType === 'Amount') {                    
                    let service = {
                        isAmount : true,
                        isPercentage : false,
                        LineId : productData.Id,
                        serviceId : this.serviceIndex +1, 
                        ProductName: productData.ProductId,
                        FeeAmount: productData.EstimatedAmount, //check this assignment Dinesh
                        PBEId : productData.PBEId,
                        ProductType: productData.ProductType,
                        ProductSubType: productData.ProductSubType,
                        ProductScope:productData.ProductScope,
                        EstimatedAmount: productData.EstimatedAmount,
                        BillingUnit:productData.BillingUnit,
                        BillingFrequency:productData.BillingFrequency,
                        ExpectedLaunchDate: productData.ExpectedLaunchDate,
                        ExpectedEndDate : productData.ExpectedEndDate,
                        CanUseRevenueSchedule : productData.CanUseRevenueSchedule,
                        HasRevenueSchedule : this.omniJsonData?.isclone === true? false: productData.HasRevenueSchedule,
                        IsReadOnly :true
                    };
                    this.services.push(service);
                    // Store original state for change tracking
                    this.originalServices.set(service.serviceId, JSON.parse(JSON.stringify(service)));
                    ++this.serviceIndex;
                }
            });
        }
      
    }

    //Dinesh
    initializeServicesFromDB(data = this.cpLines){
        if(data != null && data.length > 0) {
            data?.forEach(serviceData => {
                if(serviceData.ProductType === 'Service'  && serviceData.ProductSubType === 'Percentage') {
                    this.objectMap.set(serviceData.Id,'QuoteLineItem');
                    let productScopeValues;
                    let selectedFeeScopeList = '';
                    if(serviceData.FeeScope){
                        let FeeScopeList = serviceData.FeeScope?.split(';');
                        selectedFeeScopeList = serviceData.ServiceFeeScopeValues?.split(';');
                        productScopeValues = FeeScopeList?.map(item=>{  
                            let checked = selectedFeeScopeList?.includes(item) ? true : false;                          
                            return {
                                label: item,
                                value: item,
                                checked: checked
                            }
                        });            
                    }

                    let service = {
                        isAmount : false,
                        isPercentage : true,
                        LineId : serviceData.Id,
                        serviceId : this.serviceIndex, 
                        ProductName: serviceData.ProductId,
                        PBEId : serviceData.PBEId,                
                        ProductType: serviceData.ProductType,
                        ProductSubType: serviceData.ProductSubType,
                        ProductScopeValuesPopulated: productScopeValues,
                        CanUseRevenueSchedule : false,
                        ProductScope:selectedFeeScopeList,
                        IsReadOnly :true
                    };
                    this.services.push(service);
                    // Store original state for change tracking
                    this.originalServices.set(service.serviceId, JSON.parse(JSON.stringify(service)));
                    ++this.serviceIndex;
                }
            });
        }
    }
   
    addProduct() {
        ++this.prodIndex;
        let newItem;
        
        if (this.isCGrowthOpp) {
            newItem = [{ 
                id: this.prodIndex,
                PBEId: '',
                ProductType: '',
                ProductSubType: '',
                ProductName: '',
                MonthlyBudget: '',
                AlwaysOn: false,
                ExpectedLaunchDate: '',
                Months: '',
                ExpectedEndDate: '',
                TotalBudget: 0,
                isCGrowth: true
            }];
        } else {
            newItem = [{ 
                id: this.prodIndex,
                PBEId: '',
                ProductType: '',
                ProductSubType: '',
                ProductName: '',
                Retailer: '',
                ProductScope: '',
                EstimatedAmount: '',
                ExpectedLaunchDate: '',
                ExpectedEndDate: '',
                BillingUnit: '',
                BudgetType: '',
                IsReadOnly : false,
                IsReadOnlyRevenue: true,
                CanUseRevenueSchedule : '',
                RevenueUnitPrice: '',
                isCGrowth: false
            }];
        }
        
        this.products = this.products.concat(newItem);
        this.omnidata.productsConfigured =  this.products;
    }

    addService() {
        ++this.serviceIndex;
        var newItem = [{ serviceId : this.serviceIndex }];
        this.services = this.services.concat(newItem);    
        
        // this.omniApplyCallResp(this.omnidata);
    }

    handleDelete(event) {       
        const productId = event.detail.id;
        const LineId = event.detail.LineId;
        if(this.omniJsonData?.isclone === true){
            this.products = this.products.filter(function (element) {
                if (parseInt(element.id) !== parseInt(productId)) {
                    element.LineId = null;
                    return true;
                }
                return false;
            }); 
        }else{
        let oppLinesToDelete = [...this.omnidata.oppLinesDeleted];
        this.products = this.products.filter(function (element) {
            if(element.LineId === LineId) {
                oppLinesToDelete.push(element.LineId);
            }
            return parseInt(element.id) !== parseInt(productId);
        });
        // Remove from original products map to prevent update attempts
        this.originalProducts.delete(productId);
        this.omnidata.productsConfigured =  this.products;
        this.omnidata.oppLinesDeleted = oppLinesToDelete;
        }
        
    }

    handleServiceDelete(event){
        const serviceId = event.detail.id;  
        const LineId = event.detail.LineId;
        if(this.omniJsonData?.isclone === true){
            this.services = this.services.filter(function (element) {
                if (parseInt(element.serviceId) !== parseInt(serviceId)) {
                    element.LineId = null;
                    return true;
                }
                return false;
            }); 
        }else{
        let oppLinesToDelete = [...this.omnidata.oppLinesDeleted];
        let cpLinesToDelete = [...this.omnidata.cpLinesDeleted];
        let shallowObjectMap = this.objectMap;

        this.services = this.services.filter(function (element) {
            if(element.LineId === LineId){
                if(shallowObjectMap && shallowObjectMap.get(LineId) === 'OpportunityLineItem') {
                    oppLinesToDelete.push(element.LineId);
                } else {
                    cpLinesToDelete.push(element.LineId);
                }
            }
            return parseInt(element.serviceId) !== parseInt(serviceId);
        });  
        // Remove from original services map to prevent update attempts
        this.originalServices.delete(serviceId);
        this.omnidata.oppLinesDeleted = oppLinesToDelete;      
        this.omnidata.cpLinesDeleted = cpLinesToDelete; 
        }
        
    }

    handleFieldChange(event) {
        try{
            const updatedField = event.detail;            
            const index = this.products.findIndex(product => product.id === updatedField.id);
           console.log('index->',index);
            if (index !== -1) {    
                     
                if(updatedField.fieldName === 'ProductName'){
                    console.log('Updatedfield->', updatedField.fieldName, 'with value:', updatedField.fieldValue, 'for product ID:', updatedField.id);       
                     console.log('this.defaultProductData->', JSON.stringify(this.defaultProductData));
                    let productData = this.defaultProductData.get(updatedField.fieldValue);
                    console.log('productData->', JSON.stringify(productData));
                    this.products[index].PBEId = productData.PBEId;
                    this.products[index].ProductType = productData.ProductType;
                    this.products[index].ProductSubType = productData.ProductSubType;
                    this.products[index].CanUseRevenueSchedule = productData.CanUseRevenueSchedule;                    
                }
                
                // Handle AlwaysOn toggle for CGrowth products
                if(updatedField.fieldName === 'AlwaysOn') {
                    if (updatedField.fieldValue) {
                        // Always On = true, clear months and expected end date
                        this.products[index].Months = null;
                        this.products[index].ExpectedEndDate = null;
                    }
                }
                
                // Update the product field
                this.products[index] = { ...this.products[index], [updatedField.fieldName]: updatedField.fieldValue};
                
                // Log the update for debugging
                console.log(`Updated product ${this.products[index].id}, field ${updatedField.fieldName} = ${updatedField.fieldValue}`);
            }
            this.omnidata.productsConfigured =  this.products;
            console.log('Updatedproductslist->', JSON.stringify(this.products));
            // Check if all BudgetType values are "Uncapped"
            if(!this.dataFromDb || (this.dataFromDb && this.omniJsonData?.isclone)){
                this.showSaveAndClose = !this.products.every(
                    prod => prod.BudgetType === 'Uncapped'
                );
                this.omnidata.isPPC = !this.showSaveAndClose;
            }

        } catch(e){
            console.log('error-->'+e);
        }
    }

    handleServiceFieldChange(event){
        try {
            const updatedField = event.detail;          
            const index = this.services.findIndex(service => service.serviceId === updatedField.id);

            if (index !== -1) {
                // Update the specific field in the product
                if(updatedField.fieldName === 'ProductName') {
                    let productData = this.defaultServiceData.get(updatedField.fieldValue);
                    this.services[index].PBEId = productData.PBEId;
                    this.services[index].ProductType = productData.ProductType;
                    this.services[index].ProductSubType = productData.ProductSubType;
                    this.services[index].CanUseRevenueSchedule = productData.CanUseRevenueSchedule;
                }
                this.services[index] = { ...this.services[index], [updatedField.fieldName]: updatedField.fieldValue };                    
            }                
        } catch(e){
            console.log('error-->'+e);
        }
    }
}