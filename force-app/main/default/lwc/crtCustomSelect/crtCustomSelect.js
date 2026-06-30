import OmniscriptSelect from 'vlocity_cmt/omniscriptSelect';
import { track } from 'lwc';
import { getObjectInfo, getPicklistValues} from 'lightning/uiObjectInfoApi';
import { getElementValue } from 'vlocity_cmt/omniscriptInternalUtils';
import ACCOUNT_OBJECT from "@salesforce/schema/Account";
import {wire} from "lwc";

export default class CustomSelect extends OmniscriptSelect {
    mapControllingWithDependentList = {};
    dependentSourceSelect;
    recordTypeIdFromOS = '012AP000001xz6wYAA';
    fieldList = ["Account.Crt_Client_Sub_type__c", "Account.Crt_Sub_Vertical__c", "Account.Crt_Country__c","Account.Crt_Vertical__c","Account.Crt_Campaign_Currency__c"];
    
    @wire(getObjectInfo, { objectApiName: ACCOUNT_OBJECT })
    accountObject({error,data}){
        if(data){
            let objArray  = data.recordTypeInfos;
            for (let i in objArray){
                if(objArray[i].name === this.jsonData?.DirectOpsAccountType) {
                    this.recordTypeIdFromOS = objArray[i].recordTypeId;  
                    console.log('Record type Id -->',this.recordTypeIdFromOS);
                }              
            }
        }
    };

    @wire(getPicklistValues, {
        recordTypeId: '$recordTypeIdFromOS',
        fieldApiName: '$dependentSourceSelect'
    })
    wiredValues({ error, data }) {
        if (data) {
            let root = data;
            let mapControllingValueWithIndex = {};
            let result = {};

            if (root.controllerValues) {
                let controllingValues = root.controllerValues;
                for (let cValue in controllingValues) {
                    mapControllingValueWithIndex[controllingValues[cValue]] = cValue;
                }
            }
            if (!root.values) {
                console.log(this.mapControllingWithDependentList);
                return;
            }
            let pValues = root.values;
            for (let pValue of pValues) {
                result[pValue.value] = pValue.label;
                for (let validfor of pValue.validFor) {
                    if (mapControllingValueWithIndex[validfor]) {
                        if (!this.mapControllingWithDependentList[mapControllingValueWithIndex[validfor]]) {
                            this.mapControllingWithDependentList[mapControllingValueWithIndex[validfor]] = [{
                                value: '',
                                label: '-- Clear --'
                            }];
                        }

                        this.mapControllingWithDependentList[mapControllingValueWithIndex[validfor]].push({
                            value: pValue.value,
                            label: pValue.label
                        });
                    }
                }
            }
        }
    }

    connectedCallback(){
        super.connectedCallback();
        if(this.fieldList.includes(this._propSetMap.optionSource.source)) {
            this.dependentSourceSelect = this._propSetMap.optionSource.source;
        }

        console.log('jsondata >>'+JSON.stringify(this.jsonData));
        
    }

    combinedWatch(){
        super.combinedWatch();
        if(this.fieldList.includes(this._propSetMap.optionSource.source)) {
            let controllingElement = this._propSetMap.controllingField.element;
            let controllingFieldValue = getElementValue(controllingElement, this.jsonData, this.scriptHeaderDef.labelMap, this.jsonDef.JSONPath || null);
            
            if (controllingFieldValue !== null) {                
                this._realtimeOptions = this.mapControllingWithDependentList[controllingFieldValue];
            }
        }
    }
}