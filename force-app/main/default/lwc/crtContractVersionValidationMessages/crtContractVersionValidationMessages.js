import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';

import CONTRACT_VERSION_OBJECT from '@salesforce/schema/vlocity_cmt__ContractVersion__c';
import CONTRACT_OBJECT from '@salesforce/schema/Contract';

import getRolesForRecord from '@salesforce/apex/Crt_ContractVersionValidationContr.getRolesForRecord';

// ******Custom Permission****** 
import HAS_MANAGE_CONTRACT_PERMISSION from '@salesforce/customPermission/CRT_Manage_Contract';

// ****** Fields ****** 
import STATUS from '@salesforce/schema/vlocity_cmt__ContractVersion__c.vlocity_cmt__Status__c';
import CONTRACT_RECORDTYPE from '@salesforce/schema/vlocity_cmt__ContractVersion__c.vlocity_cmt__ContractId__r.RecordType.DeveloperName';
import CONTRACT_VERSION_RECORDTYPE from '@salesforce/schema/vlocity_cmt__ContractVersion__c.RecordType.DeveloperName';
import DOCUMENT_SOURCE from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_Document_Source__c';
import SIGNATURE_TYPE from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_Signature_Type__c';
import CRITEO_SIGNER from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_Criteo_Signer__c';
import CONTACT_SIGNER from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_Contact_Signer__c';
import EFFECTIVE_START_DATE from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_Effective_Start_Date__c';
import WHO_IS_PAYOR from '@salesforce/schema/vlocity_cmt__ContractVersion__c.vlocity_cmt__ContractId__r.Crt_whoispayor__c';
import CLIENT_LEGAL_ENTITY from '@salesforce/schema/vlocity_cmt__ContractVersion__c.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c';
import AGENCY_LEGAL_ENTITY from '@salesforce/schema/vlocity_cmt__ContractVersion__c.vlocity_cmt__ContractId__r.Crt_Contracted_Agency__c';
import LANGUAGE from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_Language__c';
import COMMERCIAL_PROPOSAL_STATUS from '@salesforce/schema/vlocity_cmt__ContractVersion__c.CRT_QuoteId__r.Status';
import IS_CONTRACT_TERM_POPULATED from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_IsContractTermsPopulated_Tech__c';
import CONTRACT_TERM_BLOCKED from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_SomeContractTermsBlocked__c';
import PAYOR from '@salesforce/schema/vlocity_cmt__ContractVersion__c.vlocity_cmt__ContractId__r.Crt_Payor__c';
import PURCHASE_ORDER_REQUIRED from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_Purchase_Order_Required__c';
import HAS_FILE_ATTACHED from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_Has_File__c';
import HAS_SIGNED_DOCUMENT from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_Has_Signed_Document__c';
import PROVIDED_FIELD_TO_CREATE_ORDER from '@salesforce/schema/vlocity_cmt__ContractVersion__c.Crt_Provided_Field_To_Create_Order__c';
import BLOCKING_STATUS from '@salesforce/schema/vlocity_cmt__ContractVersion__c.vlocity_cmt__ContractId__r.Crt_Payor__r.Crt_Main_Status__c';
import TERMINATION_REASON from '@salesforce/schema/vlocity_cmt__ContractVersion__c.vlocity_cmt__ContractId__r.vlocity_cmt__TerminationReason__c';
import COMMERCIAL_PROPOSAL_ORIGIN from '@salesforce/schema/vlocity_cmt__ContractVersion__c.CRT_QuoteId__r.Crt_CP_Origin__c';

