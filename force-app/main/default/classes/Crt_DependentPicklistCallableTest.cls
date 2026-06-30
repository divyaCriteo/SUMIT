@IsTest
private class Crt_DependentPicklistCallableTest {

    @IsTest
    static void testGetDependentOptions() {

        Map<String, Object> options = new Map<String, Object>{
            'objectApiName' => 'Account',
            'controllingFieldApiName' => 'Crt_Country__c',
            'dependentFieldApiName' => 'Crt_Time_Zone__c',
            'controllingValue' => 'US'
        };

        Map<String, Object> outputMap = new Map<String, Object>();

        Test.startTest();
        Boolean result = Crt_DependentPicklistCallable.getDependentOptions(
            options,
            outputMap
        );
        Test.stopTest();

        System.assertEquals(true, result);
        System.assertEquals('success', outputMap.get('result'));
        System.assert(outputMap.containsKey('dependentValues'));
    }

    @IsTest
    static void testGetDependentOptionsInvalidControllingValue() {

        Map<String, Object> options = new Map<String, Object>{
            'objectApiName' => 'Account',
            'controllingFieldApiName' => 'Crt_Country__c',
            'dependentFieldApiName' => 'Crt_Time_Zone__c',
            'controllingValue' => ''
        };

        Map<String, Object> outputMap = new Map<String, Object>();

        Test.startTest();
        Boolean result = Crt_DependentPicklistCallable.getDependentOptions(
            options,
            outputMap
        );
        Test.stopTest();

        System.assertEquals(true, result);
        System.assertEquals('success', outputMap.get('result'));

        List<String> dependentValues =
            (List<String>) outputMap.get('dependentValues');

        System.assertEquals(0, dependentValues.size());
    }

    @IsTest
    static void testInvokeMethodSuccess() {

        Crt_DependentPicklistCallable callableObj =
            new Crt_DependentPicklistCallable();

        Map<String, Object> inputMap = new Map<String, Object>();

        Map<String, Object> outputMap = new Map<String, Object>();

        Map<String, Object> options = new Map<String, Object>{
            'objectApiName' => 'Account',
            'controllingFieldApiName' => 'Crt_Country__c',
            'dependentFieldApiName' => 'Crt_Time_Zone__c',
            'controllingValue' => 'US'
        };

        Test.startTest();
        Boolean result = callableObj.invokeMethod(
            'getDependentOptions',
            inputMap,
            outputMap,
            options
        );
        Test.stopTest();

        System.assertEquals(true, result);
        System.assertEquals('success', outputMap.get('result'));
    }

    @IsTest
    static void testInvokeMethodInvalidMethod() {

        Crt_DependentPicklistCallable callableObj =
            new Crt_DependentPicklistCallable();

        Map<String, Object> inputMap = new Map<String, Object>();
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        Test.startTest();
        Boolean result = callableObj.invokeMethod(
            'invalidMethod',
            inputMap,
            outputMap,
            options
        );
        Test.stopTest();

        System.assertEquals(false, result);
        System.assertEquals(
            'Method not found: invalidMethod',
            outputMap.get('error')
        );
        System.assertEquals('error', outputMap.get('result'));
    }

    @IsTest
    static void testCallMethod() {

        Crt_DependentPicklistCallable callableObj =
            new Crt_DependentPicklistCallable();

        Map<String, Object> args = new Map<String, Object>();

        args.put('input', new Map<String, Object>());
        args.put('output', new Map<String, Object>());
        args.put(
            'options',
            new Map<String, Object>{
                'objectApiName' => 'Account',
                'controllingFieldApiName' => 'Crt_Country__c',
                'dependentFieldApiName' => 'Crt_Time_Zone__c',
                'controllingValue' => 'US'
            }
        );

        Test.startTest();
        Object result = callableObj.call(
            'getDependentOptions',
            args
        );
        Test.stopTest();

        System.assertEquals(true, result);
    }
}