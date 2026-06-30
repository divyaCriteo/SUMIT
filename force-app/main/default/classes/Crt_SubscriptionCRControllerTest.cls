@IsTest
private class Crt_SubscriptionCRControllerTest {

    @TestSetup 
    static void testDataSetup(){
        	vlocity_cmt__Subscription__c subscriptionRecord = new vlocity_cmt__Subscription__c(Name = 'TestSubscription',
                Crt_SF1_GUID__c = 'Test001GUID',
                vlocity_cmt__StartDate__c = datetime.now(),
                vlocity_cmt__EndDate__c = datetime.now().addDays(20),
                Crt_Override_Criteo_Entity__c = 'CRITEO Advertising (Beijing)',
                Crt_Grouping_Option__c = 'Client',
                Crt_Send_Bill_Option__c = 'Client only',
                Crt_Custom_Billing_Group__c = 'test billing group',
                Crt_Split_Option__c = 'By Campaign',
                Crt_Payment_Method__c = 'Transfer',
                Crt_StripeID__c = 'Stripe ID',
                vlocity_cmt__SubscriptionNumber__c = 'S-002',
                Crt_Integration_Status__c = 'Active',
                Crt_Brim_Cutoff__c = datetime.now().addDays(25));
            insert subscriptionRecord;
        
        Contact cont = new contact(firstName = 'testFName', lastName ='testLName', email = 'test@testdata.com' );
        insert cont;
        
        Crt_Subscription_Contact_Relationship__c sCRRecord = new Crt_Subscription_Contact_Relationship__c(Crt_Contact__c  = cont.Id,
                                            Crt_Subscription__c  = subscriptionRecord.Id);
        insert sCRRecord;
    }

    @IsTest
    static void testGetBySubscription_withValidData() {

        vlocity_cmt__Subscription__c subscription =
            [SELECT Id FROM vlocity_cmt__Subscription__c LIMIT 1];

        Test.startTest();

        List<Crt_Subscription_Contact_Relationship__c> result =
            Crt_SubscriptionCRController.getBySubscription(
                subscription.Id,
                10
            );

        Test.stopTest();

        System.assertEquals(1, result.size());
        System.assertEquals(subscription.Id, result[0].Crt_Subscription__c);
        System.assertNotEquals(null, result[0].Crt_Contact__r.Name);
    }

    @IsTest
    static void testGetBySubscription_nullId() {

        Test.startTest();

        List<Crt_Subscription_Contact_Relationship__c> result =
            Crt_SubscriptionCRController.getBySubscription(
                null,
                10
            );

        Test.stopTest();

        System.assertEquals(0, result.size());
    }

    @IsTest
    static void testGetBySubscription_nullLimit() {

        vlocity_cmt__Subscription__c subscription =
            [SELECT Id FROM vlocity_cmt__Subscription__c LIMIT 1];

        Test.startTest();

        List<Crt_Subscription_Contact_Relationship__c> result =
            Crt_SubscriptionCRController.getBySubscription(
                subscription.Id,
                null
            );

        Test.stopTest();

        System.assertEquals(1, result.size());
    }

}