// ****** Custom Labels ****** 
import MSG_DOCUMENT_SOURCE from '@salesforce/label/c.CRT_Document_Source_Error_Message';
import MSG_WHO_IS_PAYOR from '@salesforce/label/c.CRT_Who_Is_Payour_Error_Message';
import MSG_EFFECTIVE_START_DATE from '@salesforce/label/c.CRT_Effective_Start_Date_Error_Message';
import MSG_CLIENT_LEGAL_ENTITY from '@salesforce/label/c.CRT_Client_Legal_Entity_Error_Message';
import MSG_AGENCY_LEGAL_ENTITY from '@salesforce/label/c.CRT_Agency_Legal_Entity_Error_Message';
import MSG_CONTRACT_LANGUAGE from '@salesforce/label/c.CRT_Contract_Language_Error_Message';
import MSG_PURCHASE_ORDER_REQUIRED from '@salesforce/label/c.CRT_Purchase_Order_Required_Error_Message';
import MSG_PAYOR from '@salesforce/label/c.CRT_Payor_Error_Message';
import MSG_SIGNATURE_TYPE from '@salesforce/label/c.CRT_Signature_Type_Error_Message';
import MSG_CRITEO_SIGNER from '@salesforce/label/c.CRT_Criteo_Signer_Error_Message';
import MSG_CONTACT_SIGNER from '@salesforce/label/c.CRT_Contract_Signer_Error_Message';
import MSG_COMMERCIAL_PROPOSAL from '@salesforce/label/c.CRT_Commercial_Proposal_Error_Message';
import MSG_COMMERCIAL_PROPOSAL_CMAX from '@salesforce/label/c.CRT_Commercial_Proposal_Error_Message_CMax';


import MSG_BEFORE_SUBMIT from '@salesforce/label/c.CRT_CV_Before_Submit_Error_Message';
import MSG_VALIDATED_INTERNALLY from '@salesforce/label/c.CRT_CV_Validated_Internally_Error_Message';
import MSG_AWAITING_SIGNED from '@salesforce/label/c.CRT_CV_Awaiting_Signed_Error_Message';
import MSG_ACTIVE_SIGNED from '@salesforce/label/c.CRT_CV_Active_Signed_Error_Message';
import MSG_SIGNATURE_TYPE_EFFECTIVE_DATE from '@salesforce/label/c.CRT_Criteo_Signature_Effective_start_date_message'; //SF1-25045


//Added as part of SF1-27074 - Start
import MSG_CONTRACTUAL_DOCUMENT from '@salesforce/label/c.CRT_Contractual_Document_Error_Message_CYield';
//Added as part of SF1-27074 - End


// ****** Constants ****** 
const REQUIRED_ROLE = ['Commercial', 'Receives Invoice', 'Receives Payment reminder'];
const COMMERCIAL_PROPOSAL_STATUSES = [
    'Draft',
    'Internal Approval Ongoing',
    'Pending Business Information',
    'Escalation Ongoing',
    'Validated Internally',
    'Sent to Client'
];

const COMMERCIAL_PROPOSAL_STATUSES_CMAX = [
    'Draft',
    'Internal Approval Ongoing',
    'Pending Business Information',
    'Escalation Ongoing'
];

const STATUS_VALUES = {
    DRAFT: 'Draft',
    VALIDATED: 'Validated Internally',
    AWAITING: 'Awaiting Signature',
    SIGNED: 'Signed',
    ACTIVE: 'Active',
    INACTIVE: 'Inactive'
};

const SIGNATURE_TYPE_OTHER ='Others (Manual Signature or Via electronic Signature – 3rd Party interface)';
const SIGNATURE_TYPE_CRITEO = 'Via electronic signature – Criteo interface';


//here 
const CV_RT_CGROWTH = 'CRT_RT_ContractVersion_Operational_CGrowth';
const CV_RT_CYIELD = 'CRT_RT_ContractVersion_Operational_CYield';
const CV_RT_CMAX = 'CRT_RT_ContractVersion_Operational_CMax';


export default class CrtContractVersionValidationMessages extends LightningElement {
    @api recordId;

    hasManageContractPermission = HAS_MANAGE_CONTRACT_PERMISSION;

    errorMessages = [];
    warningMessages = [];
    cardtitle = '';
    warningtitle = 'Warning';

    lastLoadedRecord;
    roleInfo;

   // ****** Object Info ****** 
    @wire(getObjectInfo, { objectApiName: CONTRACT_VERSION_OBJECT }) contractVersionInfo;
    @wire(getObjectInfo, { objectApiName: CONTRACT_OBJECT }) contractInfo;


