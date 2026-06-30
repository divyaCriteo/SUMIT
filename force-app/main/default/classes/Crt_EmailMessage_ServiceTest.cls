/**
 * @description       : Test class for Crt_EmailMessage_Service
 * @author            : Sunny Singh (Salesforce)
 * @last modified on  : 28-08-2025
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   28-08-2025   Sunny Singh (Salesforce)   		SF1-24131
 * 2.0   04-06-2026   Mallesh Gavara(LTM)               SF1-24131
**/

@isTest
private class Crt_EmailMessage_ServiceTest {

    private static final Id DIRECTOPSACC_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
    private static final String WARNING_MESSAGE = Label.Crt_ThreadID_Warning_Message;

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
    static void testAddWarningMessage_PositiveCase() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        List<EmailMessage> emailMessages = new List<EmailMessage> {
            new EmailMessage(
                Subject = 'Outbound Test',
                ParentId = testCase.Id,
                HtmlBody = '<html><body>Test content.</body></html>',
                TextBody = 'Test content.',
                Incoming = false
            )
        };

        Test.startTest();
        Crt_EmailMessage_Service.addWarningMessage(emailMessages);
        Test.stopTest();

        EmailMessage updatedEmail = emailMessages[0];
        String expectedThreadId = System.EmailMessages.getFormattedThreadingToken(testCase.Id);

        // Assertions for the updated HtmlBody
        System.assertEquals(true, updatedEmail.HtmlBody.contains(WARNING_MESSAGE), 'Html body should contain the warning message.');
        System.assertNotEquals(null, updatedEmail.HtmlBody.contains(expectedThreadId), 'Html body should contain the generated thread ID.');

        // Assertions for the updated TextBody
        System.assertEquals(true, updatedEmail.TextBody.contains(WARNING_MESSAGE), 'Text body should contain the warning message.');
        System.assertNotEquals(null, updatedEmail.TextBody.contains(expectedThreadId), 'Text body should contain the generated thread ID.');
    }

    @isTest
    static void testAddWarningMessage_NegativeCase() {
        List<EmailMessage> emailMessages = new List<EmailMessage> {
            new EmailMessage(
                Subject = 'Inbound Test',
                ParentId = null,
                HtmlBody = '<html><body>Test inbound content.</body></html>',
                Incoming = true 
            )
        };
        
        String originalHtmlBody = emailMessages[0].HtmlBody;

        Test.startTest();
        Crt_EmailMessage_Service.addWarningMessage(emailMessages);
        Test.stopTest();

        // The method should not have modified the inbound email
        System.assertEquals(originalHtmlBody, emailMessages[0].HtmlBody, 'Inbound email body should not have been modified.');
    }
     @isTest
    static void testAddWarningMessage_ExistingThreadId() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        String expectedThreadId = System.EmailMessages.getFormattedThreadingToken(testCase.Id);

        List<EmailMessage> emailMessages = new List<EmailMessage> {
            new EmailMessage(
                Subject = 'Outbound Test',
                ParentId = testCase.Id,
                HtmlBody = 'Test content.\n' + WARNING_MESSAGE + ' ' + expectedThreadId + ' ',
                TextBody = 'Test content.' + WARNING_MESSAGE + ' ' + expectedThreadId,
                Incoming = false
            )
        };

        Test.startTest();
        Crt_EmailMessage_Service.addWarningMessage(emailMessages);
        Test.stopTest();

        EmailMessage updatedEmail = emailMessages[0];

        System.assertEquals(true, updatedEmail.HtmlBody.contains(WARNING_MESSAGE), 'Html body should contain the warning message.');
        System.assertNotEquals(null, updatedEmail.HtmlBody.contains(expectedThreadId), 'Html body should contain the generated thread ID.');

        System.assertEquals(true, updatedEmail.TextBody.contains(WARNING_MESSAGE), 'Text body should contain the warning message.');
        System.assertNotEquals(null, updatedEmail.TextBody.contains(expectedThreadId), 'Text body should contain the generated thread ID.');
    }
}