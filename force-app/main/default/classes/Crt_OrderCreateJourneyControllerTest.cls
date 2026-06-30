/**
* @File Name : Crt_OrderCreateJourneyControllerTest.cls
* @Description :
* @Author : Subhashish 
* @Last Modified By :
* @Last Modified On : September 4, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 4, 2025 | Subhashish  | Initial Version
**/
@isTest
public class Crt_OrderCreateJourneyControllerTest {
	@isTest
	static void testmethodSoql(){
		Test.StartTest();
			Id oppId;
			Crt_OrderCreateJourneyController.getOpportunityLineItems(oppId);
		Test.StopTest();
	}
}