       // ****** Record Wire ****** 
    @wire(getRecord, {
        recordId: '$recordId',
        fields: [
            STATUS,
            CONTRACT_VERSION_RECORDTYPE,
            CONTRACT_RECORDTYPE,
            DOCUMENT_SOURCE,
            EFFECTIVE_START_DATE,
            WHO_IS_PAYOR,
            SIGNATURE_TYPE,
            CRITEO_SIGNER,
            CONTACT_SIGNER,
            CLIENT_LEGAL_ENTITY,
            AGENCY_LEGAL_ENTITY,
            IS_CONTRACT_TERM_POPULATED,
            LANGUAGE,
            PAYOR,
            PURCHASE_ORDER_REQUIRED,
            COMMERCIAL_PROPOSAL_STATUS,
            HAS_FILE_ATTACHED,
            HAS_SIGNED_DOCUMENT,
            PROVIDED_FIELD_TO_CREATE_ORDER,
            BLOCKING_STATUS,
            TERMINATION_REASON,
            CONTRACT_TERM_BLOCKED,
            COMMERCIAL_PROPOSAL_ORIGIN
        ]
    })
    wiredRecord({ data, error }) {
        if (data) {
            this.lastLoadedRecord = data;
            this.tryValidate();
        } else if (error) {
            this.errorMessages = ['Unable to load record data'];
        }
    }

    // ****** Roles Wire ****** 
    @wire(getRolesForRecord, { contractVersionId: '$recordId' })
    wiredRoles({ data }) {
        if (data) {
            this.roleInfo = data;
            this.tryValidate();
        }
    }

    // ****** Run only when role and get record quired ****** 
    tryValidate() {
        if (this.lastLoadedRecord && this.roleInfo) {
            this.validateFields(this.lastLoadedRecord);
        }
    }

    // ****** Get field label ****** 
    getFieldLabel(field) {
        if (!field?.fieldApiName) return '';

        const parts = field.fieldApiName.split('.');
        const fieldApi = parts.pop();

        const sourceInfo = parts.length > 0 ? this.contractInfo : this.contractVersionInfo;
        return sourceInfo?.data?.fields?.[fieldApi]?.label || fieldApi;
    }
    
    //replace field label in message with styled HTML
    formatMessage(customLabel, fieldLabel) {
        if (!customLabel || !fieldLabel) {
            return { textBefore: customLabel };
        }
        
        const lowerText = customLabel.toLowerCase();
        const lowerLabel = fieldLabel.toLowerCase();
        
        //Exact match full label
        let index = lowerText.indexOf(lowerLabel);
        
        if (index !== -1) {
            return {
                textBefore: customLabel.substring(0, index),
                fieldLabel: '<span class="slds-text-title_bold errMessage">'+customLabel.substring(index, index + fieldLabel.length)+'</span>',
                textAfter: customLabel.substring(index + fieldLabel.length)
            };
        }
        
        //First 2 words
        const words = fieldLabel.split(' ');
        let match = words.slice(0, 2).join(' ');
        
        index = lowerText.indexOf(match.toLowerCase());
        if (index !== -1) {
            return {
                textBefore: customLabel.substring(0, index),
                fieldLabel: '<span class="slds-text-title_bold errMessage">'+customLabel.substring(index, index + match.length)+'</span>',
                textAfter: customLabel.substring(index + match.length)
            };
        }
        
        return { textBefore: customLabel };
    }


     // ****** Generic Required Field Check ****** 
    checkFieldEmpty(record, field, label) {
        if (!getFieldValue(record, field)) {
            const fieldLabel = this.getFieldLabel(field);
            this.errorMessages.push(this.formatMessage(label, fieldLabel));
        }
    }
    
