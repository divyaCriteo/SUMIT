import { LightningElement, api, track } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';
//import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import LightningToast from 'lightning/toast';
import generatePreviousOrderAmount from '@salesforce/apex/Crt_OrderLookup_LWCCtrl.getProductAggregationsByReference';

export default class CrtDisplayProductsOnOrderCreate extends OmniscriptBaseMixin(LightningElement) {
    @api contractVersionId;
    @api opportunityId;
    @api managedByContractVersion;
    @api managedByContract;
    @api orderStartDate;
    @api source;
    @api orderEndDate;
    @api orderOppEndDate;
    @api orderFinalEndDate;
    @api platform;

    @track TableOppLines = [];
    @api extractOppLines = [];
    extractOppLinesTemp = [];

    @api extractOrderLines = [];
    extractOrderLinesTemp = [];

    compOrdersProductAmts = [];

    // Reactive API properties
    @api oId;       // omnidata Order Id (optional)
    @api techRef;   // omnidata Tech Reference (optional)
    extractOrderLinesTempRec = [];
    // Payload for OmniScript
    outputJSON = {
        oppLineItems: [],
        SaveAndCloseClickedFirstStep: false
    };

    //replacePreviousOrder is input of this LWC from CampaignConfiguration v57
    _replacePreviousOrder;
    @api get replacePreviousOrder(){ return this._replacePreviousOrder;}
    set replacePreviousOrder(value){
        this.handleReplaceOrderValueChange(value);
    }
    get isCGrowth() {
    let platform = this.omniJsonData?.STP_CampaignConfiguration?.SLT_Platform ?  this.omniJsonData?.STP_CampaignConfiguration?.SLT_Platform : this.platform;
    if (typeof platform === 'object') {
        platform = platform?.value;
    }
    return platform === 'CGrowth';
}
    
    // Returns the first value that is not undefined/null/empty string
      getNonNullField(...vals) {
        for (const v of vals) {
          if (v !== undefined && v !== null && !(typeof v === 'string' && v.trim() === '')) {
            return v;
              }
        }
        return null;
      }

    // ---------- Lifecycle ----------
    async connectedCallback() {
        try {
            const hasOrderContext = !!this.oId && !!this.techRef;
            this.orderFinalEndDate = this.getNonNullField(this.orderEndDate, this.orderOppEndDate);

            if (hasOrderContext) {
                // Attempt to load previous order aggregations
                try {
                    const result = await generatePreviousOrderAmount({
                        orderId: this.oId,
                        TechReference: this.techRef, 
                        replacePreviousOrder: ''
                    });
                    this.compOrdersProductAmts = Array.isArray(result) ? result : [];

                } catch (apexError) {
                    // Show toast but continue; we can still fetch & display lines
                    const msg = apexError?.body?.message || apexError?.message || 'Failed to fetch previous order amounts.';
                    this.showMessage('Warning', msg, 'warning');
                    this.compOrdersProductAmts = [];
                }
            }

            this.fetchOppLines();
        } catch (e) {
            const msg = e?.message || 'Unexpected error in connectedCallback.';
            this.showMessage('Error', msg, 'error');
        }
    }

