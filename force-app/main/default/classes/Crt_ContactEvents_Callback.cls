/**
 * @description       : Callback Class for Contact Events
 * @author            : Dinesh Kumar Voonna(Salesforce)
 * @group             : 
 * Test Class         : Crt_ContactEvents_CallbackTest
 * @last modified on  : 06-03-2025
 * @last modified by  : Dinesh Kumar Voonna(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   06-03-2025   Dinesh Kumar Voonna(Salesforce)   Initial Version
**/
public without sharing class Crt_ContactEvents_Callback implements EventBus.EventPublishFailureCallback,EventBus.EventPublishSuccessCallback {
    Map<String, String> uuidMap;

    public Crt_ContactEvents_Callback(Map<String, String> uuidMap) {
        this.uuidMap = uuidMap;
    }

    public void onFailure(EventBus.FailureResult result) {
        try {
            updateContacts(result.getEventUuids(),false);
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,'Crt_ContactEvents_Callback_onFailure',null);
        } finally {
            Crt_Helper_LogManager.flush();
        }
    } 
       
    public void onSuccess(EventBus.SuccessResult result) {
        list<Contact> successContactList = updateContacts(result.getEventUuids(),true);
        try {
            if(!successContactList.isEmpty()) {
                Database.upsert(successContactList,Contact.Crt_SF1_GUID__c,false,AccessLevel.SYSTEM_MODE);
            }
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,'Crt_ContactEvents_Callback_onSuccess',null);
        } finally {
            Crt_Helper_LogManager.flush();
        }
    } 

    private list<Contact> updateContacts(List<String> eventUuids, Boolean isSuccess) {
        list<Contact> contactList = new list<Contact>();

        for(String uuid : eventUuids) {
            Boolean isValid = uuidMap.containsKey(uuid) ? (isSuccess ? true : false) : null;
            if(isValid) {
                contactList.add(new Contact(Crt_SF1_GUID__c=uuidMap.get(uuid),Crt_Last_Event_Date__c=System.Now()));
            } else if(!isValid) {
                Crt_Helper_LogManager.pushError('Callback Failed','Crt_ContactEvents_Callback',uuidMap.get(uuid));
            }
        }
        return contactList;
    }
}