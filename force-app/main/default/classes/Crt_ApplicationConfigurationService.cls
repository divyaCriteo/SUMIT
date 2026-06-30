public with sharing class Crt_ApplicationConfigurationService {

    // Cache per transaction
    private static Map<String, Object> cache = new Map<String, Object>();

    @testVisible
    private static final Map<String , Crt_Criteo_Application_Configuration__mdt> configurationRecordCache = new Map<String , Crt_Criteo_Application_Configuration__mdt>();

    /**
     * Retrieves and deserializes configuration into the given type.
     *
     * @param configurationName DeveloperName of the Custom Metadata record
     * @param targetType        Apex Type to deserialize into
     * @return                  Deserialized object (caller must cast)
     */
    public static Object getConfiguration(String configurationName, Type targetType) {

        if (String.isBlank(configurationName)) {
            throw new IllegalArgumentException('Configuration name cannot be null or empty.');
        }

        if (targetType == null) {
            throw new IllegalArgumentException('Target type cannot be null.');
        }

        // Return cached value if available
        if (!cache.containsKey(configurationName)) {
            Crt_Criteo_Application_Configuration__mdt record = retrieveConfigurationReord(configurationName);
            try {
                Object deserialized = JSON.deserialize(record.Crt_Configuration_value__c,targetType);
                // Store in cache
                cache.put(configurationName, deserialized);
            } catch (Exception e) {
                throw new IllegalArgumentException(
                    'Failed to deserialize configuration "' + configurationName +
                    '" to type ' + targetType.getName() + '. Error: ' + e.getMessage()
                );
            }            
        }
        return cache.get(configurationName);
    }


    private static Crt_Criteo_Application_Configuration__mdt retrieveConfigurationReord(String configurationName) {
        if (! configurationRecordCache.containsKey(configurationName)) {
            Crt_Criteo_Application_Configuration__mdt record = [
                SELECT
                    Crt_Configuration_value__c
                FROM
                    Crt_Criteo_Application_Configuration__mdt
                WHERE
                    DeveloperName = :configurationName
                LIMIT 1
            ];
            configurationRecordCache.put(configurationName, record);
            
        }
        return configurationRecordCache.get(configurationName);
    }

    /**
     * Clears cache (useful for tests)
     */
    @TestVisible
    static void clearCache() {
        cache.clear();
    }
}