import { api, LightningElement,track } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';
export default class CrtCommercialFeeConfigCmp extends OmniscriptBaseMixin(LightningElement){
    columns = [
            { label: 'Product & Services', fieldName: 'productName', type: 'text' }];
    @track tableData;
    @api products =[];
    
    defaultScopes = ['Sponsored Products', 'Onsite', 'Offsite'];
    @api cpLineItemInput;

    connectedCallback() {
        this.processData();
    }

    processData() {
        const serviceScopeSet = new Set(this.defaultScopes);
        const productMap = new Map();
        console.log('this.cpLineItemInput==>',this.cpLineItemInput);
        /*if(this.cpLineItemInput && this.cpLineItemInput!='' && this.cpLineItemInput.length>0){
            console.log('Inside if block',this.cpLineItemInput);
            for (let i = 0; i < this.cpLineItemInput.length; i++) {
                const scopes = this.cpLineItemInput[i].ServiceScope ? this.cpLineItemInput[i].ServiceScope.split(';').map((s) => s.trim()) : [];
                scopes.forEach((scope) => serviceScopeSet.add(scope));

                if (!productMap.has(this.cpLineItemInput[i].ProductName)) {
                    productMap.set(this.cpLineItemInput[i].ProductName, { 
                            id: this.cpLineItemInput[i].Id, 
                            productName: this.cpLineItemInput[i].ProductName, 
                            scopes: new Set(scopes) });
                }
                scopes.forEach((scope) => productMap.get(this.cpLineItemInput[i].ProductName).scopes.add(scope));
            }
        }*/
        
        // this.cpLineItemInput.forEach((serviceObj) => {
        //     const scopes = serviceObj.ServiceScope ? serviceObj.ServiceScope.split(';').map((s) => s.trim()) : [];
        //     scopes.forEach((scope) => serviceScopeSet.add(scope));

        //     if (!productMap.has(serviceObj.ProductName)) {
        //         productMap.set(serviceObj.ProductName, { 
        //                 id: serviceObj.Id, 
        //                 productName: serviceObj.ProductName, 
        //                 scopes: new Set(scopes) });
        //     }

        //     scopes.forEach((scope) => productMap.get(serviceObj.ProductName).scopes.add(scope));
        // });

      
       /* this.columns = [
            { label: 'Product & Services', fieldName: 'productName', type: 'text' },
            ...Array.from(serviceScopeSet).map((scope) => ({
                label: scope,
                fieldName: scope,
                type: 'text',
                cellAttributes: { alignment: 'center' }, 
            })),
        ];*/

        /*this.tableData = Array.from(productMap.values()).map((product) => {
            const row = { id: product.id, productName: product.productName };
            Array.from(serviceScopeSet).forEach((scope) => {
                row[scope] = product.scopes.has(scope) ? 'X' : ''; 
            });
            return row;
        });*/
        if(this.products.length > 0){
            let productData = this.products && this.products?.map(item => 
                                { return {id:item.Id,productName: item.ProductName }});
        this.tableData = productData?.filter((item, index, arr) =>
            item!=null && index === arr.findIndex((t) => t.productName === item.productName) 
        );
        this.showTableData = this.tableData?.length>0;
        }
        
    }

}