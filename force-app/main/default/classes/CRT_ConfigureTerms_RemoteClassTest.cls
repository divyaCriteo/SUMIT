/**
 * @description       : Code coverage for CRT_ConfigureTerms_RemoteClass
 * @author            : Ranjith Kumar M(LTIM)
 * @group             : 
 * @last modified on  : 10-19-2025
 * @last modified by  : Ranjith Kumar M(LTIM)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   10-19-2025   Ranjith Kumar M(LTIM)             Initial Version 
**/
@isTest
private class CRT_ConfigureTerms_RemoteClassTest {

    @isTest
    static void testGetTermTypeValueMap() {
        // Prepare input map
        Map<String, Object> inputMap = new Map<String, Object>();
        Map<String, Object> termDetails = new Map<String, Object>();
        termDetails.put('DefaultValue', 'CriteoBillingEntity');
        
        // Simulate ContractTermCatalog info
        Map<String, Object> contractTermCatalog = new Map<String, Object>();
        contractTermCatalog.put('Name', 'Criteo Billing Entity');
        contractTermCatalog.put('Id', 'CAT123');
        termDetails.put('ContractTermCatalog', contractTermCatalog);
        
        inputMap.put('CriteoBillingEntity', termDetails);

        // Prepare output and options maps
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        // Prepare args for call()
        Map<String, Object> args = new Map<String, Object>();
        args.put('input', inputMap);
        args.put('output', outMap);
        args.put('options', options);

        Test.startTest();
        CRT_ConfigureTerms_RemoteClass remoteClass = new CRT_ConfigureTerms_RemoteClass();
        Object result = remoteClass.call('getTermTypeValueMap', args);
        Test.stopTest();

        // Assertions
        System.assertEquals(true, (Boolean)result, 'Method should return true');
        System.assert(outMap.containsKey('CriteoBillingEntity'), 'Output map should contain term key');
        
        Map<String, Object> processedTerm = (Map<String, Object>) outMap.get('CriteoBillingEntity');
        System.assertEquals('Criteo Billing Entity', processedTerm.get('Name'), 'Name should match catalog name');
    }
}