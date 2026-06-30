import { api,wire, LightningElement, track } from 'lwc';
import query from '@salesforce/apex/Crt_GenericRelatedListController.query';
import {logError} from 'c/commonLoggingUtils'
/**
 * 
 * @author s.yenoussa@criteo.com
 * THIS COMPONENT SHOULD BE KEPT AS GENERIC AS POSSIBLE : No object specificities : REMEMBER IT CAN BE USED FOR ANY OBJECT just with configuration
 * 
 * Documentation on how to configure : https://criteo.atlassian.net/wiki/x/zQF_-Q
 * 
 */
export default class CrtGenericRelatedList extends LightningElement {
    @api
    recordId = null;

    @api
    matchUsing15DigitId = false;

    @api
    title = '';

    @api
    soqlQuery = '';

    @track
    columns;

    @track
    dataInGrid = [];
    
    @api
    iconName;

    @api
    makeNameColumnClickable = false;

    @api
    displayNewButton = false;

    @api
    creationScreenFlowApiName = '';

    @track
    sortColumn = '';
    
    @track
    sortDirection = '';

    @track
    errorMessage;

    @track
    showCreationScreenFlow;

    @track
    showEditionScreenFlow;

    editionRecordId;

    
    @api
    displayEditButton = false;

    @api
    editionScreenFlowApiName;
    

    editionColumn =
    {
        type: 'button',
        initialWidth: 110,
        resizable: false,
        typeAttributes: {
            label: 'Edit',
            name: 'editRecord',
            title: 'Click to edit record',
            class: 'slds-m-left_x-small',
            iconName: 'utility:edit',
            iconPosition: 'left'
        }
    }

    @wire
    (
        query,
        {
            SOQLquery: '$soqlQuery',
            recordId: '$recordId',
            makeNameColumnClickable: '$makeNameColumnClickable',
            sortColumn: '$sortColumn',
            sortDirection: '$sortDirection',
            matchUsing15DigitId:'$matchUsing15DigitId'
        }
    )
    wiredData({data, error}) {
        if (data) {
            this.manageDataForDatatable(data);
        } else if (error) {
            this.manageErrorOnDataTableDataRetrieve(error);
        }
    }

    async refreshDataGrid(){
        try{
            const data = await query(
                {
                    SOQLquery: this.soqlQuery,
                    recordId: this.recordId,
                    makeNameColumnClickable: this.makeNameColumnClickable,
                    sortColumn: this.sortColumn,
                    sortDirection: this.sortDirection,
                    matchUsing15DigitId: this.matchUsing15DigitId
                }
            );
            this.manageDataForDatatable(data);
        }catch(error){
            this.manageErrorOnDataTableDataRetrieve(error);
        }
    }

    manageDataForDatatable(data){
        this.error = undefined;
        this.errorMessage = undefined;
        console.log('DATA->'+ JSON.stringify(data));
        this.dataInGrid = data.listOfRows;
        this.columns = data.columns;
        // If there is an edit button, add the column
        if(this.displayEditButton){
            this.columns = [this.editionColumn].concat(this.columns);
        }
    }

    manageErrorOnDataTableDataRetrieve(error){
        let errormessage = 'Error happened in related list with SOQL query ' +  this.soqlQuery + ' and this record ID ' + this.soqlQuery + ' check error : ' + JSON.stringify(error);
        logError(errormessage,'CrtGenericRelatedList','');
        console.log('ERROR->'+ JSON.stringify(error));
        this.dataInGrid = undefined;
        this.errorMessage = JSON.stringify(error);
    }

    handleSort(event) {
        const { fieldName: sortedBy, sortDirection } = event.detail;
        this.sortColumn = sortedBy;
        this.sortDirection = sortDirection;
    }

    handleClickOnNewButton(){
        if(this.creationScreenFlowApiName == undefined){
            window.alert('Please, give a value to the Creation Screen Flow API Name');
            return;
        }
        console.log('Clicked on new button');
        this.showCreationScreenFlow = true;
    }

    onCloseCreationFlow(){
        this.showCreationScreenFlow = false;
    }

    onFinishCreationFlow(){
        this.showCreationScreenFlow = false;
        this.refreshDataGrid();
        
    }

    onCloseEditionFlow(){
        this.showEditionScreenFlow = false;
    }

    onFinishEditionFlow(){
        this.showEditionScreenFlow = false;
        this.refreshDataGrid();
        
    }

    get displayGrid(){
        return this.dataInGrid != null && this.dataInGrid != undefined && this.dataInGrid.length > 0;
    }

    get displayEmpty(){
        return (this.dataInGrid === null || this.dataInGrid === undefined) && (this.errorMessage === null || this.errorMessage === undefined);
    }

    get displayError(){
        let thereIsErrorMessage = this.errorMessage != null && this.errorMessage != undefined && this.errorMessage != '';
        let noGridData = this.dataInGrid == null || this.dataInGrid == undefined;
        return thereIsErrorMessage && noGridData;
    }

    get creationScreenFlowInputVariables(){
        return [
            {
                name: 'crt_record_id',
                type: 'String',
                value: this.recordId
            },
            {
                name: 'crt_action',
                type: 'String',
                value: 'CREATION'
            }
        
        ];
    }

    get editionScreenFlowInputVariables(){
        return [
            {
                name: 'crt_record_id',
                type: 'String',
                value: this.editionRecordId
            },
            {
                name: 'crt_action',
                type: 'String',
                value: 'EDITION'
            }
        
        ];
    }



    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;

        if (actionName === 'editRecord') {
            console.log('Clicked row: ', row);
            this.editionRecordId = row.Id;
            this.showEditionScreenFlow = true;
        }
    }
}