    // ---------- Data preparation ----------
    fetchOppLines() {
        try {
            // Normalize arrays
            this.extractOppLinesTemp = this.normalizeToArray(this.extractOppLines);
            this.extractOrderLinesTemp = this.normalizeToArray(this.extractOrderLines);
            const isCreateOrder = this.source === 'CreateOrder';
            const isFastTrack = this.source === 'FastTrack';
            const isConfigureOrder = this.source === 'ConfigureOrder';
            const isChangeOrder = this.source === 'ChangeOrder';

            const newOrExisting = this.omniJsonData?.STP_OrderReference?.RD_OrderReferenceNewOrExisting;
            const isExisting = newOrExisting === 'Existing';

            // From Opportunity lines:
            // For source === 'CreateOrder', read from Opp only when NOT Existing
            // For source === 'FastTrack', always read Opp
            if ((isCreateOrder || isFastTrack) && !isExisting) {
                for (const oppLine of this.extractOppLinesTemp) {
                    const unitPrice = this.safeNumber(oppLine?.UnitPrice);
                    const localProduct = {
                        ...oppLine,
                        ManagedBy: this.managedByContractVersion,
                        CRT_Previous_Amount__c: '0.00', // keep as string if downstream expects string
                        CRT_Order_Amount__c: unitPrice // numeric value
                    };
                    this.TableOppLines = [...this.TableOppLines, localProduct];
                    this.outputJSON.oppLineItems = [...this.outputJSON.oppLineItems, localProduct];
                }
            }

            // From Order lines:
            // For ConfigureOrder, ChangeOrder, or CreateOrder with Existing
            if (isConfigureOrder || isChangeOrder || isExisting) {
                for (const orderLine of this.extractOrderLinesTemp) {
                    const unitPrice = this.safeNumber(orderLine?.UnitPrice);

                    // Try to match aggregation by product id (handle case variations)
                    /*const product2IdOrder = orderLine?.Product2Id || orderLine?.product2Id;
                    console.log('compOrdersProductAmts:'+JSON.stringify(this.compOrdersProductAmts));
                    const aggMatch = this.compOrdersProductAmts.find(
                        (i) => (i?.Product2Id || i?.product2Id) === product2IdOrder
                    );*/
                    
                    const aggMatch = this.compOrdersProductAmts.find( i => i?.compositeKey === orderLine.compositeKeyDR );

                    const previousAmount = this.safeNumber(aggMatch?.totalUnitPrice, 0);
                    const localProduct = {
                        ...orderLine,
                        ManagedBy: this.managedByContractVersion,
                        CRT_Previous_Amount__c: isConfigureOrder ? orderLine.CRT_Previous_Amount__c : previousAmount.toFixed(2), // store as string to match existing schema
                        CRT_Order_Amount__c: this.safeNumber(previousAmount + unitPrice),

                        Crt_Always_On__c: orderLine.Crt_Always_On__c || false,
                        Crt_Monthly_Budget__c: orderLine.Crt_Monthly_Budget__c || 0,
                        Crt_Months__c: orderLine.Crt_Months__c || 0,
                        Crt_Total_Budget__c: orderLine.Crt_Total_Budget__c || 0,


                    };

                    this.TableOppLines = [...this.TableOppLines, localProduct];
                    this.outputJSON.oppLineItems = [...this.outputJSON.oppLineItems, localProduct];
                }
            }

            // Push payload to OmniScript
            this.safeOmniApplyCallResp(this.outputJSON);
            // Optional: update totals immediately
            this.updateTotals();
        } catch (e) {
            const msg = e?.message || 'Failed to prepare line items.';
            this.showMessage('Error', msg, 'error');
        }
    }

