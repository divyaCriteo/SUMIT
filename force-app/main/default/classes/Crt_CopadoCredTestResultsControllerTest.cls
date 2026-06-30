@isTest
public class Crt_CopadoCredTestResultsControllerTest {

    private static final String COPADO_ORG_NAME = 'Test Org';
    private static final String FILE_TITLE = 'ApextTestResult';

    @testSetup
    static void setupTestData() {
        // Create test data for copado__Apex_Test_Result__c
        copado__Org__c copadoOrg = new copado__Org__c(Name = COPADO_ORG_NAME);
        insert copadoOrg;

        copado__Apex_Test_Result__c testResult = new copado__Apex_Test_Result__c(
            copado__Failures__c = 3,
            copado__Org__c = copadoOrg.Id
        );
        insert testResult;

        Attachment attach = new Attachment(
            Name = 'ApexTestResult',
            ParentId = testResult.Id,
            Body  = Blob.valueOf('{"failures":3,"classCoverageResults":{"TestClass":{"coverage":80}},"testClassResults":{"TestClass":{"methods":[{"name":"testMethod1","success":false,"message":"Test failed"}]}}}')
        );
        insert attach;
        
    }

    @isTest
    static void testFetchDataSuccess() {
        // Query test result data
        copado__Apex_Test_Result__c testResult = [
            SELECT Id, copado__Org__r.Name
            FROM copado__Apex_Test_Result__c
            LIMIT 1
        ];

        // Call the fetchData method
        Crt_CopadoCredTestResultsController.TestResultDTO result = Crt_CopadoCredTestResultsController.fetchData(
            testResult.Id,
            testResult.copado__Org__r.Name
        );

        // Verify the result
        System.assertEquals(3, result.failedTestsCount, 'Failed test count should be 3');
        System.assertEquals(1, result.classesFailingCoverageCount, 'There should be one class failing coverage');
        Assert.isNotNull(result.testDate, 'Test date should be populated');
        System.assertEquals(COPADO_ORG_NAME, result.credentialNameFromDataBase, 'Credential name should match');
        Assert.isNotNull(result.classesResults, 'Classes results should not be null');
    }

    @isTest
    static void testFetchDataNoTestResult() {
        // Call the fetchData method with non-existing data
        Crt_CopadoCredTestResultsController.TestResultDTO result = Crt_CopadoCredTestResultsController.fetchData(null, 'NonExistingOrgName');

        // Verify the result for error scenario
        System.assertNotEquals(null, result.error, 'An error message should be returned');
        System.assert(result.error.contains('No Crential found'), 'Error message should mention no credential found');
    }

    @isTest
    static void testFetchDataNoContentDocument() {
        String noDocumentOrgName = 'NoDocumentOrg';
        copado__Org__c orgWithoutFile = new copado__Org__c(Name = noDocumentOrgName);
        insert orgWithoutFile;
        // Create a test result without ContentDocumentLink
        copado__Apex_Test_Result__c testResultWithoutDoc = new copado__Apex_Test_Result__c(
            copado__Failures__c = 2,
            copado__Org__c = orgWithoutFile.Id
        );
        insert testResultWithoutDoc;

        // Call the fetchData method
        Crt_CopadoCredTestResultsController.TestResultDTO result = Crt_CopadoCredTestResultsController.fetchData(
            null,
            noDocumentOrgName
        );

        // Verify the result
        System.assertNotEquals(null, result.error, 'An error message should be returned');
        System.assert(result.error.contains('could not find the file properly'), 'Error message should mention missing content document Actual Error message [' + result.error + ']');
    }

    @isTest
    private static void hasAnExceptioInCustomMetadata(){
        Set<String> testClass = new Set<String>{'Crt_Account_BillingLeglEntity_ServTest'};
        String businessClass = 'Crt_Account_BillingLegalEntity_Service';
        Boolean hasExcept = Crt_CopadoCredTestResultsController.hasADedicatedTestClass(testClass , businessClass);
        Assert.isTrue(hasExcept , 'Crt_Account_BillingLegalEntity_Service has an exception declared in custom metadata type');
    }
}