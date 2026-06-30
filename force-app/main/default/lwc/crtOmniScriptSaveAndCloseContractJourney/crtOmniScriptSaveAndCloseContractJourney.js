import { LightningElement, api,wire } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';
import { NavigationMixin } from 'lightning/navigation';
import { IsConsoleNavigation, getFocusedTabInfo, closeTab } from 'lightning/platformWorkspaceApi';
import checkIfDuplicateContractsExists from '@salesforce/apex/Crt_Helper_ContractJourney.checkIfDuplicateContractsExists';
import handleContractJourneyCloseWithDuplicates from '@salesforce/apex/Crt_Helper_ContractJourney.handleContractJourneyCloseWithDuplicates';
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import JOBFUNCTION_FIELD from '@salesforce/schema/User.Crt_Job_Function__c';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const FIELDS = [JOBFUNCTION_FIELD];
const JOBFUNCTIONSBYPASSDUPLICATION = ['CAA/VMD', 'Advanced Business Admin', 'System Administration']; 

export default class CrtOmniScriptSaveAndCloseContractJourney extends OmniscriptBaseMixin(NavigationMixin(LightningElement)) {
    @api cancelnav;
    @api showPreviousButton = false;
    @api showNextButton = false;
    @api showFinishButton = false;
    @api showCancelButton = false;
    @api prevContactId;
    @api prevContactName;
    @api prevKey
    @api prevEmail
    @api prevPhone
    @api ContainerCurrentStep;
    duplicateContractExists = false;
    showModal = false;
    modalData = [];
    showContinueButtonAfterDuplication = false;
    sourceButtonClicked;

    get IsChangePayor() {
        return (this.omniJsonData?.IsChangePayor || this.omniJsonData?.CPOrigin == "Change Payor");
    }

    get ChangePayorInitialCV(){
        return this.omniJsonData?.SkipContractVersion;
    }

    get IsCheckForDuplicatesNeeded(){
        return (this.omniJsonData?.IsLaunchedInContainer && this.omniJsonData?.IsInitial && this.ContainerCurrentStep == 'ContainerStep1'); 
    }

    /** Start - Formulas to send data to apex */
    /**
     * Formula Variable: FinalWhoisPayor - Used
     * Determines the final who is payor value based on contract stage and agency presence
     * 
     */
    get finalWhoisPayor() {
        const omniData = this.omniJsonData || {};
        const isInitial = omniData.IsInitial;
        const contractedAgency = omniData.ContractedAgency;
        const sltWhoIsPayor = omniData.STP_ContractDetails?.BLK_CenteredSectionPayor?.SLT_WhoIsPayor;
        const txtPayorTypeReadOnly = omniData.STP_ContractDetails?.BLK_CenteredSectionPayor?.TXT_PayorTypeReadOnly;

        // Check if initial AND contracted agency is not null/empty
        if (isInitial && contractedAgency !== null && contractedAgency !== '') {
            return sltWhoIsPayor;
        }

        // Check if readonly payor type is not empty/null
        if (txtPayorTypeReadOnly && txtPayorTypeReadOnly !== '') {
            return txtPayorTypeReadOnly;
        }

        // Default to 'Client'
        return 'Client';
    }

    /**
     * Formula Variable: FX_PayorId - Not used
     * Determines the payor ID based on who is paying (Client or Contracted Agency)
     * 
     */
    get fxPayorId() {
        const omniData = this.omniJsonData || {};
        const isInitial = omniData.IsInitial;

        if (isInitial) {
            // If initial, check if who is payor is 'Contracted Agency'
            if (omniData.SLT_WhoIsPayor === 'Contracted Agency') {
                return omniData.FX_AgencyId || null;
            } else {
                return omniData.FX_ClientId || null;
            }
        } else {
            // If not initial, check the readonly payor type
            if (omniData.TXT_PayorTypeReadOnly === 'Contracted Agency') {
                return omniData.FX_AgencyIdReadOnly || null;
            } else {
                return omniData.FX_ClientIdReadOnly || null;
            }
        }
    }

    /**
     * Formula Variable: FinalClientId- Used
     * Returns the final client ID based on whether the contract is in initial state or not
     * 
     * Formula: IF(%IsInitial%, %FX_ClientId%, %FX_ClientIdReadOnly%)
     */
    get finalClientId() {
        const omniData = this.omniJsonData || {};
        const isInitial = omniData.IsInitial;

        if (isInitial) {
            return omniData.STP_ContractDetails?.BLK_CenteredSectionContractLegalEntity?.['TABLK_ClientLegalEntity-Block']?.FX_ClientId || null;
        } else {
            return omniData.FX_ClientIdReadOnly || null;
        }
    }

