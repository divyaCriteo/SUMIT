import { LightningElement, track ,wire} from 'lwc';
import retrieveBatchList from '@salesforce/apex/Crt_BatchesMonitoringController.retrieveBatchList';
import retrieveBatchDetails from '@salesforce/apex/Crt_BatchesMonitoringController.retrieveBatchDetails';
import retrieveLogsOfARun from '@salesforce/apex/Crt_BatchesMonitoringController.retrieveLogsOfARun';
import relaunchScheduledBatch from '@salesforce/apex/Crt_BatchesMonitoringController.relaunchScheduledBatch';
import {logError} from 'c/commonLoggingUtils'





export default class CrtBatchesMonitoring extends LightningElement {
    // ---------------- DATA ----------------
    componentName = 'CrtBatchesMonitoring';
    @track batches = [];

    @track runs = [];

    @track logs = [];

    @track selectedBatch = {};
    
    selectedBatchId;

    selectedBatchIdAsAnArrayForTheDatatable = [];

    selectedRunId;

    selectedRunIdAsAnArrayForTheDatatable = [];

    justification;

    showJustification = false;

    // used to force refresh via wire when a batch is relaunched
    notUsedInBackendVariable = 'unusedVariable';

    // ---------------- COLUMNS ----------------
    batchColumns = [
        {
            label: '',
            fieldName: 'iconPlaceholder',
            type: 'text',
            fixedWidth: 50,
            cellAttributes: {
                iconName: {
                    fieldName: 'statusIcon'
                },
                iconPosition: 'left',
                iconClass:{
                    fieldName: 'statusIconClass'
                },
                title:{
                    fieldName: 'statusIconTitle'
                }
            }
        },
        { label: 'Batch Class Name', fieldName: 'name',initialWidth: 230},
        { label: 'Latest known status', fieldName: 'latestsKnownStatus',initialWidth: 170},
        { label: 'Action to Take', fieldName: 'actionToTake', wrapText: true}

        
    ];

    runColumns = [
        {
            label: 'Date',
            fieldName: 'CreatedDate',
            type: 'date',
            typeAttributes: {
                year: 'numeric',
                month: 'short',
                day: '2-digit',
                hour: '2-digit',
                minute: '2-digit'
            }
        },
        { label: 'Status', fieldName: 'Crt_Job_status__c' },
        { label: 'Duration', fieldName: 'Crt_Job_duration__c' }
    ];

    
    logColumns = [
        {
            label: 'Date',
            fieldName: 'CreatedDate',
            type: 'date',
            initialWidth: 150,
            typeAttributes: {
                year: 'numeric',
                month: 'short',
                day: '2-digit',
                hour: '2-digit',
                minute: '2-digit'
            }
        },
        {
            label: 'LEVEL',
            initialWidth: 90,
            fieldName: 'Crt_Level__c'
        },
        {
            label: 'Stack',
            fieldName: 'Crt_StackTrace__c',
            wrapText: true
        }
    ];


    @wire(retrieveBatchList ,{notUsedInBackendVariable: '$notUsedInBackendVariable'})
    wireRetrieveBatchList({error, data}){
        if(error){
            logError('Error fetching wireRetrieveBatchList: ' + JSON.stringify(error) , this.componentName, null);
            return;
        }
        if(! data || data.length === 0){
            return;
        }
        console.log('Data: ' + JSON.stringify(data));
        this.batches = this.transformBatchDataForDisplay(data);
    }

    @wire(retrieveLogsOfARun , {backgroundTaskRunId: '$selectedRunId'})
    wireRetrieveLogsOfARun({error, data}){
        if(error){
            logError('Error fetching wireRetrieveLogsOfARun: ' + JSON.stringify(error) , this.componentName, null);
            return;
        }
        
        console.log('Data: ' + JSON.stringify(data));
        this.logs = data;
    }
    

    @wire(retrieveBatchDetails , {bakgroundJobTakId: '$selectedBatchId', notUsedInBackendVariable: '$notUsedInBackendVariable'})
    wireRetrieveBatchDetails({error, data}){
        if(error){
            logError('Error fetching wireRetrieveBatchDetails: ' + JSON.stringify(error) , this.componentName, null);
            return;
        }
        if(! data){
            return;
        }
        console.log('Data: ' + JSON.stringify(data));
        this.selectedBatch = data;
        this.runs = data?.latestsRuns || [];
        this.logs = [];
    }
    

    // ---------------- HANDLERS ----------------
    handleBatchSelect(event) {
        const selectedRows = event.detail.selectedRows;
        if (selectedRows.length > 0) {
            this.selectedBatchId = selectedRows[0].id;
            this.selectedBatchIdAsAnArrayForTheDatatable = [this.selectedBatchId];
        }
    }

    handleRunSelect(event) {
        const selectedRows = event.detail.selectedRows;
        if (selectedRows.length > 0) {
            this.selectedRunId = selectedRows[0].Id;
            this.selectedRunIdAsAnArrayForTheDatatable = [this.selectedRunId];
        }
    }

    handleRelaunch() {
        this.showJustification = true;
    }

    async confirmRelaunch(){
        if(! this.justification || (this.justification && this.justification.length < 10)){
            return;
        }
        this.showJustification = false;
        try{
             await relaunchScheduledBatch({
                backgroundTaskId: this.selectedBatch.id,
                justification: this.justification
            });
            // resetting the variable used in the wire to force refresh
            
            setTimeout(() => {
                this.notUsedInBackendVariable = 'unusedVariable' + new Date().getTime();
            }, 1000);

            
        }catch(error){
            logError('Error confirmRelaunch: ' + JSON.stringify(error) , this.componentName, null);
        }
       

    }

    transformBatchDataForDisplay(batch){
        let batchData = batch.map(row => {
            const status = row.latestsKnownStatus; // or any field you want

            let statusIcon = 'action:approval';
            let statusIconClass = 'slds-icon-text-success';
            let statusIconTitle = 'Finished';
            let actionToTake = ''

            let twoTimesNormalDuration = row.averageDuration ? row.averageDuration * 2 : null;
            let notNormalLongRunning = status === 'Running' && twoTimesNormalDuration &&  row.latestRunDuration > twoTimesNormalDuration;

            let statusIsError = status === 'Error';

            if(notNormalLongRunning || statusIsError){
                statusIcon = 'action:close';
            }
            // Actions to take
            if(statusIsError){
                actionToTake = 'Investigate the error by checking the logs of the latest runs. If the issue is resolved, consider relaunching the batch if necessary.';
            }
            if(notNormalLongRunning){
                actionToTake = 'The batch is running longer than expected. Average is ' + row.averageDuration + ' seconds, current run is ' + row.latestRunDuration + ' seconds. Monitor the progress and investigate if necessary.';
            }

            return {
                ...row,
                statusIcon,
                statusIconClass,
                statusIconTitle,
                iconPlaceholder: '', // keeps column text empty; icon still shows
                actionToTake
            };
        });
        return batchData;
    }

    
    handleJustificationChange(event) {
        this.justification = event.target.value;
    }

    handleCloseModal(){
        this.showJustification = false;
        this.justification = '';
    }

    handleRefresh(){
        // force refresh by changing the value of the variable used in the wire
        this.notUsedInBackendVariable = 'unusedVariable' + new Date().getTime();
    }
    


    get relaunchDisabled(){
        return this.selectedBatchId == null || this.selectedBatchId == undefined;
    }

    get refreshDisabled(){
        return ! this.batches || this.batches.length === 0;
    }
}