     // ****** Validations ****** 
       validateFields(record) {
           this.errorMessages = [];
           this.warningMessages = [];
   
           if (this.hasManageContractPermission){
                const status = getFieldValue(record, STATUS);
        
                switch (status) {
                    case STATUS_VALUES.DRAFT:
                        this.cardtitle = MSG_BEFORE_SUBMIT;
                        this.handleDraft(record);
                        break;
        
                    case STATUS_VALUES.VALIDATED:
                        this.cardtitle = MSG_VALIDATED_INTERNALLY;
                        this.handleValidated(record);
                        break;
        
                    case STATUS_VALUES.AWAITING:
                        this.cardtitle = MSG_AWAITING_SIGNED;
                        this.handleAwaiting(record);
                        break;
        
                    case STATUS_VALUES.SIGNED:
                    case STATUS_VALUES.ACTIVE:
                        this.cardtitle = MSG_ACTIVE_SIGNED;
                        this.handleActive(record);
                        break;
                }
                 let cardString = this.errorMessages.length == 1 ? 'critical issue' : 'critical issues';
                this.cardtitle += ` (${this.errorMessages.length} `+cardString+')';
            }
           this.handleWarnings(record);
       }
   
       // ****** Status checks methods ****** 

     //  here
        handleDraft(record) {
            const quoteStatus = getFieldValue(record, COMMERCIAL_PROPOSAL_STATUS);
            const cvRecordType = getFieldValue(record, CONTRACT_VERSION_RECORDTYPE);

            if (cvRecordType === CV_RT_CYIELD && COMMERCIAL_PROPOSAL_STATUSES.includes(quoteStatus)) {
                this.errorMessages.push(this.formatMessage(MSG_COMMERCIAL_PROPOSAL, 'Commercial Proposal'));
            }

            if (cvRecordType === CV_RT_CMAX && COMMERCIAL_PROPOSAL_STATUSES_CMAX.includes(quoteStatus)) {
                this.errorMessages.push({
                    textBefore: 'Please ',
                    fieldLabel: '<span class="slds-text-title_bold errMessage">' + MSG_COMMERCIAL_PROPOSAL_CMAX + '</span>'
                });
            }
        
           this.checkFieldEmpty(record, WHO_IS_PAYOR, MSG_WHO_IS_PAYOR);
           this.checkFieldEmpty(record, CLIENT_LEGAL_ENTITY, MSG_CLIENT_LEGAL_ENTITY);
           if(getFieldValue(record,CONTRACT_RECORDTYPE) === 'CRT_RT_Contract_Operational_CMax' && getFieldValue(record,WHO_IS_PAYOR)  === 'Contracted Agency'){
                this.checkFieldEmpty(record, AGENCY_LEGAL_ENTITY, MSG_AGENCY_LEGAL_ENTITY);
            }
            this.checkFieldEmpty(record, DOCUMENT_SOURCE, MSG_DOCUMENT_SOURCE);
            //SF1-27074-Start
            this.checkFieldEmpty(record, SIGNATURE_TYPE, MSG_SIGNATURE_TYPE);
             if(getFieldValue(record,HAS_FILE_ATTACHED) == false && getFieldValue(record,DOCUMENT_SOURCE) === '3rd Party document') {
               this.warningMessages.push(this.formatMessage(MSG_CONTRACTUAL_DOCUMENT, 'Contractual Document'));
               
           }
            //SF1-27074-End
            //  if(getFieldValue(record,SIGNATURE_TYPE) === SIGNATURE_TYPE_OTHER){
            //     this.checkFieldEmpty(record, EFFECTIVE_START_DATE, MSG_EFFECTIVE_START_DATE);
            // }
            const isCGrowth =
                getFieldValue(record, CONTRACT_VERSION_RECORDTYPE) === 'CRT_RT_ContractVersion_Operational_CGrowth';

            if (
                getFieldValue(record, SIGNATURE_TYPE) === SIGNATURE_TYPE_OTHER &&
                !isCGrowth
            ) {
                this.checkFieldEmpty(record, EFFECTIVE_START_DATE, MSG_EFFECTIVE_START_DATE);
            }



                
           this.checkFieldEmpty(record, LANGUAGE, MSG_CONTRACT_LANGUAGE);
           this.checkFieldEmpty(record, PAYOR, MSG_PAYOR);
           this.checkFieldEmpty(record, PURCHASE_ORDER_REQUIRED, MSG_PURCHASE_ORDER_REQUIRED);
   
           if (!getFieldValue(record, IS_CONTRACT_TERM_POPULATED)) {
               this.errorMessages.push({
                   textBefore: 'Please complete ',
                   fieldLabel: '<span class="slds-text-title_bold errMessage">all missing contract terms</span>'
               });
           }
   
           if (getFieldValue(record, CONTRACT_TERM_BLOCKED) > 0) {
               this.errorMessages.push({
                   textBefore: 'Submission blocked. ',
                   fieldLabel: '<span class="slds-text-title_bold errMessage">One or more selected Terms are not validated.</span>'
               });
           }

         
       }
    //here
    handleValidated(record) {
        const quoteStatus = getFieldValue(record, COMMERCIAL_PROPOSAL_STATUS);
        const cvRecordType = getFieldValue(record, CONTRACT_VERSION_RECORDTYPE);

        if (cvRecordType === CV_RT_CYIELD && COMMERCIAL_PROPOSAL_STATUSES.includes(quoteStatus)) {
            this.errorMessages.push(this.formatMessage(MSG_COMMERCIAL_PROPOSAL, 'Commercial Proposal'));
        }

        if (cvRecordType === CV_RT_CMAX && COMMERCIAL_PROPOSAL_STATUSES_CMAX.includes(quoteStatus)) {
            this.errorMessages.push({
                textBefore: 'Please ',
                fieldLabel: '<span class="slds-text-title_bold errMessage">' + MSG_COMMERCIAL_PROPOSAL_CMAX + '</span>'
            });
        }

  
           
        //    if(getFieldValue(record,SIGNATURE_TYPE) === SIGNATURE_TYPE_OTHER){
        //             this.checkFieldEmpty(record, EFFECTIVE_START_DATE, MSG_EFFECTIVE_START_DATE);
        //     }

            const isCGrowth =
            getFieldValue(record, CONTRACT_VERSION_RECORDTYPE) === 'CRT_RT_ContractVersion_Operational_CGrowth';

        if (
            getFieldValue(record, SIGNATURE_TYPE) === SIGNATURE_TYPE_OTHER &&
            !isCGrowth
        ) {
            this.checkFieldEmpty(record, EFFECTIVE_START_DATE, MSG_EFFECTIVE_START_DATE);
        }


           this.checkFieldEmpty(record, SIGNATURE_TYPE, MSG_SIGNATURE_TYPE);
           this.checkFieldEmpty(record, CONTACT_SIGNER, MSG_CONTACT_SIGNER);
           this.checkFieldEmpty(record, CRITEO_SIGNER, MSG_CRITEO_SIGNER);
           this.checkFieldEmpty(record, DOCUMENT_SOURCE, MSG_DOCUMENT_SOURCE);
           this.checkFieldEmpty(record, LANGUAGE, MSG_CONTRACT_LANGUAGE);
   
           //SF1-25045 START
           const effectiveStartDate = getFieldValue(record, EFFECTIVE_START_DATE);
           if((!effectiveStartDate || effectiveStartDate === '') && getFieldValue(record,SIGNATURE_TYPE) === SIGNATURE_TYPE_CRITEO && getFieldValue(record,COMMERCIAL_PROPOSAL_ORIGIN) === 'Change Payor'){
             this.errorMessages.push(this.formatMessage(MSG_SIGNATURE_TYPE_EFFECTIVE_DATE, 'Effective Start date'));
           }
           //SF1-25045 END
   
           this.validateRoles();
       }
   
