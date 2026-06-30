import { api, LightningElement } from 'lwc';
import LightningModal from 'lightning/modal';
import { CloseActionScreenEvent } from 'lightning/actions';
export default class CommonRedirectUtils extends LightningModal {

    @api
    redirectUrl;

    @api
    waitTime;

    progress = 0;

    interval;

    @api
    redirectToTitle;

    connectedCallback(){
        this.adjustSize();
        this.redirect();
    }
    
    redirect(){
        this.interval = setInterval(() => {
            if(this.progress <= 100){
                this.progress++;
            }
            if(this.progress === 100){
                this.handleRedirect();
            }
        }, this.waitTime);        
    }

    adjustSize(){
        var modals = document.getElementsByClassName("slds-modal__container");
        Array.prototype.filter.call(
            modals, (modals) => modals.style.width = '20%',
        );
    }

    handleRedirect(){
        window.open(this.redirectUrl, "_blank");
        this.handleClose();
    }

    handleCancel(){
        this.handleClose();
    }

    handleClose(){
        this.dispatchEvent(new CloseActionScreenEvent({ bubbles: true, composed: true }));
    }

    disconnectedCallback(){
        clearInterval(this.interval);
    }
}