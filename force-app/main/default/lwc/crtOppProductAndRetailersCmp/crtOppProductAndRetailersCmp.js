import { LightningElement,api, track } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';
export default class CrtOppProductAndRetailersCmp extends OmniscriptBaseMixin(LightningElement) {
    /*@api  get inputProducts(){
      return this._data;
    }
    _data;
    set inputProducts(data){
      this._data = data;
      this.initializeSelectedProductsFromJSON();
      this.initializeProductsFromJSON();
    } */
    @api inputProducts ;
    @track
    tableProducts = [];
    isPrivateMarketChecked = false;
    
    ouputJSON = {
       seletedProduct : [],
       isProductSelected : false,
       pmValue: false
    };

    connectedCallback() {
      this.initializeSelectedProductsFromJSON();
      this.initializeProductsFromJSON();
        
    }

    initializeSelectedProductsFromJSON(data = this.inputProducts){
      let localProduct ;
      console.log('testing data',JSON.stringify(data));
      data.forEach(productData =>{
        localProduct = {...productData};
        localProduct.numberOfRetailers = 1;
        this.ouputJSON.seletedProduct.push(localProduct);
      })
      this.omniApplyCallResp(this.ouputJSON);
      
    }
    
    
    initializeProductsFromJSON(data = this.inputProducts){
      this.tableProducts = [];
      let localProduct ;
      data.forEach(productData =>{
        if(productData.ProductType === 'Product'){
          localProduct = {...productData};
          localProduct.isReadOnly = true;
          localProduct.numberOfRetailers = 1;
          localProduct.isSelectedProduct = false;
       
        this.tableProducts.push(localProduct);
        }
        
      })
      
      
    }
    
    handleCheckboxChange(event) {
      const productId = event.target.dataset.id;
      this.tableProducts= this.tableProducts.map(product => {
       
        if (product.ProductId === productId ) {
          let newProduct = {...product};
          newProduct.isReadOnly = !(event.target.checked);
          newProduct.isSelectedProduct = true;
          this.ouputJSON.isProductSelected = true;
          if(newProduct.isReadOnly){
                newProduct.numberOfRetailers = 1;
                newProduct.isSelectedProduct = false;
                //this.ouputJSON.isProductSelected = false;
          }
              // Toggle the isEditable property based on checkbox selection
              return newProduct;
          }

          return product;
      });
      let newIsProductSelected = false;
      this.tableProducts.forEach(item=>{
        newIsProductSelected = newIsProductSelected || item.isSelectedProduct;
      });
      this.ouputJSON.isProductSelected = newIsProductSelected;
      this.ouputJSON.seletedProduct = this.tableProducts;
      this.omniApplyCallResp(this.ouputJSON);

        
    }

    handleChange(event){
      
      const productId = event.target.dataset.id;
      const fieldValue = event.target.value;
      this.tableProducts= this.tableProducts.map(product => {
        if (product.ProductId === productId && !product.isReadOnly) {
          let newProduct = {...product};
          newProduct.numberOfRetailers = fieldValue;
          newProduct.ProductId = product.ProductId;
          return newProduct;
          
        }
        return product;
      })
      
    }

    handleDataPass(event){
      
      const productId = event.target.dataset.id;
    
      const fieldValue = event.target.value;
      console.log(JSON.stringify(this.tableProducts));
      this.tableProducts= this.tableProducts.map(product => {
        
        if (product.ProductId === productId && !product.isReadOnly) {
          
          this.ouputJSON.seletedProduct.forEach(selectedProductData =>{
            
            if(selectedProductData.ProductId === productId){
                selectedProductData.numberOfRetailers = fieldValue;
                selectedProductData.isSelectedProduct = true; 
            }
            
          });
          
        }
        return product;
      });
      
      this.omniApplyCallResp(this.ouputJSON);
    }

    handlePrivateCheckboxChange(event){
      this.isPrivateMarketChecked = event.target.checked;
      console.log('isPrivateMarketChecked ',JSON.stringify(this.isPrivateMarketChecked));
      this.ouputJSON.pmValue = this.isPrivateMarketChecked
      this.omniApplyCallResp(this.ouputJSON);
    }
}