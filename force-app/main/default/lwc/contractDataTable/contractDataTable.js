import { LightningElement,api, wire } from 'lwc';
import getContractsByOpportunity
    from '@salesforce/apex/OptContactController.getContractsByOpportunity';
import getPpcEligibilityContext
    from '@salesforce/apex/OptContactController.getPpcEligibilityContext';

const columns = [
    {
        label: 'Contract ID',
        fieldName: 'contractUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'contractNumber' },
            target: '_blank'
        }
    },
    {
        label: 'Payor',
        fieldName: 'payorUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'payorName' },
            target: '_blank'
        }
    },
    {
        label: 'Current Contract Version',
        fieldName: 'contractVersionUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'contractVersionName' },
            target: '_blank'
        }
    },
    {
        label: 'Current Contract Version Status',
        fieldName: 'contractVersionStatus',
        type: 'text'
    }
];    
export default class ContractDataTable extends LightningElement {
@api recordId;
    columns = columns;
    contracts = [];
    context  = [];
    @wire(getContractsByOpportunity, { opportunityId: '$recordId' })
    wiredContracts({ data, error }) {
        if (data) {
            this.contracts = data.map(row => ({
                ...row,
                contractUrl: '/' + row.contractId,
                payorUrl: row.payorId ? '/' + row.payorId : null,
                contractVersionUrl: row.contractVersionId
                    ? '/' + row.contractVersionId
                    : null
            }));
        } else if (error) {
            console.error(error);
        }
    }
    @wire(getPpcEligibilityContext, { opportunityId: '$recordId' })
wiredContext({ data, error }) {
    if (data) {
        this.context  = data;
        console.log('PPC contracts', JSON.stringify(data));
    } else if (error) {
        console.error('Error fetching PPC contracts', error);
        this.context  = [];
    }
}

    get contractsCount() {
        return this.contracts.length;
    }

    get pluralLabel() {
        return this.contracts.length === 1 ? '' : 's';
    }
    get showLinkPpcButton() {
    return this.context?.hasEditAccess
        && this.context?.areAllLineItemsUncapped
        && this.context?.eligibleContracts?.length > 0;
}
}