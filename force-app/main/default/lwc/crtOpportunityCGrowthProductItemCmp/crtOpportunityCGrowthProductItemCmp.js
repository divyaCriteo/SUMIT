import { LightningElement, api, track } from 'lwc';

const MONTHLY_BUDGET_REQUIRED_MESSAGE = 'Please enter Monthly Budget.';
const MONTHS_REQUIRED_MESSAGE = 'Please enter number of Months.';

export default class CrtOpportunityCGrowthProductItemCmp extends LightningElement {
    @api product;
    @api productsOptions;
    @api oppDealClosedDate;

    @track errors = {}; // Field-specific error messages
    @track errorMessages = ''; // Consolidated row-level errors
    @track hasErrors = false;

    @api
    checkProductData() {
        return this.validate(); // Validate all fields
    }

    connectedCallback() {
        console.log('CGrowth Product Item Component Connected');
        
        // Calculate Expected End Date if we have launch date and months when loading existing data
        // Only calculate for CGrowth when AlwaysOn is false
        if (this.product && this.product.ExpectedLaunchDate && this.product.Months && parseInt(this.product.Months) > 0 && !this.product.AlwaysOn) {
            this.calculateExpectedEndDate();
        }
    }

    validate(fieldName = null, fieldValue = null) {
        let isValid = true;
        let errors = { ...this.errors };

        const mandatoryFields = ['ProductName', 'MonthlyBudget', 'ExpectedLaunchDate'];
        const conditionalFields = ['Months'];

        const rules = {
            ProductName: (value) => {
                if (value == null || value.length <= 0) {
                    return 'Please enter Product Name.';
                }
            },
            MonthlyBudget: (value) => {
                // Monthly Budget is always required
                if (value == null || value.length <= 0 || parseFloat(value) <= 0) {
                    return MONTHLY_BUDGET_REQUIRED_MESSAGE;
                }
            },
            ExpectedLaunchDate: (value) => {
                if (value == null || (value != null && value.length <= 0)) {
                    return 'Please provide an Expected Launch Date.';
                }

                if (value != null && value.length > 0 && this.oppDealClosedDate) {
                    let convertedExpectedLaunchDate = new Date(value);
                    let opportunityDealClosedDate = new Date(this.oppDealClosedDate);
                    let launchDateInTimestamp = convertedExpectedLaunchDate.getTime();
                    let opportunityDealClosedTimeStamp = opportunityDealClosedDate.getTime();

                    if (launchDateInTimestamp < opportunityDealClosedTimeStamp) {
                        return 'Expected Launch Date should be greater than Deal close date.';
                    }
                }
            },
            Months: (value) => {
                // Months is only required if Always On is false
                if (!this.product.AlwaysOn && (value == null || value.length <= 0 || parseInt(value) <= 0)) {
                    return MONTHS_REQUIRED_MESSAGE;
                }
            }
        };

        if (fieldName) {
            if (!mandatoryFields.includes(fieldName) && !conditionalFields.includes(fieldName)) {
                return true; // Non-validated field, no validation required
            }

            const error = rules[fieldName] ? rules[fieldName](fieldValue) : null;

            if (error) {
                errors[fieldName] = error;
                isValid = false;
            } else {
                delete errors[fieldName];
            }
        } else {
            // Validate mandatory fields
            mandatoryFields.forEach((key) => {
                const value = this.product[key];
                const error = rules[key](value);
                if (error) {
                    errors[key] = error;
                    isValid = false;
                } else {
                    delete errors[key];
                }
            });

            // Validate conditional fields
            if (!this.product.AlwaysOn) {
                conditionalFields.forEach((key) => {
                    const value = this.product[key];
                    const error = rules[key](value);
                    if (error) {
                        errors[key] = error;
                        isValid = false;
                    } else {
                        delete errors[key];
                    }
                });
            }
        }

        this.setErrors(errors);
        return isValid;
    }

    setErrors(errors) {
        this.errors = errors || {};
        this.errorMessages = Object.values(errors);
        this.hasErrors = Object.keys(errors).length > 0;
    }

    get productNameClass() {
        return this.errors.ProductName ? 'slds-has-error' : '';
    }

    get monthlyBudgetClass() {
        return this.errors.MonthlyBudget ? 'slds-has-error' : '';
    }

    get monthsClass() {
        return this.errors.Months ? 'slds-has-error' : '';
    }

    get expectedLaunchDateClass() {
        return this.errors.ExpectedLaunchDate ? 'slds-has-error' : '';
    }

