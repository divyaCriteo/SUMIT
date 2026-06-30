import { LightningElement, wire, api,track } from "lwc";
import { CurrentPageReference } from "lightning/navigation";
import executeMove from '@salesforce/apex/Crt_MoveBillingContactController.executeMove';
import getBySubscription from "@salesforce/apex/Crt_SubscriptionCRController.getBySubscription";
import USER_ID from '@salesforce/user/Id';
import JOBFUNCTION_FIELD from '@salesforce/schema/User.Crt_Job_Function__c';
import { getRecord } from 'lightning/uiRecordApi';

const FIELDS = [JOBFUNCTION_FIELD];
const ALLOWEDJOBFUNCTIONS = ['CAA/VMD', 'Data Governance', 'System Administration', 'Advanced Business Admin'];

export default class CrtScrRelatedListViewAll extends LightningElement {
    @api subscriptionId;
    rows = [];
    errorMessage;
    isLoading = true;

    @track jobFunction;

    get columns() {
        const baseColumns = [
            {
                label: '',
                fieldName: 'rowNumber',
                type: 'row-number'
            },
            {
                label: "Name",
                fieldName: "contactUrl",
                type: "url",
                typeAttributes: {
                    label: { fieldName: "contactName" },
                    target: "_self"
                }
            },
            { label: "Status", fieldName: "contactStatus", type: "text" },
            {
                label: "Email",
                fieldName: "contactEmail",
                type: "email"
            },
            { label: "Email Status", fieldName: "contactEmailStatus", type: "text" },
            { label: "Type", fieldName: "contactType", type: "text" },
            { label: "Source", fieldName: "source", type: "text" },
            { label: "Integration Status", fieldName: "integrationStatus", type: "text" },
            {
                label: "Subscription Contact Relationship",
                fieldName: "scrUrl",
                type: "url",
                typeAttributes: {
                    label: { fieldName: "scrName" },
                    target: "_self"
                }
            }
        ];

        // Add Actions column only if user has access
         if (this.hasCreateAccess) {
            baseColumns.push({
                label: "Actions",
                fieldName: "actions",
                type: "button",
                headerType: 'button',
                headerAttributes: {
                    label: 'Add',
                    name: 'headerActionsAdd',
                    variant: 'neutral'
                },
                typeAttributes: {
                    label: 'Move',
                    name: 'move',
                    variant: 'neutral'
                }
            });
        }

        baseColumns.push({
            label: ' ',
            fieldName: 'delete',
            type: 'icon-button',
            typeAttributes: {
                iconName: 'utility:delete',
                title: 'Delete',
                name: 'delete',
                variant: 'bare'
            }
        });

        return baseColumns;
    }

    get columnsWithHeaderType() {
        return this.columns.map(col => ({
            ...col,
            isTextHeader: !col.headerType,
            isIconHeader: col.headerType === 'icon-button',
            isButtonHeader: col.headerType === 'button'
        }));
    }

    @wire(getRecord, { recordId: USER_ID, fields: FIELDS })
    wiredUser({ data, error }) {
        if (data) {
            this.jobFunction = data.fields.Crt_Job_Function__c?.value;
        } else if (error) {
            console.error('Error fetching user job function', error);
        }
    }

    get hasCreateAccess() {
        return this.jobFunction && ALLOWEDJOBFUNCTIONS.includes(this.jobFunction);
    }

    @wire(CurrentPageReference)
    wiredPageRef(pageRef) {
        const subId = pageRef?.state?.c__subscriptionId;
        if (subId && subId !== this.subscriptionId) {
            this.subscriptionId = subId;
        }
    }

    @wire(getBySubscription, { subscriptionId: "$subscriptionId", limitSize: 2000 })
    wiredScr({ data, error }) {
        this.isLoading = false;

        if (error) {
            this.rows = [];
            this.errorMessage = this.normalizeError(error);
            return;
        }

        this.errorMessage = null;
        this.rows = (data || []).map((r) => {
            const contact = r.Crt_Contact__r || {};
            return {
                Id: r.Id,
                contactUrl: r.Crt_Contact__c ? `/${r.Crt_Contact__c}` : null,
                contactName: contact.Name || "",
                contactEmail: contact.Email || "",
                contactStatus: contact.vlocity_cmt__Status__c || contact.Status__c || "",
                contactEmailStatus: contact.Crt_Email_Status__c || "",
                contactType: contact.CRT_Contact_Type__c || contact.Contact_Type__c || "",
                source: r.Crt_Source__c || "",
                integrationStatus: r.Crt_Integration_Status__c || "",
                scrUrl: r.Id ? `/${r.Id}` : null,
                scrName: r.Name || "",
                whoReceivesBill: r.Crt_Subscription__r?.Crt_Send_Bill_Option__c || ""
            };
        });
    }

    get countLabel() {
        const n = this.rows?.length || 0;
        return `${n} items`;
    }

    get cardTitle() {
        const n = this.rows?.length || 0;
        return `Subscription Contact Relationships (${n})`;
    }

    handleViewAll() {
        this[NavigationMixin.Navigate]({
            type: "standard__navItemPage",
            attributes: { apiName: "SCR_View_All" },
            state: { c__subscriptionId: this.recordId }
        });
    }

    normalizeError(err) {
        try {
            if (Array.isArray(err?.body)) return err.body.map((e) => e.message).join(", ");
            if (typeof err?.body?.message === "string") return err.body.message;
            return "Unknown error while loading SCR records.";
        } catch (e) {
            return "Unknown error while loading SCR records.";
        }
    }

    handleRowAction(event) {
        const actionName = event.detail.action;
        const recordId = event.detail.id;
        const row = event.detail.row;

       
        if (!row) {
            console.error('row is undefined', event.detail);
            return;
        }

        if (actionName === "delete") {
            this.refs?.removeModal?.open(recordId);
        }

        if (actionName === "move") {
            this.refs?.moveModal?.open(row);
        }
    }


    async handleDirectMove(event) {
        try {
            const { row, target } = event.detail;

            await executeMove({
                scrId: row.Id,
                target
            });

            this.refs?.moveModal?.close();
            //Refresh the subscription record page
            window.location.reload();
            //await this.loadData();
          
        } catch (error) {
            console.log('Apex message:', error?.body?.message);
              this.errorMessage = error?.body?.message;
        }
    }


    handleHeaderAction(event) {
        const headerActionName = event.detail.action;
        if (headerActionName === 'headerActionsAdd') {
            this.handleNew();
        }
    }

    handleNew() {
        const modal = this.refs?.newScrModal;
        if (!modal) {

            console.error('Modal ref not found');
            return;
        }
        modal.open();
    }
}