import { LightningElement } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class CrtDisplayCompletedOrders extends OmniscriptBaseMixin(NavigationMixin(LightningElement)) {
    
    displayOrders = [];
    orderSize = 0;
    selectedOrderId = '';
    outputJSON = {
       SelectedExistingOrder : {},
    };

    connectedCallback() {
        

        let orders = [];

        if(!Array.isArray(this.omniJsonData?.CompletedOrders)){
          orders.push(this.omniJsonData?.CompletedOrders);
        } else {
          orders = this.omniJsonData?.CompletedOrders;
        }
        

        if(orders && orders.length >0 ){
            
            let selected = orders.length == 1 ? true : false;
            
            this.displayOrders = orders.map(item =>{

                let orderItem = {...item}
                orderItem.isSelected = selected;
                orderItem.StartDate = this.getFormattedDate(item.StartDate);
                orderItem.EndDate = this.getFormattedDate(item.EndDate);
                return orderItem;

            });
        }
        this.orderSize = this.displayOrders.length;
        if(this.displayOrders.length == 1){
          
          this.outputJSON.SelectedExistingOrder = {
            "OrderReference" : this.displayOrders[0].TechRefNumber,
            "OrderId" : this.displayOrders[0].Id
          }
          this.outputJSON.OrderId = this.displayOrders[0].Id;
          this.omniApplyCallResp(this.outputJSON);
        }
        
    }
    
    getFormattedDate(dateValue){
      
      if(dateValue != null){
        const monthNames = [
                  "January", "February", "March", "April", "May", "June",
                  "July", "August", "September", "October", "November", "December"
              ];
        const dt = new Date(dateValue);
        const month = monthNames[dt.getMonth()];
        const day = dt.getDate();
        const year = dt.getFullYear();
        let formattedDateString = `${month} ${day}, ${year}`
        return formattedDateString;
      } else {
        return '';
      }
    }
    
    handleOrderSelection(event){

      this.selectedOrderId = event.target.value;
        const data = this.displayOrders;
        data.forEach(orderData => 
            {
                if(orderData.Id == this.selectedOrderId){
                    this.selectedOrderRef =  orderData.TechRefNumber ;
                    
                    this.outputJSON.SelectedExistingOrder = {
                      "OrderReference" : this.selectedOrderRef,
                      "OrderId" : this.selectedOrderId
                    }
                    this.outputJSON.OrderId = this.selectedOrderId;
                    this.omniApplyCallResp(this.outputJSON);
                }
            })  
        
    }

    /*onNextClick(){
        if (!this.validateRequiredFields()) {
            return;
        }
        this.omniNextStep();
    }

    validateRequiredFields() {
      let isValid = true;
      console.log('this.selectedOrderId-->'+this.selectedOrderId);
      console.log('this.selectedOrderId-->'+this.omniJsonData?.STP_OrderReference?.RD_OrderReferenceNewOrExisting);
      if (this.omniJsonData?.STP_OrderReference?.RD_OrderReferenceNewOrExisting == 'Existing' && this.selectedOrderId == '') {
        this.dispatchEvent(
          new ShowToastEvent({
                title: 'Validation Error',
                message: 'Please select an Order before proceeding.',
                variant: 'error'
                })
        );
        isValid = false;
      }
      return isValid;
    }*/
}