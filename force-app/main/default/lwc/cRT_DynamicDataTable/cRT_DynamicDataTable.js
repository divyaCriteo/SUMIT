import { LightningElement, api } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import crt_dynamicDataTableCSSResource from '@salesforce/resourceUrl/cRT_DynamicDataTableCSS';

/*
Sample JSON:
	[
		{ "fieldName": "Crt_ProductName__c", "label": "Products", "type": "link" },
		{ "fieldName": "Crt_Retailer__c", "label": "Retailer" },
		{ "fieldName": "CRT_Previous_Amount__c", "label": "Previous Amount", "currency": "parent.Crt_Platform_Currency__c" },
		{ "fieldName": "UnitPrice", "label": "Add/Decrease by", "currency": "parent.Crt_Platform_Currency__c" },
		{ "fieldName": "CRT_Order_Amount__c", "label": "Order Amount", "currency": "parent.Crt_Platform_Currency__c" },
		{ "fieldName": "ServiceDate", "label": "Expected Start Date", "type": "date" },
		{ "fieldName": "EndDate", "label": "Expected End Date", "type": "date" }
	]
*/

export default class DynamicDatatable extends LightningElement {
    @api records = [];
    @api parent;
    @api columnsJson;
    @api title;

    columns = [];
    data = [];

    connectedCallback() {
		console.log('Connected Callback, loading table: ', this.title);
		loadStyle(this, crt_dynamicDataTableCSSResource);
        if (this.columnsJson) {
            this.parseColumns();
        }
        if (this.records) {
            this.prepareData();
        }
    }

    parseColumns() {
        let parsed = typeof this.columnsJson === 'string'
            ? JSON.parse(this.columnsJson)
            : this.columnsJson;

        this.columns = parsed.map(col => {
            const fieldName = col.fieldName.replace('.', '_');

            let column = {
                label: col.label,
                fieldName: fieldName,
                type: col.currency ? 'currency' : (col.type || 'text'),
                wrapText: true,
				cellAttributes: {
            		class: 'tall-cell'
        		}
            };

            if (col.type === 'link') {
                column.type = 'url';
                column.fieldName = fieldName + '_url';

                column.typeAttributes = {
                    label: { fieldName: fieldName },
                    target: '_blank'
                };
            }

            if (col.currency) {
                column.type = 'currency';
                column.typeAttributes = {
                    ...(column.typeAttributes || {}),
                    currencyCode: { fieldName: col.currency.replace('.', '_') },
                    minimumFractionDigits: col.minimumFractionDigits || 2
                };
            }

            return column;
        });
    }

    prepareData() {
        const records = Array.isArray(this.records)
            ? this.records
            : JSON.parse(this.records);

        this.data = records.map(rec => {
            let flat = { Id: rec.Id };

            Object.keys(rec).forEach(key => {
                let value = rec[key];

                if (typeof value === 'string' && value.includes('<a')) {
                    const hrefMatch = value.match(/href="([^"]+)"/);
                    const textMatch = value.match(/>([^<]+)</);

                    if (hrefMatch && textMatch) {
                        flat[key] = textMatch[1];
                        flat[`${key}_url`] = hrefMatch[1];
                        return;
                    }
                }

                if (value && typeof value === 'object') {
                    Object.keys(value).forEach(sub => {
                        flat[`${key}_${sub}`] = value[sub];
                    });
                } else {
					flat[key] = value;
                }
            });

            if (this.parent) {
                Object.keys(this.parent).forEach(key => {
                    flat[`parent_${key}`] = this.parent[key];
                });
            }

            const linkFields = this.columns
                .filter(c => c.type === 'url')
                .map(c => c.fieldName.replace('_url', ''));

            linkFields.forEach(field => {
                if (!flat[`${field}_url`]) {
                    flat[`${field}_url`] = '/' + rec.Id;
                }
            });

            return flat;
        });
    }
}