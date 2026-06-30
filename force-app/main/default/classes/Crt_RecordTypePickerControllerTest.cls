/**
 * @description       : Test Class for Crt_RecordTypePickerController
**/
@IsTest
private class Crt_RecordTypePickerControllerTest {
    final static String OBJECT_NAME = 'Account'; // Object API Name user should have access to
    final static String RECORDTYPE_DEVNAME = 'Crt_RT_Account_Business_Account'; // RecordType DeveloperName user should have access to
    final static String USER_ALIAS = 'rtTest';

    @TestSetup
    static void makeData(){
        final String BASE_PROFILE_NAME = 'Standard User'; // base profile name to assign test user

        Profile baseProfile = [
            SELECT Id
            FROM Profile
            WHERE Name = :BASE_PROFILE_NAME
            LIMIT 1
        ];

        User testUser = New User(
            Username = String.valueOf(DateTime.now().getTime()) + '@recordtypetesting.com',
            Email = 'test@test.invalid',
            LastName = 'Test',
            EmailEncodingKey='UTF-8',
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US',
            TimeZoneSidKey='America/New_York',
            ProfileId = baseProfile.Id,
            alias = Crt_RecordTypePickerControllerTest.USER_ALIAS
        );
        insert testUser;
        // Query the Permission Set License
		PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = testUser.Id);
        // Assign permission sets to the test user
        List<PermissionSet> permSets = [
			SELECT Id
			FROM PermissionSet
			WHERE Name IN ('CRT_PS_Object_Account_Business_Account_Create', 'CRT_PS_Apex_Class_Access')
			];
        
        List<PermissionSetAssignment> permSetAssignments = new List<PermissionSetAssignment>();
        for (PermissionSet permSet : permSets) {
            permSetAssignments.add(new PermissionSetAssignment(
                AssigneeId = testUser.Id,
                PermissionSetId = permSet.Id
            ));
        }
      
        insert permSetAssignments;
    }

    @IsTest
    static void getRecordTypes_shouldReturnUserAvailableRecordTypes(){

        User testUser = [
            SELECT Id
            FROM User
            WHERE Alias = :Crt_RecordTypePickerControllerTest.USER_ALIAS
            LIMIT 1
        ];

        List<RecordType> recordTypes = new List<RecordType>();

        System.runAs(testUser){
            Test.startTest();
            recordTypes = Crt_RecordTypePickerController.getRecordTypes(Crt_RecordTypePickerControllerTest.OBJECT_NAME);
            Test.stopTest();
        }

        System.assertEquals(
            Crt_RecordTypePickerControllerTest.RECORDTYPE_DEVNAME,
            recordTypes[0].DeveloperName,
            'Retrieved RecordType DeveloperName does not match expected RecordType'
        );
    }

    @IsTest 
    static void invokeGetRecordTypes_invokeShouldHaveSameResultsAsGetRecordTypes() {

        Crt_RecordTypePickerController.Request request = New Crt_RecordTypePickerController.Request();
        request.objectApiName = Crt_RecordTypePickerControllerTest.OBJECT_NAME;

        List<Crt_RecordTypePickerController.Result> results = 
            Crt_RecordTypePickerController.invokeGetRecordTypes(
                New List<Crt_RecordTypePickerController.Request>{ request }
            );

        List<RecordType> recordTypesFromAuraEnabled = 
            Crt_RecordTypePickerController.getRecordTypes(Crt_RecordTypePickerControllerTest.OBJECT_NAME);
        
        System.assertEquals(
            recordTypesFromAuraEnabled.size(),
            results[0].recordTypes.size(),
            'Results from Invocable do not match results from getRecordTypes'
        );
    }

    @IsTest 
    static void getObjectsWithRecordTypes_shouldReturnAccount(){
        List<EntityDefinition> entities = new List<EntityDefinition>();

        Test.startTest();
        entities = Crt_RecordTypePickerController.getObjectsWithRecordTypes();
        Test.stopTest();

        System.assertEquals(
            entities[0].QualifiedApiName,
            Crt_RecordTypePickerControllerTest.OBJECT_NAME,
            'getObjectsWithRecordTypes did not return the expected object'
        );
    }

}