    // ---------- UI Field handlers ----------
    handleChange(event) {
        try {
            const itemId = event?.target?.dataset?.id;
            const field = event?.target?.dataset?.field;
            const rawValue = event?.target?.value;

            if (!itemId || !field) return;

            this.TableOppLines = this.TableOppLines.map((oppLine) => {
                if (oppLine.Id !== itemId) return oppLine;

                const updated = { ...oppLine };

                switch (field) {
                    case 'UnitPrice': {
                        const newUnitPrice = this.safeNumber(rawValue);
                        const prev = this.safeNumber(updated.CRT_Previous_Amount__c);
                        updated.UnitPrice = newUnitPrice;
                        updated.CRT_Order_Amount__c = this.safeNumber(prev + newUnitPrice);
                        break;
                    }

                    case 'LaunchDate': {
                        const serviceDate = this.toDateOnly(rawValue);
                        const startDate = this.toDateOnly(this.orderStartDate);

                        if (!this.isValidDate(serviceDate) || (startDate && !this.isValidDate(startDate))) {
                            this.showMessage('Error', 'Invalid date value provided.', 'error');
                            return oppLine; // keep original
                        }
                        if (serviceDate < startDate) {
                            this.showMessage(
                                'Error',
                                `Expected Start Date must be on or after contract’s start date (${this.orderStartDate}).`,
                                'error'
                            );
                            return oppLine;
                        }
                        updated.ServiceDate = rawValue;
                         // Recalculate end date when start date changes
                        if (!updated.Crt_Always_On__c && updated.ServiceDate && updated.Crt_Months__c) {
                            updated.CRT_End_Date__c = this.calculateEndDate(
                                updated.ServiceDate,
                                updated.Crt_Months__c,
                                itemId
                            );
                        }
                        break;
                    }

                    case 'EndDate': {
                        const serviceEndDate = this.toDateOnly(rawValue);
                        const startDate = this.toDateOnly(this.orderStartDate);
                        const orderFinalEndDate = this.toDateOnly(this.orderFinalEndDate);

                        // Validate dates
                        if (!this.isValidDate(serviceEndDate) || (startDate && !this.isValidDate(startDate))) {
                            this.showMessage('Error', 'Invalid date value provided.', 'error');
                            return oppLine; // keep original
                        }

                        // Validate end date is not before start date
                        if (serviceEndDate < startDate) {
                            this.showMessage(
                                'Error',
                                `Expected End Date must be on or after order start date (${this.orderStartDate}).`,
                                'error'
                            );
                            return oppLine;
                        }

                        // Update the current row's end date
                        updated.CRT_End_Date__c = rawValue;

                        // Calculate maximum end date across all rows (using updated value for current row)
                         let maxEndDate = new Date(serviceEndDate);
                        for (const row of this.TableOppLines) {
                            // Use the updated value for the current row being edited
                            const rowEndDate = row.Id === itemId 
                                ? new Date(serviceEndDate) 
                                : this.toDateOnly(row.CRT_End_Date__c);
                            
                            if (this.isValidDate(rowEndDate) && rowEndDate > maxEndDate) {
                                maxEndDate = rowEndDate;
                            }
                        }

                        // Update output JSON and order final end date if max date is valid
                        if (this.isValidDate(maxEndDate)) {
                            const formattedMaxDate = this.formatDate(maxEndDate);
                            this.outputJSON.DT_OrderEndDate = formattedMaxDate;
                            this.outputJSON.Default_OrderEndDate = rawValue;
                            if(this.platform == 'CGrowth'){
                             this.outputJSON.DT_OrderEndDateCGrowth = (this.orderEndDate && formattedMaxDate > this.orderEndDate) ? formattedMaxDate :this.orderEndDate;
                            }
                            this.safeOmniApplyCallResp(this.outputJSON);
                        }
                        break;
                    }

                    case 'PreviousAmount': {
                        const newPrev = this.safeNumber(rawValue);
                        updated.CRT_Previous_Amount__c = newPrev.toFixed(2);
                        const unitPrice = this.safeNumber(updated.UnitPrice);
                        updated.CRT_Order_Amount__c = this.safeNumber(newPrev + unitPrice);
                        break;
                    }

                    case 'MonthlyBudget': {
                        updated.Crt_Monthly_Budget__c = this.safeNumber(rawValue);

                        if (!updated.Crt_Always_On__c) {
                            updated.Crt_Total_Budget__c =
                                this.safeNumber(updated.Crt_Monthly_Budget__c) *
                                this.safeNumber(updated.Crt_Months__c);
                        }
                        break;
                    }

                    case 'Months': {
                        updated.Crt_Months__c = this.safeNumber(rawValue);

                        if (!updated.Crt_Always_On__c) {
                                updated.Crt_Total_Budget__c = this.safeNumber(updated.Crt_Monthly_Budget__c) * this.safeNumber(updated.Crt_Months__c);
                                if (updated.ServiceDate && updated.Crt_Months__c) {
                                    updated.CRT_End_Date__c = this.calculateEndDate(updated.ServiceDate,updated.Crt_Months__c,itemId);
                                }
                        }
                        break;
                    }

               case 'Crt_Always_On__c':
                case 'AlwaysOn': {
                    const checked = event.target.checked;
                    updated.Crt_Always_On__c = checked;

                    if (checked) {
                        updated.Crt_Months__c = null;
                        updated.CRT_End_Date__c = null;
                        updated.Crt_Total_Budget__c = null;
                    } else {
                        updated.Crt_Total_Budget__c =
                            this.safeNumber(updated.Crt_Monthly_Budget__c) *
                            this.safeNumber(updated.Crt_Months__c);
                    }
                    break;
                }
                    default:
                        // no-op for unknown fields
                        break;
                }
                return updated;
            });
            // Update totals after change
            //console.log('FULL Data JSON of Omniscript On Change-->' + JSON.stringify(this.omniJsonData));
            this.updateTotals();
this.outputJSON.oppLineItems = this.TableOppLines.map(item => {
    if (item.Crt_Always_On__c) {
        return {
            ...item,
            Crt_Months__c: null,
            CRT_End_Date__c: null,
            Crt_Total_Budget__c: null
        };
    }
    return item;
});

this.safeOmniApplyCallResp(this.outputJSON);

        } catch (e) {
            const msg = e?.message || 'Failed to apply change.';
            this.showMessage('Error', msg, 'error');
        }
    }

