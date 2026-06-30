import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import hasManageContract from '@salesforce/customPermission/CRT_Manage_Contract';

const FIELDS = [
  'vlocity_cmt__ContractVersion__c.vlocity_cmt__Type__c',
  'vlocity_cmt__ContractVersion__c.vlocity_cmt__VersionNumber__c',
  'vlocity_cmt__ContractVersion__c.vlocity_cmt__Status__c'
];

export default class CrtConfigureOmniButton extends LightningElement {
  @api label = 'Configure';
  @api recordId; // Contract Version Id 
  @api stepName; 
  @api sectionName;
  @api showBackground = false;
  cvType;
  versionNumber;
  status;
  @api showButton= false;

  @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
  wiredRecord({ data }) {
    if (data) {
      this.cvType = data.fields.vlocity_cmt__Type__c?.value;
      this.versionNumber = data.fields.vlocity_cmt__VersionNumber__c?.value;
      this.status = data.fields.vlocity_cmt__Status__c?.value;
      if((this.status === 'Draft' || this.status ==='Validated Internally') && hasManageContract){
        this.showButton = true;
      }
      else{
        this.showButton = false;
      }
    }
    console.log('status '+this.status);
  }


  handleClick() {
    const base = window.location.origin;
    const params = new URLSearchParams();

    // Common params
    params.set('omniscript__type', 'CRT');
    params.set('omniscript__language', 'English');
    params.set('omniscript__theme', 'lightning');

    // Context always includes CV Id
    params.set('c__ContextId', this.recordId);
    // Step-specific OmniScript selection
    switch (this.stepName) {
      case 'LegalEntitiesAndPayor':
        params.set('omniscript__subType', 'ContractJourneyPayorAndLegalEntities');
        if (this.cvType) params.set('c__Type', this.cvType);
        if (this.versionNumber !== undefined && this.versionNumber !== null) {
          params.set('c__versionnumber', String(this.versionNumber));
        }
        break;

      case 'PaymentBillingConditions':
        params.set('omniscript__subType', 'ConfigureContractTermsDM');
        break;

      case 'OtherLegalTermsConditions':
        params.set('omniscript__subType', 'ConfigureContractTermsDM');
        break;

      case 'ContractContactRelationships':
        params.set('omniscript__subType', 'ContractJourneyContactRelationships');
        break;

      case 'SignatureDetails':
        params.set('omniscript__subType', 'ContractJourneySignatureDetails');
        break;

      default:
        console.error('Invalid stepName provided:', this.stepName);
        return;
    }

    const url = `${base}/lightning/page/omnistudio/omniscript?${params.toString()}`;
    window.open(url, '_self');
  }

  connectedCallback() {
    console.log('connectedCallback '+this.recordId+this.status);
    const stepNameConfig = {
      LegalEntitiesAndPayor: {
        sectionName: 'Legal Entities and Payor',
        showBackground: true,
      },
      PaymentBillingConditions: {
        sectionName: 'Payment and Billing Conditions',
        showBackground: true,
      },
      OtherLegalTermsConditions: {
        sectionName: 'Other Legal Terms and Conditions',
        showBackground: true,
      },
      ContractContactRelationships: {
        sectionName: 'Contacts',
        showBackground: true,
      },
      SignatureDetails: {
        sectionName: 'Contract Details',
        showBackground: true,
      }
    };

    const step = stepNameConfig[this.stepName];
    if (step) {
      this.sectionName = step.sectionName;
      this.showBackground = step.showBackground;
    }

  }
}