    /**
     * Formula Variable: FinalAgencyId - Used
     * Returns the final agency ID based on available agency values in priority order
     * 
     */
    get finalAgencyId() {
        const omniData = this.omniJsonData || {};

        // Check TABLK_AgencyLegalEntity-Block first
        
        const agencyIdFromRequired = omniData?.STP_ContractDetails?.BLK_CenteredSectionContractLegalEntity?.['TABLK_AgencyLegalEntity-Block']?.FX_AgencyId;
        if (agencyIdFromRequired !== null && agencyIdFromRequired !== undefined) {
            return agencyIdFromRequired;
        }

        // Check TABLK_AgencyLegalEntityNoReq-Block second
        const agencyIdFromNoReq = omniData?.STP_ContractDetails?.BLK_CenteredSectionContractLegalEntity?.['TABLK_AgencyLegalEntity-Block']?.FX_AgencyIdNoReq;
        if (agencyIdFromNoReq !== null && agencyIdFromNoReq !== undefined) {
            return agencyIdFromNoReq;
        }

        // Check TABLK_AgencyLegalEntityReadOnly-Block third
        const agencyIdFromReadOnly = omniData['TABLK_AgencyLegalEntityReadOnly-Block']?.FX_AgencyIdReadOnly;
        if (agencyIdFromReadOnly !== null && agencyIdFromReadOnly !== undefined) {
            return agencyIdFromReadOnly;
        }

        // Default to null
        return null;
    }

    /**
     * Formula Variable: FX_AddressId - Used
     * Returns the ship-to address ID based on the payor type
     * Uses the selected address from the appropriate address table (client or agency)
     */
    get fxAddressId() {
        const omniData = this.omniJsonData || {};

        // Check if payor is 'Contracted Agency' and get agency address
        if (this.finalWhoisPayor === 'Contracted Agency' || omniData.STP_ContractDetails?.BLK_CenteredSectionPayor?.SLT_WhoIsPayor === 'Contracted Agency' || omniData.STP_ContractDetails?.BLK_CenteredSectionPayor?.TXT_PayorTypeReadOnly === 'Contracted Agency') {
            // Return agency address ID
            return omniData?.STP_ContractDetails?.BLK_CenteredSectionContractLegalEntity?.['TABLK_ShipToAddressAgency-Block']?.FX_AddressIdAgency || null;
        }

        // Otherwise return client address ID
        return omniData?.STP_ContractDetails?.BLK_CenteredSectionContractLegalEntity?.['TABLK_ShipToAddress-Block']?.FX_AddressId || null;
    }

    /**
     * Getter: ContractSearchWrapper
     * Bundles all formula variables into a single object for passing to Apex methods
     * IMPORTANT: Forces evaluation of all getters BEFORE creating the wrapper
     */
    get ContractSearchWrapper() {
        // Verify omniJsonData exists
        if (!this.omniJsonData) {
            console.warn('WARNING: omniJsonData is undefined/null in ContractSearchWrapper getter!');
            return {
                oaId: null,
                ioaId: null,
                whoIsPayor: null,
                payorId: null,
                clientLegalEntityId: null,
                agencyLegalEntityId: null,
                specificBillingAddressId: null,
                contextId: null
            };
        }

        // FORCE EVALUATION: Call all getters first and store in local variables
        // This ensures all computed values are fully evaluated before wrapper creation
        const evaluatedFinalWhoisPayor = this.finalWhoisPayor;
        const evaluatedFxPayorId = this.fxPayorId;
        const evaluatedFinalClientId = this.finalClientId;
        const evaluatedFinalAgencyId = this.finalAgencyId;
        const evaluatedFxAddressId = this.fxAddressId;


        // Now build wrapper with the pre-evaluated values
        const wrapper = {
            oaId: this.omniJsonData?.AccountId || null,
            ioaId: this.omniJsonData?.CPContractedAgency || null,
            whoIsPayor: evaluatedFinalWhoisPayor, 
            payorId: this.omniJsonData?.STP_ContractDetails?.BLK_CenteredSectionContractLegalEntity?.FX_PayorId || evaluatedFxPayorId || null,
            clientLegalEntityId: evaluatedFinalClientId,
            agencyLegalEntityId: evaluatedFinalAgencyId,
            specificBillingAddressId: evaluatedFxAddressId,
            contextId: this.cancelnav
        };
        console.log('wrapper:', wrapper);

        return wrapper;
    }
    /* End - Formulas to send data to apex */




