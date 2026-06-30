/**
 * @description       : Service Class for Contact Trigger
 * @author            : Dinesh Kumar Voonna(Salesforce)
 * @group             : 
 * Test Class         : Crt_Contact_ServiceTest
 * @last modified on  : 06-03-2025
 * @last modified by  : Dinesh Kumar Voonna(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   06-03-2025   Dinesh Kumar Voonna(Salesforce)   Initial Version
**/
public inherited sharing class Crt_Contact_Service {
    private static final String CLASS_NAME                  = 'Crt_Contact_Service'; 
    private static final String CONST_CONTACT               = 'Contact';
    public static final String CONST_UPDATE                 = 'Update';
    public static final String STATUS_INACTIVE              = 'Inactive';
    public static final String SOURCE_SUBSCRIPTION          = 'Subscription';

    @TestVisible
    private static List<Crt_Contact_Event__e> updateContactEventList;
    public static Map<String, String> uuidMap               = new Map<String, String>(); 
    public static Set<Id> updatedContactIdSet               = new Set<Id>();
    public static Map<Id,Boolean> conSubCriteriaMap         = new Map<Id,Boolean>();

    public static void updateContactFieldValues(Map<Id,Contact> newMap, Map<Id,Contact> oldMap) {
        if(conSubCriteriaMap.isEmpty()) {
            subscriptionCriteriaCheck(newMap);
        }
        for(Contact con : newMap.values()) {
            Boolean contactCheck                            = contactCriteriaCheck(con, oldMap.get(con.Id));
            Boolean subscriptionCheck                       = conSubCriteriaMap !=null && conSubCriteriaMap.containsKey(con.Id) && conSubCriteriaMap.get(con.Id);
            if(contactCheck && subscriptionCheck) {
                con.Crt_Last_Modified_Date_for_BRIM__c      = System.Now();
                updatedContactIdSet.add(con.Id);
            }
        }
    }

   public static void handleInactiveContacts(Map<Id, Contact> newMap, Map<Id, Contact> oldMap) {
        Set<Id> inactiveContactIds = new Set<Id>();

        for (Id conId : updatedContactIdSet) {
            Contact newCon = newMap.get(conId);
            Contact oldCon = oldMap.get(conId);

            if (newCon != null && oldCon != null &&
                newCon.vlocity_cmt__Status__c == STATUS_INACTIVE &&
                oldCon.vlocity_cmt__Status__c != STATUS_INACTIVE) {

                inactiveContactIds.add(conId);
            }
        }

        if (inactiveContactIds.isEmpty()) return;

        List<Crt_Subscription_Contact_Relationship__c> toDelete = new List<Crt_Subscription_Contact_Relationship__c>();
        List<Crt_Subscription_Contact_Relationship__c> toUpdate = new List<Crt_Subscription_Contact_Relationship__c>();

        List<Crt_Subscription_Contact_Relationship__c> rels = [
            SELECT Id, Crt_Contact__c, Crt_Source__c
            FROM Crt_Subscription_Contact_Relationship__c
            WHERE Crt_Contact__c IN :inactiveContactIds
        ];

        for (Crt_Subscription_Contact_Relationship__c rel : rels) {
            if (String.isNotBlank(rel.Crt_Source__c)) {

                List<String> values = rel.Crt_Source__c.split(';');
                List<String> filtered = new List<String>();

                for (String val : values) {
                    if (val.trim() != SOURCE_SUBSCRIPTION) {
                        filtered.add(val.trim());
                    }
                }

                if (values.size() != filtered.size()) {
                    if (filtered.isEmpty()) {
                        toDelete.add(rel);
                    } else {
                        rel.Crt_Source__c = String.join(filtered, ';');
                        toUpdate.add(rel);
                    }
                }
            }
        }

        try {
            if (!toDelete.isEmpty()) {
                List<Database.DeleteResult> results = Database.delete(toDelete, true);
                Crt_Helper_Contact.processResults(results, CLASS_NAME, String.join(inactiveContactIds, ','));
            }

            if (!toUpdate.isEmpty()) {
                update toUpdate;
            }
        } catch (Exception ex) {
            Crt_Helper_LogManager.pushError(ex, CLASS_NAME, String.join(inactiveContactIds, ','));
        }
    }

    public static void invokePlatformEvents(Map<Id,Contact> newMap, Map<Id,Contact> oldMap) {
        updateContactEventList                              = new list<Crt_Contact_Event__e>();

        for(Contact con : newMap.values()) {
            if(!updatedContactIdSet.isEmpty() && updatedContactIdSet.contains(con.Id)) {
                final String payload = Crt_Helper_Contact.preparePayloadForContact(con,oldMap.get(con.Id));

                if(payload != '') {
                    Crt_Contact_Event__e contactEvent   = (Crt_Contact_Event__e)Crt_Contact_Event__e.sObjectType.newSObject(null, true);
                    //contactEvent.Crt_SF1_GUID__c        = con.Crt_SF1_GUID__c;
                    contactEvent.Crt_Payload__c         = payload;
                    contactEvent.Crt_Operation__c       = CONST_UPDATE;

                    updateContactEventList.add(contactEvent);
                    uuidMap.put(contactEvent.EventUUID, con.Crt_SF1_GUID__c);
                }
            }
        }
        publishPlatformEvents();
    }

    private static void publishPlatformEvents() {
        List<Database.SaveResult> results                   = new list<Database.SaveResult>();
        try {
            if(!updateContactEventList.isEmpty()) {
                results                                     = EventBus.publish(updateContactEventList,new Crt_ContactEvents_Callback(uuidMap));
                Crt_Helper_Contact.processResults(results,CLASS_NAME,String.join(uuidMap.values(), ','));
            }            
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(uuidMap.values(), ','));
        }
    }

    private static Boolean contactCriteriaCheck(Contact currentContact, Contact oldContact) {
        Boolean isFieldUpdated                                  = false;  
        final List<String> fieldList                            = Crt_Helper_Contact.FIELDSTRING?.split(',');           
        final Map<String,Schema.SObjectField> fieldMap          = Schema.getGlobalDescribe().get(CONST_CONTACT).getDescribe().fields.getMap();
        
        for(String fieldString : fieldList) {                        
            if(fieldMap.get(fieldString) != null && String.valueof(currentContact.get(fieldMap.get(fieldString))) != String.valueof(oldContact.get(fieldMap.get(fieldString)))) {
                isFieldUpdated = true;
                break;
            }
        }    
        return isFieldUpdated;
    }

    private static void subscriptionCriteriaCheck(Map<Id,Contact> conMap) {
        for(Crt_Subscription_Contact_Relationship__c scr : [select id,Crt_Contact__c,Crt_Subscription__c,Crt_Subscription__r.Crt_Integration_Status__c,Crt_Subscription__r.vlocity_cmt__Status__c from Crt_Subscription_Contact_Relationship__c where Crt_Contact__c =: conMap.values() and Crt_Subscription__c != null]) {
            Boolean subscriptionStatus                          = scr.Crt_Subscription__r.vlocity_cmt__Status__c != null && scr.Crt_Subscription__r.vlocity_cmt__Status__c != 'Terminated' && scr.Crt_Subscription__r.vlocity_cmt__Status__c != 'Cancelled';
            Boolean subscriptionIntStatus                       = scr.Crt_Subscription__r.Crt_Integration_Status__c == 'Active';
            if(subscriptionStatus && subscriptionIntStatus) {
                conSubCriteriaMap.put(scr.Crt_Contact__c, true);
            } 
        }
    }
}