import { LightningElement, api, wire } from "lwc";

import shouldDisplayComponent from "@salesforce/apex/CustomReassignController.shouldDisplayComponent";

const FLOW_API_NAME = "CRT_SCREEN_CustomButton_AssignActor";

export default class CustomReassignButton extends LightningElement {

    @api recordId;

    showModal = false;
    flowParams = [];
    flowKey = 0;

    isVisible = false;

    @wire(shouldDisplayComponent, {
        workItemId: "$recordId"
    })
    wiredVisibility({ data, error }) {

       if (data) {
           this.isVisible = true;
        } else {
            this.isVisible = false;
        }

        if (error) {
            console.error(error);
            this.isVisible = false;
        }
    }

    handleReassign() {

        this.flowParams = [
            {
                name: "recordId",
                type: "String",
                value: this.recordId
            }
        ];

        this.flowKey += 1;
        this.showModal = true;
    }

    closeModal() {

        this.showModal = false;
        this.flowParams = [];
    }

    handleFlowStatus(event) {

        if (
            event.detail.status === "FINISHED" ||
            event.detail.status === "FINISHED_SCREEN"
        ) {

            this.showModal = false;

            setTimeout(() => {
                window.location.reload();
            }, 500);
        }
    }

    get flowApiName() {
        return FLOW_API_NAME;
    }
}