    @wire(IsConsoleNavigation) isConsoleNavigation;
    async closeTab() {
        if (!this.isConsoleNavigation) {
            return;
        }
        const { tabId } = await getFocusedTabInfo();
        await closeTab(tabId);
    }

    @wire(getRecord, { recordId: USER_ID, fields: FIELDS })
    wiredUser({ error, data }) {
        if (data) {
            this.userJobFunction = data?.fields?.Crt_Job_Function__c?.value;
        } else if (error) {
            console.log('Error-->'+error);
        }
    }

    get skipDuplicationLogic(){
        if (!this.userJobFunction) {
            return false;
        }
        return JOBFUNCTIONSBYPASSDUPLICATION.includes(this.userJobFunction);
    }


    handleSaveClose() {
        
        if (this.IsCheckForDuplicatesNeeded ) { 
            this.sourceButtonClicked = 'handleSaveClose';
            this.CheckforDuplicateContracts('handleSaveClose');
        } else {
            this.proceedWithExistingLogichandleSaveClose();
        }
    }

    proceedWithExistingLogichandleSaveClose() {
        this.omniApplyCallResp({
            SaveAndCloseOContractJourney : true
        });
        this.omniUpdateDataJson(true);
        this.omniNextStep();
    }

    formatRecords(records) {
        return records.map(record => {
            const values = [];
            
            // Add non-blank values only (without attribute names)
            if (record.contractName?.trim()) values.push(record.contractName);
            if (record.contractNumber?.trim()) values.push(record.contractNumber);
            if (record.whoIsPayor?.trim()) values.push(record.whoIsPayor);
            if (record.clientLegalEntity?.trim()) values.push(record.clientLegalEntity);
            if (record.clientLegalEntityBillingAddress?.trim()) values.push(record.clientLegalEntityBillingAddress);
            if (record.agencyLegalEntity?.trim()) values.push(record.agencyLegalEntity);
            if (record.agencyLegalEntityBillingAddress?.trim()) values.push(record.agencyLegalEntityBillingAddress);
            
            // Join all non-blank values with ',' separator
            return values.join(', ');
        });
    }

    closeModal() {
        this.showModal = false;
        this.modalData = [];
        this.showContinueButtonAfterDuplication = false;
    }

