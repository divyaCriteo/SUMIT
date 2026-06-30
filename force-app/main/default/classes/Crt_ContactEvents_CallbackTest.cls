/**
 * @description       : Test class for Crt_ContactEvents_Callback
 * @author            : Dinesh Kumar Voonna(Salesforce)
 * @group             : 
 * @last modified on  : 06-03-2025
 * @last modified by  : Dinesh Kumar Voonna(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   06-03-2025   Dinesh Kumar Voonna(Salesforce)   Initial Version
**/
@isTest
public class Crt_ContactEvents_CallbackTest {
    private static final String ACCOUNTRTDIRECTOPERATION = 'Crt_RT_Account_Direct_Operation_Account';
    private static final Id OPERATIONACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTOPERATION).getRecordTypeId();

    @TestSetup
    static void setup() {
        Account operationalAccount = new Account(RecordTypeId = OPERATIONACCOUNT,
                                                Name = 'Operational Account',                                    
                                                Crt_Client_Name__c='TestAccount',
                                                Crt_Platform__c = 'CGrowth',
                                                Crt_Client_Type__c = 'Advertiser',
                                                Crt_Client_Sub_type__c = 'Brand',
                                                Crt_Client_Status__c = 'Live',
                                                Website = 'www.test.com',
                                                Crt_Sector__c = '1',
                                                Crt_Vertical__c = '200009',
                                                Crt_Sub_Vertical__c = '159',
                                                Crt_Region__c = 'APAC',
                                                Crt_Country__c = 'IN'
                                            );
        insert operationalAccount;

        Contact con = new Contact(FirstName = 'TestFirstName',
                                LastName = 'TestLastName',
                                AccountId = operationalAccount.Id,
                                vlocity_cmt__Status__c = 'Active',
                                Email = 'TestContact@testcontact.com'
                            );
        insert con;

        vlocity_cmt__Subscription__c sub = new vlocity_cmt__Subscription__c(Name = 'TestSubscription',
                                                                            vlocity_cmt__SubscriptionNumber__c = 'sub'+ Integer.valueof((Math.random() * 100)),
                                                                            Crt_Integration_Status__c = 'Active',
                                                                            vlocity_cmt__Status__c = 'Active'
                                                                        );
        insert sub;

        Crt_Subscription_Contact_Relationship__c scr = new Crt_Subscription_Contact_Relationship__c(
                                                                                                    Crt_Contact__c = con.Id,
                                                                                                    Crt_Subscription__c = sub.Id
                                                                                                );
        insert scr;
    }

    @isTest
    static void successCallbackCheck(){
        Contact con = [Select Id, lastname, Crt_SF1_GUID__c from Contact LIMIT 1];
        con.lastname = 'updatedlastname';
        Test.StartTest();
        update con;
        Test.stopTest();
        Assert.isNotNull(Con.Crt_SF1_GUID__c,'Contact should be created');
    }

    @isTest
    static void failureCallbackCheck(){
        Contact con = [Select Id, firstname, Crt_SF1_GUID__c from Contact LIMIT 1];
        con.firstname = 'updatedfirstname';
        Test.StartTest();
        update con;
        Test.getEventBus().fail();
        Test.stopTest();
        Assert.isNotNull(Con.Crt_SF1_GUID__c,'Contact should be created');
    }

    @isTest
    static void failureCallbackCheckWithException(){
        Crt_ContactEvents_Callback cls = new Crt_ContactEvents_Callback(null);
        Test.StartTest();
        cls.onFailure(null);
        Test.stopTest();
        List<Criteo_Log__c> logs = [SELECT Id, Crt_Level__c, Crt_StackTrace__c, Crt_Component_Name__c FROM Criteo_Log__c];
        System.assertEquals(1, logs.size(), 'One log record should be inserted');
    }

}