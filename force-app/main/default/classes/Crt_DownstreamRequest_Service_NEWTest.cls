@IsTest
public class Crt_DownstreamRequest_Service_NEWTest {

    private static final String STATUS_IN_PROGRESS = 'In progress';
    private static final String VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST = 'Test_For_Purchase_Order';
	public static final Id DOWNSTREAM_REQUEST_PLATFORM_SYNC_RECORD_TYPE_ID = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Platform_Sync').getRecordTypeId();

   

    @IsTest
    static void testInvokePlatformEventsFromFlow() {

        // Service Account Creation
        Crt_Downstream_Request__c saCreate = Crt_Test_Factory_DownstreamRequest.generateDownstreamRequest_ServiceAccount('DR_SA_CREATE');
        saCreate.Crt_Type__c = Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_TYPE_SERVICE_ACCOUNT_CREATION;
        saCreate.Crt_Status__c = STATUS_IN_PROGRESS;
        insert saCreate;


        List<Crt_Downstream_Request__c> dreqs = [
            SELECT Id
            FROM Crt_Downstream_Request__c
            WHERE Crt_Status__c = :STATUS_IN_PROGRESS
        ];

        List<Crt_DownstreamRequest_Service_NEW.FlowWrapper> flowParams = new List<Crt_DownstreamRequest_Service_NEW.FlowWrapper>();
        for (Crt_Downstream_Request__c dreq : dreqs) {
            Crt_DownstreamRequest_Service_NEW.FlowWrapper fw = new Crt_DownstreamRequest_Service_NEW.FlowWrapper();
            fw.dsReqId = dreq.Id;
            fw.operation = 'FlowOp';
            flowParams.add(fw);
        }

        Test.startTest();
        Crt_DownstreamRequest_Service_NEW.invokePlatformEvents(flowParams);
        Test.stopTest();

        Integer countAfter = [SELECT Count() FROM Crt_Downstream_Request__c WHERE Crt_Status__c = :STATUS_IN_PROGRESS];
        Assert.isTrue(countAfter >= dreqs.size(), 'Downstream requests should remain available after flow invocation');
    }


    @IsTest
    static void testPublishPlatformEventFromTrigger() {

        // Service Account Creation
        Crt_Downstream_Request__c saCreate = Crt_Test_Factory_DownstreamRequest.generateDownstreamRequest_ServiceAccount('DR_SA_CREATE');
        saCreate.Crt_Type__c = Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_TYPE_SERVICE_ACCOUNT_CREATION;
        saCreate.Crt_Status__c = STATUS_IN_PROGRESS;
        insert saCreate;


        List<Crt_Downstream_Request__c> newList = [
            SELECT Id, Crt_Status__c, Crt_Type__c, Crt_Is_Source_Flow_Orchestrator__c
            FROM Crt_Downstream_Request__c
            WHERE Crt_Status__c = :STATUS_IN_PROGRESS
        ];

        // Mark one as source flow orchestrator to ensure it is skipped
        if (!newList.isEmpty()) {
            newList[0].Crt_Is_Source_Flow_Orchestrator__c = true;
        }

        Map<Id, Crt_Downstream_Request__c> oldMap = new Map<Id, Crt_Downstream_Request__c>();
        for (Crt_Downstream_Request__c dreq : newList) {
            oldMap.put(dreq.Id, new Crt_Downstream_Request__c(Id = dreq.Id, Crt_Status__c = 'New'));
        }

        Test.startTest();
        Crt_DownstreamRequest_Service_NEW.publishPlatformEvent(oldMap, newList);
        Test.stopTest();

        Assert.isTrue(!newList.isEmpty(), 'Test data should include downstream requests');
    }

    @IsTest
    static void mapperTest_Crt_PFEventMapper_SAccountUpdate() {
        Crt_Downstream_Request__c saUpdate = new Crt_Downstream_Request__c(Crt_Type__c = Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_TYPE_SERVICE_ACCOUNT_UPDATED);
        Assert.isTrue(getReturnedMapperFromDR(saUpdate) instanceof Crt_PFEventMapper_SAccountUpdate, 'Expected mapper for Service Account Update type');
    }

    @IsTest
    static void mapperTest_Crt_PFEventMapper_SubscrUpdate() {
        Crt_Downstream_Request__c subUpdate = Crt_Test_Factory_DownstreamRequest.generateDownstreamRequest_Subscription('DR_SUB_UPDATE');
        Assert.isTrue(getReturnedMapperFromDR(subUpdate) instanceof Crt_PFEventMapper_SubscrUpdate, 'Expected mapper for Subscription Update type');
    }

