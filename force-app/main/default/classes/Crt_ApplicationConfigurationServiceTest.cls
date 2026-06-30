@IsTest
private class Crt_ApplicationConfigurationServiceTest {

    // Simple wrapper used for deserialization
    private class TestConfigWrapper {
        public Integer retryCount;
        public String endpoint;
    }


    @IsTest
    static void testSuccessfulDeserialization() {

        Crt_ApplicationConfigurationService.configurationRecordCache.putAll(generateTestRecords());

        Test.startTest();
        TestConfigWrapper config = (TestConfigWrapper) Crt_ApplicationConfigurationService.getConfiguration('Valid_Config', TestConfigWrapper.class);

        Test.stopTest();

        System.assertEquals(3, config.retryCount);
        System.assertEquals('https://api.test.com', config.endpoint);
    }

    @IsTest
    static void testCacheBehavior() {

        Crt_ApplicationConfigurationService.configurationRecordCache.putAll(generateTestRecords());

        Object firstCall = Crt_ApplicationConfigurationService.getConfiguration('Valid_Config', TestConfigWrapper.class);
        Object secondCall = Crt_ApplicationConfigurationService.getConfiguration('Valid_Config', TestConfigWrapper.class);

        // Same instance expected from cache
        System.assertEquals(firstCall, secondCall);
    }

    

    @IsTest
    static void testBlankNameException() {
        Crt_ApplicationConfigurationService.configurationRecordCache.putAll(generateTestRecords());
        try {
            Crt_ApplicationConfigurationService.getConfiguration('', TestConfigWrapper.class);
            System.assert(false, 'Exception should have been thrown.');
        } catch (IllegalArgumentException e) {
            System.assert(e.getMessage().contains('cannot be null or empty'));
        }
    }

    @IsTest
    static void testNullTypeException() {
        Crt_ApplicationConfigurationService.configurationRecordCache.putAll(generateTestRecords());
        try {
            Crt_ApplicationConfigurationService.getConfiguration('Valid_Config', null);

            System.assert(false, 'Exception should have been thrown.');
        } catch (IllegalArgumentException e) {
            System.assert(e.getMessage().contains('Target type cannot be null'));
        }
    }

    @IsTest
    static void testInvalidJsonException() {

        Crt_ApplicationConfigurationService.configurationRecordCache.putAll(generateTestRecords());

        try {
            Crt_ApplicationConfigurationService.getConfiguration('Invalid_JSON', TestConfigWrapper.class);
            System.assert(false, 'Exception should have been thrown.');
        } catch (IllegalArgumentException e) {
            System.assert(e.getMessage().contains('Failed to deserialize'));
        }
    }

    private static Map<String, Crt_Criteo_Application_Configuration__mdt> generateTestRecords() {
        return new Map<String, Crt_Criteo_Application_Configuration__mdt>{
            'Valid_Config' => new Crt_Criteo_Application_Configuration__mdt(
                DeveloperName = 'Valid_Config',
                MasterLabel   = 'Valid Config',
                Crt_Configuration_value__c = '{"retryCount":3,"endpoint":"https://api.test.com"}'
            ),
            'Invalid_JSON' => new Crt_Criteo_Application_Configuration__mdt(
                DeveloperName = 'Invalid_JSON',
                MasterLabel   = 'Invalid JSON',
                Crt_Configuration_value__c = '{"retryCount":3,"endpoint":}' // malformed JSON
            )
        };
    }
}