    handleDataPass(event) {
        try {
            const itemId = event?.target?.dataset?.id;
            const field = event?.target?.dataset?.field;
            const rawValue = event?.target?.value;

            if (!itemId || !field) return;

            // Reflect changes into outputJSON.oppLineItems (kept for OmniScript downstream)
            this.outputJSON.oppLineItems = this.outputJSON.oppLineItems.map((data) => {
                if (data.Id !== itemId) return data;

                const updated = { ...data };

                switch (field) {
                    case 'UnitPrice': {
                        const newUnitPrice = this.safeNumber(rawValue);
                        const prev = this.safeNumber(updated.CRT_Previous_Amount__c);
                        updated.UnitPrice = newUnitPrice;
                        updated.CRT_Order_Amount__c = this.safeNumber(prev + newUnitPrice);
                        break;
                    }

                    case 'LaunchDate': {
                        updated.ServiceDate = rawValue;
                        break;
                    }

                    case 'EndDate': {
                        updated.CRT_End_Date__c = rawValue;
                        break;
                    }

                    case 'PreviousAmount': {
                        const newPrev = this.safeNumber(rawValue);
                        updated.CRT_Previous_Amount__c = newPrev.toFixed(2);
                        const unitPrice = this.safeNumber(updated.UnitPrice);
                        updated.CRT_Order_Amount__c = this.safeNumber(newPrev + unitPrice);
                        break;
                    }

  case 'MonthlyBudget': {
    updated.Crt_Monthly_Budget__c = this.safeNumber(rawValue);

    if (!updated.Crt_Always_On__c) {
        updated.Crt_Total_Budget__c =
            this.safeNumber(updated.Crt_Monthly_Budget__c) *
            this.safeNumber(updated.Crt_Months__c);
    }
    break;
}

case 'Months': {
    updated.Crt_Months__c = this.safeNumber(rawValue);

    if (!updated.Crt_Always_On__c) {
        updated.Crt_Total_Budget__c =
            this.safeNumber(updated.Crt_Monthly_Budget__c) *
            this.safeNumber(updated.Crt_Months__c);
    }
    break;
}

case 'AlwaysOn': {
    const checked = event.target.checked;
    updated.Crt_Always_On__c = checked;

    if (checked) {
        updated.Crt_Months__c = null;
        updated.CRT_End_Date__c = null;
        updated.Crt_Total_Budget__c = null;
    } else {
        updated.Crt_Total_Budget__c =
            this.safeNumber(updated.Crt_Monthly_Budget__c) *
            this.safeNumber(updated.Crt_Months__c);
    }
    break;
}


                    default:
                        break;
                }
                return updated;
            });
    this.outputJSON.oppLineItems = this.outputJSON.oppLineItems.map(item => {
        if (item.Crt_Always_On__c) {
            return {
                ...item,
                Crt_Months__c: null,
                CRT_End_Date__c: null,
                Crt_Total_Budget__c: null
            };
        }
        return item;
    });
    
            this.safeOmniApplyCallResp(this.outputJSON);
        } catch (e) {
            const msg = e?.message || 'Failed to pass data.';
            this.showMessage('Error', msg, 'error');
        }
    }