    get expectedEndDateClass() {
        return this.errors.ExpectedEndDate ? 'slds-has-error' : '';
    }

    get showMonthsAndEndDate() {
        return !this.product.AlwaysOn;
    }
    // For #SF1-29998
    get isAlwaysOnCheckboxChecked() {  
        return this.product.AlwaysOn;
    }

    get totalBudget() {
        if (!this.product.AlwaysOn && this.product.MonthlyBudget && this.product.Months) {
            return parseFloat(this.product.MonthlyBudget) * parseInt(this.product.Months);
        }
        return this.product.AlwaysOn && this.product.MonthlyBudget ? parseFloat(this.product.MonthlyBudget) : 0;
    }

    validateField(fieldName, fieldValue) {
        return this.validate(fieldName, fieldValue); // Validate a single field
    }

    handleFieldChange(event) {
        try {
            const fieldName = event.target.name;
            let fieldValue = event.target.value;

            // Handle checkbox differently
            if (event.target.type === 'checkbox') {
                fieldValue = event.target.checked;
            }

            this.validateField(fieldName, fieldValue);

            // If Months or ExpectedLaunchDate changes, recalculate Expected End Date
            // Only for CGrowth when AlwaysOn is false
            if (['Months', 'ExpectedLaunchDate'].includes(fieldName)) {
                // After field value is updated in the parent, recalculate
                // Use a small delay to ensure parent has updated the value
                setTimeout(() => {
                    if (this.product.ExpectedLaunchDate && this.product.Months && parseInt(this.product.Months) > 0 && !this.product.AlwaysOn) {
                        this.calculateExpectedEndDate();
                    }
                }, 0);
            }

            // Dispatch a custom event to notify the parent about the change
            this.dispatchEvent(new CustomEvent('fieldchange', {
                detail: {
                    id: this.product.id,
                    fieldName: fieldName,
                    fieldValue: fieldValue
                }
            }));

            // After dispatching the field change, also dispatch TotalBudget update if Months, MonthlyBudget, or AlwaysOn changed
            // Use setTimeout to ensure parent has updated the product field first
            if (['MonthlyBudget', 'Months', 'AlwaysOn'].includes(fieldName)) {
                setTimeout(() => {
                    this.calculateAndDispatchTotalBudget();
                }, 0);
            }
        } catch (error) {
            console.log('error--->' + error);
        }
    }

    calculateExpectedEndDate() {
        // Only calculate for CGrowth when AlwaysOn is false
        if (this.product.ExpectedLaunchDate && this.product.Months && parseInt(this.product.Months) > 0 && !this.product.AlwaysOn) {
            let launchDate = new Date(this.product.ExpectedLaunchDate);
            let endDate = new Date(launchDate);
            endDate.setMonth(endDate.getMonth() + parseInt(this.product.Months));

            // Format date as YYYY-MM-DD
            const year = endDate.getFullYear();
            const month = String(endDate.getMonth() + 1).padStart(2, '0');
            const day = String(endDate.getDate()).padStart(2, '0');
            const calculatedEndDate = `${year}-${month}-${day}`;

            // Dispatch the calculated end date to parent, don't mutate @api product
            this.dispatchEvent(new CustomEvent('fieldchange', {
                detail: {
                    id: this.product.id,
                    fieldName: 'ExpectedEndDate',
                    fieldValue: calculatedEndDate
                }
            }));
        }
    }

    calculateAndDispatchTotalBudget() {
        setTimeout(() => {
            let totalBudget = 0;
            
            if (this.product.AlwaysOn && this.product.MonthlyBudget) {
                totalBudget = parseFloat(this.product.MonthlyBudget);
            } else if (!this.product.AlwaysOn && this.product.MonthlyBudget && this.product.Months) {
                totalBudget = parseFloat(this.product.MonthlyBudget) * parseInt(this.product.Months);
            }

            console.log(`Calculating TotalBudget: AlwaysOn=${this.product.AlwaysOn}, MonthlyBudget=${this.product.MonthlyBudget}, Months=${this.product.Months}, Result=${totalBudget}`);

            // Dispatch the calculated total budget to parent
            this.dispatchEvent(new CustomEvent('fieldchange', {
                detail: {
                    id: this.product.id,
                    fieldName: 'TotalBudget',
                    fieldValue: totalBudget
                }
            }));
        }, 0);
    }

    handleDelete(event) {
        // Notify parent component to delete this product
        this.dispatchEvent(new CustomEvent('delete', {
            detail: { id: this.product.id, LineId: event.target.accessKey }
        }));
    }
}