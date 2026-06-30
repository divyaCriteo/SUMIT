import { LightningElement, api } from 'lwc';

export default class crtCustomDatatable extends LightningElement {

    @api columns = [];
    @api data = [];

    /** 
     * Przetwarza dane, dodając flagi typu komórki: isUrl, isAction, isText
     */
    get processedData() {
        if (!this.data || !this.columns) return [];

        return this.data.map((row, index) => {
            return {
                Id: row.Id,

                cells: this.columns.map(col => {
                    if (col.type === 'row-number') {
                        const labelField = col.typeAttributes?.label?.fieldName;
                        return {
                            rowNumber: index + 1,
                            fieldName: col.fieldName,
                            type: 'number',
                            href: row[col.fieldName],
                            label: labelField ? row[labelField] : row[col.fieldName],
                            target: col.typeAttributes?.target || '_self',
                            isUrl: false,
                            isAction: false,
                            isText: false,
                            isIcon: false,
                            isRowNumber: true
                        };
                    }

                    // URL TYPE
                    if (col.type === 'url') {
                        const labelField = col.typeAttributes?.label?.fieldName;
                        return {
                            fieldName: col.fieldName,
                            type: 'url',
                            href: row[col.fieldName],
                            label: labelField ? row[labelField] : row[col.fieldName],
                            target: col.typeAttributes?.target || '_self',
                            isUrl: true,
                            isAction: false,
                            isText: false,
                            isIcon: false,
                        };
                    }

                    if (col.type === 'button') {
                        return {
                            key: row.Id + '-' + col.fieldName,
                            value: row[col.fieldName],
                            isText: col.type === 'text' || !col.type,
                            isButton: col.type === 'button',
                            isIconButton: col.type === 'icon-button',
                            label: col.typeAttributes?.label,
                            variant: col.typeAttributes?.variant || 'neutral',
                            name: col.typeAttributes?.name
                        };
                    }

                    if (col.type === 'icon-button') {
                        return {
                            key: row.Id + '-' + col.fieldName,
                            value: row[col.fieldName],
                            isText: col.type === 'text' || !col.type,
                            isButton: col.type === 'button',
                            isIconButton: col.type === 'icon-button',
                            iconName: col.typeAttributes?.iconName,
                            title: col.typeAttributes?.title,
                            variant: col.typeAttributes?.variant || 'border-filled',
                            name: col.typeAttributes?.name
                        };
                    }


                    // DEFAULT TEXT
                    return {
                        fieldName: col.fieldName,
                        type: 'text',
                        value: row[col.fieldName],
                        isUrl: false,
                        isAction: false,
                        isText: true,
                        isIcon: false
                    };
                })
            };
        });
    }

    get isIconHeader() {
        return (col) => col.headerType === 'icon-button';
    }

    get isButtonHeader() {
        return (col) => col.headerType === 'button';
    }


    /**
     * here1
     */
    handleAction(event) {
        const recordId = event.currentTarget.dataset.id;
        const actionName = event.currentTarget.dataset.action;
        const row = this.data.find(r => r.Id === recordId);
        this.dispatchEvent(
            new CustomEvent('rowaction', {
                detail: {
                    action: actionName,
                    id: recordId,
                    row: row
                }
            })
        );
    }

    //    handleAction(event) {
    //     const recordId = event.currentTarget.dataset.id;
    //     const actionName = event.currentTarget.dataset.action;

    //     const row = this.data.find(r => r.Id === recordId);
    //     console.log(row);
    //     console.log(actionName);
    //     console.log(recordId);
    //     this.dispatchEvent(
    //         new CustomEvent('rowaction', {
    //             detail: {
    //                 action: actionName,
    //                 id: recordId
    //             }
    //         })
    //     );
    // }
    //
    handleHeaderAction(event) {
        const actionName = event.currentTarget.name;
        console.log(actionName);
        this.dispatchEvent(
            new CustomEvent('headeraction', {
                detail: { action: actionName }
            })
        );
    }
}