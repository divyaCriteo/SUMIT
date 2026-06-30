import { LightningElement, api, wire, track } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import { encodeDefaultFieldValues } from "lightning/pageReferenceUtils";
import executeMove from '@salesforce/apex/Crt_MoveBillingContactController.executeMove';
import getBySubscription from "@salesforce/apex/Crt_SubscriptionCRController.getBySubscription";
import USER_ID from '@salesforce/user/Id';
import JOBFUNCTION_FIELD from '@salesforce/schema/User.Crt_Job_Function__c';
import { getRecord } from 'lightning/uiRecordApi';
import SubsriptionContactAccess from '@salesforce/label/c.SubsriptionContactAccess';


const ALLOWEDJOBFUNCTIONS = SubsriptionContactAccess
    .split(';')
    .map(item => item.trim());
const FIELDS = [JOBFUNCTION_FIELD];


export default class CrtScrRelatedList extends NavigationMixin(LightningElement) {
    @api recordId;


    @api relationshipApiName = "Crt_Subscription_Contact_Relationships__r";
    @api pageSize = 50;
    @track allRows = [];

    @track rows = [];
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

    @wire(getBySubscription, { subscriptionId: "$recordId", limitSize: "$pageSize" })
    wiredScr({ data, error }) {
        this.isLoading = false;

        if (error) {
            this.rows = [];
            this.errorMessage = this.normalizeError(error);
            return;
        }

        this.errorMessage = null;
        const mapped = (data || []).map((r) => {
            const contactId = r.Crt_Contact__c;
            const contact = r.Crt_Contact__r || {};

            return {
                Id: r.Id,
                contactUrl: contactId ? `/${contactId}` : null,
                contactName: contact.Name || "",
                contactStatus: contact.vlocity_cmt__Status__c || "",
                contactEmailStatus: contact.Crt_Email_Status__c || "",
                contactType: contact.CRT_Contact_Type__c || "",
                contactEmail: contact.Email || "",
                source: r.Crt_Source__c || "",
                integrationStatus: r.Crt_Integration_Status__c || "",
                scrUrl: r.Id ? `/${r.Id}` : null,
                scrName: r.Name || ""
            };
        });
        this.allRows = mapped;

        this.rows = mapped.slice(0, 10);

    }

    get hasData() {
        return Array.isArray(this.rows) && this.rows.length > 0;
    }

    get countLabel() {
        if (!this.allRows.length) return "";
        const count = this.allRows.length > 10 ? "10+" : this.allRows.length;
        return `${count} items`;
    }

    get cardTitle() {
        const n = this.allRows.length || 0;
        const displayCount = n > 10 ? "10+" : n;
        return `Subscription Contact Relationships (${displayCount})`;
    }

    isOpen = false;

    openModal() {
        this.isOpen = true;
    }

    closeModal() {
        this.isOpen = false;
    }


    handleNew() {
        const modal = this.refs?.newScrModal;
        if (!modal) {

            console.error('Modal ref not found');
            return;
        }
        modal.open();
    }

    // here 1
    handleBinClick(event) {
        const scrId = event.currentTarget.dataset.scrId;
        if (!scrId) return;

        this.refs.removeModal.open(scrId);
    }

    handleViewAll() {
        this[NavigationMixin.Navigate]({
            type: "standard__navItemPage",
            attributes: { apiName: "SCR_View_All" },
            state: { c__subscriptionId: this.recordId }
        });
    }

    handleRowAction(event) {
        const actionName = event.detail.action;
        const recordId = event.detail.id;
        const row = event.detail.row;
        if (actionName === "delete") {
            this.refs.removeModal.open(recordId);
        }
        if (actionName === "move") {
            this.refs?.moveModal?.open(row);
        }
    }


    handleHeaderAction(event) {
        const headerActionName = event.detail.action;
        if (headerActionName === 'headerActionsAdd') {
            this.handleNew();
        }
    }

    normalizeError(err) {
        try {
            if (Array.isArray(err?.body)) {
                return err.body.map((e) => e.message).join(", ");
            }
            if (typeof err?.body?.message === "string") {
                return err.body.message;
            }
            return "Unknown error while loading SCR related list.";
        } catch (e) {
            return "Unknown error while loading SCR related list.";
        }
    }

    //SF1-27359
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
            // await this.loadData();
        } catch (error) {
            console.error('Apex message:', error?.body?.message);
            this.errorMessage = 'Error in Confirm move:' + error?.body?.message;
        }
    }

}