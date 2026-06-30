import { LightningElement, api, wire, track } from "lwc";
import getApprovalWorkItems from "@salesforce/apex/Crt_CVApprovalWorkItemsController.getApprovalWorkItems";
import LABEL_APPROVALWORKITEMS from "@salesforce/label/c.crt_crtContractVersionApprovalWorkItems_ApprovalWorkItems";
import LABEL_APPROVE from "@salesforce/label/c.crt_crtContractVersionApprovalWorkItems_Approve";
import LABEL_REJECT from "@salesforce/label/c.crt_crtContractVersionApprovalWorkItems_Reject";
import LABEL_REASSIGN from "@salesforce/label/c.crt_crtContractVersionApprovalWorkItems_Reassign";
import LABEL_RECALL from "@salesforce/label/c.crt_crtContractVersionApprovalWorkItems_Recall";

export default class CrtContractVersionApprovalWorkItems extends LightningElement {
    @api recordId;

    @track rows = [];
    @track currentRow;
    @track approvalSubmissionId;
    @track wiLabels

    label = {
        LABEL_APPROVALWORKITEMS,
        LABEL_APPROVE,
        LABEL_REJECT,
        LABEL_REASSIGN,
        LABEL_RECALL
    }

    showModal = false;
    flowName;
    flowParams =[];
    modalTitle;
    wiredResult;
    columns = [];

  @wire(getApprovalWorkItems, { contractVersionId: "$recordId" })
    wiredData(result) {
        this.wiredResult = result;
        if (result.data) {
            this.rows = result.data.rows;
            this.approvalSubmissionId = result.data.activeApprovalSubmissionId;
            this.currentRow = this.rows.find((r) => r.isCurrent);
            this.wiLabels = result.data.labels;
            this.columns =[
                {
                    label: this.wiLabels.objectLabel,
                    fieldName: "workItemUrl",
                    type: "url",
                    typeAttributes: { label: { fieldName: "workItemName" }, target: "_blank" }
                },
                { 
                    label: this.wiLabels.approvalCondition, 
                    fieldName: "approvalConditionName" 
                },
                {
                    label: this.wiLabels.reviewedDate,
                    fieldName: 'reviewedDate',
                    type: 'date'
                },
                {
                    label: "Reviewed by", //Changed the Label as part of Bug SF1-27244
                    fieldName: 'reviewedByName'
                },
                {
                    label: this.wiLabels.status,
                    fieldName: 'status'
                },
                {
                    label: "Assigned To", //Changed the Label as part of Bug SF1-27244
                    fieldName: 'assignedToName'
                },
                {
                    label: this.wiLabels.comments,
                    fieldName: 'comments'
                }
            ];
        }
    }

    get canReview() {
        return this.currentRow && this.currentRow.canReview;
    }
    get canReassign() {
        return this.currentRow && this.currentRow.canReassign;
    }
    get canRecall() {
        if (this.currentRow) return this.currentRow.canRecall;
        return this.approvalSubmissionId != null;
    }

    handleApprove() {
        this.openFlow(
            "CRT_SCR_Approval_ReviewWorkItem",
            [
                {
                    name: "workItemId",
                    type: "String",
                    value: this.currentRow.workItemId
                },
                { name: "decision", type: "String", value: this.label.LABEL_APPROVE }
            ],
            this.label.LABEL_APPROVE
        );
    }

    handleReject() {
        this.openFlow(
            "CRT_SCR_Approval_ReviewWorkItem",
            [
                {
                    name: "workItemId",
                    type: "String",
                    value: this.currentRow.workItemId
                },
                { name: "decision", type: "String", value: this.label.LABEL_REJECT }
            ],
            this.label.LABEL_REJECT
        );
    }

  handleReassign() {
        this.openFlow(
            "CRT_SCR_Approval_ReassignWorkItem",
            [
                {
                    name: "workItemId",
                    type: "String",
                    value: this.currentRow.workItemId
                },
                {
                    name: "approvalSubmissionId",
                    type: "String",
                    value: this.approvalSubmissionId
                }
            ],
            this.label.LABEL_REASSIGN
        );
    }
    
    handleRecall() {
        this.openFlow(
            "CRT_SCR_Approval_Recall",
            [
                {
                    name: "approvalSubmissionId",
                    type: "String",
                    value: this.approvalSubmissionId
                }
            ],
            this.label.LABEL_RECALL
        );
    }

    openFlow(flow, params, title) {
        this.flowName = flow;
        this.flowParams = params;
        this.modalTitle = title;
        this.showModal = true;
    }

    closeModal() {
        this.showModal = false;
    }

    handleFlowStatus(event) {
        if (
            event.detail.status === "FINISHED" ||
            event.detail.status === "FINISHED_SCREEN"
        ) {
            this.showModal = false;
            // eslint-disable-next-line @lwc/lwc/no-async-operation
            setTimeout(() => {
                window.location.reload();
            }, 500);
        }
    }

    get hasRows() {
        return this.rows && this.rows.length > 0;
    }
}