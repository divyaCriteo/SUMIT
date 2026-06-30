import { LightningElement,api } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_cmt/omniscriptBaseMixin';

export default class CrtDisplayContractsAndCPLines extends OmniscriptBaseMixin(LightningElement) {
    contracts = []; // List of contracts
    selectedContractId = ''; // Currently selected contract ID
    selectedCPLines = [];
    contractSize = 0;

    connectedCallback() {
        console.log('Omni COntracts Data:'+JSON.stringify(this.omniJsonData));
        let contracts = this.omniJsonData.ContractDetails;
        console.log('Selected Contract:'+JSON.stringify(contracts));
        let contractSelected = this.omniJsonData.STP_SelectFrameContract?.CLWC_DisplayContracts?.selectedContractId;
        let isSkip = this.omniJsonData.STP_SelectFrameContract?.CLWC_DisplayContracts?.isSkip;
        console.log('isSKip:'+isSkip);
        let existingFrameContractId = this.omniJsonData.ExistingFrameContractId;
        let contractedAgency = this.omniJsonData.STP_AddContractedAgency?.['TABLK_Contract_Agency-Block']?.Id;
        console.log('contracts len-->'+contracts.length);
        if(contracts && contracts.length>0){
            this.contracts = contracts.map(item =>{
                let contractItem = {...item}
                let isBlocked = ['Blocked - Pending Owner Correction', 'Blocked - Unbillable'].includes(contractItem.MainStatus);
                contractItem.disabled = isBlocked;  // Disable row if the contract is blocked
                
                
                if(contractItem.PrivateMarket != this.omniJsonData.OpportunityPrivateMarket) { //SF1-23993
                    contractItem.disabled = true
                }
                
                if(contractSelected && contractItem.Id == contractSelected){
                    contractItem.isSelected = true;
                }
                else if(isSkip != true && contractItem.Id == existingFrameContractId){
                    contractItem.isSelected = true;
                }
                contractItem.selectable = contractItem.AgencyOnContract == contractedAgency ? true : false;
                return contractItem;
            });
            this.contracts.sort((a, b) => String(b.selectable).localeCompare(String(a.selectable)));
            console.log('this.contracts.length-->'+this.contracts.length);
        }
        this.contractSize = this.contracts.length;
    }

    handleContractSelection(event) {
        this.selectedContractId = event.target.value;
        console.log('Handle Contract Selection..'+this.selectedContractId );
        const data = this.contracts;
        data.forEach(contractData => 
            {
                if(contractData.Id == this.selectedContractId){
                    this.selectedCPLines =  contractData.CPLI ;
                    const updatedData = {
                        selectedCPLines: this.selectedCPLines,
                        selectedContractId: this.selectedContractId,
                        isSkip:false
                      };
                      this.omniUpdateDataJson(updatedData);
                      console.log('Omni Data after selection:', JSON.stringify(this.omniJsonData));
                }
            })
    }

    clearSelection(event){
        console.log('Selected Contract Id:'+typeof this.selectedContractId);
        this.selectedContractId = null;
        const updatedData = {
            selectedCPLines: [],
            selectedContractId: null,
            isSkip:true
        };
        this.omniUpdateDataJson(updatedData);
        const updateSuccess = {
            success : true
        };
        this.omniApplyCallResp(updateSuccess);
        this.omniNextStep();
    }

}