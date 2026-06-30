/**
 * @description       : Test Class for Crt_Contact_Service
 * @author            : Dinesh Kumar Voonna(Salesforce)
 * @group             : 
 * @last modified on  : 06-03-2025
 * @last modified by  : Dinesh Kumar Voonna(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   06-03-2025   Dinesh Kumar Voonna(Salesforce)   Initial Version
**/
@isTest
public class Crt_Contact_ServiceTest {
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

        vlocity_cmt__Subscription__c sub2 = new vlocity_cmt__Subscription__c(Name = 'TestSubscription2',
                                                                            vlocity_cmt__SubscriptionNumber__c = 'sub'+ Integer.valueof((Math.random() * 100)),
                                                                            Crt_Integration_Status__c = 'Active',
                                                                            vlocity_cmt__Status__c = 'Active'
                                                                        );
        insert sub2;

        Crt_Subscription_Contact_Relationship__c scr = new Crt_Subscription_Contact_Relationship__c(
                                                                                                    Crt_Contact__c = con.Id,
                                                                                                    Crt_Subscription__c = sub.Id,
                                                                                                    Crt_Source__c = Crt_Contact_Service.SOURCE_SUBSCRIPTION
                                                                                                );
        insert scr;

        Crt_Subscription_Contact_Relationship__c scr2 = new Crt_Subscription_Contact_Relationship__c(
                                                                                                    Crt_Contact__c = con.Id,
                                                                                                    Crt_Subscription__c = sub2.Id,
                                                                                                    Crt_Source__c = Crt_Contact_Service.SOURCE_SUBSCRIPTION+';Indirect OA'
                                                                                                );
        insert scr2;
    }

    @isTest
    static void serviceCheck(){
        Contact con = [Select Id, lastname, Crt_SF1_GUID__c from Contact LIMIT 1];
        con.lastname = 'updated lastname';
        Test.StartTest();
        update con;
        Test.stopTest();
        Assert.isNotNull(Con.Crt_SF1_GUID__c,'Contact should be created');
    }

    @isTest
    static void shouldDeleteSubscriptionRelationsWhenContactBecomesInactive() {
        Contact con = [
            SELECT Id, vlocity_cmt__Status__c
            FROM Contact
            LIMIT 1
        ];

        Integer beforeCount = [
            SELECT COUNT()
            FROM Crt_Subscription_Contact_Relationship__c
            WHERE Crt_Contact__c = :con.Id
        ];
        System.assertEquals(2, beforeCount, 'There should be 2 relations before update');

        con.vlocity_cmt__Status__c = Crt_Contact_Service.STATUS_INACTIVE;

        Test.startTest();
        update con;
        Test.stopTest();

        System.assert(!Crt_Contact_Service.updateContactEventList.isEmpty(), 'Platform Event should be published');
        System.assertEquals(Crt_Contact_Service.CONST_UPDATE, Crt_Contact_Service.updateContactEventList[0].Crt_Operation__c);
        System.assert(Crt_Contact_Service.updateContactEventList[0].Crt_Payload__c.contains(Crt_Contact_Service.STATUS_INACTIVE), 'Payload should contain updated status');

        Integer afterCount = [
            SELECT COUNT()
            FROM Crt_Subscription_Contact_Relationship__c
            WHERE Crt_Contact__c = :con.Id AND Crt_Source__c = :Crt_Contact_Service.SOURCE_SUBSCRIPTION
        ];

        System.assertEquals(0, afterCount, 'Relations should have been deleted');

        Integer afterCount2 = [
            SELECT COUNT()
            FROM Crt_Subscription_Contact_Relationship__c
            WHERE Crt_Contact__c = :con.Id AND Crt_Source__c = 'Indirect OA'
        ];

        System.assertEquals(1, afterCount2, 'Relations should have been cleared from source Subscription but not deleted');
    }

    @isTest
    static void shouldNotDeleteRelationsWhenStatusNotChangedToInactive() {
        Contact con = [
            SELECT Id, LastName, vlocity_cmt__Status__c
            FROM Contact
            LIMIT 1
        ];

        Integer beforeCount = [
            SELECT COUNT()
            FROM Crt_Subscription_Contact_Relationship__c
            WHERE Crt_Contact__c = :con.Id 
            AND Crt_Source__c = :Crt_Contact_Service.SOURCE_SUBSCRIPTION
        ];
        System.assertEquals(1, beforeCount, 'There should be one relation before update');

        con.LastName = 'No status change';

        Test.startTest();
        update con;
        Test.stopTest();

        Integer afterCount = [
            SELECT COUNT()
            FROM Crt_Subscription_Contact_Relationship__c
            WHERE Crt_Contact__c = :con.Id 
            AND Crt_Source__c = :Crt_Contact_Service.SOURCE_SUBSCRIPTION
        ];

        System.assertEquals(beforeCount, afterCount, 'Relations should NOT be deleted');
    }
}