    // ---------- Helpers ----------
    normalizeToArray(input) {
        if (!input) return [];
        return Array.isArray(input) ? input : [input];
    }

    safeNumber(value, fallback = 0) {
        const n = Number(value);
        return Number.isFinite(n) ? n : fallback;
    }

    isValidDate(d) {
        return d instanceof Date && !Number.isNaN(d.getTime());
    }

  /*toDateOnly(dateStrOrDate) {
        const d = dateStrOrDate instanceof Date ? new Date(dateStrOrDate) : new Date(dateStrOrDate);
        if (!this.isValidDate(d)) return new Date('Invalid');
        d.setHours(0, 0, 0, 0);
        return d;
    }*/

    toDateOnly(dateStrOrDate) {

    if (!dateStrOrDate) {
        return null;
    }

    const d = new Date(dateStrOrDate);

    if (!this.isValidDate(d)) {
        return null;
    }

    // Return only date part without time issue
    return new Date(
        d.getFullYear(),
        d.getMonth(),
        d.getDate()
    );
}

    updateTotals() {
        try {
            // OTA: sum of UnitPrice (current entries)
            const prevOrderBalance = this.TableOppLines.reduce((sum, ol) => sum + this.safeNumber(ol.CRT_Previous_Amount__c), 0);
            const OTA = this.TableOppLines.reduce((sum, ol) => sum + this.safeNumber(ol.UnitPrice), 0);
            const currentCum = this.safeNumber(this.omniJsonData?.STP_CampaignConfiguration?.CRN_CurrentCumulativeAmount);
            

            const payload = {
                CRN_CurrentCumulativeAmount: Number(prevOrderBalance.toFixed(2)),
                CRNC_TotalEstimatedAmount: Number(OTA.toFixed(2)),
                //CRN_AdjustedAmount: Number((currentCum + OTA).toFixed(2))
                CRN_AdjustedAmount: Number((prevOrderBalance + OTA).toFixed(2))
            };

            this.safeOmniApplyCallResp(payload);
        } catch (e) {
            // Silent failure to avoid breaking UX; optionally log
            this.showMessage('Warning', 'Failed to recompute totals.', 'warning');
        }
    }

    safeOmniApplyCallResp(payload) {
        try {
            this.omniApplyCallResp(payload);
        } catch (e) {
            const msg = e?.message || 'Failed to apply OmniScript payload.';
            this.showMessage('Error', msg, 'error');
        }
    }

    
    showMessage(title, message, variant = 'info', mode = 'dismissible') {
      LightningToast.show(
        {
          label: title,
          message,
          variant,        // 'info' | 'success' | 'warning' | 'error'
          mode            // 'dismissible' | 'pester' | 'sticky'
        },
        this              // context is required
      );
    }

    handleReplaceOrderValueChange(value) {
        
        
        const replacePrevChangeConfigure = this._replacePreviousOrder !== undefined && value !== undefined && this._replacePreviousOrder != value && this.source === 'ConfigureOrder' ? true : false;
        const replacePrevChangeOther = this.source !== 'ConfigureOrder' ? true : false;
        if(replacePrevChangeConfigure || replacePrevChangeOther){
            this.handleOmniAction(value);
        }
        this._replacePreviousOrder = value;
        
    }


