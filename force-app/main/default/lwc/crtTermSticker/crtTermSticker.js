import { LightningElement, api, track } from 'lwc';
import LABEL_BLOCKED from '@salesforce/label/c.crt_TermSticker_Blocked';
import LABEL_NON_STANDARD from '@salesforce/label/c.crt_TermSticker_NonStandard';
import LABEL_STANDARD from '@salesforce/label/c.crt_TermSticker_Standard';
import LABEL_ERROR from '@salesforce/label/c.crt_TermSticker_Error';
import LABEL_INVALID_VALUE from '@salesforce/label/c.crt_TermSticker_InvalidValue';
import LABEL_INVALID_NUMERIC from '@salesforce/label/c.crt_TermSticker_InvalidNumericValue';

export default class CrtTermSticker extends LightningElement {
    get computedBadgeClass() {
        switch (this.internalStatus?.variant) {
            case 'error':
                return 'slds-badge slds-theme_error';
            case 'warning':
                return 'slds-badge slds-theme_warning';
            case 'success':
                return 'slds-badge slds-theme_success';
            default:
                return 'slds-badge';
        }
    }

    @api termid;

    @api get mode() { return this._mode; }
    set mode(value) {
        this._mode = value;
        this.recalculateStatus();
    }

    @api get val() { return this._val; }
    set val(value) {
        this._val = value;
        this.recalculateStatus();
    }

    @api get settings() { return this._settings; }
    set settings(value) {
        this._settings = value;
        this.recalculateStatus();
    }

    //SF1-26295
    @api get inheritedfrommsa() { return this._inheritedfrommsa; }
    set inheritedfrommsa(value) {
        this._inheritedfrommsa = value;
        this.recalculateStatus();
    }

    @track internalStatus;

    recalculateStatus() {
        if (this.isEmpty(this._val) || this.isEmpty(this._mode)) {
            this.setEmptyStatus();
            this.dispatchStatusChange('None');
            return;
        }

        const parsedSettings = this.parsedSettings;
        let status = { label: null };

        if (this._mode === 'text') {
            status = this.getTextStatus(parsedSettings);
        } else if (this._mode === 'numeric') {
            status = this.getNumericStatus(parsedSettings);
        }

        this.internalStatus = status;
        this.dispatchStatusChange(this.internalStatus);
    }

    isEmpty(value) {
        return !value || value === '';
    }

    setEmptyStatus() {
        this.internalStatus = { label: null };
    }

    getTextStatus(parsedSettings) {
        const blocked = parsedSettings.blockedValues || [];
        const val1 = parsedSettings.validation1Values || [];
        const val2 = parsedSettings.validation2Values || [];
        const available = parsedSettings.availableValues || [];
        if(this.inheritedfrommsa){//SF1-26295
            return {
                label: LABEL_NON_STANDARD,
                variant: 'error',
                message: parsedSettings.warningMessage
            };
        } else {

            if (blocked.includes(this._val)) {
                return {
                    label: LABEL_BLOCKED,
                    variant: 'error',
                    message: parsedSettings.warningMessage
                };
            } else if (val1.includes(this._val) || val2.includes(this._val)) {
                return {
                    label: LABEL_NON_STANDARD,
                    variant: 'error',
                    message: parsedSettings.warningMessage
                };
            } else if (available.includes(this._val)) {
                return {
                    label: LABEL_STANDARD,
                    variant: 'success'
                };
            } else {
                return {
                    label: LABEL_ERROR,
                    variant: 'error',
                    message: LABEL_INVALID_VALUE
                };
            }
        }
    }

    getNumericStatus(parsedSettings) {
        const numericVal = Number(this._val);
        const standardValue = Number(parsedSettings.standardValue);
        const acceptableStandardDeviation = Number(parsedSettings.acceptableStandardDeviation) || 0;
        if(this.inheritedfrommsa){//SF1-26295
            return {
                label: LABEL_NON_STANDARD,
                variant: 'error',
                message: parsedSettings.warningMessage
            };        
        } else {

            if (!isNaN(numericVal) && !isNaN(standardValue)) {
                if (numericVal >= standardValue - acceptableStandardDeviation) {
                    return {
                        label: LABEL_STANDARD,
                        variant: 'success'
                    };
                } else {
                    return {
                        label: LABEL_NON_STANDARD,
                        variant: 'error',
                        message: parsedSettings.warningMessage
                    };
                }
            } else {
                return {
                    label: LABEL_ERROR,
                    variant: 'error',
                    message: LABEL_INVALID_NUMERIC
                };
            }

        }
        
    }

    dispatchStatusChange(internalStatus) {
        this.dispatchEvent(new CustomEvent('statuschange', {
            detail: {
                status: internalStatus,
                termid: this.termid
            }
        }));
    }

    get parsedSettings() {
        if(this._settings === undefined) {
            return {};
        }
        let raw = this._settings;
        let parsed = {};
        try {
            const obj = raw;
            for (const [key, value] of Object.entries(obj)) {
                let newKey = key.charAt(0).toLowerCase() + key.slice(1);
                if (value === 'EMPTY_VALUE' || value === null || value === undefined) {
                    parsed[newKey] = "";
                } else if (typeof value === 'string' && value.includes(';')) {
                    parsed[newKey] = value.split(';').map(v => v.trim()).filter(Boolean);
                } else {
                    parsed[newKey] = value;
                }
            }
        } catch (e) {
            console.error('Failed to parse settings JSON:', this.termid, this._val, this._settings, e);
        }
        return parsed;
    }
}