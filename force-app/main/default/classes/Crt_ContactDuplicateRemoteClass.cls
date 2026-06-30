/**
 * @description       : 
 * @author            : Niladri Chakraborty(Salesforce)
 * @group             : 
 * @last modified on  : 10-17-2024
 * @last modified by  : Niladri Chakraborty(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   10-10-2024   Niladri Chakraborty(Salesforce)   Initial Version
**/
global with sharing class Crt_ContactDuplicateRemoteClass implements vlocity_cmt.VlocityOpenInterface,System.Callable
{
    private static final String METHOD_GET_DUPLICATE_CONTACTS           = 'getDuplicateContacts';
    private static final String METHOD_CREATE_CONTACT_WITH_DUPLICATE    = 'createContactWithDuplicate';
    private static final String METHOD_UPDATE_CONTACT                   = 'updateContact';
    private static final String NODE_CONTACT_DETAILS                    = 'ContactDetails';
    private static final String NODE_CONTACT_FIRST_NAME                 = 'TXT_FirstName';
    private static final String NODE_CONTACT_LAST_NAME                  = 'TXT_LastName';
    private static final String NODE_CONTACT_EMAIL                      = 'Email';
	private static final String NODE_CONTACT_ACCOUNT_ID					= 'Associated_Account_Id'; 
    private static final String NODE_SALUTATION							= 'SLT_Salutation';
    private static final String NODE_LANGUAGE							= 'Select_Language';
    private static final String NODE_BUSINESS_PHONE						= 'Tel_BusinessPhone';
    private static final String NODE_JOB_TITLE							= 'TXT_Job_Title';
    private static final String NODE_SENIORITY_LEVEL					= 'Select_SeniorityLevel';
    private static final String NODE_MOBILE_PHONE						= 'Tel_MobilePhone';
    private static final String NODE_NOTES								= 'TextArea_notes';
    private static final String NODE_MAILING_STREET						= 'TA_MailingStreet';
    private static final String NODE_MAILING_POSTAL_CODE				= 'TXT_Postalcode';
    private static final String NODE_MAILING_CITY						= 'TXT_City';
    private static final String NODE_MAILING_STATE						= 'TXT_State';
    private static final String NODE_MAILING_COUNTRY					= 'TXT_Country';
    private static final String NODE_ADDRESS_BLOCK						= 'Blk_Address';
    private static final String NODE_EMAIL_STATUS						= 'EmailStatus';
    private static final String NODE_CONTACT_STATUS						= 'ContactStatus';
    private static final String NODE_INVALID_EMAIL_REASON				= 'InvalidEmailAddressReason';
    private static final String NODE_CONTACT_ID          				= 'ContactId';
    
    
    
    public Object call(String action, Map<String,Object> args)
    {
        Map<String,Object> inputMap = (Map<String,Object>)args.get('input');
        Map<String,Object> outMap = (Map<String,Object>)args.get('output');
        Map<String,Object> options = (Map<String,Object>)args.get('options');
        
        return invokeMethod(action, inputMap, outMap, options); 
    }
    public Boolean invokeMethod(String methodName,Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options){
        
        If(methodName == METHOD_GET_DUPLICATE_CONTACTS) {
            return getDuplicateContacts(inputMap,outMap,options);
        }
        else if(methodName == METHOD_CREATE_CONTACT_WITH_DUPLICATE)	{
            return createContactWithDuplicate(inputMap,outMap,options);
        }	
        else if(methodName == METHOD_UPDATE_CONTACT){
            return updateContact(inputMap,outMap,options);
        }
        return null;
        
    }
    private boolean getDuplicateContacts(Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options){
        Map<String, Object> contactDetails = ( Map<String, Object>)inputMap.get(NODE_CONTACT_DETAILS);
        System.debug('contactDetails=='+contactDetails);
        Contact c = new Contact();
        c.firstName 							= String.valueOf(contactDetails.get(NODE_CONTACT_FIRST_NAME));
        c.LastName 								= String.valueOf(contactDetails.get(NODE_CONTACT_LAST_NAME));
        c.email 								= String.valueOf(contactDetails.get(NODE_CONTACT_EMAIL));
        c.LeadSource                            ='Outbound Lead';
        
        
        List<Contact> contactList = new List<Contact>();
        contactList.add(c);
        
        List< Map<String,Object>> duplicateResponseList= Crt_Helper_DuplicateRule.getDuplicateResults(contactList);
        List< Map<String,Object>> hardDuplicateResponseList = new List< Map<String,Object>>();
        List< Map<String,Object>> softDuplicateResponseList = new List< Map<String,Object>>();
        for(Map<String,Object> duplicateResponse:duplicateResponseList){
            List<SObject> matchedResult = (List<SObject>)duplicateResponse.get('MatchedRecords');
            if(!matchedResult.isEmpty()){
                if(!Boolean.valueOf(duplicateResponse.get('AllowSave'))){
                    hardDuplicateResponseList.add(duplicateResponse);
                }
                else{
                    softDuplicateResponseList.add(duplicateResponse);
                }
            }
        }
        if(hardDuplicateResponseList.size()>0){
            softDuplicateResponseList.clear();
        }
        outMap.put('HardDuplicateResponse',hardDuplicateResponseList);
        outMap.put('SoftDuplicateResponse',softDuplicateResponseList);
        outMap.put('DuplicateResponse',duplicateResponseList);
        return true;
    }
    private boolean createContactWithDuplicate(Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options){
        Map<String, Object> contactDetails = ( Map<String, Object>)inputMap.get(NODE_CONTACT_DETAILS);
        Contact c = new Contact();
        c.firstName 							= String.valueOf(contactDetails.get(NODE_CONTACT_FIRST_NAME));
        c.LastName 								= String.valueOf(contactDetails.get(NODE_CONTACT_LAST_NAME));
        c.email 								= String.valueOf(contactDetails.get(NODE_CONTACT_EMAIL));
        c.accountId 							= String.valueOf(contactDetails.get(NODE_CONTACT_ACCOUNT_ID));
        c.salutation 							= String.valueOf(contactDetails.get(NODE_SALUTATION));
        c.Crt_Main_language__c 					= String.valueOf(contactDetails.get(NODE_LANGUAGE));
        c.phone					 				= String.valueOf(contactDetails.get(NODE_BUSINESS_PHONE));
        c.title 								= String.valueOf(contactDetails.get(NODE_JOB_TITLE));
        c.Crt_Seniority_Level__c 				= String.valueOf(contactDetails.get(NODE_SENIORITY_LEVEL));
        c.AssistantPhone 						= String.valueOf(contactDetails.get(NODE_MOBILE_PHONE));
        c.Crt_Notes__c	 						= String.valueOf(contactDetails.get(NODE_NOTES));
        Map<String,Object> addressDetails 		= (Map<String,Object>)contactDetails.get(NODE_ADDRESS_BLOCK);
        if(addressDetails!=null){
            c.MailingStreet 						= String.valueOf(addressDetails.get(NODE_MAILING_STREET));
            c.MailingPostalCode						= String.valueOf(addressDetails.get(NODE_MAILING_POSTAL_CODE));
            c.MailingCity	 						= String.valueOf(addressDetails.get(NODE_MAILING_CITY));
            c.MailingState	 						= String.valueOf(addressDetails.get(NODE_MAILING_STATE));
            c.MailingCountry 						= String.valueOf(addressDetails.get(NODE_MAILING_COUNTRY));    
        }
        c.Crt_Email_Last_Verification_Date__c 	= Date.today();
        c.Crt_Email_Status__c					= 'Valid';
        c.vlocity_cmt__Status__c				='Active';
        Map<String,Object> dbResponse =Crt_Helper_DuplicateRule.upsertDuplicateRecords(c,true);
        outMap.put('InsertResponse',dbResponse);
        return true;

    }
    private boolean updateContact(Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options){
        Map<String, Object> contactDetails = ( Map<String, Object>)inputMap.get(NODE_CONTACT_DETAILS);
        Contact c = new Contact();
        c.email                                 = String.valueOf(contactDetails.get(NODE_CONTACT_EMAIL));
        c.Id                                    = String.valueOf(inputMap.get(NODE_CONTACT_ID));
        c.Crt_Email_Status__c                   = String.valueOf(inputMap.get(NODE_EMAIL_STATUS));
        c.vlocity_cmt__Status__c                = String.valueOf(inputMap.get(NODE_CONTACT_STATUS));
        c.Crt_Invalid_Email_Address_Reason__c   = String.valueOf(inputMap.get(NODE_INVALID_EMAIL_REASON));
        c.Crt_Email_Last_Verification_Date__c 	= Date.today();
        Map<String,Object> dbResponse =Crt_Helper_DuplicateRule.upsertDuplicateRecords(c,false);
        outMap.put('InsertResponse',dbResponse);
        return true;
    }

    
}