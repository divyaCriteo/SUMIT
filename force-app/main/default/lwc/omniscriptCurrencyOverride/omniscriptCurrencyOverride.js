import omniscriptCurrency from 'vlocity_cmt/omniscriptCurrency';
import LOCALE from "@salesforce/i18n/locale";

export default class OmniscriptCurrencyOverride extends omniscriptCurrency {

    connectedCallback() {
        super.connectedCallback();

        console.log('Currency Override Component Loaded:'+JSON.stringify(this.omniJsonData));

        // Platform currency coming from OmniScript JSON
        this.platformCurrency = this.omniJsonData?.SLT_PlatformCurrency || 'EUR';

        console.log('Platform Currency from OS:', this.platformCurrency);
    }

    /**
     * Override initialization logic of base component
     */
    initCompVariables() {
        super.initCompVariables();

        console.log('initCompVariables triggered:');

        // Platform currency
        this.platformCurrency = this.omniJsonData?.SLT_PlatformCurrency || 'EUR';

        // Example debug to see component state
        console.log('Component State:', JSON.parse(JSON.stringify(this)));
    }

    /**
     * Override blur event (fires when element commits value)
     */
    handleBlur(evt) {

        console.log('handleBlur triggered');
       console.log('Platform Currency:', this.platformCurrency);
        let value = evt?.target?.value;

        console.log('Raw Value:', value);

        if(value !== undefined && value !== null) {

            const formatted = new Intl.NumberFormat(this.platformCurrency, {
                style: 'currency',
                currency: this.platformCurrency
            }).format(value);

            console.log('Formatted Value:', formatted);

            value = formatted;
        }

        // push value back to OmniScript
        this.applyCallResp(value);
    }

    /**
     * Validate incoming currency value
     */
    validateData(data) {

        console.log('validateData called with:', data);

        let valid = typeof data === 'number' || data === null;

        if(valid && data < 0 && !this._propSetMap.allowNegative) {
            valid = false;
            data = null;
        }

        return {
            valid: valid,
            dataToApply: data
        };
    }

}