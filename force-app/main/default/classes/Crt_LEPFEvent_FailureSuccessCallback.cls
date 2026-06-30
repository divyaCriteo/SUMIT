/**
 * @description       : Callback class for Legal Enity Platform Events 
 * @author            : Dinesh Kumar Voonna(Salesforce)
 * @group             : 
 * Test Class         : Crt_LEPFEvent_FailureSuccessCallbackTest 
 * @last modified on  : 30-01-2025
 * @last modified by  : Dinesh Kumar Voonna(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   30-01-2025   Dinesh Kumar Voonna(Salesforce)   Initial Version 
 * 2.0   25-03-2025   Dinesh Kumar Voonna(Salesforce)   SF1-766  
**/
public class Crt_LEPFEvent_FailureSuccessCallback implements EventBus.EventPublishFailureCallback,EventBus.EventPublishSuccessCallback{
	 Map<String, String> uuidMap;

    public Crt_LEPFEvent_FailureSuccessCallback(Map<String, String> uuidMap) { 
        this.uuidMap = uuidMap;
    }

    public void onFailure(EventBus.FailureResult result) { 
        try {
            updateAccounts(result.getEventUuids(),false);
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,'Crt_LEPFEvent_FailureSuccessCallback_onFailure',null);
        } finally {
            Crt_Helper_LogManager.flush();
        }
    } 
       
    public void onSuccess(EventBus.SuccessResult result) {
        list<Account> successAccountList = updateAccounts(result.getEventUuids(),true);
       
        try {
            if(!successAccountList.isEmpty()) {
                 System.debug('successAccountList-->'+successAccountList);
                Database.upsert(successAccountList,Account.Crt_SF1_GUID__c,false,AccessLevel.SYSTEM_MODE);
                 System.debug('successAccountList-->'+successAccountList);
            }
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,'Crt_LEPFEvent_FailureSuccessCallback_onSuccess',null);
        } finally {
            Crt_Helper_LogManager.flush();
        }
    } 

    private list<Account> updateAccounts(List<String> eventUuids, Boolean isSuccess) {
        list<Account> accountList = new list<Account>();

        for(String uuid : eventUuids) {
            Boolean isValid = uuidMap.containsKey(uuid) ? (isSuccess ? true : false) : null;
            if(isValid) {
                accountList.add(new Account(Crt_SF1_GUID__c=uuidMap.get(uuid),Crt_Last_Event_Date__c=System.Now()));
                System.debug('accountList--->'+accountList);
            } else if(!isValid) {
                Crt_Helper_LogManager.pushError('Callback Failed','Crt_LEPFEvent_FailureSuccessCallback',uuidMap.get(uuid));
            }
        }
        return accountList;
    }
}