/**
 * @description       :
 * @author            : Madhu Mundra(Salesforce)
 * @group             : 
 * @last modified on  : 28-Feb-2025
 * @test class        : Crt_SubContactRelation_ServiceTest 
 * @last modified by  :Madhu Mundra(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   28-Feb-2025   Madhu Mundra(Salesforce)   Initial Version
**/

public with sharing class Crt_SubContactRelation_Service {
    private static final string CLASS_NAME = ' Crt_SubContactRelation_Service';
    private static final string STATUS_INPROGRESS = 'In progress';
    private static final string TYPE_SUBSCRIPTION_BILLING_CONTACT = 'Subscription Billing Contact';
    private static final string RECORDTYPENAME_BILLING = 'Crt_RT_Billing_System_Sync';
    public static Boolean skipBillContactDRCreation = false; //flag to skip unnecessary billing contact downstream request creation coming from Subscription trigger

    public static void publishBillingContactRelationshipPlatformEvent(List<Crt_Subscription_Contact_Relationship__c> scrList) {
        if(skipBillContactDRCreation){
            return;
        }
        List<Crt_Subscription_Contact_Relationship__c> activeSubSCRList = new List<Crt_Subscription_Contact_Relationship__c>();
        List<Crt_Downstream_Request__c> toCreateDRList = new List<Crt_Downstream_Request__c>();
        List<Id> subList = new List<Id>();
        
        for(Crt_Subscription_Contact_Relationship__c scr : scrList){
            if(scr.Crt_Subscription_Integration_Status__c == 'Active'){
                Crt_Downstream_Request__c downstreamRequest = createDownstreamRequestForSCR(scr.Crt_Subscription__c,false);
                toCreateDRList.add(downstreamRequest);
                subList.add(scr.Crt_Subscription__c);
            }
        }
        try {
            List<Database.SaveResult> results = new list<Database.SaveResult>();
        	results = Database.Insert(toCreateDRList);
            processResults(results,CLASS_NAME,String.join(subList, ','));
        } catch (DmlException ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(subList, ','));
        }
        
    }
    
    // Method to create or update a Downstream Request record with given values
    private static Crt_Downstream_Request__c createDownstreamRequestForSCR(
        String subscription, 
       Boolean isSourceFlowOrchestrator) {
		
        Id platformRecordTypeId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get(RECORDTYPENAME_BILLING).getRecordTypeId();
        
        // Create a new DownstreamRequest object 
        Crt_Downstream_Request__c downstreamRequest = new Crt_Downstream_Request__c();
		downstreamRequest.Crt_Status__c = STATUS_INPROGRESS;
        downstreamRequest.Crt_Subscription__c = subscription;
        downstreamRequest.Crt_Type__c = TYPE_SUBSCRIPTION_BILLING_CONTACT;
        downstreamRequest.RecordTypeId = platformRecordTypeId;
        downstreamRequest.Crt_Is_Source_Flow_Orchestrator__c = isSourceFlowOrchestrator;
        downstreamRequest.Crt_Operation__c = 'Create';
        
        return downstreamRequest;
    }
    
    public static void processResults(list<Database.SaveResult> results, String className, String entityId) {
        for (Database.SaveResult sr : results) {
            if(!sr.isSuccess()) {
                for(Database.Error err : sr.getErrors()) {
                    Crt_Helper_LogManager.pushError('Status Code :'+err.getStatusCode() +'; Error Fields : '+err.getFields() +'; Error Message : '+err.getMessage(), className, entityId);
                }
            }   
        }
    }
    
    private static void processResultsDelete(list<Database.DeleteResult> results, String className, String entityId) {
        for (Database.DeleteResult sr : results) {
            if(!sr.isSuccess()) {
                for(Database.Error err : sr.getErrors()) {
                    Crt_Helper_LogManager.pushError('Status Code :'+err.getStatusCode() +'; Error Fields : '+err.getFields() +'; Error Message : '+err.getMessage(), className, entityId);
                }
            }   
        }
    }
    
    public static void mergeSCRByAccContactIntoSource(List<Crt_Subscription_Contact_Relationship__c> scrList){
        Set<Id> contactId = new Set<Id>();
        Set<Id> subscribtionId = new Set<Id>();
        List<Id> subList = new List<Id>();
        List<Crt_Subscription_Contact_Relationship__c> scrListToDelete = new List<Crt_Subscription_Contact_Relationship__c>();
        for(Crt_Subscription_Contact_Relationship__c newscr : scrList){
            subscribtionId.add(newscr.Crt_Subscription__c);
            contactId.add(newscr.Crt_Contact__c);
        }
                    
        List<Crt_Subscription_Contact_Relationship__c> existingScrToMerge = [SELECT ID,Crt_Subscription__c,Crt_Contact__c,Crt_Source__c FROM Crt_Subscription_Contact_Relationship__c where Crt_Contact__c IN :contactId AND Crt_Subscription__c IN :subscribtionId];
        List<Crt_Subscription_Contact_Relationship__c> scrListToUpdate = new List<Crt_Subscription_Contact_Relationship__c>();

        for(Crt_Subscription_Contact_Relationship__c existingScr : existingScrToMerge){
            for(Crt_Subscription_Contact_Relationship__c newScr : scrList){
                    if(    existingScr.Crt_Subscription__c == newScr.Crt_Subscription__c
                        && existingScr.Crt_Contact__c == newScr.Crt_Contact__c
                        && existingScr.Id != newScr.Id){
                        Crt_Subscription_Contact_Relationship__c newScrToUpdate = new Crt_Subscription_Contact_Relationship__c();
                        newScrToUpdate.Id = existingScr.Id;    
                        newScrToUpdate.Crt_Source__c = addMultiPicklistValues(newScr.Crt_Source__c,existingScr.Crt_Source__c);
                        scrListToDelete.add(newScr);
                        scrListToUpdate.add(newScrToUpdate);    
                    }
            }
        }
        if(!scrListToDelete.isEmpty()){
                    deleteSCRFromMerge(JSON.serialize(scrListToDelete));
        }
        
        
        if(!scrListToUpdate.isEmpty()){
             try {
                List<Database.SaveResult> results = new list<Database.SaveResult>();
                results = Database.update(scrListToUpdate);
                processResults(results,CLASS_NAME,String.join(scrListToUpdate, ','));
            } catch (DmlException ex) {
                Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(scrListToUpdate, ','));
            }
        }
        
        
        
    }
    
    
    @future
    private static void deleteSCRFromMerge(String jsonScr){
        
		List<Crt_Subscription_Contact_Relationship__c> scrListToDelete = (List<Crt_Subscription_Contact_Relationship__c>) JSON.deserialize(jsonScr, List<Crt_Subscription_Contact_Relationship__c>.class);        
        
        if(!scrListToDelete.isEmpty()){
             try {
                List<Database.DeleteResult> results = new list<Database.DeleteResult>();
                results = Database.delete(scrListToDelete);
                processResultsDelete(results,CLASS_NAME,String.join(scrListToDelete, ','));
            } catch (DmlException ex) {
                Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(scrListToDelete, ','));
            }
        }
    }
    
    @TestVisible
    private static String addMultiPicklistValues(String fieldValue, String values) {
            if (String.isBlank(values)) {
                return fieldValue;
            }
            Set<String> existing = new Set<String>();
            List<String> result = new List<String>();

            if (!String.isBlank(fieldValue)) {
                for (String v : fieldValue.split(';')) {
                    String trimmed = v.trim();
                    if (!existing.contains(trimmed)) {
                        existing.add(trimmed);
                        result.add(trimmed);
                    }
                }
            }
                    for (String v : values.split(';')) {
                        String trimmed = v.trim();
                        if (!existing.contains(trimmed)) {
                            existing.add(trimmed);
                            result.add(trimmed);
                        }
                    }
            return String.join(result, ';');
        }
}