@isTest
public  class Crt_PFEventMapper_OrderTest {

    private static final String ORDER_REF_BEGIN = 'IO-';
    private static final String ORDER_REF_END = '123456ABC';

    private static final String ORDER_TECH_REF_NUMBER = ORDER_REF_BEGIN  + ORDER_REF_END;

    @TestSetup
    static void makeData(){
        PriceBook2 pbook = Crt_Test_Data_Factory.generateCustomPriceBook('PRICEBOOK_NAME', 'ITS A PRICEBOOK');
        insert pbook;
        

        // CONTRACT

        // Contracted Agency
        Account contractedAgency = Crt_Test_Factory_Account.generate_LegalEntityAccount();
        // change that to avoid to have to bypass duplicate rules
        contractedAgency.Name = 'CONTRACTED_AGENCY';
        contractedAgency.Crt_Company_VAT_Number__c = '987';
        contractedAgency.Crt_Company_ID_Number__c = '9633';
        insert contractedAgency;


        // Client legal entity
        Account clientLegalEntity = Crt_Test_Factory_Account.generate_LegalEntityAccount();
        clientLegalEntity.Name = 'CLEGAL';
        insert clientLegalEntity;

        Crt_Downstream_Request__c dreq = Crt_Test_Factory_DownstreamRequest.generateDownstreamRequest_Order(ORDER_TECH_REF_NUMBER);
        insert dreq;

        Order ord1 = [SELECT Id, EffectiveDate, EndDate, ContractId, AccountId FROM Order WHERE Id = :dreq.Crt_Order__c LIMIT 1];
        
        Contract contract = Crt_Test_Factory_Contract_Contract_Vers.generateContract(ord1.AccountId, 'CONTRACT_NAME');
        contract.Crt_Client_Legal_Entity__c = clientLegalEntity.Id;
        contract.CurrencyIsoCode = 'EUR';
        insert contract;

        contract.Status = 'Activated';
        update contract;
        // CONTRACT
        
        ord1.Pricebook2Id = pbook.Id;
        ord1.ContractId = contract.Id;
        update ord1;

        Crt_Test_Data_Factory.ProductWrapper objPWrap = new Crt_Test_Data_Factory.ProductWrapper();
        objPWrap.productName = 'CMax - Onsite';
        objPWrap.productCode = 'BRL4';
        objPWrap.description = 'Test';
        objPWrap.productFamily = 'cMax';
        objPWrap.productType = 'Product';
        objPWrap.subtype = 'Amount';
        objPWrap.sendToBrim = 'No';
        Product2 product = Crt_Test_Data_Factory.generateProduct(objPWrap);
        product.Crt_SendtoBRIM__c = 'Yes';
        insert product;
        
        PricebookEntry standardEntry = Crt_Test_Data_Factory.genaratePricebookEntry(product.Id , Test.getStandardPricebookId());
        insert standardEntry;

        PricebookEntry entry2 = Crt_Test_Data_Factory.genaratePricebookEntry(product.Id , pbook.Id);
        insert entry2;

        OrderItem orderitem = Crt_Test_Data_Factory.generateOrderItem(ord1.Id, entry2.Id);
        insert orderitem;
    }
    

    


