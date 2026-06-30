@isTest
public  class Crt_PFEventMapper_Bill_ContTest {

    private static final String VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST = 'VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST';
    @TestSetup
    static void makeData(){
        Crt_Downstream_Request__c dreq = Crt_Test_Factory_DownstreamRequest.generateDownstreamRequest_Billing_Contact(VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST);
        insert dreq;
    }


    @isTest
    static void payloadMapping(){

        // I need to have a DR with all fields populated.
        // I'll just get the Id and use the DAO to have all fields populated

        // Get ID
        Crt_Downstream_Request__c dreqJustWithTheID = [SELECT Id FROM Crt_Downstream_Request__c WHERE Crt_RD_SA_ID__c = :VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST];
        // Use DAO
        List<Crt_Downstream_Request__c> dreqList = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dreqJustWithTheID.Id});
        Crt_PFEventMapper_Abstract mapper = Crt_PFEventMapper_Bill_Cont.getInstance(dreqList);
        
        // Use DR we got from DAO :)
        Crt_Downstream_Request__c singleDR = dreqList.get(0);
        
        Crt_DReq_PFEvent_Payloads_Wrap.BillingContact_DTO billingContactDTO = (Crt_DReq_PFEvent_Payloads_Wrap.BillingContact_DTO) mapper.computePayload(singleDR, null);  
        Assert.isNotNull(billingContactDTO.Subscription);
        Assert.areEqual(2, billingContactDTO.SubscriptionContactRelationship.size(), 'there are 2 contact relationships for this subscription (see in test factory)');
        // Verify the email of the 2 contacts relationships. can be one or another because there is no order
        String email1 = billingContactDTO.SubscriptionContactRelationship.get(0).Email;
        String email2 = billingContactDTO.SubscriptionContactRelationship.get(1).Email;

        Assert.isTrue(email1 == Crt_Test_Factory_DownstreamRequest.CONTACT1_EMAIL || email1 == Crt_Test_Factory_DownstreamRequest.CONTACT2_EMAIL, 'The email should be one of the 2 contacts emails');
        Assert.isTrue(email2 == Crt_Test_Factory_DownstreamRequest.CONTACT1_EMAIL || email2 == Crt_Test_Factory_DownstreamRequest.CONTACT2_EMAIL, 'The email should be one of the 2 contacts emails');


    }
    @isTest
    static void payloadMapping_NoRelationships() {
        // Create a DR with a subscription but no relationships
        Crt_Downstream_Request__c dreq = new Crt_Downstream_Request__c(Crt_Status__c='New', Crt_Type__c='Subscription Billing Contact');
        insert dreq;
        // Remove all relationships for this subscription
        List<Crt_Subscription_Contact_Relationship__c> rels = [SELECT Id FROM Crt_Subscription_Contact_Relationship__c WHERE Crt_Subscription__c = :dreq.Crt_Subscription__c];
        if (!rels.isEmpty()) delete rels;
        List<Crt_Downstream_Request__c> dreqList = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dreq.Id});
        Crt_PFEventMapper_Abstract mapper = Crt_PFEventMapper_Bill_Cont.getInstance(dreqList);
        Crt_DReq_PFEvent_Payloads_Wrap.BillingContact_DTO billingContactDTO = (Crt_DReq_PFEvent_Payloads_Wrap.BillingContact_DTO) mapper.computePayload(dreqList[0], null);
        Assert.isNotNull(billingContactDTO.Subscription);
        Assert.areEqual(0, billingContactDTO.SubscriptionContactRelationship.size(), 'Should be no relationships');
    }

    @isTest
    static void payloadMapping_NullSubscription() {
        // Create a DR with no subscription
        Crt_Downstream_Request__c dreq = new Crt_Downstream_Request__c(Crt_Status__c='New', Crt_Type__c='Subscription Billing Contact');
        insert dreq;
        List<Crt_Downstream_Request__c> dreqList = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dreq.Id});
        Crt_PFEventMapper_Abstract mapper = Crt_PFEventMapper_Bill_Cont.getInstance(dreqList);
        Crt_DReq_PFEvent_Payloads_Wrap.BillingContact_DTO billingContactDTO = (Crt_DReq_PFEvent_Payloads_Wrap.BillingContact_DTO) mapper.computePayload(dreqList[0], null);
        Assert.isNotNull(billingContactDTO.Subscription);
        Assert.isTrue(String.isBlank(billingContactDTO.Subscription.GUID), 'GUID should be blank if no subscription');
        Assert.areEqual(0, billingContactDTO.SubscriptionContactRelationship.size(), 'Should be no relationships');
    }

    @isTest
    static void testMapDownstreamRequestToPlatformeEvent() {
        // Use existing test data
        Crt_Downstream_Request__c dreq = [SELECT Id FROM Crt_Downstream_Request__c LIMIT 1];
        List<Crt_Downstream_Request__c> dreqList = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dreq.Id});
        Crt_PFEventMapper_Abstract mapper = Crt_PFEventMapper_Bill_Cont.getInstance(dreqList);
        String operation = 'TestOp';
        SObject evt = mapper.mapDownstreamRequestToPlatformeEvent(dreqList[0], operation);
        Assert.isNotNull(evt, 'Event should not be null');
        Assert.areEqual(operation, (String)evt.get('Crt_Operation__c'));
        Assert.areEqual(dreqList[0].Crt_SF1_GUID__c, (String)evt.get('Crt_SF1_GUID__c'));
        Assert.isNotNull(evt.get('Crt_Payload__c'), 'Payload should not be null');
    }
}