       handleAwaiting(record) {
           if(!getFieldValue(record,HAS_SIGNED_DOCUMENT) && getFieldValue(record,SIGNATURE_TYPE) === SIGNATURE_TYPE_OTHER){
             this.errorMessages.push({
                   textBefore: 'Please ',
                   fieldLabel: '<span class="slds-text-title_bold errMessage">upload the signed contract and refresh</span>',
                   textAfter: ' the page.'
               });
           }
       }
   
       handleActive(record) {
       const cvRecordType =  getFieldValue(record, CONTRACT_VERSION_RECORDTYPE);
            if(getFieldValue(record,PROVIDED_FIELD_TO_CREATE_ORDER) == false && cvRecordType !== CV_RT_CGROWTH) {
                const msg = {
                    textBefore: 'Please ',
                    fieldLabel: '<span class="slds-text-title_bold errMessage">contact the Finance team.</span> The <span class="slds-text-title_bold errMessage">Payor</span> related to the Contract is either <span class="slds-text-title_bold errMessage">blocked or under Finance Review</span>',
                    textAfter: '. For more information.'
                };
                this.errorMessages.push(msg);
            }
            if((getFieldValue(record,BLOCKING_STATUS) == 'Blocked - Pending Owner Correction') || (getFieldValue(record,BLOCKING_STATUS) == 'Blocked - Unbillable')){
                const msg={
                    textBefore : 'Please ',
                    fieldLabel: '<span class="slds-text-title_bold errMessage">contact the Finance team.</span> The <span class="slds-text-title_bold errMessage">Legal Entity</span> related to the Contract is <span class="slds-text-title_bold errMessage">blocked</span>',
                };
                this.errorMessages.push(msg);
            }
       }
   
