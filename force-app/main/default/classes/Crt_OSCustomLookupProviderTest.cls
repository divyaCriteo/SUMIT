/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : Crt_OSCustomLookupProviderTest
 * Description     : This class is test class for Crt_OSCustomLookupProvider
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  March 19, 2026  │ Subhashish Sahu(LTM)   │ SF1-27373
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */

@isTest
private class Crt_OSCustomLookupProviderTest {
	@testSetup static void setup() {
		// Create common test records
	}

	@isTest static void testName() {

		Test.StartTest();
		Map<String,Object> arg = new Map<String,Object>();
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> inputMap = new Map<String, Object>();
        arg.put('input',inputMap); 
        arg.put('output',outputMap);
		CRT_OSCustomLookupProvider lookupProvider = new CRT_OSCustomLookupProvider();
        lookupProvider.call('LegalUserDetails',arg);

		Test.StopTest();
	}
}