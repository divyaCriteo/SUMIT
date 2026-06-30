import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';
import { api, LightningElement } from 'lwc';
import pubsub from 'vlocity_cmt/pubsub';

export default class CrtSelectOverride extends OmniscriptBaseMixin(LightningElement) {
  pubsubStepsData;
  isPubsubRegistered = false;

  renderedCallback() {
    if (this.isPubsubRegistered) {
      return;
    }

    this.isPubsubRegistered = true;

    console.log('renderedCallback...');

    pubsub.register('omniscript_step', {
      data: this.handleStepLoadData.bind(this)
    });

    pubsub.register('omniscript_action', {
      data: this.handleOmniAction.bind(this)
    });
  }

  handleStepLoadData(data) {
    this.pubsubStepsData = data?.pubSubData;
    console.log('pubsubStepsData', this.pubsubStepsData);
  }

  handleOmniAction(data) {
    console.log('pubsubStepsData11', data?.pubSubData);

    this.omniApplyCallResp({
      "TABLK_AgencyLegalEntity-Block": {
        "AgencyMultipleBillingAddresses": null,
        "FX_AgencyId": null,
        "FX_AgencyName": null,
        "Id": null,
        "Name": "",
        "TABLK_AgencyLegalEntity": null,
        "TXT_AgencyBillingAddress": "",
        "TXT_AgencyCompanyIDType": "",
        "TXT_AgencyCompanyIdNumber": "",
        "TXT_AgencyCompanyVATNumber": "",
        "TXT_AgencyCompanyVATNumberType": "",
        "TXT_AgencyCountry": "",
        "TXT_AgencyStatus": ""
      }
    });
  }

  @api
  get whoispayor() {

  }
  set whoispayor(value) {
    if (value !== null && value !== '' && value !== undefined) {
      if (this.omniJsonData?.PayorShipToId != null && this.omniJsonData?.PayorShipToId != '') {
        this.omniApplyCallResp({
          "PayorShipToId": ''
        })
      } else {
        this.omniApplyCallResp({
          "TABLK_ShipToAddress-Block": {
            "TABLK_ShipToAddress": null,
            "FX_AddressId": "",
            "Name": "",
            "Id": ""
          }
        });
      }
    }
  }

  @api
  get client() {

  }
  set client(value) {
    if (value !== null && value !== '' && value !== undefined) {
      if (this.omniJsonData?.PayorShipToId != null && this.omniJsonData?.PayorShipToId != '') {
        this.omniApplyCallResp({
          "PayorShipToId": ''
        })
      } else {
        this.omniApplyCallResp({
          "TABLK_ShipToAddress-Block": {
            "TABLK_ShipToAddress": null,
            "FX_AddressId": "",
            "Name": "",
            "Id": ""
          }
        });
      }
    }
  }

  @api
  get agency() {

  }
  set agency(value) {
    if (value !== null && value !== '' && value !== undefined) {
      if (this.omniJsonData?.PayorShipToId != null && this.omniJsonData?.PayorShipToId != '') {
        this.omniApplyCallResp({
          "PayorShipToId": ''
        })
      } else {
        this.omniApplyCallResp({
          "TABLK_ShipToAddress-Block": {
            "TABLK_ShipToAddress": null,
            "FX_AddressId": "",
            "Name": "",
            "Id": ""
          }
        });
      }
    }
  }
}