import omniscriptSelect from 'vlocity_cmt/omniscriptSelect';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';
import {api} from 'lwc';
import { getDataHandler } from "vlocity_cmt/utility";
import crtOmniSelect from './crtOmniSelect.html';
export default class CrtOmniSelect extends OmniscriptBaseMixin(omniscriptSelect) {

    isValueInitiated = false; 
    _jsonData;
    contractTerms;
    termType;
    blockName;
    blockIndex;
    JSONData;
    showCombo = false;

    render(){
        return crtOmniSelect;
    }

    get jsonData(){
        return this._jsonData;
    }

    @api
    set jsonData(value){
        this._jsonData = value;
        let paymentTerms = this._jsonData?.STP_ConfigureContractTerms?.BLK_PaymentAndBillingContractTerms;
        let financeTerms = this._jsonData?.STP_ConfigureContractTerms?.BLK_OtherFinanceContractTerms;
        let otherTerms = this._jsonData?.STP_ConfigureContractTerms?.BLK_OtherLegalContractTerms;
        let allTermsLoaded = paymentTerms && financeTerms && otherTerms;
        if(this.jsonDef && allTermsLoaded && !this.isValueInitiated){
            this.getBlockNameAndIndex();
            this.setDefaultValue();
            this.isValueInitiated = true;
        }
        if(this.isValueInitiated){
            this.loadBillingCurreny();
        }
    }

    loadBillingCurreny(){
        if(this.blockName == 'BLK_OtherFinanceContractTerms' && this.getTermType(this.JSONData,this.blockName) == 'Billing Currency'
        && this.JSONData?.STP_ConfigureContractTerms?.BLK_OtherFinanceContractTerms?.length){
            const billingEntity = this.JSONData?.STP_ConfigureContractTerms?.BLK_OtherFinanceContractTerms.find(termObj => termObj.TXT_TermType_Fin === 'Criteo Billing Entity')
            const defaultEntityVal = billingEntity?.FX_DefaultTermValue_Fin;
            const selectedEntity = billingEntity?.FX_ContractTermValue_Fin;
            this._realtimeOptions = this.getCurrencyFromFinanceCard(selectedEntity,this.JSONData?.FinanceTermsMapping);
            this.showCombo = true;
        }
    }

    getCurrencyFromFinanceCard(selectedEntity,financeTermsMapping){
        if(financeTermsMapping && financeTermsMapping && financeTermsMapping.length > 0){
            let financeTerm = financeTermsMapping.find(term => term.preferredCriteoEntity === selectedEntity && term.termChannel ===  this.JSONData?.channel );
            return financeTerm ? this.getOptions(financeTerm?.possibleCurrencies) : this.JSONData?.billCurrenciesFromTermsMapping;
        }
    }

    getOptions(dataString){
        let possibleTermValues = dataString ;
        const options = possibleTermValues?.split(';')?.sort()?.filter(i => i).map(value => {
                let item = {};
                item.value = value;
                item.label = value;
                return item;
        });
        return options;
    }

    getBlockNameAndIndex(){
        this.JSONData = this.jsonData;
        let JSONDef = this.jsonDef;
        let blockNameAndIndex = (JSONDef?.JSONPath?.split(':'))[1];
        this.blockName = (blockNameAndIndex?.split('|'))[0];
        this.blockIndex = parseInt((blockNameAndIndex?.split('|'))[1]);
    }

    setDefaultValue(){
        let defaultTermValueName = this.blockName == 'BLK_PaymentAndBillingContractTerms' ? 'FX_DefaultTermValue_PB' : (this.blockName == 'BLK_OtherFinanceContractTerms' ? 'FX_DefaultTermValue_Fin' :'FX_DefaultTermValue_Legal');
        let defaultTermValue = this.JSONData?.STP_ConfigureContractTerms?.[this.blockName][this.blockIndex-1]?.[defaultTermValueName];        
        this.elementValue =  defaultTermValue;
    }

    getTermType(jsonData,blockName){
        let termTypeName = blockName == 'BLK_PaymentAndBillingContractTerms' ? 'TXT_TermType_PB' : (blockName == 'BLK_OtherFinanceContractTerms' ? 'TXT_TermType_Fin' :'TXT_TermType_Legal');
        return jsonData?.STP_ConfigureContractTerms?.[this.blockName][this.blockIndex-1]?.[termTypeName];
    }

    handleChange(evt){
        super.handleChange(evt);
        this.getBlockNameAndIndex();
        this.contractTerms = this.JSONData?.ContractTerms;
        this.termType = this.getTermType(this.jsonData,this.blockName);
        this.contractTerms = this.contractTerms.map(term => {
            if (term.Name === this.termType) {
            return {
                ...term,
                ContractTermValue: this.elementValue
            };
            }
            return term;
        });
        this.getBRIMCode();
    }

    getBRIMCode(){
        let inputMap = { 
            "list": {
                "ContractTermValueNew" : this.elementValue
            }
            };
        let datasourcedef = {
            type: "DataRaptor",
            value: {
                bundleName: "crtDMEGetBillingGroupAttribute",
                inputMap: inputMap,
                optionsMap: "{}",
            },
        };
        getDataHandler(datasourcedef).then(data => {
            //Logic after getting response from DR
            let response = JSON.parse(data);
            if(response[0]?.CatalogTermsMapping){
                let CatalogTermsMappingList = response[0]?.CatalogTermsMapping;
                CatalogTermsMappingList?.forEach(catalog=>{
                    if(catalog.TermValue == this.elementValue){
                        this.contractTerms = this.contractTerms.map(term => {
                            if (term.Name === this.termType) {
                                return {
                                    ...term,
                                    BRIMCode: catalog.BRIMCode
                                };
                            }
                            return term;
                        });
                    }
                });
            }
            this.omniApplyCallResp({'ContractTerms':this.contractTerms});
        }).catch(error => {
            logError('Failed to get BRIM Codes' + JSON.stringify(error),'CrtShowPossibleTermValues',this.possibleTermValues);
        });
    }

}