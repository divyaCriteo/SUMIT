import { LightningElement, api, track } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';
import { getDataHandler } from "vlocity_cmt/utility";
import { NavigationMixin } from "lightning/navigation";
import { logError } from 'c/commonLoggingUtils';

// Constants
const POLLING_INTERVAL_MS = 2000;
const MAX_RETRY_ATTEMPTS = 30; // Maximum 60 seconds (30 * 2 seconds)
const DATA_RAPTOR_BUNDLE = 'crtDMEOpportunityLineAndSchedule';

export default class CrtDisplayRevenueSchedulesCmp extends NavigationMixin(OmniscriptBaseMixin(LightningElement)) {
    @api opportunityId;
    @api recordId;

    // Reactive properties
    @track opportunityLineDetails;
    @track errorMessage;
    
    // State properties
    showSpinner = true;
    showErrorMessage = false;
    isChange = false;
    
    // Private properties
    passRecordId;
    retryCount = 0;
    timeoutId;

    connectedCallback() {
        this.passRecordId = this.opportunityId || this.recordId;
        
        if (!this.passRecordId) {
            this.handleError('No Opportunity or Record ID provided');
            return;
        }

        if (this.showSpinner) {
            this.checkRevenueSchedulesCreated(this.passRecordId);
        }
    }

    disconnectedCallback() {
        // Clean up timeout on component destruction
        if (this.timeoutId) {
            clearTimeout(this.timeoutId);
        }
    }

    checkRevenueSchedulesCreated(oppId) {
        if (!oppId) {
            this.handleError('Invalid Opportunity ID');
            return;
        }

        // Prevent infinite loops with retry limit
        if (this.retryCount >= MAX_RETRY_ATTEMPTS) {
            this.handleError('Maximum retry attempts reached. Revenue schedules may still be processing.');
            return;
        }

        const dataSourceDef = JSON.stringify({
            type: "dataraptor",
            value: {
                bundleName: DATA_RAPTOR_BUNDLE,
                inputMap: { OpportunityId: oppId }
            }
        });
        console.log('value->', dataSourceDef);
        getDataHandler(dataSourceDef)
            .then(data => {
                this.processRevenueScheduleData(data, oppId);
            })
            .catch(error => {
                this.handleError('Failed to load revenue schedule details', error, oppId);
            });
    }

    processRevenueScheduleData(data, oppId) {
        try {
            const parsedData = JSON.parse(data);
            
            if (!parsedData || !Array.isArray(parsedData) || parsedData.length === 0) {
                this.scheduleRetry(oppId);
                return;
            }

            const jsonData = parsedData[0];
            
            // Handle null/undefined values safely
            const sumOfInstalments = jsonData?.SumOfInstalments ?? 0;
            const noOfRevenueSchedules = jsonData?.NoOfRevenueSchedules ?? 0;

            // Update CP ID if needed
            if (this.omniJsonData && !this.omniJsonData.cpid && jsonData?.CPId) {
                this.omniApplyCallResp({ "cpid": jsonData.CPId });
            }

            // Check if schedules are ready
            if (sumOfInstalments === noOfRevenueSchedules && sumOfInstalments > 0) {
                this.showSpinner = false;
                this.retryCount = 0; // Reset retry count on success
                this.opportunityLineDetails = this.transformOpportunityLineItems(jsonData.OpportunityLineItem);
            } else if (sumOfInstalments === 0 && noOfRevenueSchedules === 0) {
                // No revenue schedules found - check if we should retry or show error
                if (this.retryCount < 5) {
                    // Retry a few times in case schedules are still being created
                    this.scheduleRetry(oppId);
                } else {
                    // After several retries, show error message
                    this.handleError(
                       // 'No revenue schedules found. Please ensure that opportunity line items have installment counts configured and revenue schedules have been generated.'
                       'Revenue schedules are not applicable in this case, they require start and end dates for products or services and none have been configured for this opportunity.'
                    );
                }
            } else {
                // Mismatch - show error
                this.handleError(
                    `Data mismatch: Expected ${sumOfInstalments} schedules but found ${noOfRevenueSchedules}. Please verify that all revenue schedules have been created correctly.`
                );
            }
        } catch (error) {
            this.handleError('Failed to parse revenue schedule data', error, oppId);
        }
    }

    transformOpportunityLineItems(opportunityLineItems) {
        if (!opportunityLineItems || !Array.isArray(opportunityLineItems)) {
            return [];
        }

        return opportunityLineItems.map(lineItem => {
            const transformedItem = { ...lineItem };

            if (lineItem.LineItemSchedule && Array.isArray(lineItem.LineItemSchedule) && lineItem.LineItemSchedule.length > 0) {
                transformedItem.LineItemSchedule = lineItem.LineItemSchedule.map(schedule => {
                    return this.transformScheduleItem(schedule);
                });
            }

            transformedItem.rowSpan = transformedItem.LineItemSchedule?.length || 0;
            
            if (transformedItem.LineItemSchedule && transformedItem.LineItemSchedule.length > 0) {
                transformedItem.LineItemSchedule[0].isFirstRow = true;
            }

            return transformedItem;
        });
    }

