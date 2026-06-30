/**
 * @description       : Test class for Crt_ConvertLead
 * @author            : Dinesh Kumar Voonna(Salesforce)
 * @group             : 
 * @last modified on  : 07-03-2025
 * @last modified by  : Vasantha Shanmukha(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0  06-01-2025   Dinesh Kumar Voonna(Salesforce)   Initial Version
**/
@isTest
private with sharing class Crt_Helper_ConvertLeadTest {

@testSetup
    static void insertTestData(){
        Id indirectAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
        Id businessAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Business_Account').getRecordTypeId();
        PriceBook2 pricebk = new PriceBook2(Name = 'CMax',
                            Description = 'This pricebook is dedicated to all CGrowth products & related fees',
                            IsActive = true
                    );
        insert pricebk;
        
        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.DuplicateRuleHeader.allowSave = true;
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
        Database.insert(testAccountL1, dmo);
        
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
        Database.insert(testAccountL2, dmo);

        Lead testLead = new Lead(Crt_Unique_Visitors__c = 'Under 50,000',
                                Email='testemail@testemail.com', 
                                FirstName='testFirstName',
                                LastName='testLastName',
                                Company='Test Company',
                                Title='STC',
                                Crt_Lead_Source_Detail__c='Social Media',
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
                                Country='United States',
                                PostalCode='12345',
                                AnnualRevenue=12345
                            );
        insert testLead;   
        
        Lead testLeadAgency = new Lead(Crt_Unique_Visitors__c = 'Under 50,000',
                                Email='testemail123@testemail.com', 
                                FirstName='testFirstTestName',
                                LastName='testLastTestName',
                                Company='Test Company',
                                Title='STC',
                                Crt_Lead_Source_Detail__c='Social Media',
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
        Lead qLead = [select id,Crt_Unique_Visitors__c,Email,FirstName,LastName,Company,Title,Crt_Lead_Source_Detail__c,LeadSource,Salutation,Status,Website,Crt_Lead_Country__c,OwnerId,Phone,Street,City,Country,AnnualRevenue,Crt_No_of_Employees__c,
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

        Lead qLead = [select id,Crt_Unique_Visitors__c,Email,FirstName,LastName,Company,Title,Crt_Lead_Source_Detail__c,LeadSource,Salutation,Status,Website,Crt_Lead_Country__c,OwnerId,Phone,Street,City,Country,AnnualRevenue,Crt_No_of_Employees__c,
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

        test.startTest();
        testClass.call(Crt_ConvertLead.METHOD_CONVERT_LEAD,args);
        testClass.call(Crt_ConvertLead.METHOD_UPDATE_OPP_CON_ROLE,args);
        Assert.isNotNull(createContact.get(Crt_ConvertLead.NODE_ACCOUNTID),'Account should be created');
        test.stopTest();
    }


     @isTest
    static void testSetContactAgencyScenario() {
            Id agencyRecordType = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
            Test.startTest();
            Account agencyAccount1 = new Account(RecordTypeId = agencyRecordType,
                                            Crt_Client_Name__c='TestAccountL155',
                                            Crt_Platform__c = 'Multiplatform',
                                            Crt_Client_Type__c = 'Agency',
                                            Crt_Client_Sub_type__c = 'HoldCo’s',
                                            Crt_Client_Status__c = 'New',
                                            Website = 'www.test234.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN',
                                            Crt_Account_Level__c = 'L1');
        Account agencyAccount2 = new Account(RecordTypeId = agencyRecordType,
                                            Name = 'BA L2',
                                            Crt_Client_Name__c='TestAccountL245',
                                            Crt_Platform__c = 'Multiplatform',
                                            Crt_Client_Type__c = 'Partner',
                                            Crt_Client_Sub_type__c = 'Reseller',
                                            Crt_Client_Status__c = 'New',
                                            Website = 'www.testL2422.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200010',
                                            Crt_Sub_Vertical__c = '65',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'AU',
                                            Crt_Account_Level__c = 'L1');
           
            insert new List<Account>{agencyAccount1, agencyAccount2};
            
            Map<String, Object> contactDetails1 = new Map<String, Object>{
                Crt_ConvertLead.NODE_AGENCY_CONTACT => 'Yes',
                Crt_ConvertLead.NODE_LEAD_AGENCY => agencyAccount1.Id,
                Crt_ConvertLead.NODE_AGENCY_STATUS => 'New'
            };
            
            Map<String, Object> contactDetails2 = new Map<String, Object> {
                Crt_ConvertLead.NODE_AGENCY_CONTACT => 'Yes',
                Crt_ConvertLead.NODE_LEAD_AGENCY => agencyAccount2.Id,
                Crt_ConvertLead.NODE_AGENCY_STATUS => 'New'
            };
            
            Map<String, Map<String, Object>> result1 = Crt_Helper_ConvertLead.setContactAgency(
                agencyAccount1.Id, 
                contactDetails1, 
                new Map<String, Object>()
            );
            Map<String, Map<String, Object>> result2 = Crt_Helper_ConvertLead.setContactAgency(
                agencyAccount2.Id, 
                contactDetails2, 
                new Map<String, Object>()
            );
            Test.stopTest();
    }

}