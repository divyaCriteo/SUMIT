import { LightningElement, track } from 'lwc';

const DEFAULT_SETTINGS = {
    AvailableValues: "Transfer;ACH",
    BlockedValues: "SEPA;Check",
    Validation1Values: "EMPTY_VALUE",
    WarningMessage: "This value requires approval.",
    HelpText: "This is the legal help text for the term.",
    standardValue: 100,
    acceptableStandardDeviation: 80
};

export default class CrtTermStickerWrapper extends LightningElement {
    @track mode = 'text';
    @track val = '';
    @track isLegal = [];
    @track settingsJsonString = { ...DEFAULT_SETTINGS };
    @track eventOutput = '';
    @track termId = Math.floor(Math.random() * 1000000).toString();

    handleTermIdChange(event) {
        this.termId = event.detail.value;
    }

    get modeOptions() {
        return [
            { label: 'Text', value: 'text' },
            { label: 'Numeric', value: 'numeric' }
        ];
    }

    get isLegalOptions() {
        return [
            { label: 'Legal', value: 'true' }
        ];
    }

    handleModeChange(event) {
        this.mode = event.detail.value;
    }

    handleValChange(event) {
        this.val = event.detail.value;
    }

    handleIsLegalChange(event) {
        this.isLegal = event.detail.value;
    }

    handleSettingsChange(event) {
        try {
            this.settingsJsonString = JSON.parse(event.detail.value);
        } catch (e) {
            // If invalid JSON, keep previous value or handle error as needed
        }
    }

    handleStatusChange(event) {
        this.eventOutput = JSON.stringify(event.detail, null, 2);
    }

    get settingsJsonStringForTextarea() {
        return JSON.stringify(this.settingsJsonString, null, 2);
    }
}