    handleCancel() {
        if (this.cancelnav) {
            if (this.duplicateContractExists) {
                this.handleContractJourneyCloseWithDuplicates();
            } else {
                //existing logic to navigate to quote record page and close the tab
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                        attributes: {
                            recordId: this.cancelnav,
                            objectApiName: 'Quote',
                            actionName: 'view'
                        }
                    }
                );
                this.closeTab();
            }
            
        } else {
            console.error('cancelnav missing');
        }
    }

    onPreviousClick() {
        const omniData = this.omniJsonData || {};
        const contactId = omniData?.FX_ContactId || '';
        const contactName = omniData?.TABLK_ContactSigner || '';
        //console.log('omniData?.DMP_FetchContractVersion?.Language prev',omniData?.fx_prevlanguage)
        //console.log('ContractLanguage  prev',omniData?.fx_prevlanguage1 )
        //add: omniApplyCallResp -- SLT_Language : omniData?.fx_prevlanguage || omniData?.fx_prevlanguage1
        this.omniApplyCallResp({
            FX_ContactId: this.prevContactId,
            TABLK_ContactSigner: this.prevContactName,
            FX_searchKey : this.prevKey,
            FX_selectedEmail : this.prevEmail,
            FX_selectedPhone : this.prevPhone
        });
        this.omniUpdateDataJson(true); 
        this.omniPrevStep();
    }
    
    onNextClick() {
        const omniData = this.omniJsonData || {};
        //const language = omniData?.DMP_FetchContractVersion?.Language
        //console.log('omniData?.DMP_FetchContractVersion?.Language next',omniData?.DMP_FetchContractVersion?.Language)
        //console.log('ContractLanguage  next',omniData?.ContractLanguage )
        //add: omniApplyCallResp --fx_prevlanguage : this.omniJsonData?.DMP_FetchContractVersion?.Language,
         //add: omniApplyCallResp --fx_prevlanguage1 : this.omniJsonData?.ContractLanguage
        
        if (this.IsCheckForDuplicatesNeeded ) { // && !this.skipDuplicationLogic
            this.sourceButtonClicked = 'onNextClick';
            this.CheckforDuplicateContracts('onNextClick');
        } else {
            this.proceedWithExistingNextLogic();
        }
    }

    proceedWithExistingNextLogic() {
        this.omniApplyCallResp({
            SaveAndCloseContractJourney: false,
            /*FX_ContactId: this.omniJsonData?.FX_ContactId, 
            TABLK_ContactSigner: this.omniJsonData?.TABLK_ContactSigner,
            FX_searchKey: this.omniJsonData?.FX_searchKey,
            FX_selectedEmail: this.omniJsonData?.FX_selectedEmail,
            FX_selectedPhone: this.omniJsonData?.FX_selectedPhone*/
            FX_ContactId:  this.omniJsonData?.FX_ContactId || this.prevContactId,
            TABLK_ContactSigner: this.omniJsonData?.TABLK_ContactSigner || this.prevContactName,
            FX_searchKey : this.omniJsonData?.FX_searchKey || this.prevKey,
            FX_selectedEmail : this.omniJsonData?.FX_selectedEmail || this.prevEmail,
            FX_selectedPhone : this.omniJsonData?.FX_selectedPhone || this.prevPhone
        });
        this.omniUpdateDataJson(true);
        this.omniNextStep();
    }

    CheckforDuplicateContracts(source){
        
        
        // Get the wrapper object
        const wrapperObject = this.ContractSearchWrapper;
        console.log('wrapper object:', wrapperObject);
        
        // JSON serialize the wrapper
        const serializedWrapper = JSON.stringify(wrapperObject);
        console.log('Serialized wrapper JSON:', serializedWrapper);
        
        // Send the serialized JSON string to Apex
        checkIfDuplicateContractsExists({ contractSearchWrpJson: serializedWrapper })
                .then(result => {
                    console.log('Duplicate Result received from Apex:', result);
                    if (result && Array.isArray(result) && result.length > 0) {
                        this.modalData = this.formatRecords(result);
                        this.showModal = true;
                        this.duplicateContractExists = true;
                        this.showContinueButtonAfterDuplication = this.skipDuplicationLogic;
                    } else {
                        console.log('No duplicates found, proceeding with existing logic.');
                        this.duplicateContractExists = false;
                        if(source == 'onNextClick'){
                            this.proceedWithExistingNextLogic();
                        } else if (source == 'handleSaveClose'){
                            this.proceedWithExistingLogichandleSaveClose();
                        }
                        
                    }
                })
                .catch(error => {
                    console.error('Error checking duplicate contracts:', error);
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: error.body?.message || error.message || 'Unknown error',
                            variant: 'error'
                        })
                    );
                });
    }

    handleContractJourneyCloseWithDuplicates() {
        
        handleContractJourneyCloseWithDuplicates({IsChangePayor : this.IsChangePayor, cpId : this.cancelnav })
            .then((response) => {
                if (response) {
                    if (this.IsChangePayor) {
                        // Navigate to Contract Version Id
                        this[NavigationMixin.Navigate]({
                            type: 'standard__recordPage',
                            attributes: {
                                recordId: this.ChangePayorInitialCV,
                                actionName: 'view'
                            }
                        });
                    } else {
                        // Navigate to cancelnav (Quote record)
                        this[NavigationMixin.Navigate]({
                            type: 'standard__recordPage',
                            attributes: {
                                recordId: this.cancelnav,
                                objectApiName: 'Quote',
                                actionName: 'view'
                            }
                        });
                    }
                    this.closeTab();
                }
            })
            .catch(error => {
                console.error('Error handling contract journey close with duplicates:', error);
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: error.body?.message || error.message || 'Unknown error',
                        variant: 'error'
                    })
                );
            });
    }

    handleContinueOnDuplication(){
        console.log('sourceButtonClicked-->'+this.sourceButtonClicked);
        if(this.sourceButtonClicked == 'onNextClick'){
            this.proceedWithExistingNextLogic();
        } else if (this.sourceButtonClicked == 'handleSaveClose'){
            this.proceedWithExistingLogichandleSaveClose();
        }
    }

    

}