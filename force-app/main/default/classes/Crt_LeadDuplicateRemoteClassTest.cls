/**
 * @description       : 
 * @author            : Vasantha Shanmukha(Salesforce)
 * @group             : 
 * @last modified on  : 06-11-2024
 * @last modified by  : Vasantha Shanmukha(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   06-11-2024   Vasantha Shanmukha(Salesforce)   Initial Version
**/
@IsTest 
private class Crt_LeadDuplicateRemoteClassTest {
    
   
    private static final String NODE_LEAD_LAST_NAME                  = 'TXT_LastName';
    private static final String METHOD_GET_DUPLICATE_LEADS           = 'getDuplicateLeads';
    private static final String METHOD_UPDATE_LEAD                   = 'updateLead';
    private static final String NODE_LEAD_DETAILS                    = 'LeadDetails';
    private static final String NODE_LEAD_EMAIL                      = 'Email';
    private static final String NODE_EMAIL_STATUS					 = 'EmailStatus';
    private static final String NODE_INVALID_EMAIL_REASON			 = 'InvalidEmailAddressReason';
    private static final String NODE_LEAD_ID          				 = 'LeadId';
      
   
    @testSetup
    static void insertTestData(){
        Lead lead = new Lead(lastName ='testLName', email = 'test@testdata.com',LeadSource='Inbound Lead',
                            Crt_Client_Type__c='Advertiser',Company ='test',Crt_Region__c  ='APAC',Crt_Lead_Country__c='IN',Crt_Sector__c='1',Crt_Vertical__c='200009');
                            
        insert lead;
    }
    @IsTest
    static void testGetDuplicateLeads(){
        Map<String,Object> inputMap = new Map<String,Object>();
        Map<String,Object> outputtMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();

        Map<String,Object> leadDetails = new Map<String,Object>();
        leadDetails.put(NODE_LEAD_LAST_NAME,'testLName');
        leadDetails.put(NODE_LEAD_EMAIL,'test@testdata.com');
        inputMap.put(NODE_LEAD_DETAILS,leadDetails);
        
        Map<String,Object> args = new Map<String,Object>();
        Crt_LeadDuplicateRemoteClass testClass = new Crt_LeadDuplicateRemoteClass();
		System.debug('inputMap '+inputMap);
        args.put('input',inputMap);
        args.put('output',outputtMap);
        args.put('options',options);

        test.startTest();
        testClass.call(METHOD_GET_DUPLICATE_LEADS,args);
        System.assert(outputtMap.get('HardDuplicateResponse')!=null,METHOD_GET_DUPLICATE_LEADS+' method failed');
        test.stopTest();
    }
    @IsTest
    static void testUpdateContact(){

        Lead l = [SELECT id from Lead where email ='test@testdata.com'];


        Map<String,Object> inputMap = new Map<String,Object>();
        Map<String,Object> outputtMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();

        Map<String,Object> leadDetails = new Map<String,Object>();
        leadDetails.put(NODE_LEAD_LAST_NAME,'testLName');
        leadDetails.put(NODE_LEAD_EMAIL,'test@testdata.com');
        inputMap.put(NODE_LEAD_DETAILS,leadDetails);
        inputMap.put(NODE_EMAIL_STATUS,'InValid');
        inputMap.put(NODE_INVALID_EMAIL_REASON,'test');
        inputMap.put(NODE_LEAD_ID,l.Id);

        Map<String,Object> args = new Map<String,Object>();
        Crt_LeadDuplicateRemoteClass testClass = new Crt_LeadDuplicateRemoteClass();
		System.debug('inputMap '+inputMap);
        args.put('input',inputMap);
        args.put('output',outputtMap);
        args.put('options',options);
        test.startTest();
        testClass.call(METHOD_UPDATE_LEAD,args);
        System.assert(outputtMap.get('InsertResponse')!=null,METHOD_UPDATE_LEAD+' method failed');
        test.stopTest();

    }
}