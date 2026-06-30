import { LightningElement,api } from 'lwc';

export default class CrtActionCell extends LightningElement {

    @api typeAttributes;

    handleMove(event) {
        event.stopPropagation();

        this.dispatchEvent(
            new CustomEvent('rowaction', {
                bubbles: true,
                composed: true,
                detail: {
                    action: 'move',
                    id: this.typeAttributes.recordId
                }
            })
        );
    }

    handleDelete(event) {
        event.stopPropagation();

        this.dispatchEvent(
            new CustomEvent('rowaction', {
                bubbles: true,
                composed: true,
                detail: {
                    action: 'delete',
                    id: this.typeAttributes.recordId
                }
            })
        );
    }
}