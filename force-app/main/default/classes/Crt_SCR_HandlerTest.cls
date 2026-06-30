/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 04-18-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@isTest
public class Crt_SCR_HandlerTest {
    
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
    }
    
    @isTest
    static void publishValidSubscriptionBillingContactCreateTest() {
        vlocity_cmt__Subscription__c subscriptionRecord = getSubscription('S-002');
        Contact cont = getContact('test@testdata.com');
        Test.startTest();
        Crt_Subscription_Contact_Relationship__c sCRRecord = new Crt_Subscription_Contact_Relationship__c(Crt_Contact__c  = cont.Id,
                                            Crt_Subscription__c  = subscriptionRecord.Id);
        insert sCRRecord;
        Test.stopTest();
        String eventUUID = [select id,Crt_EventUUID__c,Crt_SF1_GUID__c from Crt_Downstream_Request__c LIMIT 1].Crt_SF1_GUID__c;
        Assert.isNotNull(eventUUID,'Event UUID should not be null');
    }
    
    @isTest
    static void publishValidSubscriptionBillingContactDeleteTest() {
        vlocity_cmt__Subscription__c subscriptionRecord = getSubscription('S-002');
        Contact cont = getContact('test@testdata.com');
        Test.startTest();
        Crt_Subscription_Contact_Relationship__c sCRRecord = new Crt_Subscription_Contact_Relationship__c(Crt_Contact__c  = cont.Id,
                                            Crt_Subscription__c  = subscriptionRecord.Id);
        insert sCRRecord;
        Delete sCRRecord;
        Test.stopTest();
        String eventUUID = [select id,Crt_EventUUID__c,Crt_SF1_GUID__c from Crt_Downstream_Request__c LIMIT 1].Crt_SF1_GUID__c;
        Assert.isNotNull(eventUUID,'Event UUID should not be null');
    }
    
    static vlocity_cmt__Subscription__c getSubscription(String subscriptionNumber) {
        return [SELECT Id, Name, Crt_SF1_GUID__c, vlocity_cmt__StartDate__c, vlocity_cmt__EndDate__c, Crt_Override_Criteo_Entity__c, Crt_Grouping_Option__c, Crt_Send_Bill_Option__c, Crt_Custom_Billing_Group__c, Crt_Split_Option__c, Crt_BillingGroupName_Formula__c,Crt_Payment_Method__c, Crt_StripeID__c, vlocity_cmt__SubscriptionNumber__c, Crt_Brim_Cutoff__c
                FROM vlocity_cmt__Subscription__c WHERE vlocity_cmt__SubscriptionNumber__c =: subscriptionNumber];
    }
    static Contact getContact(String contactEmail) {
        return [SELECT Id, firstName, lastName
                FROM Contact WHERE email =: contactEmail];
    }

}