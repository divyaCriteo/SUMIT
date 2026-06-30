/**
 * @description       :  This class is used to test and cover Crt_LEPFEvent_FailureSuccessCallback Class
 * @author            : Dinesh Kumar Voonna(Salesforce)
 * @group             : 
 * @last modified on  : 30-01-2025
 * @last modified by  : Dinesh Kumar Voonna(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   30-01-2025   Dinesh Kumar Voonna(Salesforce)   Initial Version 
 * 2.0   25-03-2025   Dinesh Kumar Voonna(Salesforce)   SF1-766  
**/
@isTest
public class Crt_LEPFEvent_FailureSuccessCallbackTest {
    
	
    @isTest
    static void  onSuccessTest(){
        Map<String, String> uuidMap = new Map<String, String>{
            'event-uuid-1' => 'GUID-0',
            'event-uuid-2' => 'GUID-1'
        };
        
        Crt_LEPFEvent_FailureSuccessCallback callback = new Crt_LEPFEvent_FailureSuccessCallback(uuidMap);
	    List<String> eventUuids = new List<String>{'event-uuid-1', 'event-uuid-2'};
	    EventBus.SuccessResult successResult = new MockSuccessResult(eventUuids);   
        Test.startTest();
    		callback.onSuccess(successResult);
    	Test.stopTest();
        List<Account> accList = [Select id from Account];
        
        
    }
    
    @isTest
    static void  onFailureTest(){
                
        Map<String, String> uuidMap = new Map<String, String>{
            'event-uuid-1' => 'GUID-0',
            'event-uuid-2' => 'GUID-1'
        };
        
        Crt_LEPFEvent_FailureSuccessCallback callback = new Crt_LEPFEvent_FailureSuccessCallback(uuidMap);
	    List<String> eventUuids = new List<String>{'event-uuid-1', 'event-uuid-2'};
	   EventBus.FailureResult failtureResult = new MockFailureResult(eventUuids);   
        Test.startTest();
    		callback.onFailure(failtureResult);
    	Test.stopTest();
    }
    
    public class MockSuccessResult implements EventBus.SuccessResult {
    	private List<String> eventUuids;
    	public MockSuccessResult(List<String> uuids) {
    	    this.eventUuids = uuids;
    	}
    	public List<String> getEventUuids() {
       		return eventUuids;
    	}
}

	public class MockFailureResult implements EventBus.FailureResult {
    	private List<String> eventUuids;
    	public MockFailureResult(List<String> uuids) {
    	    this.eventUuids = uuids;
    	}
    	public List<String> getEventUuids() {
    	    return eventUuids;
    	}
	}

}