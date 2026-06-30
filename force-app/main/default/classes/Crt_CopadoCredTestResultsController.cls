public without sharing class Crt_CopadoCredTestResultsController {

    private static final Integer MINIMUM_CLASS_VOVERAGE = 85;

    private static final List<Crt_Apex_Class_without_Text_Excep__mdt> LIST_OF_CLASSES_WITH_EXCEPT = [SELECT Crt_Apex_Class_Name__c , Crt_Corresponding_Test_Apex_Class_Name__c FROM Crt_Apex_Class_without_Text_Excep__mdt];

    private static Map<String , String> EXCEPT_MAP;
    
    @AuraEnabled(cacheable = true)
    public static TestResultDTO fetchData(String recordId , String credentialRecordName){

        copado__Apex_Test_Result__c testResultForCredential;
        try {
            testResultForCredential = [
                SELECT
                    Id,
                    copado__Failures__c,
                    CreatedDate,
                    copado__Org__r.Name
                FROM
                    copado__Apex_Test_Result__c
                WHERE
                    copado__Org__r.Name = :credentialRecordName
                    OR
                    copado__Org__c = :recordId
                ORDER BY
                    CreatedDate DESC
                LIMIT 1
            ];

        } catch (Exception e) {
            TestResultDTO error = new TestResultDTO();
            error.error = 'No Crential found for this recordId: ' + recordId + ' OR credential name: ' + credentialRecordName + ' error detail: ' + e.getMessage();
            return error;
        }

        // Get file content
        String jsonContentAsAString;
        try{
            Attachment attachmentToGetJSONFile;
            attachmentToGetJSONFile = [
                SELECT
                    Id,
                    Body
                FROM
                    Attachment
                WHERE
                    ParentId = :testResultForCredential.Id
            ];

        Blob fileContentAsABlob = attachmentToGetJSONFile.Body;
        jsonContentAsAString = fileContentAsABlob.toString();
        }
        catch(Exception e){
            TestResultDTO error = new TestResultDTO();
            error.error = 'Could get the credential record but could not find the file properly ' + e.getMessage();
            return error;
        }
        

        
        Map<String, Object> jsonAsAMap = (Map<String, Object>) JSON.deserializeUntyped(jsonContentAsAString);
        TestResultDTO resultToReturn = mapFailedTestToDTO(jsonAsAMap);
        List<ApexClassCoverageRestultDTO> classesResults = mapCoverageFailedClassesToDTO(jsonAsAMap);
        List<TestLessClass> classesWithoutTest = classesWithoutDedicatedTestClass(jsonAsAMap);

        resultToReturn.testClassesWithoutDedicatedTestClass = classesWithoutTest;
        resultToReturn.classesCoverageResults = classesResults;
        resultToReturn.classesFailingCoverageCount = classesResults.size();
        resultToReturn.testDate = testResultForCredential.CreatedDate;
        resultToReturn.credentialNameFromDataBase = testResultForCredential.copado__Org__r.Name;
        resultToReturn.expectedCoverage = MINIMUM_CLASS_VOVERAGE;
        return resultToReturn;
        
    }

    private static List<ApexClassCoverageRestultDTO> mapCoverageFailedClassesToDTO(Map<String, Object> jsonAsAMap){
        List<ApexClassCoverageRestultDTO> listToReturn = new List<ApexClassCoverageRestultDTO>();
        Map<String, Object> classCoverageResults = (Map<String, Object>) jsonAsAMap.get('classCoverageResults');
        for(String className : classCoverageResults.keySet()){
            // Map of values
            Map<String, Object> classCoverageInfos = (Map<String, Object>) classCoverageResults.get(className);

            Double classCoverage = (Double) classCoverageInfos.get('coverage');
            if(classCoverage >= MINIMUM_CLASS_VOVERAGE){
                continue;
            }

            ApexClassCoverageRestultDTO coverageResult = new ApexClassCoverageRestultDTO();
            coverageResult.className = className;
            coverageResult.coverage = classCoverage;
            listToReturn.add(coverageResult);
        }
        return listToReturn;
    }


    private static TestResultDTO mapFailedTestToDTO(Map<String, Object> fileAsAMap){
        

        TestResultDTO toReturn = new TestResultDTO();

        toReturn.classesResults = new List<TestClassResultDTO>();
        toReturn.failedTestsCount = (Integer) fileAsAMap.get('failures');

        
        Map<String, Object> testClassResults = (Map<String, Object>) fileAsAMap.get('testClassResults');
        

        for(String className : testClassResults.keySet()){
            Map<String, Object> methodsDetailsForTheClass = (Map<String, Object>) testClassResults.get(className);
            
            TestClassResultDTO classResultDTO = mapTestClassResultDTO(methodsDetailsForTheClass, className);           
            
            List<Object> methods = (List<Object>) methodsDetailsForTheClass.get('methods');
            for(Object methoddetails : methods){
                Map<String, Object> methoddetailsAsAMap = (Map<String, Object>) methoddetails;
                TestMethodResultDTO results = mapMethodResults(className , methoddetailsAsAMap);
                // are all test success?
                classResultDTO.allSuccess = classResultDTO.allSuccess && results.success;
                // add only failing methods
                if(!results.success){
                    classResultDTO.children.add(results);
                }
                
            }
            // add only if there is a failure: allsuccess = false
            if(! classResultDTO.allSuccess){
                toReturn.classesResults.add(classResultDTO);
            }
        }

        return toReturn;
    }

    private static List<TestLessClass> classesWithoutDedicatedTestClass(Map<String, Object> jsonAsAMap){
        List<TestLessClass> testClassesWithoutDedicatedTestClass = new List<TestLessClass>();
        Set<String> businessClasses = ((Map<String, Object>) jsonAsAMap.get('classCoverageResults')).keySet();
        Set<String> testClasses = ((Map<String, Object>) jsonAsAMap.get('testClassResults')).keySet();
        
        for(String businessTestClassName : businessClasses){
            Boolean hasADedicatedTestClass = hasADedicatedTestClass(testClasses, businessTestClassName);

            if(! hasADedicatedTestClass){
                TestLessClass classWithoutTest = new TestLessClass();
                classWithoutTest.className = businessTestClassName;
                testClassesWithoutDedicatedTestClass.add(classWithoutTest);
            }
        }
        return testClassesWithoutDedicatedTestClass;
    }

    @testVisible
    private static Boolean hasADedicatedTestClass(Set<String> testClasses, String businessTestClassName){
        Boolean hasAnExceptionInTheDedicatedCustomMetadataType = hasAnExceptioInCustomMetadata(testClasses, businessTestClassName);

        Boolean hasADedicatedTestClass = testClasses.contains(businessTestClassName + 'test');
        hasADedicatedTestClass = hasADedicatedTestClass || testClasses.contains(businessTestClassName + 'Test');
        hasADedicatedTestClass = hasADedicatedTestClass || testClasses.contains(businessTestClassName + '_test');
        hasADedicatedTestClass = hasADedicatedTestClass || testClasses.contains(businessTestClassName + '_Test');
        hasADedicatedTestClass = hasADedicatedTestClass || hasAnExceptionInTheDedicatedCustomMetadataType;
        return hasADedicatedTestClass;
    }

    private static Boolean hasAnExceptioInCustomMetadata(Set<String> testClasses, String businessTestClassName){
        Map<String , String> ExceptMap = getExceptMap();
        String expectedTestClassName = ExceptMap.get(businessTestClassName);
        Boolean hasAnExceptio = ExceptMap.containsKey(businessTestClassName);
        hasAnExceptio = hasAnExceptio && testClasses.contains(expectedTestClassName);
        return hasAnExceptio;
    }

    private static Map<String , String> getExceptMap(){
        if(EXCEPT_MAP == null){
            EXCEPT_MAP = new Map<String, String>();
            for(Crt_Apex_Class_without_Text_Excep__mdt classExceptMetadata : LIST_OF_CLASSES_WITH_EXCEPT){
                EXCEPT_MAP.put(classExceptMetadata.Crt_Apex_Class_Name__c , classExceptMetadata.Crt_Corresponding_Test_Apex_Class_Name__c);
            }
        }
        return EXCEPT_MAP;
    }
    
    private static TestClassResultDTO mapTestClassResultDTO(Map<String, Object> coverageDetailsForTheClass, String className){
        TestClassResultDTO TestClassResultDTOToMap = new TestClassResultDTO();
        TestClassResultDTOToMap.allSuccess = true;
        TestClassResultDTOToMap.children = new List<TestMethodResultDTO>();
        TestClassResultDTOToMap.className = className;
        return TestClassResultDTOToMap;
    }

    private static TestMethodResultDTO mapMethodResults(String className, Map<String, Object> methoddetailsAsAMap){
        TestMethodResultDTO methodResult = new TestMethodResultDTO();
        methodResult.methodName = (String) methoddetailsAsAMap.get('name');
        methodResult.className = className;
        methodResult.message = (String) methoddetailsAsAMap.get('message');
        methodResult.success = (Boolean) methoddetailsAsAMap.get('success');
        return methodResult;
    }


    public class TestResultDTO{
        @AuraEnabled public String credentialNameFromDataBase;
        @AuraEnabled public List<TestLessClass> testClassesWithoutDedicatedTestClass;
        @AuraEnabled public String error;
        @AuraEnabled public Integer failedTestsCount;
        @AuraEnabled public Integer classesFailingCoverageCount;
        @AuraEnabled public List<TestClassResultDTO> classesResults;
        @AuraEnabled public List<ApexClassCoverageRestultDTO> classesCoverageResults;
        @AuraEnabled public DateTime testDate;
        @AuraEnabled public Integer expectedCoverage;
    }

    public class TestClassResultDTO{
        @AuraEnabled public Boolean allSuccess;
        @AuraEnabled public String className;
        @AuraEnabled public List<TestMethodResultDTO> children;
    }

    public class TestMethodResultDTO{
        @AuraEnabled public String className;
        @AuraEnabled public String methodName;
        @AuraEnabled public Boolean success;
        @AuraEnabled public String message;
    }

    public class ApexClassCoverageRestultDTO{
        @AuraEnabled public String className;
        @AuraEnabled public Double coverage;
    }
    
    public class TestLessClass{
        @AuraEnabled public String className;
    }
}