    @isTest
    public static void testMapping(){
        // setup
        Crt_Downstream_Request__c dreq = [SELECT Id FROM Crt_Downstream_Request__c WHERE Crt_Type__c = :Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_TYPE_ORDER_INIT];
        List<Crt_Downstream_Request__c> drPopulatedList = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dreq.Id});
        
        // Mapper
        Crt_PFEventMapper_Abstract mapper = Crt_PFEventMapper_Order.getInstance(drPopulatedList);
        
        Crt_Downstream_Request__c singleDR = drPopulatedList.get(0);
        Crt_DReq_PFEvent_Payloads_Wrap.Order_DTO orderDTO = (Crt_DReq_PFEvent_Payloads_Wrap.Order_DTO) mapper.computePayload(singleDR, null);

        Assert.isNotNull(orderDTO, 'The mapper should have returned a non null Object');
        // Verify mapping
        Assert.areEqual(singleDR.Crt_Order__r?.Crt_SF1_GUID__c,orderDTO.Order.OrderGUID);
        Assert.areEqual(ORDER_REF_END,orderDTO.Order.OrderNumber, 'The order number should have been extracted correctly by removing the beginning correctly as per regex');
        Assert.areEqual(singleDR?.Crt_Order__r?.Status , orderDTO.Order.OrderStatus);
        Assert.areEqual(singleDR?.Crt_Order__r?.CurrencyIsoCode, orderDTO.Order.OrderCurrency);
        Assert.isNotNull(orderDTO.Order.StartDate);
        Assert.isNotNull(orderDTO.Order.EndDate);

    }


    @isTest
    public static void testPlatformEventMapping(){

        // setup
        Crt_Downstream_Request__c dreq = [SELECT Id FROM Crt_Downstream_Request__c WHERE Crt_Type__c = :Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_TYPE_ORDER_INIT];

        List<Crt_Downstream_Request__c> drPopulatedList = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dreq.Id});
        // Mapper
        Crt_PFEventMapper_Abstract mapper = Crt_PFEventMapper_Order.getInstance(drPopulatedList);
        Crt_Downstream_Request__c singleDR = drPopulatedList.get(0);

        String operation = 'coup de poing';
        Crt_Order_Create_Event__e event = (Crt_Order_Create_Event__e) mapper.mapDownstreamRequestToPlatformeEvent(singleDR, operation);
        Assert.areEqual(singleDR.Crt_SF1_GUID__c, event.Crt_SF1_GUID__c);
        Assert.areEqual(operation, event.Crt_Operation__c);
    }



    @isTest
    public static void extractOrderNumber(){
        Crt_PFEventMapper_Order mapper = new Crt_PFEventMapper_Order(new List<Crt_Downstream_Request__c>());
        String tocatch = 'TOCATxH12349988';

        // O-yyy      returns yyy
        String caught = mapper.extractOrderNumber('O-' + tocatch);
        Assert.areEqual(tocatch, caught);
        
        // IO-yyy     returns yyy
        caught = mapper.extractOrderNumber('IO-' + tocatch);
        Assert.areEqual(tocatch, caught);

        // C-xxx-yyy  returns yyy (third segment)
        caught = mapper.extractOrderNumber('C-BLABLABLA-' + tocatch);
        Assert.areEqual(tocatch, caught);

        caught = mapper.extractOrderNumber('we don care, just it doesnt match the pattern' + tocatch);
        Assert.isTrue(String.isBlank(caught), 'Not matching the pattern should return a blank String');
    }

    // BEGIN: retrieveOrderDateSpan tests
    @isTest
    public static void testRetrieveOrderDateSpan_ReplacedYes() {
        /*User byPass = Crt_Test_Factory_User.generateSysAdminUser('jean-michel@apeupres.fr');
        byPass.Crt_Bypass_Validation_Rules__c = true;
        byPass.Crt_Bypass_Automations__c = true;
        insert byPass;*/
        User byPass = Crt_Test_Factory_User.generateSysAdminUserWithPermissionSetGroup('System Administration','System Administration'); 
        
        System.runAs(byPass){
            // Use factory to create base downstream request and related account/order
            Crt_Downstream_Request__c dreq = [SELECT Id FROM Crt_Downstream_Request__c WHERE Crt_Type__c = :Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_TYPE_ORDER_INIT];
            dreq = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dreq.Id}).get(0);
            Order ord1 = [SELECT Id, EffectiveDate, EndDate, ContractId, AccountId, Pricebook2Id,CurrencyIsoCode,Crt_TECH_Reference_Number__c FROM Order WHERE Id = :dreq.Crt_Order__c LIMIT 1];
            Date baseEffectiveDate =ord1.EffectiveDate;
            
            // Create a second related order with 'Draft' status and later EndDate
            Order ord2 = ord1.clone(false, true, false, false);
            ord2.Status = 'Draft';
            ord2.EffectiveDate = ord2.EffectiveDate.addDays(5);
            ord2.EndDate = ord2.EndDate.addDays(5);
            ord2.Type = Crt_PFEventMapper_Order.CHANGE_ORDER;
            insert ord2;

            // create OLI
            OrderItem orderitem = Crt_Test_Data_Factory.generateOrderItem(ord2.Id, [SELECT Id FROM PricebookEntry WHERE Pricebook2Id = :ord1.Pricebook2Id LIMIT 1].Id);
            insert orderitem;

            ord2.Status = Crt_PFEventMapper_Order.STATUS_COMPLETED;
            ord2.Crt_Replace_Previous_Order__c = 'Yes';
            update ord2;
            
            // Update ord1 to 'Replaced' and set Crt_Replace_Previous_Order__c
            ord1.Status = Crt_PFEventMapper_Order.STATUS_REPLACED;
            update ord1;

            // Replace the order in Downstream Request
            dreq.Crt_Order__c = ord2.Id;
            update dreq;
            // Reload dreq to get updated order relationship
            dreq = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dreq.Id}).get(0);
            ord1 = [SELECT Id, EffectiveDate, EndDate, ContractId, AccountId FROM Order WHERE Id = :dreq.Crt_Order__c LIMIT 1];

            Crt_PFEventMapper_Order mapper = Crt_PFEventMapper_Order.getInstance(new List<Crt_Downstream_Request__c>{dreq});
            Test.startTest();
            Crt_PFEventMapper_Order.Crt_OrderDatesWrapper wrapper = mapper.retrieveOrderDateSpan(dreq);
            Test.stopTest();
            Assert.isNotNull(wrapper, 'Wrapper should not be null');
            Assert.isNotNull(ord1.ContractId, 'Contract ID should not be null');
            Assert.areEqual(baseEffectiveDate, wrapper.earliestStartDate, 'Earliest start date should match');
            Assert.areEqual(ord2.EndDate, wrapper.latestEndDate, 'Latest end date should match');
        }        
    }

    @isTest
    public static void testRetrieveOrderDateSpan_ReplacedNo() {

        User byPass = Crt_Test_Factory_User.generateSysAdminUser('jean-michel@apeupres.fr');
        byPass.Crt_Bypass_Validation_Rules__c = true;
        byPass.Crt_Bypass_Automations__c = true;
        insert byPass;
        
        System.runAs(byPass){
            // prepare data
            Crt_Downstream_Request__c dreq = [SELECT Id FROM Crt_Downstream_Request__c WHERE Crt_Type__c = :Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_TYPE_ORDER_INIT];
            dreq = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dreq.Id}).get(0);
            
            // update order
            Order ord1 = [SELECT Id, EffectiveDate, EndDate, ContractId, AccountId FROM Order WHERE Id = :dreq.Crt_Order__c LIMIT 1];
            ord1.Status = 'Completed';
            ord1.Crt_Replace_Previous_Order__c = 'No';
            update ord1;
            
            dreq = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dreq.Id}).get(0);
            Crt_PFEventMapper_Order mapper = new Crt_PFEventMapper_Order(new List<Crt_Downstream_Request__c>());
            Test.startTest();
            Crt_PFEventMapper_Order.Crt_OrderDatesWrapper wrapper = mapper.retrieveOrderDateSpan(dreq);
            Test.stopTest();
            Assert.isNotNull(wrapper, 'Wrapper should not be null');
            Assert.areEqual(ord1.EffectiveDate, wrapper.earliestStartDate, 'Earliest start date should match');
            Assert.areEqual(ord1.EndDate, wrapper.latestEndDate, 'Latest end date should match');
        }

    }

    @isTest
    public static void testRetrieveOrderDateSpan_EmptyResult() {
        // Create a downstream request with a unique tech ref number
        String nonMatchingRef = 'NONMATCHING';
        Crt_Downstream_Request__c dreq = [SELECT Id FROM Crt_Downstream_Request__c WHERE Crt_Type__c = :Crt_Test_Factory_DownstreamRequest.DOWNSTREAM_REQUEST_TYPE_ORDER_INIT];
        dreq = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dreq.Id}).get(0);
        // Update the order to have a non-matching status and Crt_Replace_Previous_Order__c
        Order ord1 = [SELECT Id, EffectiveDate, EndDate, ContractId, AccountId FROM Order WHERE Id = :dreq.Crt_Order__c LIMIT 1];
        ord1.Status = 'Draft';
        ord1.Crt_Replace_Previous_Order__c = 'Yes';
        update ord1;
        dreq = Crt_DownstreamRequest_DAO.retrieveDownstreamRequestsFromIds(new Set<Id>{dreq.Id}).get(0);
        Crt_PFEventMapper_Order mapper = new Crt_PFEventMapper_Order(new List<Crt_Downstream_Request__c>());
        Test.startTest();
        Crt_PFEventMapper_Order.Crt_OrderDatesWrapper wrapper = mapper.retrieveOrderDateSpan(dreq);
        Test.stopTest();
        Assert.isNotNull(wrapper, 'Wrapper should not be null');
        Assert.isNull(wrapper.earliestStartDate, 'Earliest start date should be null');
        Assert.isNull(wrapper.latestEndDate, 'Latest end date should be null');
    }
    // END: retrieveOrderDateSpan tests
}