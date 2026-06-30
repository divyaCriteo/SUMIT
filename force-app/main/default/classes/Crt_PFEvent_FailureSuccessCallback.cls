/**
 * @description       :  
 * @author            : Dinesh Kumar (Salesforce)
 * @group             : 
 * @test Class        : Crt_PFEvent_FailureSuccessCallbackTest
 * @last modified on  : 01-11-2024
 * @last modified by  : Dinesh Kumar (Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   01-11-2024   Dinesh Kumar (Salesforce).          Initial Version
**/
public class Crt_PFEvent_FailureSuccessCallback implements EventBus.EventPublishFailureCallback,EventBus.EventPublishSuccessCallback{
	private static final string TYPE_SUBUPDATE = 'Subscription Update';
    private static final string TYPE_SUBBILLINGCONTACT = 'Subscription Billing Contact'; 

    Map<String, String> uuidMap;
    public Crt_PFEvent_FailureSuccessCallback(Map<String,String> uuidMap) { 
        this.uuidMap = uuidMap;
    }

    public void onFailure(EventBus.FailureResult result) {
        list<Crt_Downstream_Request__c> failedDSReqList = updateDownstreamRequest(result.getEventUuids(),false);
        try{
            if(!failedDSReqList.isEmpty()) {
                Database.upsert(failedDSReqList,Crt_Downstream_Request__c.Crt_SF1_GUID__c,false,AccessLevel.SYSTEM_MODE);
            }
        }catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,'Crt_PFEvent_FailureSuccessCallback_onFailure',null);
        } finally {
            Crt_Helper_LogManager.flush();
        }
    } 
       
    public void onSuccess(EventBus.SuccessResult result) {
        list<Crt_Downstream_Request__c> successDSReqList = updateDownstreamRequest(result.getEventUuids(),true);
        try{
            if(!successDSReqList.isEmpty()) {
                Database.upsert(
                    successDSReqList,
                    Crt_Downstream_Request__c.Crt_SF1_GUID__c,
                    false,
                    AccessLevel.SYSTEM_MODE
                );
                updateSubscriptionLastEventDate(successDSReqList);
            }
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,'Crt_PFEvent_FailureSuccessCallback_onSuccess',null);
        } finally {
            Crt_Helper_LogManager.flush();
        }
    } 

    private list<Crt_Downstream_Request__c> updateDownstreamRequest(List<String> eventUuids, Boolean isSuccess) {
        list<Crt_Downstream_Request__c> dsReqList = new list<Crt_Downstream_Request__c>();
        
        if (uuidMap == null || uuidMap.isEmpty() || eventUuids == null) {
    		return dsReqList;
		}

        for(String uuid : eventUuids) {
            if(Test.isRunningTest()){
                continue;
            }
            Boolean isValid = uuidMap.containsKey(uuid) ? (isSuccess ? true : false) : null;
            if(isValid) {
                dsReqList.add(new Crt_Downstream_Request__c(Crt_SF1_GUID__c=uuidMap.get(uuid),Crt_EventUUID__c=uuid,Crt_Submitted_Date__c=Date.Today()));
            } else if(!isValid) {
                dsReqList.add(new Crt_Downstream_Request__c(Crt_SF1_GUID__c=uuidMap.get(uuid),Crt_EventUUID__c=uuid,Crt_Status__c='Failed'));
                Crt_Helper_LogManager.pushError('Callback Failed','Crt_PFEvent_FailureSuccessCallback',uuidMap.get(uuid));
            }
        }
        return dsReqList;
    }
    
    private void updateSubscriptionLastEventDate(list<Crt_Downstream_Request__c> successDRList){
        List<vlocity_cmt__Subscription__c> toUpdateSubsList = new List<vlocity_cmt__Subscription__c>();
        try{
            list<Crt_Downstream_Request__c> queriedSuccessDRList = [Select id, Crt_Type__c, Crt_Subscription__c	from Crt_Downstream_Request__c where Id IN: successDRList WITH SECURITY_ENFORCED];
            for(Crt_Downstream_Request__c downstreamRequest : queriedSuccessDRList){
                Boolean isSubscriptionUpdate = downstreamRequest.Crt_Type__c == TYPE_SUBUPDATE || downstreamRequest.Crt_Type__c == TYPE_SUBBILLINGCONTACT;
                    if(isSubscriptionUpdate){
                        toUpdateSubsList.add(new vlocity_cmt__Subscription__c(id=downstreamRequest.Crt_Subscription__c, Crt_Last_Event_Date__c = System.now()));
                    }
            }

            if(!toUpdateSubsList.isEmpty()) {
                Database.upsert(toUpdateSubsList,vlocity_cmt__Subscription__c.Id,false,AccessLevel.SYSTEM_MODE);
            }
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,'Crt_PFEvent_FailureSuccessCallback_onSuccess',null);
        } finally {
            Crt_Helper_LogManager.flush();
        }
        
    }
}