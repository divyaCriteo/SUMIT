import { LightningElement } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';

export default class Crt_CurrencySync extends OmniscriptBaseMixin(LightningElement) {

    lastCurrency;

    set omniJsonDataStr(value) {
        if (value) {
            const data = JSON.parse(value);
            this.handleJsonChange(data);
        }
    }

    handleJsonChange(data) {
        const currency = data?.STP_CampaignConfiguration?.SLT_PlatformCurrency;

		if (currency && currency !== this.lastCurrency) {
			this.lastCurrency = currency;

			this.omniApplyCallResp({
				OmniScriptCurrencyCode: currency
			});
		}
    }
}