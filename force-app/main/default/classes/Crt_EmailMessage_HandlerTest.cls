/**
 * @description       : Test class for Crt_EmailMessage_Handler
 * @author            : Sunny Singh (Salesforce)
 * @last modified on  : 28-08-2025
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   28-08-2025   Sunny Singh (Salesforce)   		SF1-24131
 * 2.0   04-06-2026   Mallesh Gavara(LTM)               SF1-24131
**/

@isTest
private class Crt_EmailMessage_HandlerTest {

    private static final Id DIRECTOPSACC_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
    private static final String WARNING_MESSAGE = 'Do not remove';

    @TestSetup
    static void setupTestData() {
        
        Account directAcc = new Account(RecordTypeId = DIRECTOPSACC_RECORDTYPEID,
                                        Crt_Client_Name__c='DirectOpAccount',
                                        Crt_Platform__c = 'CGrowth',
                                        Crt_Client_Type__c = 'Retailer',
                                        Crt_Client_Sub_type__c = 'Retailer',
                                        Crt_Campaign_Currency__c='INR',
                                        Crt_Client_Status__c = 'New',
                                        Website = 'www.test.com',
                                        Crt_Sector__c = '1',
                                        Crt_Vertical__c = '200009',
                                        Crt_Sub_Vertical__c = '159',
                                        Crt_Region__c = 'APAC',
                                        Crt_Country__c = 'IN',
                                        Crt_Account_Level__c = 'L1');
        insert directAcc;

        Case testCase = new Case(
            Subject = 'Test Case for Email',
            Status = 'New',
            Origin = 'Email',
            RecordTypeId = SObjectType.Case.getRecordTypeInfosByDeveloperName().get('CRT_RT_Request_Client_Support_Request').getRecordTypeId(),
            AccountId = directAcc.Id
        );
        insert testCase;
    }

    @isTest
    static void testBeforeInsertHandler_PositiveCase_OutboundEmail() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        EmailMessage outboundEmail = new EmailMessage(
            Subject = 'Outbound Test Email',
            ParentId = testCase.Id,
            HtmlBody = '<html><body>Test email content.</body></html>',
            Incoming = false
        );

        System.assertNotEquals(true, outboundEmail.HtmlBody.contains(WARNING_MESSAGE), 'Email body should not contain the warning message before insertion.');

        Test.startTest();
        insert outboundEmail;
        Test.stopTest();

        EmailMessage updatedEmail = [SELECT Id, HtmlBody FROM EmailMessage WHERE Id = :outboundEmail.Id];

        // Assert that the handler correctly called the service and updated the email body
        System.assertEquals(true, updatedEmail.HtmlBody.contains(WARNING_MESSAGE), 'Email body should now contain the warning message.');
    }

    @isTest
    static void testBeforeInsertHandler_NegativeCase_InboundEmail() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        EmailMessage inboundEmail = new EmailMessage(
            Subject = 'Inbound Test Email',
            ParentId = testCase.Id,
            HtmlBody = '<html><body>Inbound email content.</body></html>',
            Incoming = true
        );

        Test.startTest();
        insert inboundEmail;
        Test.stopTest();

        EmailMessage createdEmail = [SELECT Id, HtmlBody FROM EmailMessage WHERE Id = :inboundEmail.Id];

        // Assert that the service logic correctly skipped the inbound email and did not modify the body
        System.assertNotEquals(true, createdEmail.HtmlBody.contains(WARNING_MESSAGE), 'Email body should not be updated for an inbound email.');
    }
}