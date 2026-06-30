import { LightningElement, api,track } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';
export default class CrtFeeNegotiationCmp extends OmniscriptBaseMixin(LightningElement) {

    @api productData;
    @api cpLineInput;
    @api cpData;
    @track CpLineTableData = [];

    @track serviceOptions = [];

    @track isReadyForNewItem = false;

    newCpLineIndex = 0;
    @track newCpLineTableData =[];

    defaultServiceData = new Map();

    deletedItems = [];

    @track
    isProductPresent= false;
    @track
    newProductMessage = 'You are about to add a fee that already exists in this Commercial Proposal. Adding duplicate fees is not recommended and may require additional deal desk or legal review. Please verify if this is intentional.';

    @track
    isErrorMessage = false;

    @track
    ErrorMessage = '';


    @track 
    skipValidityonLoad;


    @track omnidata = {
        cplineConfigured : [],
        deletedCPLIne : []
    };

    connectedCallback() {
        this.skipValidityonLoad = true;
        this.initializeCPLineFromJSON();
        this.initializeServiceOptionJSON();
        this.isProductPresent =this.isAnyProductNameDuplicated();
    }

    initializeServiceOptionJSON(data = this.productData){
         
        data?.forEach(service => {
            if((service.ProductType === 'Fee' || service.ProductType === 'Service') && service.ProductSubType === 'Percentage'){
                this.defaultServiceData.set(service.PBEId,service);    
                this.serviceOptions.push({label: service.ProductName, value: service.PBEId})
            }
        });
    }

    initializeCPLineFromJSON(data =this.cpLineInput){ 
        
        this.CpLineTableData = [];
        if(data && data.length>0){
             for (let i = 0; i < data.length; i++) {
               
                this.CpLineTableData.push({
                    id : data[i].Id,
                    ProductName : data[i].ProductName,
                    Percentage : data[i].Percentage,
                    PricebookEntryId:data[i].PricebookEntryId,

                    errorClass: ''
                }) 
          }
        }
       
       
    }

    removeService(event){
        const {id} = event.target.dataset;
        this.deletedItems.push(id);
        this.CpLineTableData = this.CpLineTableData.filter(item => item.id !== id);
       
        this.isProductPresent = this.isAnyProductNameDuplicated();
       
    }

    removeNewService(event){
        const {id} = event.target.dataset;
        this.newCpLineTableData = this.newCpLineTableData.filter(item => item.id != id);
        this.isProductPresent =this.isAnyProductNameDuplicated();
    }

    addProduct(){
        ++this.newCpLineIndex;

        this. newCpLineTableData.push({
            id : this.newCpLineIndex,
            ProductName : '',
            Percentage : '',
            PricebookEntryId:'',
            opportunityId: this.cpData.opportunityId,
            QuoteId: this.cpData.id,
            errorClass : ''
        })
    }

    handlePercentageChange(event){
        const {id} = event.target.dataset;
        const percentage = event.target.value;
        this.CpLineTableData= this.CpLineTableData.map(item => {
            if(item.id === id){
                item.Percentage = percentage;
            }
            return item;
        })
    }

    // this method is called when new product is added and persentage change
    handleNewPercentageChange(event){
        const {id} = event.target.dataset;
        const percentage = event.target.value;
        this.newCpLineTableData= this.newCpLineTableData.map(item => {
        
            if(item.id == id){
                item.Percentage = percentage;
            }
            return item;
        })
    }
    
    handleProductChange(event){
        const {id} = event.target.dataset;
        const productName = event.target.value;
       
        
        this.newCpLineTableData= this.newCpLineTableData.map(item => {
            if(item.id == id){
                item.ProductName = productName;
                item.PricebookEntryId = this.defaultServiceData.get(productName).PBEId;
            }
            return item;
        });
        this.isProductPresent =this.isAnyProductNameDuplicated();
    }

    createFinalOutput(){
        const finalOutput = [
                ...this.CpLineTableData.map(({errorClass,...rest})=> rest),
                ...this.newCpLineTableData.map(({errorClass,id,...rest})=>({
                ...rest
            }))
        ];
        return finalOutput;
    }


    validateData(){
        let isValid = false;
        let validateInputData = [...this.CpLineTableData,...this.newCpLineTableData];
        
        
        isValid = validateInputData.every(item=>{
            
            
            if(!item.Percentage){
                item.errorClass = 'slds-has-error';
                this.isErrorMessage = true;
                this.ErrorMessage = 'Percentage is required';
                return false;

            }else  if(item.Percentage <= 0 || item.Percentage > 100){
                    return false
            }else if(item.ProductName.length <=0) {
                isValid = false;
                item.errorClass = 'slds-has-error';
                this.isErrorMessage = true;
                this.ErrorMessage = 'Please select the Product';
                return false;
            }else{
                item.errorClass = '';
                this.isErrorMessage = false;
                this.ErrorMessage = '';
                return  true;
            }

        
        })

        

        // this.CpLineTableData.forEach(element => {

        //     if(!element.Percentage){
        //         element.errorClass = 'slds-has-error';
        //         this.isErrorMessage = true;
        //         this.ErrorMessage = 'Percentage is required';
        //         isValid = false;
        //         return;

        //     }else{
        //         element.errorClass = '';
        //         this.isErrorMessage = false;
        //         this.ErrorMessage = '';
        //         isValid = true;
        //     }
        //     if(element.Percentage <= 0 || element.Percentage > 100){
        //         isValid = false;
        //     }
        // })
        // this.newCpLineTableData.forEach(element => {
            
        //         if(!element.Percentage){
        //             element.errorClass = 'slds-has-error';
        //             this.isErrorMessage = true;
        //             this.ErrorMessage = 'Percentage is required';
        //             isValid = false;
        //             return;
        //         }else{
        //             element.errorClass = '';
        //             this.isErrorMessage = false;
        //             this.ErrorMessage = '';
        //             isValid = true;
        //         }
        //         if(!element.ProductName){
        //             isValid = false;
        //             element.errorClass = 'slds-has-error';
        //             this.isErrorMessage = true;
        //             this.ErrorMessage = 'Please select the Product';
        //         }else{
        //             element.errorClass = '';
        //             this.isErrorMessage = false;
        //             this.ErrorMessage = '';
        //             isValid = true;
        //         }
        //         if(element.Percentage <= 0 || element.Percentage > 100){
        //             isValid = false;
        //         }else{
        //             isValid = true;
        //         }
        //     })
            if(isValid == true){
                this.omnidata.cplineConfigured = this.createFinalOutput();
                this.omnidata.deletedCPLIne = this.deletedItems;
                this.omniApplyCallResp(this.omnidata);
                this.omniNextStep();
            }   
    }
    

    isAnyProductNameDuplicated() {
        const allProductNames = [
            ...this.CpLineTableData.map(item => item.PricebookEntryId),
            ...this.newCpLineTableData.map(item => item.PricebookEntryId)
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
        this.omniPrevStep();
    }
}