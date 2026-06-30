/**
* @description       : This class is used to test and cover Crt_ConvertLead class 
* @author            : Dinesh Kumar Voonna(Salesforce)
* @group             : 
* @last modified on  : 28-04-2025
* @last modified by  : Sourabh Patel(LTIMindtree)
* Modifications Log
* Ver   Date         Author                            Modification
* 1.0   10-10-2024   Dinesh Kumar Voonna(Salesforce)   Initial Version
**/
@isTest
public class Crt_ConvertLeadTest {
    @testSetup
    static void insertTestData(){
        Id indirectAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
        Id businessAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Business_Account').getRecordTypeId();
        PriceBook2 pricebk = new PriceBook2(Name = 'CMax',
                                            Description = 'This pricebook is dedicated to all CGrowth products & related fees',
                                            IsActive = true
                                           );
        insert pricebk;
        
        Account testAccountL1 = new Account(RecordTypeId = indirectAccount,
                                            Crt_Client_Name__c='TestAccountL1',
                                            Crt_Platform__c = 'Multiplatform',
                                            Crt_Client_Type__c = 'Agency',
                                            Crt_Client_Sub_type__c = 'HoldCo’s',
                                            Crt_Client_Status__c = 'New',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN',
                                            Crt_Account_Level__c = 'L1');
        Insert testAccountL1;
        
        Account testAccountL2 = new Account(RecordTypeId = businessAccount,
                                            Name = 'BA L2',
                                            Crt_Client_Name__c='TestAccountL2',
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Type__c = 'Partner',
                                            Crt_Client_Sub_type__c = 'Reseller',
                                            Crt_Client_Status__c = 'New',
                                            Website = 'www.testL2.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200010',
                                            Crt_Sub_Vertical__c = '65',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'AU',
                                            Crt_Account_Level__c = 'L2');
        Insert testAccountL2;
        Contact contactToReturn = new Contact(
            Email = 'testff.tttest@trrrest.com',
            FirstName = 'Test',
            LastName = 'Contact'
        );
        insert contactToReturn;
        
        Lead testLead = new Lead(Crt_Unique_Visitors__c = 'Under 50,000',
                                 Email='testemail@testemail.com', 
                                 FirstName='testFirstName',
                                 LastName='testLastName',
                                 Company='Test Company',
                                 Title='STC',
                                 Crt_Lead_Source_Detail__c='Social Media',
                                 Crt_Newsletters_aba__c = true,
                                 Crt_Marketing_Source__c = 'EClerx',
                                 Crt_Criteo_Products_aba__c  = true,
                                 Crt_Webinars_and_Events_aba__c  = true,
                                 Crt_Industry_Information_aba__c = true,
                                 LeadSource='Outbound Lead',
                                 Salutation='Mr.',
                                 Status='Sales Qualified Lead',
                                 Website='https://test67.com',
                                 Crt_Lead_Country__c='FR',
                                 Crt_Seniority_Level__c='Expert /Sales',
                                 CurrencyIsoCode='EUR',
                                 Crt_Main_Language__c='English',
                                 Crt_Region__c='EMEA',
                                 Crt_Client_Sub_Type__c='Advertiser',
                                 Crt_Client_Type__c='Advertiser',
                                 Crt_Vertical__c='200009',
                                 Crt_Sub_Vertical__c='159',
                                 Crt_Sector__c='1',
                                 Crt_No_of_Employees__c='51 to 250',
                                 Phone='1234567890',
                                 Street='testStreet',
                                 City='testCity',
                                 State='Alaska',
                                 Country='United States',
                                 PostalCode='12345',
                                 AnnualRevenue=12345,
                                 Crt_UTM_Medium__c ='Test1',
                                 Crt_UTM_Campaign__c = 'Test2',
                                 Crt_UTM_Source__c = 'Test3',
                                 Crt_UTM_Paid_Media_detail__c = 'Test4',    
                                 Crt_UTM_Content__c = 'Test5',
                                 /**************SF1-24408**************/
                                 Crt_UTM_campaign_dynamic__c = 'Test6',
                                 Crt_UTM_content_dynamic__c = 'Test7',
                                 Crt_UTM_medium_dynamic__c ='Test8',
                                 Crt_UTM_paid_media_detail_dynamic__c ='Test9',
                                 Crt_UTM_source_dynamic__c='Test10',
                                 Crt_UTM_term_dynamic__c ='Test11',
                                 Crt_Consent_Confirmation_Email_Sent_aba__c= false,
                                 Crt_Request_Email_Opt_Out__c=false,
                                 Crt_MQL__c= false,
                                 Crt_Exp_Managing_Platform_Campaigns__c= false,
                                 pi__pardot_hard_bounced__c=false,
                                 Crt_Self_Attributed_Source__c='Test' ,
                                 Crt_Product_Interest__c='Criteo Customer Retention' ,
                                 Crt_Consent_Grounds__c='Legitimate Interest',
                                 Crt_Consent_Grounds_Date__c= Date.today() ,
                                 Crt_Department__c='IT',
                                 Crt_device_id__c='12345',
                                 Crt_Marketing_Source_Date__c=Date.today(),
                                 Crt_ReEngagement_date__c= Date.today(),
                                 Crt_Expected_Criteo_Campaign_Start_Date__c=Date.today()
                                 /**************SF1-24408**************/
                                 
                                 
                                );
        insert testLead;   
        
        Lead testLeadAgency = new Lead(Crt_Unique_Visitors__c = 'Under 50,000',
                                       Email='testemail123@testemail.com', 
                                       FirstName='testFirstTestName',
                                       LastName='testLastTestName',
                                       Company='Test Company',
                                       Title='STC',
                                       Crt_Lead_Source_Detail__c='Social Media',
                                       Crt_Newsletters_aba__c = true,
                                       Crt_Marketing_Source__c = 'EClerx',
                                       Crt_Criteo_Products_aba__c  = true,
                                       Crt_Webinars_and_Events_aba__c  = true,
                                       Crt_Industry_Information_aba__c = true,
                                       LeadSource='Outbound Lead',
                                       Salutation='Mr.',
                                       Status='Sales Qualified Lead',
                                       Website='https://test67.com',
                                       Crt_Lead_Country__c='FR',
                                       Crt_Seniority_Level__c='Expert /Sales',
                                       CurrencyIsoCode='EUR',
                                       Crt_Main_Language__c='English',
                                       Crt_Region__c='EMEA',
                                       Crt_Client_Sub_Type__c='HoldCo’s',
                                       Crt_Client_Type__c='Agency',
                                       Crt_Vertical__c='200009',
                                       Crt_Sub_Vertical__c='159',
                                       Crt_Sector__c='1',
                                       Crt_No_of_Employees__c='51 to 250',
                                       Phone='1234567890',
                                       Street='testStreet',
                                       City='testCity',
                                       Country='United States',
                                       PostalCode='12345',
                                       AnnualRevenue=12345,
                                       Crt_Agency__c = testAccountL1.Id
                                       
                                       
                                      );
        insert testLeadAgency; 
    }
    
