import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
export default class CRTMostLikelyQuarterlyPipeline extends NavigationMixin(LightningElement) {
    showflow = false;
    titleText = 'Flow Status';
    messageText = 'The flow has finished.';
    variant = 'success';
 
    handleClick() {
        this.showflow = !this.showflow;
    }
 
    handleClose() {
        this.showflow = false;
    }
    handleStatusChange(event) {
        if (event.detail.status?.toLowerCase() === 'finished') {
            this.showflow = false;
            this.showNotification('success', 'Your quarterly forecast has been saved.', 'success');
        }
    }
 
    showNotification(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(evt);
    }
}