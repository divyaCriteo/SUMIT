import { api, LightningElement } from 'lwc';

/**
 * CRT_UniversalDatatable
 * Universal datatable for Screen Flow, OmniScript, and parent LWC.
 */
export default class CrtUniversalDatatable extends LightningElement {


    _tableRows = [];
    _tableColumns = [];

    /** Row data. Primary property. */
    @api
    get tableRows() {
        return this._tableRows;
    }
    set tableRows(value) {
        this._tableRows = value ?? [];
    }

    /** Alias for tableRows. Use tableRows in new code. */
    @api
    get rows() {
        return this._tableRows;
    }
    set rows(value) {
        this._tableRows = value ?? [];
    }

    /** Column definitions. Primary property. */
    @api
    get tableColumns() {
        return this._tableColumns;
    }
    set tableColumns(value) {
        this._tableColumns = value ?? [];
    }

    /** Alias for tableColumns. */
    @api
    get columns() {
        return this._tableColumns;
    }
    set columns(value) {
        this._tableColumns = value ?? [];
    }

    /** Optional: pass whole object with rows/records/data and columns/columnDefs.*/
    @api sourceData;


    @api enablePagination = false;
    @api enableSearch = false;
    @api enableScrolling = false;
    @api enableHorizontalScroll = false;
    @api enableRowSelection = false;
    @api enableTextWrap = false;

    @api pageSize = 10;
    @api maxHeight = '400px';
    @api maxRowSelection = 1;
    @api keyField = 'Id';

    /** Minimum column width (px) so headers display fully. */
    @api defaultColumnWidth = 150;

    /** Optional title displayed above the table  */
    @api tableLabel = '';

    /** Output: selected rows as array.  */
    @api selectedRows = [];

    /** Output: selected rows as JSON string. Flow binds a Text variable to this. */
    @api selectedRowsJson = '';

    // Internal state (not exposed)
    _searchTerm = '';
    _currentPage = 1;
    //
    // Flow passes Text only. OmniScript/LWC can pass objects. We normalize both.
    //

    _normalizeToArray(value, context = '') {
        if (value == null || value === undefined) {
            return [];
        }
        if (Array.isArray(value)) {
            return value;
        }
        if (typeof value === 'string') {
            return this._parseJsonStringToArray(value, context);
        }
        return [value];
    }

    _parseJsonStringToArray(jsonString, context) {
        try {
            const parsed = JSON.parse(jsonString);
            if (Array.isArray(parsed)) {
                return parsed;
            }
            if (parsed != null) {
                return [parsed];
            }
            return [];
        } catch (e) {
            if (jsonString.trim().length > 0) {
                const msg = `[CRT_UniversalDatatable] Invalid JSON in ${context || 'input'}: ${e.message}`;
                console.warn(msg);
            }
            return [];
        }
    }

    _getRawRowsFromDataSource() {
        if (this.sourceData == null || typeof this.sourceData !== 'object') {
            return this.tableRows;
        }
        const ds = this.sourceData;
        return ds.rows ?? ds.records ?? ds.data ?? [];
    }

    _getRawRowsFromDataSourceString() {
        try {
            const obj = JSON.parse(this.sourceData);
            return obj.rows ?? obj.records ?? obj.data ?? [];
        } catch (e) {
            console.warn('[CRT_UniversalDatatable] Invalid JSON in sourceData:', e.message);
            return [];
        }
    }

    get parsedRows() {
        let raw;
        if (typeof this.sourceData === 'string') {
            raw = this._getRawRowsFromDataSourceString();
        } else {
            raw = this._getRawRowsFromDataSource();
        }
        return this._normalizeToArray(raw, 'rows');
    }

    /**
     * Strip HTML tags from a value so the table shows plain text
     * Safe for non-strings: returns value as-is.
     */
    _stripHtmlFromValue(value) {
        if (value == null || typeof value !== 'string') {
            return value;
        }
        let text = value;
        // Extract inner text from anchor tags first
        text = text.replace(/<a\s[^>]*>([\s\S]*?)<\/a>/gi, (_, inner) => (inner || '').trim());
        // Remove any remaining HTML tags
        text = text.replace(/<[^>]+>/g, '');
        // Decode common entities and trim
        text = text.replace(/&nbsp;/gi, ' ').replace(/&amp;/g, '&').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').trim();
        return text;
    }