    transformScheduleItem(schedule) {
        const transformedSchedule = { ...schedule };

        try {
            if (schedule.ScheduleDate) {
                const dateParts = schedule.ScheduleDate.split('-');
                if (dateParts.length === 3) {
                    const scheduleDate = new Date(
                        parseInt(dateParts[0], 10),
                        parseInt(dateParts[1], 10) - 1,
                        parseInt(dateParts[2], 10)
                    );
                    
                    if (!isNaN(scheduleDate.getTime())) {
                        transformedSchedule.quarter = 'Q' + Math.floor((scheduleDate.getMonth() + 3) / 3);
                        transformedSchedule.year = 'FY' + dateParts[0];
                    }
                }
            }
        } catch (error) {
            console.error('Error parsing schedule date:', error);
        }

        // Format revenue with proper null handling
        const revenue = parseFloat(schedule.Revenue);
        transformedSchedule.Revenue = isNaN(revenue) ? '0.00' : revenue.toFixed(2);

        return transformedSchedule;
    }

    scheduleRetry(oppId) {
        this.retryCount++;
        this.timeoutId = setTimeout(() => {
            this.checkRevenueSchedulesCreated(oppId);
        }, POLLING_INTERVAL_MS);
    }

    handleError(message, error = null, recordId = null) {
        this.showSpinner = false;
        this.showErrorMessage = true;
        this.errorMessage = message;

        if (error) {
            const errorDetails = {
                message: error.message || error,
                stack: error.stack,
                recordId: recordId || this.passRecordId
            };
            logError(
                `Failed to consume revenue schedule details: ${JSON.stringify(errorDetails)}`,
                'CrtDisplayRevenueSchedulesCmp',
                recordId || this.passRecordId
            );
        }
    }

    navigateToLineItem(event) {
        const recordId = event.currentTarget?.dataset?.id || event.target?.dataset?.id;
        
        if (recordId) {
            this[NavigationMixin.Navigate]({
                type: "standard__recordPage",
                attributes: {
                    objectApiName: "OpportunityLineItem",
                    actionName: "view",
                    recordId: recordId
                }
            });
        }
    }

    navigateToRetailer(event) {
        const recordId = event.currentTarget?.dataset?.id || event.target?.dataset?.id;
        
        if (recordId) {
            this[NavigationMixin.Navigate]({
                type: "standard__recordPage",
                attributes: {
                    objectApiName: "Account",
                    actionName: "view",
                    recordId: recordId
                }
            });
        }
    }

    handleChange(event) {
        const oppLineIndex = parseInt(event.target.dataset.opplineIndex, 10);
        const scheduleIndex = parseInt(event.target.dataset.scheduleIndex, 10);
        const fieldName = event.target.dataset.name;
        const newValue = event.detail.value;

        // Validate indices
        if (isNaN(oppLineIndex) || isNaN(scheduleIndex) || 
            !this.opportunityLineDetails || 
            !this.opportunityLineDetails[oppLineIndex] ||
            !this.opportunityLineDetails[oppLineIndex].LineItemSchedule ||
            !this.opportunityLineDetails[oppLineIndex].LineItemSchedule[scheduleIndex]) {
            return;
        }

        const currentValue = this.opportunityLineDetails[oppLineIndex].LineItemSchedule[scheduleIndex][fieldName];
        
        if (currentValue !== newValue) {
            const changedValue = newValue === '' ? 0 : parseFloat(newValue) || 0;
            
            // Update the schedule item
            this.opportunityLineDetails[oppLineIndex].LineItemSchedule[scheduleIndex].isModified = true;
            this.opportunityLineDetails[oppLineIndex].LineItemSchedule[scheduleIndex][fieldName] = changedValue;
            
            // Recalculate total budget
            const newBudget = this.opportunityLineDetails[oppLineIndex].LineItemSchedule.reduce((sum, schedule) => {
                return sum + (parseFloat(schedule.Revenue) || 0);
            }, 0);

            // Update line item
            this.opportunityLineDetails[oppLineIndex].TotalPrice = newBudget;
            this.opportunityLineDetails[oppLineIndex].isModified = true;
            this.opportunityLineDetails[oppLineIndex].cssClass = 'custom-blue-background';
            this.isChange = true;

            // Update OmniScript data
            this.omniUpdateDataJson(this.opportunityLineDetails);
        }
    }

    get isInfoMessage() {
        return this.errorMessage && 
               (this.errorMessage.includes("No revenue schedules found") || 
                this.errorMessage.includes("No revenue schedule created yet") ||
                this.errorMessage.includes("Revenue schedules are not applicable"));
    }

    get iconName() {
        return this.isInfoMessage ? 'utility:warning' : 'utility:error';
    }

    get iconVariant() {
        return this.isInfoMessage ? 'warning' : 'error';
    }

    get showHeader() {
        return this.isInfoMessage;
    }
}