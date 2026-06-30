//lwc for account setup section on contract version record page  SF1-28570
import { LightningElement, api, wire,track } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import hasManageContract from '@salesforce/customPermission/CRT_Manage_Contract';
import { getDataHandler } from "vlocity_cmt/utility";
const FIELDS = [
  'vlocity_cmt__ContractVersion__c.vlocity_cmt__Status__c'
];
export default class CrtAccountSetupHeader extends LightningElement {
  @api label = 'Account Setup';
  @api recordId; // Contract Version Id 
  status;
  @track showButton= false;

  @track orderDetails={};
  orderId;
  showSAScreen;
  showISAScreen;
  ipResponse;
  @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
  wiredRecord({ data }) {
    if (data) {
      console.log('CV data: '+JSON.stringify(data));
      this.status = data.fields.vlocity_cmt__Status__c?.value;
       if((this.status === 'Draft' || this.status ==='Validated Internally') && hasManageContract){
        this.showButton = true;
      }
      else{
        this.showButton = false;
      }
    }
  }



async handleClick() {
    console.log('Configure clicked');

    try {
        await this.getOrderDetails();
    const clientToCreate =
    (this.orderDetails.ClientPlatformAccountToCreate || '')
        .toUpperCase();

    const agencyToCreate =
        (this.orderDetails.AgencyPlatformAccountToCreate || '')
            .toUpperCase();

    if (clientToCreate === 'YES' && agencyToCreate === 'YES') {
        console.log('Both SA and ISA screens will not be shown');
        this.showSAScreen = false;
        this.showISAScreen = false;
    } else {
        console.log('Fetching SAISA details to determine which screens to show');
        await this.getSAISADetails();
        console.log('Fetching SA ISA Screens:'+ this.ipResponse?.ShowSAScreen + ' ' + this.ipResponse?.ShowISAScreen);
        this.showSAScreen = this.ipResponse?.ShowSAScreen; 
        this.showISAScreen = this.ipResponse?.ShowISAScreen;
    }
        
        const base = window.location.origin;
        const params = new URLSearchParams();

        params.set('omniscript__type', 'POC');
        params.set(
            'omniscript__subType',
            'OrderJourneyContainer'
        );
        params.set(
            'omniscript__language',
            'English'
        );
        params.set(
            'omniscript__theme',
            'lightning'
        );

        params.set(
            'c__OrderId',
            this.orderId
        );
        params.set(
            'c__showSAScreen',
             this.showSAScreen
        );
        params.set(
            'c__showISAScreen',
             this.showISAScreen
        );

        console.log(
            'Launching Order Journey for Order:',
            this.orderId
        );

        const url =
            `${base}/lightning/page/omnistudio/omniscript?${params.toString()}`;

        window.open(url, '_self');

    } catch (error) {
        console.error(
            'Configure launch failed',
            JSON.stringify(error)
        );
    }
}
   async getOrderDetails() {
    const drParams = JSON.stringify({
        type: 'dataraptor',
        value: {
            bundleName: 'crtDMEGetOrderOfCV',
            inputMap: JSON.stringify({
                CVId: this.recordId
            })
        }
    });

    try {
        const result = await getDataHandler(drParams);

        console.log(
            'crtDMEGetOrderOfCV Result:',
            JSON.stringify(result)
        );

        const parsedResult =
            typeof result === 'string'
                ? JSON.parse(result)
                : result;

        console.log(
            'Parsed Order Details:',
            JSON.stringify(parsedResult)
        );

        this.orderDetails = parsedResult[0]?.OrderDetails;
        console.log('Order Details:', JSON.stringify(this.orderDetails) );
        this.orderId = this.orderDetails?.Id;

        console.log('Order Id:', this.orderId);
        console.log(
            'Opportunity Id:',
            this.orderDetails?.OpportunityId
        );
        console.log('OA Id:', this.orderDetails?.OAId);
        console.log(
            'Indirect OA Id:',
            this.orderDetails?.IndirectOAId
        );
        console.log(
            'Country:',
            this.orderDetails?.Country
        );
        console.log(
            'Service Account:',
            this.orderDetails?.ServiceAccount
        );
        console.log(
            'Indirect Service Account:',
            this.orderDetails?.IndirectServiceAccount
        );

        return parsedResult;
    } catch (error) {
        console.error(
            'Error calling crtDMEGetOrderOfCV',
            JSON.stringify(error)
        );
        throw error;
    }
}
async getSAISADetails() {
console.log('Fetching SAISA details with Opportunity Id:', this.orderDetails?.OpportunityId);
    const inputData = {
        OrderOppIdforConfigure: this.orderDetails.OpportunityId,
        OrderId: this.orderDetails?.Id,
        Source: 'ConfigureOrder',
        ClientPlatformAccountToCreate: this.orderDetails?.ClientPlatformAccountToCreate,
        AgencyPlatformAccountToCreate: this.orderDetails?.AgencyPlatformAccountToCreate
    };

    const ipParams = JSON.stringify({
        type: 'integrationprocedure',
        value: {
            //ipMethod: 'CRT_UpdateOrderDetailsCGrowth',
            ipMethod: 'POC_UpdateOrderLineItems',
            inputMap: JSON.stringify(inputData)
        }
    });

    try {

        const result = await getDataHandler(ipParams);

        console.log(
            'CRT_UpdateOrderDetailsCGrowth Result:',
            JSON.stringify(result)
        );

        const parsedResult =
            typeof result === 'string'
                ? JSON.parse(result)
                : result;

        console.log(
            'Parsed IP Result:',
            JSON.stringify(parsedResult)
        );

        this.ipResponse = parsedResult.IPResult;
        console.log('IP Response:', JSON.stringify(this.ipResponse));
        return parsedResult;

    } catch (error) {

        console.error(
            'Error calling CRT_UpdateOrderDetailsCGrowth',
            JSON.stringify(error)
        );

        throw error;
    }
}
}