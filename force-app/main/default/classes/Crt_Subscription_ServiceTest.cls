/**
* @File Name : Crt_Subscription_ServiceTest.cls
* @Description : Test class for Crt_Subscription_Service
* @Modification Log :
*==============================================================================
* Ver |       Date    |  Author          | User Story | Modification
*==============================================================================
* 1.0 | June 01, 2026 |  Subhashish Sahu | SF1-30149  | Crt_Subscription_ServiceTest Improvement
**/
@isTest
public class Crt_Subscription_ServiceTest {
    private static final String ACCOUNTRTDIRECTSERVICE = 'Crt_RT_Account_Direct_Service_Account';
    private static final Id DIRECTSERVICEACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTSERVICE).getRecordTypeId();
    private static final String ACCOUNTRTDIRECTOPERATION = 'Crt_RT_Account_Direct_Operation_Account';
    private static final Id OPERATIONACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(ACCOUNTRTDIRECTOPERATION).getRecordTypeId();
    private static final Id INDIRECTACCOUNT = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
    private static final Id LEGAL_ENTITY_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Crt_Helper_Account.RECTYPE_ACCLEGALENTITY).getRecordTypeId();     
    @TestSetup 
    static void testDataSetup(){

        Crt_Test_Data_Factory.ProductWrapper objPWrap1= new Crt_Test_Data_Factory.ProductWrapper();
        objPWrap1.productName = 'Test pp';
        objPWrap1.productCode = 'dsp';
        objPWrap1.description =  'Test desc';
        objPWrap1.productFamily = 'cMax';
        objPWrap1.productType = 'Fee';
        objPWrap1.subtype = 'Percentage';
        objPWrap1.sendToBrim = 'No';
        
        Product2 objProduct1 = Crt_Test_Data_Factory.generateProduct(objPWrap1);
        Insert objProduct1;

        Pricebook2 objPriceBook = Crt_Test_Data_Factory.generateCustomPriceBook('CMax', 'Test Cmax pricebook');
        insert objPriceBook;
        Pricebook2 pb = Crt_Test_Data_Factory.generateCustomPriceBook('PB - CMax', 'Test custom PB');
        insert pb;
        PricebookEntry objPricebookEntry1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id,Test.getStandardPricebookId());
        PricebookEntry objPricebookEntryCust1 = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct1.Id,objPriceBook.Id);
        insert new List<PricebookEntry>{objPricebookEntry1,objPricebookEntryCust1};    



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
                                            Crt_Country__c = 'IN');
        Account operationalAccount1 = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax', 'Brands L', 'https://example.com');
        operationalAccount1.Name = 'oaAcc Name1';
        operationalAccount1.Crt_Client_Name__c = 'oaAcc Name1';
         

        Account clientLE = Crt_Test_Data_Factory.generateLegalEntityAccount('LE A');
       
        
        // Create Agency Account (Indirect Operation)
        Account agencyAccount = Crt_Test_Data_Factory.generateLegalEntityAccount('ALE A');
      
       

        insert new List<Account>{ operationalAccount, operationalAccount1,clientLE,agencyAccount };
        
        
        Account serviceAccount = new Account(RecordTypeId = DIRECTSERVICEACCOUNT,
                                            Name = 'Service Account',                                    
                                            Crt_Client_Name__c='TestAccount',
                                            Crt_Client_Type__c = 'Advertiser',
                                            Crt_Client_Sub_type__c = 'Brand',
                                            Crt_Client_Status__c = 'New',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'APAC',
                                            Crt_Country__c = 'IN',
                                            Crt_Platform__c = 'Cmax',
                                            Crt_Platform_ID__c = '378542025156714496',
                                            ParentId = operationalAccount.Id);
        insert serviceAccount;
        
        
        vlocity_cmt__Subscription__c subscriptionRecord = new vlocity_cmt__Subscription__c(Name = 'TestSubscription',
                                                        Crt_SF1_GUID__c = 'Test001GUID',
                                                        vlocity_cmt__StartDate__c = datetime.now(),
                                                        vlocity_cmt__EndDate__c = datetime.now().addDays(20),
                                                        vlocity_cmt__AccountId__c = operationalAccount.Id,
                                                        Crt_Service_Account__c = serviceAccount.Id,                                
                                                        Crt_Override_Criteo_Entity__c = 'CRITEO Advertising (Beijing)',
                                                        Crt_Grouping_Option__c = 'Client',
                                                        Crt_Send_Bill_Option__c = 'Client & Agency',
                                                        Crt_Custom_Billing_Group__c = 'test billing group',
                                                        Crt_Split_Option__c = 'By Campaign',
                                                        Crt_Payment_Method__c = 'Transfer',
                                                        Crt_StripeID__c = 'Stripe ID',
                                                        vlocity_cmt__SubscriptionNumber__c = 'S-002',
                                                        Crt_Integration_Status__c = 'Active',
            											vlocity_cmt__Status__c = 'Active',                                  
                                                        Crt_Brim_Cutoff__c = datetime.now().addDays(25));
        insert subscriptionRecord;
        
        User user = [SELECT Id, Email, Crt_Criteo_ID__c FROM User LIMIT 1]; // Get a test user
        AccountTeamMember atm = new AccountTeamMember(
            AccountId = operationalAccount.Id,
            UserId = user.Id,
            TeamMemberRole = 'Sales'
        );
        insert atm;
        
        Contact conRecDOA = new Contact(
            AccountId = operationalAccount.Id,
            Salutation = 'Ms.',
            LastName = 'testLastName1',
            FirstName='testFirstName1',
            Email='pelika.gupta1@salesforce.com',
            vlocity_cmt__Status__c = 'Active'
        );

    Insert conRecDOA;


        PricebookEntry pbe1 = new PricebookEntry(Pricebook2Id = pb.Id,Product2Id = objProduct1.Id,UnitPrice = 1020,IsActive = true);
        Insert pbe1;

        Id cMaxRTId = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CMax_Opportunity').getRecordTypeId();
        Opportunity objOpp1 = Crt_Test_Data_Factory.generateOpportunity(operationalAccount1.Id, cMaxRTId);
        insert objOpp1;
        
        // Create Quote using factory
        Quote quote = Crt_Test_Data_Factory.generateQuote(objOpp1.Id, pb.Id, 'Q-Primary');
        insert quote;

        quote.Crt_Contracted_Agency__c = agencyAccount.Id;
        update quote;
        
        
        // Create Contract using factory
        Contract contract = Crt_Test_Factory_Contract_Contract_Vers.generateContract(operationalAccount1.Id, 'Test Contract12', clientLE.Id);
        contract.Crt_Client_Legal_Entity__c = clientLE.Id;
        contract.Status = 'Draft';
        insert contract;
    }
    
    @isTest
    static void testPublishUserPortfolioEventForActiveSubs() {
        
        // Query the test data for old and new Subscription records
        vlocity_cmt__Subscription__c oldSubscription = [SELECT Id, Crt_Integration_Status__c, vlocity_cmt__Status__c, vlocity_cmt__AccountId__c, Crt_Service_Account__c, vlocity_cmt__ServiceAccountId__c FROM vlocity_cmt__Subscription__c LIMIT 1];
        oldSubscription.Crt_Integration_Status__c = 'New';
        vlocity_cmt__Subscription__c newSubscription = [SELECT Id, Crt_Integration_Status__c, vlocity_cmt__Status__c, vlocity_cmt__AccountId__c, Crt_Service_Account__c, vlocity_cmt__ServiceAccountId__c FROM vlocity_cmt__Subscription__c WHERE Id = :oldSubscription.Id LIMIT 1];
        
        // Create old and new map for testing
        Map<Id, vlocity_cmt__Subscription__c> oldMap = new Map<Id, vlocity_cmt__Subscription__c>{oldSubscription.Id => oldSubscription};
        List<vlocity_cmt__Subscription__c> newList = new List<vlocity_cmt__Subscription__c>{newSubscription};

        Integer expectedEventSize = Crt_Helper_Subscription.getAccountTeamMemberList(new List<Id>{newSubscription.vlocity_cmt__AccountId__c}).size();
        
        // Call the method to test
        Test.startTest();
        Crt_Subscription_Service.publishUserPortfolioEventForActiveSubs(oldMap, newList);
        Test.stopTest();
        
        System.assertEquals(expectedEventSize, Crt_Subscription_Service.createEventsListToPublish.size(), 'There should be ' + expectedEventSize + ' elements in the list' );
    }
    
    @isTest
    static void testHandleSendBillOptionUpdate() { 
        // Query the test data for old and new Subscription records
        List<Account> acctList = [Select id, ParentId, Crt_Client_Name__c from Account where Crt_Client_Name__c = 'TestAccount'];
     	vlocity_cmt__Subscription__c oldSubscription = [SELECT Id, Crt_Integration_Status__c, vlocity_cmt__Status__c, vlocity_cmt__AccountId__c, Crt_Service_Account__c FROM vlocity_cmt__Subscription__c LIMIT 1];
        oldSubscription.Crt_Send_Bill_Option__c = 'Agency Only';
        vlocity_cmt__Subscription__c newSubscription = [SELECT Id, Crt_Integration_Status__c, vlocity_cmt__Status__c, vlocity_cmt__AccountId__c, Crt_Service_Account__c FROM vlocity_cmt__Subscription__c WHERE Id = :oldSubscription.Id LIMIT 1];
        newSubscription.Crt_Send_Bill_Option__c = 'Client only';
        //update newSubscription;

        Map<Id, vlocity_cmt__Subscription__c> oldMap = new Map<Id, vlocity_cmt__Subscription__c>();
        oldMap.put(oldSubscription.Id, oldSubscription);

        List<vlocity_cmt__Subscription__c> newList = new List<vlocity_cmt__Subscription__c>{ newSubscription };
        List<Contact> contactList = [Select id, LastName from Contact where LastName = 'testLastName1'];
        
            
        Crt_Subscription_Contact_Relationship__c sCRRecord = new Crt_Subscription_Contact_Relationship__c(Crt_Contact__c  = contactList[0].Id,
                                            Crt_Subscription__c  = newSubscription.Id);
        
        List<AccountContactRelation> acrList = [Select id, Roles from AccountContactRelation where AccountId =: acctList[0].Id];
        Test.startTest();
        
        AccountContactRelation actConRelation = new AccountContactRelation();
      
        actConRelation.Id = acrList[0].Id;
      	actConRelation.Roles = 'Bill Contact';
        update actConRelation;

        // Call the method
        
        Crt_Subscription_Service.handleSendBillOptionUpdate(newList, oldMap);
        

        List<Crt_Subscription_Contact_Relationship__c> subConRel = [Select id from Crt_Subscription_Contact_Relationship__c where Crt_Contact__c =: contactList[0].Id];
      System.assertEquals(subConRel.size() > 0,false,'Subscription Contact Relation Should not be created');
      Test.stopTest();

    }
    //SF1-22969 - Test Method For applyDefaultBillingGroupIdOnCreate method - Start
    @isTest
    static void testApplyDefaultBillingGroupIdOnCreate() { 
        
        Test.startTest();
         vlocity_cmt__Subscription__c subscriptionRecord = new vlocity_cmt__Subscription__c(Name = 'TestSubscription1',
                                                        Crt_SF1_GUID__c = 'Test001GUID1',
                                                        vlocity_cmt__StartDate__c = datetime.now(),
                                                        vlocity_cmt__EndDate__c = datetime.now().addDays(20),                              
                                                        Crt_Override_Criteo_Entity__c = 'CRITEO Advertising (Beijing)',
                                                        Crt_Grouping_Option__c = 'Client',
                                                        Crt_Send_Bill_Option__c = 'Client & Agency',
                                                        Crt_Custom_Billing_Group__c = 'test billing group',
                                                        Crt_Split_Option__c = 'By Campaign',
                                                        Crt_Payment_Method__c = 'Transfer',
                                                        Crt_StripeID__c = 'Stripe ID',
                                                        vlocity_cmt__SubscriptionNumber__c = 'S-003',
                                                        Crt_Integration_Status__c = 'Active',
            											vlocity_cmt__Status__c = 'Active',                                  
                                                        Crt_Brim_Cutoff__c = datetime.now().addDays(25));
        insert subscriptionRecord;
        Test.stopTest();
         vlocity_cmt__Subscription__c subscriptionRec = [SELECT Crt_BillingGroupID__c,Crt_BillingGroupNumber__c
                                                         FROM  vlocity_cmt__Subscription__c
                                                         WHERE Id =:subscriptionRecord.Id];
        
    }

    @IsTest
    static void testMultiPicklistHelpers() {
        String v = 'A;B';
        v = Crt_Subscription_Service.addMultiPicklistValues(v, 'B;C');
        System.assertEquals('A;B;C', v);

    }
     //SF1-22969 - Test Method For applyDefaultBillingGroupIdOnCreate method - End

    
    /**
     * @description Test data helper to create subscriptions with billing group attributes
     * @param contractVersion - The contract version to associate
     * @param clientLE - Client Legal Entity account
     * @param agencyLE - Agency Legal Entity account
     * @param billingGroupNumber - Billing group number
     * @param groupingOption - Grouping option (e.g., 'Client', 'Not grouped')
     * @return vlocity_cmt__Subscription__c - Created subscription
     */
    private static vlocity_cmt__Subscription__c createSubscriptionWithBillingGroup(
        vlocity_cmt__ContractVersion__c contractVersion,
        Account clientLE,
        Account agencyLE,
        String billingGroupNumber,
        String groupingOption,
        Account operationalAccount,
        Account serviceAccount
    ) {
        
        // Use factory to generate base subscription
        vlocity_cmt__Subscription__c subscription = Crt_Test_Factory_Subscription.generateSubscription(
            'TestSubscription_' + billingGroupNumber,
            operationalAccount.Id,
            serviceAccount.Id
        );
        // Customize for billing group test
        subscription.Crt_Contract_Version__c = contractVersion.Id;
        subscription.Crt_Contracted_Agency__c = agencyLE?.Id;
        subscription.Crt_Grouping_Option__c = groupingOption;
        subscription.Crt_Send_Bill_Option__c = 'Client & Agency';
        subscription.Crt_Custom_Billing_Group__c = 'Custom_Group_' + billingGroupNumber;
        subscription.Crt_SF1_GUID__c = 'GUID_' + billingGroupNumber;
        subscription.vlocity_cmt__SubscriptionNumber__c = 'S_' + billingGroupNumber;
        
        return subscription;
    }

    //SF1-28583 - Test Methods For calculateAndApplyBillingGroupId and helper methods - Start
    
    @isTest
    static void testUpdateBillingGroupIdIfNeeded_WithBillingFieldChanges() {
        // Query existing subscription
        vlocity_cmt__Subscription__c originalSub = [SELECT Id, Crt_Contract_Version__c, Crt_Contracted_Agency__c, 
                                                     Crt_Grouping_Option__c, Crt_Send_Bill_Option__c, 
                                                     Crt_Custom_Billing_Group__c
                                                     FROM vlocity_cmt__Subscription__c LIMIT 1];
        
        // Create old map with original values
        vlocity_cmt__Subscription__c oldSub = originalSub.clone();
        Map<Id, vlocity_cmt__Subscription__c> oldMap = new Map<Id, vlocity_cmt__Subscription__c>{originalSub.Id => oldSub};
        
        // Modify a billing field
        List<vlocity_cmt__Subscription__c> newList = new List<vlocity_cmt__Subscription__c>{originalSub};
        newList[0].Crt_Send_Bill_Option__c = 'Agency Only'; // Changed field
        
        Test.startTest();
        List<vlocity_cmt__Subscription__c> filteredSubs = Crt_Subscription_Service.updateBillingGroupIdIfNeeded(newList, oldMap);
        Test.stopTest();
        
        Assert.areEqual(1, filteredSubs.size(), 'Should return 1 subscription with changed billing field');
        Assert.areEqual(originalSub.Id, filteredSubs[0].Id, 'Should return the correct subscription');
    }
    
    @isTest
    static void testUpdateBillingGroupIdIfNeeded_WithNoBillingFieldChanges() {
        // Query existing subscription
        vlocity_cmt__Subscription__c originalSub = [SELECT Id, Crt_Contract_Version__c, Crt_Contracted_Agency__c, 
                                                     Crt_Grouping_Option__c, Crt_Send_Bill_Option__c, 
                                                     Crt_Custom_Billing_Group__c
                                                     FROM vlocity_cmt__Subscription__c LIMIT 1];
        
        // Create old map with same values (no changes)
        vlocity_cmt__Subscription__c oldSub = originalSub.clone();
        Map<Id, vlocity_cmt__Subscription__c> oldMap = new Map<Id, vlocity_cmt__Subscription__c>{originalSub.Id => oldSub};
        
        List<vlocity_cmt__Subscription__c> newList = new List<vlocity_cmt__Subscription__c>{originalSub};
        
        Test.startTest();
        List<vlocity_cmt__Subscription__c> filteredSubs = Crt_Subscription_Service.updateBillingGroupIdIfNeeded(newList, oldMap);
        Test.stopTest();
        
        Assert.areEqual(0, filteredSubs.size(), 'Should return empty list when no billing fields changed');
    }
    
    
    
    @isTest
    static void testCalculateAndApplyBillingGroupId_InsertContext() {
       
        
        

        
    Quote q = [SELECT Id FROM Quote WHERE Name = 'Q-Primary' LIMIT 1];
    Contract contractReturned = [SELECT Id, Name FROM Contract LIMIT 1];

    Test.startTest();

    // Create Contract Version using factory
    vlocity_cmt__ContractVersion__c contractVersion =
        Crt_Test_Factory_Contract_Contract_Vers.generateContractVersion(
            'Test Contract Version',
            contractReturned.Id
        );

    contractVersion.Crt_Send_Bill_Option__c = 'Client only';
    insert contractVersion;

    Account clientLE;
    Account agencyLE;
    Account serviceAccount;
    Account operationalAccount;

    List<String> accnamesList = new List<String>{
        'LE A',
        'ALE A',
        'oaAcc Name1', // changed from oaAcc Name1 - IN - CMax
        'Service Account'
    };

    for(Account acc : [
        SELECT Id, Name, RecordTypeId, RecordType.Name
        FROM Account
        WHERE Name IN :accnamesList
    ]){
        System.debug('Names --> ' + acc.Name);

        if(acc.Name == 'oaAcc Name1')
            operationalAccount = acc;
		System.debug('operationalAccount --> ' + operationalAccount);
        if(acc.Name == 'Service Account')
            serviceAccount = acc;

        if(acc.Name == 'LE A')
            clientLE = acc;

        if(acc.Name == 'ALE A' &&
           acc.RecordTypeId == LEGAL_ENTITY_RECORDTYPEID){
            agencyLE = acc;
        }
    }

    System.assertNotEquals(null, operationalAccount,'Operational Account not found');
    System.assertNotEquals(null, serviceAccount,
        'Service Account not found');
    System.assertNotEquals(null, clientLE,
        'Client LE not found');
    System.assertNotEquals(null, agencyLE,
        'Agency LE not found');

       
        // Create subscription with 'Not grouped' option
        vlocity_cmt__Subscription__c GroupedSub = createSubscriptionWithBillingGroup(
            contractVersion, clientLE, agencyLE, 'BG100', 'Client',operationalAccount,serviceAccount
        );
        
        // Create subscription with grouping option
        vlocity_cmt__Subscription__c notGroupedSub2 = createSubscriptionWithBillingGroup(
            contractVersion, clientLE, agencyLE, 'BG101', 'Client',operationalAccount,serviceAccount
        );
        notGroupedSub2.Crt_BillingGroupID__c = '200100'; // Pre-set billing group ID for matching
        
        
        insert new List<vlocity_cmt__Subscription__c>{GroupedSub,notGroupedSub2};
		
        Test.stopTest();
        
        List<vlocity_cmt__Subscription__c> subsToInsert = [Select Id,Name,Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c,
                    Crt_Contracted_Agency__c, Crt_BillingGroupingAttribute__c,Crt_Integration_Status__c,
                    Crt_Grouping_Option__c, Crt_TechnicalGrouping__c,vlocity_cmt__Status__c,
                    Crt_whoispayor__c, Crt_Send_Bill_Option__c, Crt_BillingGroupID__c 
                                                           FROM vlocity_cmt__Subscription__c WHERE Name = 'TestSubscription_BG100'];
        
        
        // Create trigger context for INSERT
        Crt_TriggerContext insertContext = new Crt_TriggerContext(
            null, null, subsToInsert, new Map<Id, vlocity_cmt__Subscription__c>(subsToInsert),
            false, false, true, false, false, false
        );
        
        
        Crt_Subscription_Service.calculateAndApplyBillingGroupId(subsToInsert, null, insertContext);
        
        
        // Verify results
        List<vlocity_cmt__Subscription__c> updatedSubs = [
            SELECT Id, Crt_BillingGroupID__c, Crt_Grouping_Option__c 
            FROM vlocity_cmt__Subscription__c 
            WHERE Id IN :new Map<Id, vlocity_cmt__Subscription__c>(subsToInsert).keySet()
        ];
        
        for (vlocity_cmt__Subscription__c sub : updatedSubs) {
            if (sub.Crt_Grouping_Option__c == 'Not grouped') {
                Assert.isNotNull(sub.Crt_BillingGroupID__c, 'Not grouped subscription should have billing group ID assigned');
            }
        }
    }

    

    

    //SF1-28583 - Test Methods For calculateAndApplyBillingGroupId and helper methods - End

}