       // ****** Warnings ****** 
       handleWarnings(record) {
           if (
               getFieldValue(record, TERMINATION_REASON) === 'Termination' &&
               getFieldValue(record, STATUS) !== STATUS_VALUES.INACTIVE
           ) {
               this.warningMessages.push({
                textBefore : 'The ',
                fieldLabel: '<span class="slds-text-title_bold warningText">contract linked</span> to this contract version is either <span class="slds-text-title_bold warningText">in the process of termination</span> or has been <span class="slds-text-title_bold warningText">terminated.</span> To formally <span class="slds-text-title_bold warningText">communicate this to the client</span>, please <span class="slds-text-title_bold warningText">go to the contract and send an email using the template available in the Activity section.</span> You must also ensure that <span class="slds-text-title_bold warningText">all campaigns in RMP are ended.</span>',
            });
           }
       }
   
   // ****** Role Validation ****** 
   validateRoles() {
    const needsClient = !this.roleInfo.hasAgency || this.roleInfo.billOption === 'Client' || this.roleInfo.billOption === 'Client & Agency';
    const needsAgency = this.roleInfo.hasAgency && (this.roleInfo.billOption === 'Agency Only' || this.roleInfo.billOption === 'Client & Agency');
        
        if (needsClient) {
            let clientRoles = this.roleInfo?.clientRoles;
            
            // normalize
            if (!Array.isArray(clientRoles)) {
                clientRoles = [];
            }
            REQUIRED_ROLE.forEach(contactRole => {
                if (!clientRoles.includes(contactRole)) {
                    this.errorMessages.push({ textBefore: 'Please add the', fieldLabel: `<span class="slds-text-title_bold errMessage"> Client ${contactRole} Contact</span>` });
                }
            });
        }
        if (needsAgency) {
            let agencyRoles = this.roleInfo?.agencyRoles;
            
            if (!Array.isArray(agencyRoles)) {
                agencyRoles = [];
            }
            
            
            REQUIRED_ROLE.forEach(contactRole => {
                if (!agencyRoles.includes(contactRole)) {
                    this.errorMessages.push({ textBefore: 'Please add the', fieldLabel: `<span class="slds-text-title_bold errMessage"> Agency ${contactRole} Contact</span>` });
                }
            });
        }
        
    }
   
       // ****** html Template Values ****** 
       get hasErrors() {
           return this.errorMessages.length > 0;
       }
   
       get hasWarning() {
           return this.warningMessages.length > 0;
       }
   
       get hasBoth() {
           return this.hasErrors && this.hasWarning;
       }

       get eitherErrorOrWarning() {
           return this.hasErrors || this.hasWarning;
       }
   
       // ****** render with style of span ****** 
       renderedCallback() {
           [...this.errorMessages, ...this.warningMessages].forEach(msg => {
               const el = this.template.querySelector(`[data-id='${msg.fieldLabel}']`);
               if (el && !el.innerHTML) {
                   el.innerHTML = msg.fieldLabel;
               }
           });
       }
    }