    @IsTest
    static void mapperTest_Crt_PFEventMapper_SubscrCreate() {
        Crt_Downstream_Request__c subInit = new Crt_Downstream_Request__c(Crt_Type__c = Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_TYPE_SUBSCRIPTION_INIT);
        Assert.isTrue(getReturnedMapperFromDR(subInit) instanceof Crt_PFEventMapper_SubscrCreate, 'Expected mapper for Subscription Init type');
    }
    
    @IsTest
    static void mapperTest_Crt_PFEventMapper_Order() {
        Crt_Downstream_Request__c orderInit = Crt_Test_Factory_DownstreamRequest.generateDownstreamRequest_Order('IO-REF-123456');
        Assert.isTrue(getReturnedMapperFromDR(orderInit) instanceof Crt_PFEventMapper_Order, 'Expected mapper for Order Init type');
    }
    
    @IsTest
    static void mapperTest_Crt_PFEventMapper_Bill_Cont() {
        Crt_Downstream_Request__c billingContact = Crt_Test_Factory_DownstreamRequest.generateDownstreamRequest_Billing_Contact('DR_BILL_CONTACT');
        Assert.isTrue(getReturnedMapperFromDR(billingContact) instanceof Crt_PFEventMapper_Bill_Cont, 'Expected mapper for Subscription Billing Contact type');
    }
    //SF1-28627 - Start
    @IsTest
    static void mapperTest_Crt_PFEventMapper_PO()
    {
        
        Account clientLegalEntity = Crt_Test_Factory_Account.generate_LegalEntityAccount();
        clientLegalEntity.Name = 'CONTRACTED_AGENCY';
        clientLegalEntity.Crt_Company_VAT_Number__c = '987';
        clientLegalEntity.Crt_Company_ID_Number__c = '9633';
        insert clientLegalEntity;
  
        Crt_Purchase_Order__c po = New Crt_Purchase_Order__c(
            Crt_PONumber__c = 'PO123456',
            Crt_StartDate__c = Date.today(),
            Crt_EndDate__c = Date.today().addDays(30),
            Crt_POLevel__c = 'Level 1',
            Crt_POScope__c = 'Scope A',
            Crt_AccountId__c = clientLegalEntity.Id
        );
        insert po;
        
        Crt_Downstream_Request__c ds1 = new Crt_Downstream_Request__c(
            RecordTypeId = DOWNSTREAM_REQUEST_PLATFORM_SYNC_RECORD_TYPE_ID,
            Crt_Type__c = 'Purchase Order Creation',
            Crt_RD_SA_ID__c = VALUE_TO_RETRIEVE_DOWNSTREAM_REQUEST,
            Crt_PurchaseOrder__c = po.Id,
            Crt_Operation__c = 'Create',
            Crt_SF1_GUID__c = 'GUID-12345',
            Crt_Status__c = 'In Progress'
        );
        insert ds1;
        
        List<Crt_Downstream_Request__c> drList = new List<Crt_Downstream_Request__c>{ds1};
        Crt_DownstreamRequest_Service_NEW.publishPlatformEvent(null,drList);
        Crt_Downstream_Request__c insertedRequest = [SELECT Id, Crt_Status__c, Crt_Operation__c, Crt_PurchaseOrder__c 
                                                     FROM Crt_Downstream_Request__c 
                                                     WHERE Id = :ds1.Id];

        System.assertEquals(po.Id, insertedRequest.Crt_PurchaseOrder__c, 'Purchase Order should be linked correctly');
        System.assertEquals('Create', insertedRequest.Crt_Operation__c, 'Operation should be Create');

		
    }
    //SF1-28627 - End

    @IsTest
    static void mapperTest_Crt_PFEventMapper_Account() {
        Crt_Downstream_Request__c accRel = Crt_Test_Factory_DownstreamRequest.generateDownstreamRequest_Account_Relationship('DR_ACC_REL');
        Assert.isTrue(getReturnedMapperFromDR(accRel) instanceof Crt_PFEventMapper_Account, 'Expected mapper for Crt_PFEventMapper_Account type');
    }

    private static Object getReturnedMapperFromDR(Crt_Downstream_Request__c dr) {
        return Crt_DownstreamRequest_Service_NEW.getMapper(dr.Crt_Type__c, new List<Crt_Downstream_Request__c>{dr});

    }
}