    async handleOmniAction(value){
        const hasOrderContext = !!this.oId && !!this.techRef;
        
        
        if(hasOrderContext){
            try {
                    
                    
                    //const subsequentOrderFinal = this.omniJsonData?.SubsequentOrderForConfigure !== null && this.omniJsonData?.SubsequentOrderForConfigure !== undefined ? this.omniJsonData?.SubsequentOrderForConfigure : this.oId;
const subsequentOrderFinal =
                        this.source === 'ConfigureOrder'
                            ? this.omniJsonData?.SubsequentOrderForConfigure ?? ''
                            : this.oId;
                    const result = await generatePreviousOrderAmount({
                        orderId: subsequentOrderFinal,
                        TechReference: this.techRef, 
                        replacePreviousOrder: value 
                    });
                    this.compOrdersProductAmts = Array.isArray(result) ? result : [];
                } catch (apexError) {
                    // Show toast but continue; we can still fetch & display lines
                    const msg = apexError?.body?.message || apexError?.message || 'Failed to fetch previous order amounts.';
                    this.showMessage('Warning', msg, 'warning');
                    this.compOrdersProductAmts = [];
                }

        }
        this.hanldleOnlyPreviousAmount();

    }

    hanldleOnlyPreviousAmount(){
        this.outputJSON.oppLineItems = [];
        this.TableOppLines = this.TableOppLines.map(orderLine => {
            const unitPrice = this.safeNumber(orderLine?.UnitPrice);

            /*const product2IdOrder = orderLine?.Product2Id || orderLine?.product2Id;
            const aggMatch = this.compOrdersProductAmts.find(
                i => (i?.Product2Id || i?.product2Id) === product2IdOrder
            );*/
            const aggMatch = this.compOrdersProductAmts.find(
                i => i?.compositeKey === orderLine.compositeKeyDR
            );

            const previousAmount = this.safeNumber(aggMatch?.totalUnitPrice, 0);

            return {
                ...orderLine,
                CRT_Previous_Amount__c: previousAmount.toFixed(2),
                CRT_Order_Amount__c: this.safeNumber(previousAmount + unitPrice)
            };
        });

        this.outputJSON.oppLineItems = [...this.TableOppLines];
        this.safeOmniApplyCallResp(this.outputJSON);
        this.updateTotals();    	
    }


    isAlwaysOn(item) {
    return item.Crt_Always_On__c;
}

formatDate(date) {
    return [
        date.getFullYear(),
        String(date.getMonth() + 1).padStart(2, '0'),
        String(date.getDate()).padStart(2, '0')
    ].join('-');
}

calculateEndDate(startDateStr, months, itemId) {

    const startDate = new Date(startDateStr);

    if (!this.isValidDate(startDate) || !months) {
        return null;
    }

    const startDay = startDate.getDate();

    const targetMonthDate = new Date(
        startDate.getFullYear(),
        startDate.getMonth() + Number(months),
        1
    );

    // Get last day of target month (handles leap year automatically)
    const lastDayOfMonth = new Date(
        targetMonthDate.getFullYear(),
        targetMonthDate.getMonth() + 1,
        0
    ).getDate();

    // If original day exceeds target month max day, clamp it
    const finalDay = Math.min(startDay, lastDayOfMonth);

    const endDate = new Date(
        targetMonthDate.getFullYear(),
        targetMonthDate.getMonth(),
        finalDay
    );

    const calculatedEndDate = this.formatDate(endDate);

    this.updateOrderEndDate(itemId, calculatedEndDate);

    return calculatedEndDate;
}

updateOrderEndDate(itemId, currentEndDate) {

    let maxEndDate =
        this.toDateOnly(currentEndDate);

    for (const row of this.TableOppLines) {

        const rowEndDate = row.Id === itemId
            ? this.toDateOnly(currentEndDate)
            : this.toDateOnly(row.CRT_End_Date__c);

        if (
            this.isValidDate(rowEndDate) &&
            rowEndDate > maxEndDate
        ) {
            maxEndDate = rowEndDate;
        }
    }

    if (this.isValidDate(maxEndDate)) {

        const finalMaxDate =
            this.formatDate(maxEndDate);

        this.outputJSON.DT_OrderEndDate =
            finalMaxDate;

        this.outputJSON.Default_OrderEndDate =
            finalMaxDate;

        if (this.platform === 'CGrowth') {
            this.outputJSON.DT_OrderEndDateCGrowth = (this.orderEndDate && finalMaxDate > this.orderEndDate) ? finalMaxDate :this.orderEndDate;
        }
        this.safeOmniApplyCallResp(
            this.outputJSON
        );
    }
}
}