    @isTest
    static void testCreateAccConOpp() {
        Map<String,Object> inputMap = new Map<String,Object>();
        Map<String,Object> outputtMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();
        Test.startTest();
        Lead qLead = [select id,Crt_Unique_Visitors__c,Email,FirstName,LastName,Company,Title,Crt_Lead_Source_Detail__c,Crt_Newsletters_aba__c,Crt_Marketing_Source__c,Crt_Criteo_Products_aba__c,Crt_Webinars_and_Events_aba__c,Crt_Industry_Information_aba__c,LeadSource,Salutation,Status,Website,Crt_Lead_Country__c,OwnerId,Phone,Street,City,Country,AnnualRevenue,Crt_No_of_Employees__c,
                      Crt_Seniority_Level__c,CurrencyIsoCode,Crt_Main_Language__c,Crt_Region__c,Crt_Client_Sub_Type__c,Crt_Client_Type__c,Crt_Vertical__c,Crt_Sub_Vertical__c,Crt_Sector__c,State,PostalCode,Crt_utm_campaign__c,Crt_utm_content__c,
                      Crt_utm_medium__c,Crt_utm_source__c,Crt_utm_term__c, Industry, Crt_Agency__c,Crt_Advertising_Budget__c,Crt_Agency_International_Network__c,Crt_No_of_Offices_Agency__c,Crt_utm_Paid_Media_Detail__c,Crt_Sales__c,
                      Crt_UTM_campaign_dynamic__c,Crt_UTM_content_dynamic__c,Crt_UTM_medium_dynamic__c,Crt_UTM_paid_media_detail_dynamic__c,Crt_UTM_source_dynamic__c,Crt_UTM_term_dynamic__c,Crt_Consent_Confirmation_Email_Sent_aba__c,
                      Crt_Request_Email_Opt_Out__c,Crt_MQL__c,Crt_Exp_Managing_Platform_Campaigns__c,pi__pardot_hard_bounced__c,Crt_AgencyProductInterest__c,Crt_Consent_Grounds__c,Crt_Consent_Grounds_Date__c,Crt_Marketing_Source_Date__c,Crt_Department__c,
                      Crt_Device_ID__c,Crt_Email_Status__c,Fax,Crt_Marketing_Unique_ID__c,Crt_Product_Interest__c,Crt_Self_Attributed_Source__c,Crt_Self_Attributed_Source_Normalized__c,Crt_ReEngagement_date__c,Crt_Expected_Criteo_Campaign_Start_Date__c
                      from lead WHERE Crt_Client_Type__c = 'Advertiser'];
        Account indirectOperationAccount = [SELECT Id,Crt_Client_Name__c FROM Account WHERE Crt_Client_Name__c ='TestAccountL1'];
        Account L2Account = [SELECT Id,Crt_Client_Name__c FROM Account WHERE Crt_Client_Name__c ='TestAccountL2'];
        
        Map<String,Object> createAccount = new Map<String,Object>();
        createAccount.put(Crt_ConvertLead.NODE_COMPANY_NAME,qLead.Company);
        createAccount.put(Crt_ConvertLead.NODE_PLATFORM,'CMax');
        createAccount.put(Crt_ConvertLead.NODE_SECTOR,qLead.Crt_Sector__c);
        createAccount.put(Crt_ConvertLead.NODE_CLIENT_TYPE,qLead.Crt_Client_Type__c);
        createAccount.put(Crt_ConvertLead.NODE_VERTICAL,qLead.Crt_Vertical__c);
        createAccount.put(Crt_ConvertLead.NODE_CLIENT_SUBTYPE,qLead.Crt_Client_Sub_Type__c);
        createAccount.put(Crt_ConvertLead.NODE_CLIENT_SEGMENT,'Brands L');
        createAccount.put(Crt_ConvertLead.NODE_SUB_VERTICAL,qLead.Crt_Sub_Vertical__c);
        createAccount.put(Crt_ConvertLead.NODE_REGION,qLead.Crt_Region__c);
        createAccount.put(Crt_ConvertLead.NODE_WEBSITE, qLead.Website);
        createAccount.put(Crt_ConvertLead.NODE_COUNTRY,qLead.Crt_Lead_Country__c);
        createAccount.put(Crt_ConvertLead.NODE_CAMP_CURRENCY,qLead.CurrencyIsoCode);
        createAccount.put(Crt_ConvertLead.NODE_ACC_LEVEL,'L1');
        createAccount.put(Crt_ConvertLead.NODE_CLIENT_STATUS,'Prospect');
        createAccount.put(Crt_ConvertLead.NODE_ACC_VALIDATION,'Not validated');
        createAccount.put(Crt_ConvertLead.NODE_ACC_RECORDTYPE_NAME,'Crt_RT_Account_Direct_Operation_Account');
        createAccount.put(Crt_ConvertLead.NODE_TOTAL_EMPLOYEES,qLead.Crt_No_of_Employees__c);
        createAccount.put(Crt_ConvertLead.NODE_SHIP_STREET,qLead.Street);
        createAccount.put(Crt_ConvertLead.NODE_SHIP_STATE,qLead.State);
        createAccount.put(Crt_ConvertLead.NODE_SHIP_COUNTRY,qLead.country);
        createAccount.put(Crt_ConvertLead.NODE_SHIP_POSTAL,qLead.postalcode);
        createAccount.put(Crt_ConvertLead.NODE_SHIP_CITY,qLead.city);
        createAccount.put(Crt_ConvertLead.NODE_ANN_REVENUE,qLead.AnnualRevenue);
        createAccount.put(Crt_ConvertLead.NODE_UNIQ_VISITORS,qLead.Crt_Unique_Visitors__c);
        createAccount.put(Crt_ConvertLead.NODE_OWNERID,qLead.OwnerId);
        createAccount.put(Crt_ConvertLead.NODE_EXISTING_ACCID,'');
        createAccount.put(Crt_ConvertLead.NODE_PARENT,L2Account.Id);
        createAccount.put(Crt_ConvertLead.NODE_CUSTOM_PARENT,L2Account.Id);
        inputMap.put(Crt_ConvertLead.NODE_ACCOUNT_DETAILS,createAccount);
        
        
        
        Map<String,Object> updateLead = new Map<String,Object>();
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_MEDIUM,qLead.Crt_utm_medium__c );
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_CAMPAIGN, qLead.Crt_utm_campaign__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_SOURCE,qLead.Crt_utm_source__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_PAID_MEDIA,qLead.Crt_utm_Paid_Media_Detail__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_CONTENT,qLead.Crt_utm_content__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_INDUSTRY,qLead.Industry);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_CLIENT_AGENCY,qLead.Crt_Agency__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_ADVERTISING_BUDGET,qLead.Crt_Advertising_Budget__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_INTERNATIONAL_NETWORK,qLead.Crt_Agency_International_Network__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_OFFICE_AGENCY,qLead.Crt_No_of_Offices_Agency__c);
        updateLead.put(Crt_ConvertLead.NODE_SALES,qLead.Crt_Sales__c);
        /**************SF1-24408**************/
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_CAMPAIGN_DYNAMIC,qLead.Crt_utm_campaign_dynamic__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_CONTENT_DYNAMIC,qLead.Crt_utm_content_dynamic__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_MEDIUM_DYNAMIC,qLead.Crt_utm_medium_dynamic__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_PAID_MEDIA_DETAIL_DYNAMIC,qLead.Crt_utm_Paid_Media_Detail_dynamic__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_SOURCE_DYNAMIC,qLead.Crt_utm_source_dynamic__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_TERM_DYNAMIC,qLead.Crt_utm_term_dynamic__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_ACCOUNT_ENGAGEMENT_HARD_BOUNCED,qLead.pi__pardot_hard_bounced__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_AGENCY_PRODUCT_INTEREST,qLead.Crt_Product_Interest__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_CONSENT_GROUNDS,qLead.Crt_Consent_Grounds__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_CONSENT_GROUNDS_DATE,qLead.Crt_Consent_Grounds_Date__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_DEVICE_ID,qLead.Crt_device_id__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_PRODUCT_INTEREST, 'Retail media for Brands');
        updateLead.put(Crt_ConvertLead.NODE_LEAD_MQL, false);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_PARDOT_SOURCE, 'test source');
        updateLead.put(Crt_ConvertLead.NODE_LEAD_REQUEST_EMAIL_OPT_OUT, true);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_SEND_CONSENT_CONFIRMATION_EMAIL, true); 
        updateLead.put(Crt_ConvertLead.NODE_LEAD_DEPARTMENT,'Marketing');
        updateLead.put(Crt_ConvertLead.NODE_LEAD_DATA_SOURCE_DATE, System.Today());
        updateLead.put(Crt_ConvertLead.NODE_LEAD_MQL_MOST_RECENT_DATE, System.Today());
        updateLead.put(Crt_ConvertLead.NODE_LEAD_MQL_TIMESTAMP, System.now());
        updateLead.put(Crt_ConvertLead.NODE_LEAD_ReEngagement_Date,System.Today());
        updateLead.put(Crt_ConvertLead.NODE_LEAD_EXPECTED_CRITEO_CAMPAIGN_START_DATE, System.Today());
        updateLead.put(Crt_ConvertLead.NODE_LEAD_EXPERIENCE_MANAGING_PLATFORM_CAMPAIGNS, true);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_SOURCE_DETAIL, 'Other');
        updateLead.put(Crt_ConvertLead.NODE_NEWSLETTERS, qLead.Crt_Newsletters_aba__c);
        updateLead.put(Crt_ConvertLead.NODE_MARKETING_SOURCE, qLead.Crt_Marketing_Source__c);
        updateLead.put(Crt_ConvertLead.NODE_CRITEO_PRODUCTS, qLead.Crt_Criteo_Products_aba__c);
        updateLead.put(Crt_ConvertLead.NODE_WEBINARS_EVENTS, qLead.Crt_Webinars_and_Events_aba__c);
        updateLead.put(Crt_ConvertLead.NODE_INDUSTRY_INFORMATION, qLead.Crt_Industry_Information_aba__c);
        
        
        updateLead.put(Crt_ConvertLead.NODE_MAILING_STREET, 'testStreet1'); 
        updateLead.put(Crt_ConvertLead.NODE_MAILING_CITY, 'testCity1'); 
        updateLead.put(Crt_ConvertLead.NODE_MAILING_POSTAL_CODE, '23456'); 
        updateLead.put(Crt_ConvertLead.NODE_MAILING_STATE, 'Arizona'); 
        updateLead.put(Crt_ConvertLead.NODE_MAILING_COUNTRY, 'Canada');
        
        /**************SF1-24408**************/
        inputMap.put(Crt_ConvertLead.NODE_LEAD_EXISTING_DETAILS,updateLead);
        inputMap.put(Crt_ConvertLead.NODE_LEADID,qLead.Id);
        
        Map<String,Object> createContact = new Map<String,Object>();
        createContact.put(Crt_ConvertLead.NODE_OWNERID,qLead.OwnerId);
        createContact.put(Crt_ConvertLead.NODE_ACCOUNTID,L2Account.Id);
        createContact.put(Crt_ConvertLead.NODE_CONTACT_FIRST_NAME,qLead.FirstName);
        createContact.put(Crt_ConvertLead.NODE_CONTACT_LAST_NAME,qLead.LastName);
        createContact.put(Crt_ConvertLead.NODE_CONTACT_EMAIL,'testemail2@testemail.com');
        createContact.put(Crt_ConvertLead.NODE_SALUTATION,qLead.Salutation);
        createContact.put(Crt_ConvertLead.NODE_LANGUAGE,qLead.Crt_Main_Language__c);
        createContact.put(Crt_ConvertLead.NODE_BUSINESS_PHONE,qLead.Phone);
        createContact.put(Crt_ConvertLead.NODE_JOB_TITLE,qLead.Title);
        createContact.put(Crt_ConvertLead.NODE_SENIORITY_LEVEL,qLead.Crt_Seniority_Level__c);
        createContact.put(Crt_ConvertLead.NODE_MOBILE_PHONE,qLead.Phone);
        createContact.put(Crt_ConvertLead.NODE_NOTES,'Test Note');
        createContact.put(Crt_ConvertLead.NODE_MAILING_STREET,qLead.street);
        createContact.put(Crt_ConvertLead.NODE_MAILING_POSTAL_CODE,qLead.postalcode);
        createContact.put(Crt_ConvertLead.NODE_MAILING_CITY,qLead.city);
        createContact.put(Crt_ConvertLead.NODE_MAILING_STATE,qLead.state);
        createContact.put(Crt_ConvertLead.NODE_MAILING_COUNTRY,qLead.country);
        createContact.put(Crt_ConvertLead.NODE_EXISTING_CONID,'');/*
createContact.put(Crt_ConvertLead.NODE_LEAD_AGENCY,indirectOperationAccount.Id);
createContact.put(Crt_ConvertLead.NODE_AGENCY_CONTACT,'Yes');*/
        /**************SF1-24408**************/
        createContact.put(Crt_ConvertLead.NODE_LEAD_ACCOUNT_ENGAGEMENT_HARD_BOUNCED,qLead.pi__pardot_hard_bounced__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_AGENCY_PRODUCT_INTEREST,qLead.Crt_Product_Interest__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_CONSENT_GROUNDS,qLead.Crt_Consent_Grounds__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_CONSENT_GROUNDS_DATE,qLead.Crt_Consent_Grounds_Date__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_DATA_SOURCE_DATE,qLead.Crt_Marketing_Source_Date__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_DEPARTMENT,qLead.Crt_Department__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_DEVICE_ID,qLead.Crt_device_id__c);
        //createContact.put(Crt_ConvertLead.NODE_LEAD_EMAIL_STATUS,qLead.Crt_Email_Status__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_FAX,qLead.Phone);
        createContact.put(Crt_ConvertLead.NODE_LEAD_MARKETNG_UNIQUE_ID,qLead.Crt_device_id__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_MQL,qLead.Crt_MQL__c);
        createContact.put(Crt_ConvertLead.NODE_NEWSLETTERS, qLead.Crt_Newsletters_aba__c);
        createContact.put(Crt_ConvertLead.NODE_MARKETING_SOURCE, qLead.Crt_Marketing_Source__c);
        createContact.put(Crt_ConvertLead.NODE_CRITEO_PRODUCTS, qLead.Crt_Criteo_Products_aba__c);
        createContact.put(Crt_ConvertLead.NODE_WEBINARS_EVENTS, qLead.Crt_Webinars_and_Events_aba__c);
        createContact.put(Crt_ConvertLead.NODE_INDUSTRY_INFORMATION, qLead.Crt_Industry_Information_aba__c);
        
        /**************SF1-24408**************/
        inputMap.put(Crt_ConvertLead.NODE_CONTACT_DETAILS,createContact);
        
        Map<String,Object> createOpportunity = new Map<String,Object>();
        createOpportunity.put(Crt_ConvertLead.NODE_OWNERID,qLead.OwnerId);
        createOpportunity.put(Crt_ConvertLead.NODE_EXISTING_OPPID,'');
        createOpportunity.put(Crt_ConvertLead.NODE_DEAL_CLOSED_DATE,'2025-01-18');
        createOpportunity.put(Crt_ConvertLead.NODE_FORECAST_CATEGORY,'Pipeline');
        createOpportunity.put(Crt_ConvertLead.NODE_LEAD_SOURCE,qLead.LeadSource);
        createOpportunity.put(Crt_ConvertLead.NODE_AGENCY_ID,qLead.Crt_Agency__c);
        createOpportunity.put(Crt_ConvertLead.NODE_OPP_CURRENCYCODE,qLead.CurrencyIsoCode);
        createOpportunity.put(Crt_ConvertLead.NODE_OPP_NAME_SUFFIX,'suffix');
        createOpportunity.put(Crt_ConvertLead.NODE_OPP_SOURCE,'Marketing Lead');
        createOpportunity.put(Crt_ConvertLead.NODE_PROBABILITY,10);
        createOpportunity.put(Crt_ConvertLead.NODE_STAGE,'Prospect Identified');
        createOpportunity.put(Crt_ConvertLead.NODE_SUB_STAGE,'');
        createOpportunity.put(Crt_ConvertLead.NODE_COMPETITORS,'');
        createOpportunity.put(Crt_ConvertLead.NODE_EXP_LAUNCH_DATE,'');
        createOpportunity.put(Crt_ConvertLead.NODE_ESTIMATED_AMOUNT,'');
        createOpportunity.put(Crt_ConvertLead.NODE_PITCH_EFFORT,'Meta pitch');
        createOpportunity.put(Crt_ConvertLead.NODE_OPP_CON_ROLE,'Business User');
        inputMap.put(Crt_ConvertLead.NODE_OPPORTUNITY_DETAILS,createOpportunity);
        
        Map<String,Object> createACR = new Map<String,Object>();
        createACR.put(Crt_ConvertLead.NODE_INFLUENCER_LEVEL,'Influencer');
        createACR.put(Crt_ConvertLead.NODE_REL_STRENGTH,'Strong');
        createACR.put(Crt_ConvertLead.NODE_ROLES,'Commercial;Agency Contact');
        createACR.put(Crt_ConvertLead.NODE_ACR_ID,'');
        inputMap.put(Crt_ConvertLead.NODE_ACR_DETAILS,createACR);
        
        Map<String,Object> args = new Map<String,Object>();
        Crt_ConvertLead testClass = new Crt_ConvertLead();
        args.put('input',inputMap);
        args.put('output',outputtMap);
        args.put('options',options);

        testClass.call(Crt_ConvertLead.METHOD_CONVERT_LEAD,args);
        testClass.call(Crt_ConvertLead.METHOD_UPDATE_OPP_CON_ROLE,args);
        Assert.isNotNull(createContact.get(Crt_ConvertLead.NODE_ACCOUNTID),'Account should be created');
        Test.stopTest();
    }
    
    @isTest
    static void testAgencyLeadConvert() { 
        Map<String,Object> inputMap = new Map<String,Object>();
        Map<String,Object> outputtMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();
        Test.startTest();
        Lead qLead = [select id,Crt_Unique_Visitors__c,Email,FirstName,LastName,Company,Title,Crt_Lead_Source_Detail__c,Crt_Newsletters_aba__c,Crt_Marketing_Source__c,Crt_Criteo_Products_aba__c,Crt_Webinars_and_Events_aba__c,Crt_Industry_Information_aba__c,LeadSource,Salutation,Status,Website,Crt_Lead_Country__c,OwnerId,Phone,Street,City,Country,AnnualRevenue,Crt_No_of_Employees__c,
                      Crt_Seniority_Level__c,CurrencyIsoCode,Crt_Main_Language__c,Crt_Region__c,Crt_Client_Sub_Type__c,Crt_Client_Type__c,Crt_Vertical__c,Crt_Sub_Vertical__c,Crt_Sector__c,State,PostalCode,Crt_Agency__c
                      from lead WHERE Crt_Client_Type__c = 'Advertiser'];
        Account indirectOperationAccount = [SELECT Id,Crt_Client_Name__c FROM Account WHERE Crt_Client_Name__c ='TestAccountL1'];
        Account L2Account = [SELECT Id,Crt_Client_Name__c FROM Account WHERE Crt_Client_Name__c ='TestAccountL2'];
        Map<String,Object> createAccount = new Map<String,Object>();
        createAccount.put(Crt_ConvertLead.NODE_COMPANY_NAME,qLead.Company);
        createAccount.put(Crt_ConvertLead.NODE_PLATFORM,'CMax');
        createAccount.put(Crt_ConvertLead.NODE_SECTOR,qLead.Crt_Sector__c);
        createAccount.put(Crt_ConvertLead.NODE_CLIENT_TYPE,qLead.Crt_Client_Type__c);
        createAccount.put(Crt_ConvertLead.NODE_VERTICAL,qLead.Crt_Vertical__c);
        createAccount.put(Crt_ConvertLead.NODE_CLIENT_SUBTYPE,qLead.Crt_Client_Sub_Type__c);
        createAccount.put(Crt_ConvertLead.NODE_CLIENT_SEGMENT,'Brands L');
        createAccount.put(Crt_ConvertLead.NODE_SUB_VERTICAL,qLead.Crt_Sub_Vertical__c);
        createAccount.put(Crt_ConvertLead.NODE_REGION,qLead.Crt_Region__c);
        createAccount.put(Crt_ConvertLead.NODE_WEBSITE, qLead.Website);
        createAccount.put(Crt_ConvertLead.NODE_COUNTRY,qLead.Crt_Lead_Country__c);
        createAccount.put(Crt_ConvertLead.NODE_CAMP_CURRENCY,qLead.CurrencyIsoCode);
        createAccount.put(Crt_ConvertLead.NODE_ACC_LEVEL,'L1');
        createAccount.put(Crt_ConvertLead.NODE_CLIENT_STATUS,'Prospect');
        createAccount.put(Crt_ConvertLead.NODE_ACC_VALIDATION,'Not validated');
        createAccount.put(Crt_ConvertLead.NODE_ACC_RECORDTYPE_NAME,'Crt_RT_Account_Direct_Operation_Account');
        createAccount.put(Crt_ConvertLead.NODE_TOTAL_EMPLOYEES,qLead.Crt_No_of_Employees__c);
        createAccount.put(Crt_ConvertLead.NODE_SHIP_STREET,qLead.Street);
        createAccount.put(Crt_ConvertLead.NODE_SHIP_STATE,qLead.State);
        createAccount.put(Crt_ConvertLead.NODE_SHIP_COUNTRY,qLead.country);
        createAccount.put(Crt_ConvertLead.NODE_SHIP_POSTAL,qLead.postalcode);
        createAccount.put(Crt_ConvertLead.NODE_SHIP_CITY,qLead.city);
        createAccount.put(Crt_ConvertLead.NODE_ANN_REVENUE,qLead.AnnualRevenue);
        createAccount.put(Crt_ConvertLead.NODE_UNIQ_VISITORS,qLead.Crt_Unique_Visitors__c);
        createAccount.put(Crt_ConvertLead.NODE_OWNERID,qLead.OwnerId);
        createAccount.put(Crt_ConvertLead.NODE_EXISTING_ACCID,''); 
        createAccount.put(Crt_ConvertLead.NODE_PARENT,L2Account.Id);
        createAccount.put(Crt_ConvertLead.NODE_CUSTOM_PARENT,L2Account.Id);          
        inputMap.put(Crt_ConvertLead.NODE_ACCOUNT_DETAILS,createAccount);
        inputMap.put(Crt_ConvertLead.NODE_LEADID,qLead.Id);        
        //   inputMap.put(Crt_ConvertLead.NODE_LEAD_EXISTING_DETAILS, qLead);        
        Map<String,Object> createContact = new Map<String,Object>();
        createContact.put(Crt_ConvertLead.NODE_OWNERID,qLead.OwnerId);
        createContact.put(Crt_ConvertLead.NODE_ACCOUNTID,L2Account.Id);
        createContact.put(Crt_ConvertLead.NODE_CONTACT_FIRST_NAME,qLead.FirstName);
        createContact.put(Crt_ConvertLead.NODE_CONTACT_LAST_NAME,qLead.LastName);
        createContact.put(Crt_ConvertLead.NODE_CONTACT_EMAIL,'testemail2@testemail.com');
        createContact.put(Crt_ConvertLead.NODE_SALUTATION,qLead.Salutation);
        createContact.put(Crt_ConvertLead.NODE_LANGUAGE,qLead.Crt_Main_Language__c);
        createContact.put(Crt_ConvertLead.NODE_BUSINESS_PHONE,qLead.Phone);
        createContact.put(Crt_ConvertLead.NODE_JOB_TITLE,qLead.Title);
        createContact.put(Crt_ConvertLead.NODE_SENIORITY_LEVEL,qLead.Crt_Seniority_Level__c);
        createContact.put(Crt_ConvertLead.NODE_MOBILE_PHONE,qLead.Phone);
        createContact.put(Crt_ConvertLead.NODE_NOTES,'Test Note');
        createContact.put(Crt_ConvertLead.NODE_MAILING_STREET,qLead.street);
        createContact.put(Crt_ConvertLead.NODE_MAILING_POSTAL_CODE,qLead.postalcode);
        createContact.put(Crt_ConvertLead.NODE_MAILING_CITY,qLead.city);
        createContact.put(Crt_ConvertLead.NODE_MAILING_STATE,qLead.state);
        createContact.put(Crt_ConvertLead.NODE_MAILING_COUNTRY,qLead.country);
        createContact.put(Crt_ConvertLead.NODE_EXISTING_CONID,'');
        createContact.put(Crt_ConvertLead.NODE_LEAD_AGENCY,indirectOperationAccount.Id);
        createContact.put(Crt_ConvertLead.NODE_AGENCY_CONTACT,'Yes');
        createContact.put(Crt_ConvertLead.NODE_NEWSLETTERS, qLead.Crt_Newsletters_aba__c);
        createContact.put(Crt_ConvertLead.NODE_MARKETING_SOURCE, qLead.Crt_Marketing_Source__c);
        createContact.put(Crt_ConvertLead.NODE_CRITEO_PRODUCTS, qLead.Crt_Criteo_Products_aba__c);
        createContact.put(Crt_ConvertLead.NODE_WEBINARS_EVENTS, qLead.Crt_Webinars_and_Events_aba__c);
        createContact.put(Crt_ConvertLead.NODE_INDUSTRY_INFORMATION, qLead.Crt_Industry_Information_aba__c);
        inputMap.put(Crt_ConvertLead.NODE_CONTACT_DETAILS,createContact);
        
        Map<String,Object> createOpportunity = new Map<String,Object>();
        createOpportunity.put(Crt_ConvertLead.NODE_OWNERID,qLead.OwnerId);
        createOpportunity.put(Crt_ConvertLead.NODE_EXISTING_OPPID,'');
        createOpportunity.put(Crt_ConvertLead.NODE_DEAL_CLOSED_DATE,'2025-01-18');
        createOpportunity.put(Crt_ConvertLead.NODE_FORECAST_CATEGORY,'Pipeline');
        createOpportunity.put(Crt_ConvertLead.NODE_LEAD_SOURCE,qLead.LeadSource);
        createOpportunity.put(Crt_ConvertLead.NODE_AGENCY_ID,qLead.Crt_Agency__c);
        createOpportunity.put(Crt_ConvertLead.NODE_OPP_CURRENCYCODE,qLead.CurrencyIsoCode);
        createOpportunity.put(Crt_ConvertLead.NODE_OPP_NAME_SUFFIX,'suffix');
        createOpportunity.put(Crt_ConvertLead.NODE_OPP_SOURCE,'Marketing Lead');
        createOpportunity.put(Crt_ConvertLead.NODE_PROBABILITY,10);
        createOpportunity.put(Crt_ConvertLead.NODE_STAGE,'Prospect Identified');
        createOpportunity.put(Crt_ConvertLead.NODE_SUB_STAGE,'');
        createOpportunity.put(Crt_ConvertLead.NODE_COMPETITORS,'');
        createOpportunity.put(Crt_ConvertLead.NODE_EXP_LAUNCH_DATE,'');
        createOpportunity.put(Crt_ConvertLead.NODE_ESTIMATED_AMOUNT,'');
        createOpportunity.put(Crt_ConvertLead.NODE_PITCH_EFFORT,'Meta pitch');
        createOpportunity.put(Crt_ConvertLead.NODE_OPP_CON_ROLE,'Business User');
        createOpportunity.put(Crt_ConvertLead.NODE_EXP_LAUNCH_DATE,String.valueOf(Date.today()));
        inputMap.put(Crt_ConvertLead.NODE_OPPORTUNITY_DETAILS,createOpportunity);
        
        Map<String,Object> createACR = new Map<String,Object>();
        createACR.put(Crt_ConvertLead.NODE_INFLUENCER_LEVEL,'Influencer');
        createACR.put(Crt_ConvertLead.NODE_REL_STRENGTH,'Strong');
        createACR.put(Crt_ConvertLead.NODE_ROLES,'Commercial;Agency Contact');
        createACR.put(Crt_ConvertLead.NODE_ACR_ID,'');
        inputMap.put(Crt_ConvertLead.NODE_ACR_DETAILS,createACR);
        
        
        Map<String,Object> args = new Map<String,Object>();
        Crt_ConvertLead testClass = new Crt_ConvertLead();
        args.put('input',inputMap);
        args.put('output',outputtMap);
        args.put('options',options);

        testClass.call(Crt_ConvertLead.METHOD_CONVERT_LEAD,args);
        testClass.call(Crt_ConvertLead.METHOD_UPDATE_OPP_CON_ROLE,args);
        // Crt_ConvertLead.updateLead(qLead.Id, accountDetails,contactDetails ,leadExistingDetails, outputtMap, options);
        Assert.isNotNull(createContact.get(Crt_ConvertLead.NODE_ACCOUNTID),'Account should be created');
        Test.stopTest();
    }
    
    @isTest
    static void testAgencyLeadConvert2() {
        Map<String,Object> inputMap = new Map<String,Object>();
        Map<String,Object> outputtMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();
        Test.startTest();
        Lead qLead = [select id,Crt_Unique_Visitors__c,Email,FirstName,LastName,Company,Title,Crt_Lead_Source_Detail__c,Crt_Newsletters_aba__c,Crt_Marketing_Source__c,Crt_Criteo_Products_aba__c,Crt_Webinars_and_Events_aba__c,Crt_Industry_Information_aba__c,LeadSource,Salutation,Status,Website,Crt_Lead_Country__c,OwnerId,Phone,Street,City,Country,AnnualRevenue,Crt_No_of_Employees__c,
                      Crt_Seniority_Level__c,CurrencyIsoCode,Crt_Main_Language__c,Crt_Region__c,Crt_Client_Sub_Type__c,Crt_Client_Type__c,Crt_Vertical__c,Crt_Sub_Vertical__c,Crt_Sector__c,State,PostalCode,Crt_utm_campaign__c,Crt_utm_content__c,
                      Crt_utm_medium__c,Crt_utm_source__c,Crt_utm_term__c, Industry, Crt_Agency__c,Crt_Advertising_Budget__c,Crt_Agency_International_Network__c,Crt_No_of_Offices_Agency__c,Crt_utm_Paid_Media_Detail__c,Crt_Sales__c,
                      Crt_UTM_campaign_dynamic__c,Crt_UTM_content_dynamic__c,Crt_UTM_medium_dynamic__c,Crt_UTM_paid_media_detail_dynamic__c,Crt_UTM_source_dynamic__c,Crt_UTM_term_dynamic__c,Crt_Consent_Confirmation_Email_Sent_aba__c,
                      Crt_Request_Email_Opt_Out__c,Crt_MQL__c,Crt_Exp_Managing_Platform_Campaigns__c,pi__pardot_hard_bounced__c,Crt_AgencyProductInterest__c,Crt_Consent_Grounds__c,Crt_Consent_Grounds_Date__c,Crt_Marketing_Source_Date__c,Crt_Department__c,
                      Crt_Device_ID__c,Crt_Email_Status__c,Fax,Crt_Marketing_Unique_ID__c,Crt_Product_Interest__c,Crt_Self_Attributed_Source__c,Crt_Self_Attributed_Source_Normalized__c,Crt_ReEngagement_date__c,Crt_Expected_Criteo_Campaign_Start_Date__c
                      from lead WHERE Crt_Client_Type__c = 'Advertiser'];
        Account indirectOperationAccount = [SELECT Id,Crt_Client_Name__c FROM Account WHERE Crt_Client_Name__c ='TestAccountL1'];
        Account L2Account = [SELECT Id,Crt_Client_Name__c FROM Account WHERE Crt_Client_Name__c ='TestAccountL2'];
        contact Ccont=[select id,email from contact where email='testff.tttest@trrrest.com'];   
        Map<String,Object> createAccount = new Map<String,Object>();
        createAccount.put(Crt_ConvertLead.NODE_COMPANY_NAME,qLead.Company);
        createAccount.put(Crt_ConvertLead.NODE_PLATFORM,'CMax');
        createAccount.put(Crt_ConvertLead.NODE_SECTOR,qLead.Crt_Sector__c);
        createAccount.put(Crt_ConvertLead.NODE_CLIENT_TYPE,qLead.Crt_Client_Type__c);
        createAccount.put(Crt_ConvertLead.NODE_VERTICAL,qLead.Crt_Vertical__c);
        createAccount.put(Crt_ConvertLead.NODE_CLIENT_SUBTYPE,qLead.Crt_Client_Sub_Type__c);
        createAccount.put(Crt_ConvertLead.NODE_CLIENT_SEGMENT,'Brands L');
        createAccount.put(Crt_ConvertLead.NODE_SUB_VERTICAL,qLead.Crt_Sub_Vertical__c);
        createAccount.put(Crt_ConvertLead.NODE_REGION,qLead.Crt_Region__c);
        createAccount.put(Crt_ConvertLead.NODE_WEBSITE, qLead.Website);
        createAccount.put(Crt_ConvertLead.NODE_COUNTRY,qLead.Crt_Lead_Country__c);
        createAccount.put(Crt_ConvertLead.NODE_CAMP_CURRENCY,qLead.CurrencyIsoCode);
        createAccount.put(Crt_ConvertLead.NODE_ACC_LEVEL,'L1');
        createAccount.put(Crt_ConvertLead.NODE_CLIENT_STATUS,'Prospect');
        createAccount.put(Crt_ConvertLead.NODE_ACC_VALIDATION,'Not validated');
        createAccount.put(Crt_ConvertLead.NODE_ACC_RECORDTYPE_NAME,'Crt_RT_Account_Direct_Operation_Account');
        createAccount.put(Crt_ConvertLead.NODE_TOTAL_EMPLOYEES,qLead.Crt_No_of_Employees__c);
        createAccount.put(Crt_ConvertLead.NODE_SHIP_STREET,qLead.Street);
        createAccount.put(Crt_ConvertLead.NODE_SHIP_STATE,qLead.State);
        createAccount.put(Crt_ConvertLead.NODE_SHIP_COUNTRY,qLead.country);
        createAccount.put(Crt_ConvertLead.NODE_SHIP_POSTAL,qLead.postalcode);
        createAccount.put(Crt_ConvertLead.NODE_SHIP_CITY,qLead.city);
        createAccount.put(Crt_ConvertLead.NODE_ANN_REVENUE,qLead.AnnualRevenue);
        createAccount.put(Crt_ConvertLead.NODE_UNIQ_VISITORS,qLead.Crt_Unique_Visitors__c);
        createAccount.put(Crt_ConvertLead.NODE_OWNERID,qLead.OwnerId);
        createAccount.put(Crt_ConvertLead.NODE_EXISTING_ACCID,'');
        createAccount.put(Crt_ConvertLead.NODE_PARENT,L2Account.Id);
        createAccount.put(Crt_ConvertLead.NODE_CUSTOM_PARENT,L2Account.Id);
        inputMap.put(Crt_ConvertLead.NODE_ACCOUNT_DETAILS,createAccount);
        inputMap.put(Crt_ConvertLead.NODE_ACCOUNT_TYPE,'NEW_ACCOUNT');
        
        
        
        Map<String,Object> updateLead = new Map<String,Object>();
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_MEDIUM,qLead.Crt_utm_medium__c );
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_CAMPAIGN, qLead.Crt_utm_campaign__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_SOURCE,qLead.Crt_utm_source__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_PAID_MEDIA,qLead.Crt_utm_Paid_Media_Detail__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_CONTENT,qLead.Crt_utm_content__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_INDUSTRY,qLead.Industry);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_CLIENT_AGENCY,qLead.Crt_Agency__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_ADVERTISING_BUDGET,qLead.Crt_Advertising_Budget__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_INTERNATIONAL_NETWORK,qLead.Crt_Agency_International_Network__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_OFFICE_AGENCY,qLead.Crt_No_of_Offices_Agency__c);
        updateLead.put(Crt_ConvertLead.NODE_SALES,qLead.Crt_Sales__c);
        /**************SF1-24408**************/
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_CAMPAIGN_DYNAMIC,qLead.Crt_utm_campaign_dynamic__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_CONTENT_DYNAMIC,qLead.Crt_utm_content_dynamic__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_MEDIUM_DYNAMIC,qLead.Crt_utm_medium_dynamic__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_PAID_MEDIA_DETAIL_DYNAMIC,qLead.Crt_utm_Paid_Media_Detail_dynamic__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_SOURCE_DYNAMIC,qLead.Crt_utm_source_dynamic__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_UTM_TERM_DYNAMIC,qLead.Crt_utm_term_dynamic__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_ACCOUNT_ENGAGEMENT_HARD_BOUNCED,qLead.pi__pardot_hard_bounced__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_AGENCY_PRODUCT_INTEREST,qLead.Crt_Product_Interest__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_CONSENT_GROUNDS,qLead.Crt_Consent_Grounds__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_CONSENT_GROUNDS_DATE,qLead.Crt_Consent_Grounds_Date__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_DEVICE_ID,qLead.Crt_device_id__c);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_PRODUCT_INTEREST, 'Retail media for Brands');
        updateLead.put(Crt_ConvertLead.NODE_LEAD_MQL, false);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_PARDOT_SOURCE, 'test source');
        updateLead.put(Crt_ConvertLead.NODE_LEAD_REQUEST_EMAIL_OPT_OUT, true);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_SEND_CONSENT_CONFIRMATION_EMAIL, true); 
        updateLead.put(Crt_ConvertLead.NODE_LEAD_DEPARTMENT,'Marketing');
        updateLead.put(Crt_ConvertLead.NODE_LEAD_DATA_SOURCE_DATE, System.Today());
        updateLead.put(Crt_ConvertLead.NODE_LEAD_MQL_MOST_RECENT_DATE, System.Today());
        updateLead.put(Crt_ConvertLead.NODE_LEAD_MQL_TIMESTAMP, System.now());
        updateLead.put(Crt_ConvertLead.NODE_LEAD_ReEngagement_Date,System.Today());
        updateLead.put(Crt_ConvertLead.NODE_LEAD_EXPECTED_CRITEO_CAMPAIGN_START_DATE, System.Today());
        updateLead.put(Crt_ConvertLead.NODE_LEAD_EXPERIENCE_MANAGING_PLATFORM_CAMPAIGNS, true);
        updateLead.put(Crt_ConvertLead.NODE_LEAD_SOURCE_DETAIL, 'Other');
        updateLead.put(Crt_ConvertLead.NODE_NEWSLETTERS, qLead.Crt_Newsletters_aba__c);
        updateLead.put(Crt_ConvertLead.NODE_MARKETING_SOURCE, qLead.Crt_Marketing_Source__c);
        updateLead.put(Crt_ConvertLead.NODE_CRITEO_PRODUCTS, qLead.Crt_Criteo_Products_aba__c);
        updateLead.put(Crt_ConvertLead.NODE_WEBINARS_EVENTS, qLead.Crt_Webinars_and_Events_aba__c);
        updateLead.put(Crt_ConvertLead.NODE_INDUSTRY_INFORMATION, qLead.Crt_Industry_Information_aba__c);
        
        
        updateLead.put(Crt_ConvertLead.NODE_MAILING_STREET, 'testStreet1'); 
        updateLead.put(Crt_ConvertLead.NODE_MAILING_CITY, 'testCity1'); 
        updateLead.put(Crt_ConvertLead.NODE_MAILING_POSTAL_CODE, '23456'); 
        updateLead.put(Crt_ConvertLead.NODE_MAILING_STATE, 'Arizona'); 
        updateLead.put(Crt_ConvertLead.NODE_MAILING_COUNTRY, 'Canada');
        
        /**************SF1-24408**************/
        inputMap.put(Crt_ConvertLead.NODE_LEAD_EXISTING_DETAILS,updateLead);
        inputMap.put(Crt_ConvertLead.NODE_LEADID,qLead.Id);
        
        Map<String,Object> createContact = new Map<String,Object>();
        createContact.put(Crt_ConvertLead.NODE_OWNERID,qLead.OwnerId);
        createContact.put(Crt_ConvertLead.NODE_ACCOUNTID,L2Account.Id);
        createContact.put(Crt_ConvertLead.NODE_CONTACT_FIRST_NAME,qLead.FirstName);
        createContact.put(Crt_ConvertLead.NODE_CONTACT_LAST_NAME,qLead.LastName);
        createContact.put(Crt_ConvertLead.NODE_CONTACT_EMAIL,'testemail2@testemail.com');
        createContact.put(Crt_ConvertLead.NODE_SALUTATION,qLead.Salutation);
        createContact.put(Crt_ConvertLead.NODE_LANGUAGE,qLead.Crt_Main_Language__c);
        createContact.put(Crt_ConvertLead.NODE_BUSINESS_PHONE,qLead.Phone);
        createContact.put(Crt_ConvertLead.NODE_JOB_TITLE,qLead.Title);
        createContact.put(Crt_ConvertLead.NODE_SENIORITY_LEVEL,qLead.Crt_Seniority_Level__c);
        createContact.put(Crt_ConvertLead.NODE_MOBILE_PHONE,qLead.Phone);
        createContact.put(Crt_ConvertLead.NODE_NOTES,'Test Note');
        createContact.put(Crt_ConvertLead.NODE_MAILING_STREET,qLead.street);
        createContact.put(Crt_ConvertLead.NODE_MAILING_POSTAL_CODE,qLead.postalcode);
        createContact.put(Crt_ConvertLead.NODE_MAILING_CITY,qLead.city);
        createContact.put(Crt_ConvertLead.NODE_MAILING_STATE,qLead.state);
        createContact.put(Crt_ConvertLead.NODE_MAILING_COUNTRY,qLead.country);
        createContact.put(Crt_ConvertLead.NODE_EXISTING_CONID,Ccont.Id);/*
createContact.put(Crt_ConvertLead.NODE_LEAD_AGENCY,indirectOperationAccount.Id);
createContact.put(Crt_ConvertLead.NODE_AGENCY_CONTACT,'Yes');*/
        /**************SF1-24408**************/
        createContact.put(Crt_ConvertLead.NODE_LEAD_ACCOUNT_ENGAGEMENT_HARD_BOUNCED,qLead.pi__pardot_hard_bounced__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_AGENCY_PRODUCT_INTEREST,qLead.Crt_Product_Interest__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_CONSENT_GROUNDS,qLead.Crt_Consent_Grounds__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_CONSENT_GROUNDS_DATE,qLead.Crt_Consent_Grounds_Date__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_DATA_SOURCE_DATE,qLead.Crt_Marketing_Source_Date__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_DEPARTMENT,qLead.Crt_Department__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_DEVICE_ID,qLead.Crt_device_id__c);
        //createContact.put(Crt_ConvertLead.NODE_LEAD_EMAIL_STATUS,qLead.Crt_Email_Status__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_FAX,qLead.Phone);
        createContact.put(Crt_ConvertLead.NODE_LEAD_MARKETNG_UNIQUE_ID,qLead.Crt_device_id__c);
        createContact.put(Crt_ConvertLead.NODE_LEAD_MQL,qLead.Crt_MQL__c);
        createContact.put(Crt_ConvertLead.NODE_NEWSLETTERS, qLead.Crt_Newsletters_aba__c);
        createContact.put(Crt_ConvertLead.NODE_MARKETING_SOURCE, qLead.Crt_Marketing_Source__c);
        createContact.put(Crt_ConvertLead.NODE_CRITEO_PRODUCTS, qLead.Crt_Criteo_Products_aba__c);
        createContact.put(Crt_ConvertLead.NODE_WEBINARS_EVENTS, qLead.Crt_Webinars_and_Events_aba__c);
        createContact.put(Crt_ConvertLead.NODE_INDUSTRY_INFORMATION, qLead.Crt_Industry_Information_aba__c);
        
        /**************SF1-24408**************/
        inputMap.put(Crt_ConvertLead.NODE_CONTACT_DETAILS,createContact);
        
        Map<String,Object> createOpportunity = new Map<String,Object>();
        createOpportunity.put(Crt_ConvertLead.NODE_OWNERID,qLead.OwnerId);
        createOpportunity.put(Crt_ConvertLead.NODE_EXISTING_OPPID,'');
        createOpportunity.put(Crt_ConvertLead.NODE_DEAL_CLOSED_DATE,'2025-01-18');
        createOpportunity.put(Crt_ConvertLead.NODE_FORECAST_CATEGORY,'Pipeline');
        createOpportunity.put(Crt_ConvertLead.NODE_LEAD_SOURCE,qLead.LeadSource);
        createOpportunity.put(Crt_ConvertLead.NODE_AGENCY_ID,qLead.Crt_Agency__c);
        createOpportunity.put(Crt_ConvertLead.NODE_OPP_CURRENCYCODE,qLead.CurrencyIsoCode);
        createOpportunity.put(Crt_ConvertLead.NODE_OPP_NAME_SUFFIX,'suffix');
        createOpportunity.put(Crt_ConvertLead.NODE_OPP_SOURCE,'Marketing Lead');
        createOpportunity.put(Crt_ConvertLead.NODE_PROBABILITY,10);
        createOpportunity.put(Crt_ConvertLead.NODE_STAGE,'Prospect Identified');
        createOpportunity.put(Crt_ConvertLead.NODE_SUB_STAGE,'');
        createOpportunity.put(Crt_ConvertLead.NODE_COMPETITORS,'');
        createOpportunity.put(Crt_ConvertLead.NODE_EXP_LAUNCH_DATE,'');
        createOpportunity.put(Crt_ConvertLead.NODE_ESTIMATED_AMOUNT,'');
        createOpportunity.put(Crt_ConvertLead.NODE_PITCH_EFFORT,'Meta pitch');
        createOpportunity.put(Crt_ConvertLead.NODE_OPP_CON_ROLE,'Business User');
        inputMap.put(Crt_ConvertLead.NODE_OPPORTUNITY_DETAILS,createOpportunity);
        
        Map<String,Object> createACR = new Map<String,Object>();
        createACR.put(Crt_ConvertLead.NODE_INFLUENCER_LEVEL,'Influencer');
        createACR.put(Crt_ConvertLead.NODE_REL_STRENGTH,'Strong');
        createACR.put(Crt_ConvertLead.NODE_ROLES,'Commercial;Agency Contact');
        createACR.put(Crt_ConvertLead.NODE_ACR_ID,'');
        inputMap.put(Crt_ConvertLead.NODE_ACR_DETAILS,createACR);
        
        Map<String,Object> args = new Map<String,Object>();
        Crt_ConvertLead testClass = new Crt_ConvertLead();
        args.put('input',inputMap);
        args.put('output',outputtMap);
        args.put('options',options);

        testClass.call(Crt_ConvertLead.METHOD_CONVERT_LEAD,args);
        testClass.call(Crt_ConvertLead.METHOD_UPDATE_OPP_CON_ROLE,args);
        Assert.isNotNull(createContact.get(Crt_ConvertLead.NODE_ACCOUNTID),'Account should be created');
        Test.stopTest();
    }

    @isTest
static void testUpdateLeadCurrency() {
    Test.startTest();
    Lead testLead = [SELECT Id, CurrencyIsoCode FROM Lead LIMIT 1];
    String oppCurrency = String.valueOf(testLead.CurrencyIsoCode);

    Map<String,Object> inputMap = new Map<String,Object>{
        Crt_ConvertLead.NODE_LEADID => testLead.Id,
        Crt_ConvertLead.NODE_OPP_CURRENCYCODE => oppCurrency
    };
    Map<String,Object> outputtMap = new Map<String,Object>();
    Map<String,Object> options = new Map<String,Object>();

    Crt_ConvertLead sut = new Crt_ConvertLead();
    Map<String,Object> args = new Map<String,Object>{
        'input' => inputMap,
        'output' => outputtMap,
        'options' => options
    };
        sut.call(Crt_ConvertLead.METHOD_UPDATE_LEADCURRENCY, args);


    Lead updatedLead = [SELECT Id, CurrencyIsoCode FROM Lead WHERE Id = :testLead.Id];
        Test.stopTest();
    Assert.areEqual(oppCurrency, updatedLead.CurrencyIsoCode, 'Lead currency should be updated.');
   
}


}