    _normalizeRow(row) {
        if (row == null || typeof row !== 'object') return row;
        const out = {};
        for (const key of Object.keys(row)) {
            out[key] = this._stripHtmlFromValue(row[key]);
        }
        return out;
    }

    /** Parsed rows with HTML stripped from cell values so only plain text is displayed. */
    get normalizedParsedRows() {
        return this.parsedRows.map((row) => this._normalizeRow(row));
    }

    /**
     * Config for columns that should render as record links.
     */
    static LINK_COLUMN_CONFIG = {
        'Crt_Order_Number__c': {
            idField: 'Id',
            objectApiName: 'Order',
            urlKey: '_orderNumberUrl',
            labelKey: '_orderNumberLabel'
        },
        'Crt_Opportunity_Formula__c': {
            idField: 'OpportunityId',
            objectApiName: 'Opportunity',
            urlKey: '_opportunityUrl',
            labelKey: '_opportunityLabel'
        },
        'Crt_Subscription_Formula__c': {
            idField: 'Crt_Subscription__c',
            objectApiName: 'vlocity_cmt__Subscription__c',
            urlKey: '_subscriptionUrl',
            labelKey: '_subscriptionLabel'
        },
        'Crt_ManagedAgency_Formula__c': {
            idField: 'Crt_ManagedAgency__c',
            objectApiName: 'Account',
            urlKey: '_managedAgencyUrl',
            labelKey: '_managedAgencyLabel'
        },
        'Crt_ClientPlatformAccount_Formula__c': {
            idField: 'Crt_ClientPlatformAccount__c',
            objectApiName: 'Account',
            urlKey: '_clientPlatformAccountUrl',
            labelKey: '_clientPlatformAccountLabel'
        }
    };

    _getRecordUrl(objectApiName, recordId) {
        if (!recordId || !objectApiName) return null;
        const id = String(recordId).trim();
        if (!id) return null;
        return `/lightning/r/${objectApiName}/${id}/view`;
    }

    /** Normalized rows with URL and label fields added for link columns  */
    get rowsWithLinkColumns() {
        const config = CrtUniversalDatatable.LINK_COLUMN_CONFIG;
        return this.normalizedParsedRows.map((row) => {
            const out = { ...row };
            for (const [apiName, cfg] of Object.entries(config)) {
                const id = row[cfg.idField];
                const url = this._getRecordUrl(cfg.objectApiName, id);
                out[cfg.urlKey] = url || '';
                out[cfg.labelKey] = url ? (row[apiName] ?? '') : (row[apiName] ?? '');
            }
            return out;
        });
    }

    _getRawColumnsFromDataSource() {
        if (this.sourceData == null || typeof this.sourceData !== 'object') {
            return this.tableColumns;
        }
        const ds = this.sourceData;
        return ds.columns ?? ds.columnDefs ?? [];
    }

    _getRawColumnsFromDataSourceString() {
        try {
            const obj = JSON.parse(this.sourceData);
            return obj.columns ?? obj.columnDefs ?? [];
        } catch (e) {
            console.warn('[CRT_UniversalDatatable] Invalid JSON in sourceData:', e.message);
            return [];
        }
    }

    get parsedColumns() {
        let raw;
        if (typeof this.sourceData === 'string') {
            raw = this._getRawColumnsFromDataSourceString();
        } else {
            raw = this._getRawColumnsFromDataSource();
        }
        return this._normalizeToArray(raw, 'columns');
    }



    _rowMatchesSearch(row, term) {
        const values = Object.values(row);
        for (const val of values) {
            if (val == null) continue;
            const strVal = String(val).toLowerCase();
            if (strVal.includes(term)) {
                return true;
            }
        }
        return false;
    }

    get filteredRows() {
        const rows = this.rowsWithLinkColumns;
        if (!this.enableSearch) {
            return rows;
        }
        const term = (this._searchTerm || '').trim().toLowerCase();
        if (!term) {
            return rows;
        }
        return rows.filter((row) => this._rowMatchesSearch(row, term));
    }

    _getPageSize() {
        const parsed = parseInt(this.pageSize, 10);
        return Math.max(1, isNaN(parsed) ? 10 : parsed);
    }

    _getClampedCurrentPage(rows, size) {
        const totalPages = Math.max(1, Math.ceil(rows.length / size));
        const page = this._currentPage;
        if (page < 1) return 1;
        if (page > totalPages) return totalPages;
        return page;
    }

