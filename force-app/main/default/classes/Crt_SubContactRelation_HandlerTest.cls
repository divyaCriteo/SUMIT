/**
 * @description       : This class is used to test and cover Crt_SubContactRelation_Handler class 
 * @author            : Madhu Mundra(Salesforce)
 * @group             : 
 * @last modified on  : 28-02-2025
 * @last modified by  :Madhu Mundra(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   10-10-2024   Madhu Mundra(Salesforce)   Initial Version
 */ 
@istest
public class Crt_SubContactRelation_HandlerTest {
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
    
    @isTest
    static void publishBillingContactRelationshipPlatformEventTest() {
		List<Crt_Subscription_Contact_Relationship__c> scrList = [Select id,Crt_Subscription__c,Crt_Subscription_Integration_Status__c from Crt_Subscription_Contact_Relationship__c];
        Test.startTest();
        Crt_SubContactRelation_Service.publishBillingContactRelationshipPlatformEvent(scrList);
        Test.stopTest();
        String eventUUID = [select id,Crt_EventUUID__c,Crt_SF1_GUID__c from Crt_Downstream_Request__c LIMIT 1].Crt_SF1_GUID__c;
        Assert.isNotNull(eventUUID,'Event UUID should not be null');
    }
    
    @isTest
    static void DeleteSubscriptionContactRelationshipTest() {
		List<Crt_Subscription_Contact_Relationship__c> scrList = [Select id,Crt_Subscription__c,Crt_Subscription_Integration_Status__c from Crt_Subscription_Contact_Relationship__c];
        Test.startTest();
       	Delete scrList;
        Test.stopTest();
        List<Crt_Subscription_Contact_Relationship__c> deletedScrList = [Select id,Crt_Subscription__c,Crt_Subscription_Integration_Status__c from Crt_Subscription_Contact_Relationship__c];
        Assert.areEqual(0,deletedScrList.size(),'Subscription Contact Relationship record delete');
    }
}