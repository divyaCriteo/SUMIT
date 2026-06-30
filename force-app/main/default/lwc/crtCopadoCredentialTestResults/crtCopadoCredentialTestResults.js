import { api, wire, LightningElement, track } from 'lwc';
import fetchData from '@salesforce/apex/Crt_CopadoCredTestResultsController.fetchData';

export default class CrtCopadoCredentialTestResults extends LightningElement {
    @api
    credentialId='';

    @api
    credentialName='';

    @api
    componentStyle;

    @track
    apexTestsResultsTreeGridData = [];

    @track
    apexClassCoverageGridData = [];

    @track
    failedTestsCount;

    @track
    classesFailingCoverageCount;

    @track
    testDate;

    @track
    credentialNameFromDataBase;

    @track
    error;

    @track
    expectedCoverage;

    @track
    testClassesWithoutDedicatedTestClass;
    
    

    
    


    

    @wire(fetchData,{recordId: '$credentialId', credentialRecordName: '$credentialName'}) 
    wireData({error, data}){
        if(data){
            this.apexClassCoverageGridData = data.classesCoverageResults;
            this.failedTestsCount = data.failedTestsCount;
            this.classesFailingCoverageCount = data.classesFailingCoverageCount;
            this.testDate = data.testDate;
            this.credentialNameFromDataBase = data.credentialNameFromDataBase;
            this.error = data.error;
            this.expectedCoverage = data.expectedCoverage;
            this.testClassesWithoutDedicatedTestClass = data.testClassesWithoutDedicatedTestClass;
            
            // Transform unit tests results : change children key to _children
            this.apexTestsResultsTreeGridData = data?.classesResults?.map(
                obj => {
                    return {
                        allSuccess: obj.allSuccess,
                        className: obj.className,
                        _children: obj.children
                    }
                }
            );
        }
        if(error){
            this.error = JSON.stringify(error);
        }
        console.log('DATA-> ' + JSON.stringify(data));
    }


    get classesFailingTestNameCount(){
        if(this.testClassesWithoutDedicatedTestClass)
            return this.testClassesWithoutDedicatedTestClass.length;
        return 0;
    }

    get componentStyleClassToUse(){
        if(this.componentStyle == 'Base'){
            return 'slds-box slds-theme_default';
        }
        if(this.componentStyle == 'Shade'){
            return 'slds-box slds-theme_shade';
        }
        if(this.componentStyle == 'Texture'){
            return 'slds-box slds-theme_shade slds-theme_alert-texture';
        }
    }
    
    get classNaming(){
        let isFailing = this.testClassesWithoutDedicatedTestClass;
        isFailing = isFailing && this.testClassesWithoutDedicatedTestClass.length > 0;
        return isFailing ? 'divFailing' : 'divSuccess';
    }

    get coverageDivClass(){
        return this.classesFailingCoverageCount > 0 ? 'divFailing' : 'divSuccess';
    }

    get failingTestDivClass(){
        return this.failedTestsCount > 0 ? 'divFailing' : 'divSuccess';
    }


    apexClassCoverageGridColumns = [
        {
            type: 'text',
            fieldName: 'className',
            label: 'Class Name',
        },
        {
            type: 'text',
            fieldName: 'coverage',
            label: 'Class coverage',
        }
    ];
    classWithoutTestColumns = [
        {
            type: 'text',
            fieldName: 'className',
            label: 'Class Name',
        }
    ];
    apexTestsResultsTreeGridColumns = [
        {
            type: 'text',
            fieldName: 'className',
            label: 'Class Name',
        },
        {
            type: 'text',
            fieldName: 'methodName',
            label: 'Method Name',
        },
        {
            type: 'text',
            fieldName: 'message',
            label: 'Failure Detail',
            wrapText: true
        }
    ];

}