    get displayRows() {
        const rows = this.filteredRows;
        if (!this.enablePagination) {
            return rows;
        }
        const size = this._getPageSize();
        const page = this._getClampedCurrentPage(rows, size);
        const startIndex = (page - 1) * size;
        const endIndex = startIndex + size;
        return rows.slice(startIndex, endIndex);
    }

    get totalPages() {
        const rows = this.filteredRows;
        if (!this.enablePagination) {
            return 1;
        }
        const size = this._getPageSize();
        return Math.max(1, Math.ceil(rows.length / size));
    }

    get displayColumns() {
        const cols = this.parsedColumns;
        if (!cols || cols.length === 0) {
            return [];
        }
        const minWidth = Math.max(200, parseInt(this.defaultColumnWidth, 10) || 200);
        const linkConfig = CrtUniversalDatatable.LINK_COLUMN_CONFIG;

        return cols.map((col) => {
            const fieldName = col.fieldName ?? col.apiName;
            const label = col.label ?? col.customHeaderLabel ?? fieldName ?? '';
            const cfg = linkConfig[fieldName];
            const isLinkColumn = !!cfg;

            let type = col.type === 'customRichText' ? 'text' : (col.type || 'text');
            let colFieldName = fieldName;
            let typeAttributes = {};

            if (isLinkColumn) {
                type = 'url';
                colFieldName = cfg.urlKey;
                typeAttributes = {
                    label: { fieldName: cfg.labelKey },
                    target: '_blank'
                };
            }

            let initialWidth = col.initialWidth;
            if (initialWidth == null || initialWidth < minWidth) {
                initialWidth = minWidth;
            }

            const base = {
                ...col,
                fieldName: colFieldName,
                label,
                type,
                initialWidth
            };

            if (Object.keys(typeAttributes).length > 0) {
                base.typeAttributes = typeAttributes;
            }

            if (this.enableTextWrap && base.wrapText === undefined) {
                base.wrapText = true;
            }

            return base;
        });
    }


    get currentPage() {
        return this._currentPage;
    }

    get isFirstPage() {
        return this._currentPage <= 1;
    }

    get isLastPage() {
        return this._currentPage >= this.totalPages;
    }

    get showPaginationBar() {
        return this.enablePagination && this.totalPages > 1;
    }

    get hideCheckboxColumn() {
        return !this.enableRowSelection;
    }

    get maxRowSelectionValue() {
        if (!this.enableRowSelection) {
            return 1;
        }
        const parsed = parseInt(this.maxRowSelection, 10);
        return Math.max(1, isNaN(parsed) ? 1 : parsed);
    }

    get hasRecords() {
        const rows = this.filteredRows;
        return rows && rows.length > 0;
    }

    /** Number of rows currently displayed */
    get displayRowCount() {
        return (this.displayRows && this.displayRows.length) || 0;
    }

    /** Total number of rows */
    get totalRowCount() {
        return (this.filteredRows && this.filteredRows.length) || 0;
    }

    get containerClass() {
        return 'datatable-scroll-container';
    }

    get containerStyle() {
        const parts = [];
        if (this.enableScrolling) {
            const height = this.maxHeight || '400px';
            parts.push(`max-height: ${height}`);
            parts.push('overflow-y: auto');
        }
        const overflowX = this.enableHorizontalScroll ? 'auto' : 'hidden';
        parts.push(`overflow-x: ${overflowX}`);
        return parts.join('; ');
    }

    handleSearchChange(event) {
        this._searchTerm = event.target.value;
        this._currentPage = 1;
    }

    handleFirst() {
        if (!this.isFirstPage) {
            this._currentPage = 1;
        }
    }

    handlePrevious() {
        if (!this.isFirstPage) {
            this._currentPage--;
        }
    }

    handleNext() {
        if (!this.isLastPage) {
            this._currentPage++;
        }
    }

    handleLast() {
        if (!this.isLastPage) {
            this._currentPage = this.totalPages;
        }
    }

    handleRowSelection(event) {
        if (!this.enableRowSelection) {
            return;
        }
        const selected = event.detail.selectedRows || [];
        this.selectedRows = [...selected];
        this.selectedRowsJson = JSON.stringify(this.selectedRows);

        this.dispatchEvent(
            new CustomEvent('rowselection', {
                detail: { selectedRows: this.selectedRows },
                bubbles: true,
                composed: true
            })
        );
    }
}