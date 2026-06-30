/**
 * @description       : Helper class forfor Contact Trigger 
 * @author            : Dinesh Kumar Voonna(Salesforce)
 * @group             : 
 * Test Class         : Crt_Helper_ContactTest
 * @last modified on  : 06-03-2025
 * @last modified by  : Dinesh Kumar Voonna(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   06-03-2025   Dinesh Kumar Voonna(Salesforce)   Initial Version
**/
public inherited sharing class Crt_Helper_Contact {
    private static JsonGenerator generator;
    public static final String FIELDSTRING                      = System.Label.CRT_PE_ContactFields;

    private static final String CONST_CONTACT                   = 'Contact';
    private static final String CLASS_NAME                      = 'Crt_Contact_Helper';
    private static final String TYPE_STRING                     = 'String';
    private static final String TYPE_DATETIME                   = 'DateTime';

    private static final String NODE_BASE                       = 'Base';
    private static final String NODE_GUID                       = 'ContactGUID';
    private static final String NODE_FIRSTNAME                  = 'FirstName';
    private static final String NODE_LASTNAME                   = 'LastName';
    private static final String NODE_EMAIL                      = 'Email';
    private static final String NODE_CONSTATUS                  = 'ContactStatus';
    private static final String NODE_BRIMDATE                   = 'LastModifiedDateForBRIM';

    public static void processResults(list<Database.SaveResult> results, String className, String entityId) {
        for (Database.SaveResult sr : results) {
            if(!sr.isSuccess()) {
                for(Database.Error err : sr.getErrors()) {
                    Crt_Helper_LogManager.pushError('Status Code :'+err.getStatusCode() +'; Error Fields : '+err.getFields() +'; Error Message : '+err.getMessage(), className, entityId);
                }
            } 
        }
    }

    public static void processResults(list<Database.DeleteResult> results, String className, String entityId) {
        for (Database.DeleteResult sr : results) {
            if(!sr.isSuccess()) {
                for(Database.Error err : sr.getErrors()) {
                    Crt_Helper_LogManager.pushError('Status Code :'+err.getStatusCode() +'; Error Fields : '+err.getFields() +'; Error Message : '+err.getMessage(), className, entityId);
                }
            } 
        }
    }

    public static String preparePayloadForContact(Contact con, Contact oldCon) {
        string payload = '';
        generator = Json.createGenerator(true);

        try {
            generator.writeStartObject();
            prepareBaseNode(con,oldCon); //Base Node
            generator.writeEndObject();
            payload = generator.getAsString();
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,con.Crt_SF1_GUID__c);
        } finally {
            generator.close();
        }
        return payload;
    }

    private static void prepareBaseNode(Contact con, Contact oldCon) {
        generator.writeFieldName(NODE_BASE);
        generator.writeStartObject();
        generator.writeStringField(NODE_GUID, (String)reduceNode(TYPE_STRING,con.Crt_SF1_GUID__c));
        generator.writeStringField(NODE_FIRSTNAME, (String)reduceNode(TYPE_STRING,con.Firstname));
        generator.writeStringField(NODE_LASTNAME, (String)reduceNode(TYPE_STRING,con.LastName));
        generator.writeStringField(NODE_EMAIL, (String)reduceNode(TYPE_STRING,con.Email));
        generator.writeStringField(NODE_CONSTATUS, (String)reduceNode(TYPE_STRING,con.vlocity_cmt__Status__c));
        generator.writeDateTimeField(NODE_BRIMDATE, DateTime.valueof(reduceNode(TYPE_DATETIME,con.Crt_Last_Modified_Date_for_BRIM__c)));
        generator.writeEndObject();
    }

    private static Object reduceNode(String type, Object value) {
        Object returnValue;
        if(type == TYPE_STRING) {
            returnValue = (value != null ? value : '');
        } else if(type == TYPE_DATETIME) {
            returnValue = (value != null ? value : null);
        } 
        return returnValue;
    }

    @AuraEnabled(cacheable=true)
    public static List<Contact> searchContactLookup(String key) {
        return [
            SELECT Id, Name, Email
            FROM Contact
            WHERE Name LIKE :('%' + key + '%')
            ORDER BY Name
            LIMIT 10
        ];
    }
}