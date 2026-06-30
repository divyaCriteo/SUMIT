/**
 * @description       : This class is used to Test and cover Crt_ContactDuplicateRemoteClass class 
 * @author            : Niladri Chakraborty(Salesforce)
 * @group             : 
 * @last modified on  : 10-18-2024
 * @last modified by  : Niladri Chakraborty(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   10-18-2024   Niladri Chakraborty(Salesforce)   Initial Version
**/
@IsTest 
private class Crt_ContactDuplicateRemoteClassTest {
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
   
   
    @testSetup
    static void insertTestData(){
        Contact cont = new contact(firstName = 'testFName', lastName ='testLName', email = 'test@testdata.com' );
        insert cont;
    }
    @IsTest
    static void testGetDuplicateContacts(){
        Map<String,Object> inputMap = new Map<String,Object>();
        Map<String,Object> outputtMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();

        Map<String,Object> contactDetails = new Map<String,Object>();
        contactDetails.put(NODE_CONTACT_FIRST_NAME,'testFName');
        contactDetails.put(NODE_CONTACT_LAST_NAME,'testLName');
        contactDetails.put(NODE_CONTACT_EMAIL,'test@testdata.com');
        inputMap.put(NODE_CONTACT_DETAILS,contactDetails);
        
        Map<String,Object> args = new Map<String,Object>();
        Crt_ContactDuplicateRemoteClass testClass = new Crt_ContactDuplicateRemoteClass();
		System.debug('inputMap '+inputMap);
        args.put('input',inputMap);
        args.put('output',outputtMap);
        args.put('options',options); 

        test.startTest();
        testClass.call(METHOD_GET_DUPLICATE_CONTACTS,args);
        System.assert(outputtMap.get('HardDuplicateResponse')!=null,METHOD_GET_DUPLICATE_CONTACTS+' method failed');
        test.stopTest();
    }
    @IsTest
    static void testCreateContactWithDuplicate(){
        Map<String,Object> inputMap = new Map<String,Object>();
        Map<String,Object> outputtMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();

        Map<String,Object> contactDetails = new Map<String,Object>();
        contactDetails.put(NODE_CONTACT_FIRST_NAME,'testFName');
        contactDetails.put(NODE_CONTACT_LAST_NAME,'testLName');
        contactDetails.put(NODE_CONTACT_EMAIL,'test1@testdata.com');
        contactDetails.put(NODE_SALUTATION,'Mr');
        contactDetails.put(NODE_LANGUAGE,'English');
        contactDetails.put(NODE_BUSINESS_PHONE,'12345678');
        contactDetails.put(NODE_JOB_TITLE,'');
        contactDetails.put(NODE_SENIORITY_LEVEL,'');
        contactDetails.put(NODE_MOBILE_PHONE,'');
        contactDetails.put(NODE_NOTES,'testFName');
        Map<String,Object> address =new Map<String,Object>();
        contactDetails.put(NODE_ADDRESS_BLOCK,address);
       
        address.put(NODE_MAILING_STREET,'testStreet');
        address.put(NODE_MAILING_POSTAL_CODE,'testPostal');
        address.put(NODE_MAILING_CITY,'testCity');
        address.put(NODE_MAILING_STATE,'testState');
        address.put(NODE_MAILING_COUNTRY,'testCountry');

        inputMap.put(NODE_CONTACT_DETAILS,contactDetails);

        inputMap.put(NODE_EMAIL_STATUS,'Valid');
        inputMap.put(NODE_CONTACT_STATUS,'Active');
        inputMap.put(NODE_INVALID_EMAIL_REASON,'');
        
        Map<String,Object> args = new Map<String,Object>();
        Crt_ContactDuplicateRemoteClass testClass = new Crt_ContactDuplicateRemoteClass();
		System.debug('inputMap '+inputMap);
        args.put('input',inputMap);
        args.put('output',outputtMap);
        args.put('options',options);
        test.startTest();
        testClass.call(METHOD_CREATE_CONTACT_WITH_DUPLICATE,args);
        System.assert(outputtMap.get('InsertResponse')!=null,METHOD_CREATE_CONTACT_WITH_DUPLICATE+' method failed');
        test.stopTest();
    }
    @IsTest
    static void testUpdateContact(){

        Contact c = [SELECT id from contact where email ='test@testdata.com'];


        Map<String,Object> inputMap = new Map<String,Object>();
        Map<String,Object> outputtMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();

        Map<String,Object> contactDetails = new Map<String,Object>();
        contactDetails.put(NODE_CONTACT_FIRST_NAME,'testFName');
        contactDetails.put(NODE_CONTACT_LAST_NAME,'testLName');
        contactDetails.put(NODE_CONTACT_EMAIL,'test1@testdata.com');
        inputMap.put(NODE_CONTACT_DETAILS,contactDetails);
        inputMap.put(NODE_EMAIL_STATUS,'InValid');
        inputMap.put(NODE_CONTACT_STATUS,'Active');
        inputMap.put(NODE_INVALID_EMAIL_REASON,'test');
        inputMap.put(NODE_CONTACT_ID,c.Id);

        Map<String,Object> args = new Map<String,Object>();
        Crt_ContactDuplicateRemoteClass testClass = new Crt_ContactDuplicateRemoteClass();
		System.debug('inputMap '+inputMap);
        args.put('input',inputMap);
        args.put('output',outputtMap);
        args.put('options',options);
        test.startTest();
        testClass.call(METHOD_UPDATE_CONTACT,args);
        System.assert(outputtMap.get('InsertResponse')!=null,METHOD_UPDATE_CONTACT+' method failed');
        test.stopTest();

    }
}