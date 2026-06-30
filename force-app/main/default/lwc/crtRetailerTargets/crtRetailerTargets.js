import { LightningElement, api,track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { getDataHandler } from "vlocity_cmt/utility"; 
import { ShowToastEvent } from 'lightning/platformShowToastEvent';


export default class CrtRetailerTargets extends NavigationMixin(LightningElement) {
    @api recordId;
    @track isShowModal = false;    
    selectedYear;
    yearOptions = [];
    accountDetailsData;
    yearRevenueMap = {};
    currentYear;
    nextYear;
    nextToNextYear;
    previousYear;
    previousYearRevenue =0;

    currentYearRevenue = 0;
    nextYearRevenue = 0;
    nextToNextYearRevenue = 0;
    isLoading = false;
    currency;

    connectedCallback() {
       
        const currentYear =  new Date().getFullYear();
        this.currentYear = currentYear;
        this.nextYear = currentYear+1;
        this.nextToNextYear = currentYear+2;
        this.previousYear = currentYear-1;
       
        this.yearOptions = [
                    { label: `${currentYear}`, value: `${currentYear}` },
                    { label: `${currentYear + 1}`, value: `${currentYear + 1}` },
                    { label: `${currentYear + 2}`, value: `${currentYear + 2}` }
                ];
        this.selectedYear = `${currentYear}`;

        this.callDataRaptor();
       
    }

    handleChange(event) {
        this.selectedYear = event.detail.value;
    }
    
    callDataRaptor(){
         let datasourcedef = JSON.stringify({
            type: "DataRaptor",
            value: {
                bundleName: "crtDMEGetAccountDetails" ,
                inputMap: {accountId: this.recordId},
                optionsMap: {}
            },
        });
        getDataHandler(datasourcedef).then(data=>{
            let parsedData = JSON.parse(data);
            this.accountDetailsData = Array.isArray(parsedData)? parsedData: [parsedData];
            this.currency = this.accountDetailsData[0].CurrencyToPopulate;     
            this.prepareYearRevenueMap();
            
        })
    }
    prepareYearRevenueMap(){
            let accountDetail = this.accountDetailsData[0]?.accountDetail;
            let accountDetailArray =  Array.isArray(accountDetail)? accountDetail: accountDetail?[accountDetail]:[];
            accountDetailArray.forEach(detail => {
            const year = detail.year;
            const revenue = detail.totalRevenue;

            if (!this.yearRevenueMap[year]) {
                this.yearRevenueMap[year] = 0;
            }

            this.yearRevenueMap[year] += revenue;
            });
            this.currentYearRevenue = this.yearRevenueMap[this.currentYear] ? this.yearRevenueMap[this.currentYear] :0;
            this.nextYearRevenue = this.yearRevenueMap[this.nextYear] ? this.yearRevenueMap[this.nextYear] :0;
            this.previousYearRevenue = this.yearRevenueMap[this.previousYear] ?  this.yearRevenueMap[this.previousYear] :0;
    }
    handleGenerate(){
        this.isLoading =true;
        this.callCreateAccountDetailsIP();
    }
    
    callCreateAccountDetailsIP(){
        let inputMap = { "AccountId":  this.recordId, "Year" : this.selectedYear, "currency" :this.currency}
        let responseIP;
        let vipRes = JSON.stringify({
            "type": "integrationprocedure",
            "value": {
                "ipMethod": "CRT_CreateAccountDetailsIP",
                "inputMap": JSON.stringify(inputMap)
            }
        });
        getDataHandler(vipRes)
        .then(data => {
            responseIP = JSON.parse(data);
             this.isLoading = false;
            if(responseIP.IPResult.Success === false){
                this.currency = 
                this.showToast('Error!',responseIP.IPResult.error, 'error')
            }else{
               
               this.showToast('Success!','Records created successfully', 'success')
               this.hideModalBox();
               window.location.reload();
            }
           
        })
    }
  navigateToReport(){
            let reportId = this.accountDetailsData[0].reportdata.reportId;
            this[NavigationMixin.GenerateUrl]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: reportId,
                    objectApiName: 'Report',
                    actionName: 'view'
                }
            }).then(url => {
                window.open(url+'?fv0='+this.recordId, "_blank");
            });
        
    } 
    handleCreateExpTarget() {  
        this.isShowModal = true;
    }

    hideModalBox() {  
        this.isShowModal = false;
    }
    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
            mode: 'dismissable'
        });
        this.dispatchEvent(event);
    }

}