@isTest
public  class Crt_Test_Factory_DownstreamRequest {

    
    public static final String DOWNSTREAM_REQUEST_TYPE_CONTRACT_INIT = 'Contract Init';
    public static final String DOWNSTREAM_REQUEST_TYPE_CONTRACT_UPDATE = 'Contract Update';
    public static final String DOWNSTREAM_REQUEST_TYPE_ORDER_PRODUCT = 'Order Product';
    public static final String DOWNSTREAM_REQUEST_TYPE_SERVICE_ACCOUNT_CREATION = 'Service Account Creation';
    public static final String DOWNSTREAM_REQUEST_TYPE_SERVICE_ACCOUNT_UPDATED = 'Service Account Updated';
    public static final String DOWNSTREAM_REQUEST_TYPE_SUBSCRIPTION_BILLING_CONTACT = 'Subscription Billing Contact';
    public static final String DOWNSTREAM_REQUEST_TYPE_SUBSCRIPTION_INIT = 'Subscription Init';
    public static final String DOWNSTREAM_REQUEST_TYPE_SUBSCRIPTION_UPDATE = 'Subscription Update';
    public static final String DOWNSTREAM_REQUEST_TYPE_ORDER_INIT = 'Order Init';

    // variables to retrieve / compare records
    public static final String CONTACT1_EMAIL = 'baguette@entreprisequiexistepas.com';
    public static final String CONTACT2_EMAIL = 'saucisson@darkvador.com';

    // other contansts
    public static final String CONTRACT_NAME = 'FABULOUS CONTRACT';
    public static final String CONTRACT_VERSION_NAME = 'VERSION 2.0 NAME';

    // Service Account constants
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PLATFORM_ACCOUNT_TYPE = 'Seller';
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_CAMPAIGN_CURRENCY     = 'INR';
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PLATFORM_COUNTRY      = 'FR';
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_TIME_ZONE             = 'UTC';
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PLATFORM_ID            = '123456';

    // Product constants
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_NAME           = 'Test pp';
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_CODE_DSP       = 'DSP';
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_CODE_CMS       = 'CMS';
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_DESCRIPTION    = 'Test desc';
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_FAMILY         = 'CGrowth';
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_TYPE           = 'Fee';
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_SUBTYPE        = 'Percentage';
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_SEND_TO_BRIM           = 'No';

    // Pricebook constants
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRICEBOOK_NAME         = 'CGrowth';
    public static final String DOWNSTREAM_REQUEST_SERVICE_PLATFORM_VALUE                      = 'CGrowth';
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRICEBOOK_DESCRIPTION  = 'This pricebook is dedicated to all CGrowth products & related fees';

    // Others
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_CONTRACT_NAME_WITH_QUOTE          = 'CON-WITH-QUOTE';
    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_SUBSCRIPTION_NAME          = 'subscription qui fait le taf';

    public static final Integer DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_QUANTITY = 1;
    public static final Integer DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_UNIT_PRICE = 100;
    
    public static final Decimal DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PERCENTAGE_DSP = 15.00;
    public static final Decimal DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PERCENTAGE_CMS = 10.00;


    public static final String DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_SCOPE_ALL = 'Onsite Display;Sponsored Products;OffSite';

    // Record Types Ids
    public static final Id CGROWTH_OPP_RECORD_ID = SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CRT_RT_Operational_CGrowth_Opportunity').getRecordTypeId();

    public static final Id DOWNSTREAM_REQUEST_BILLING_RECORD_TYPE_ID = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Billing_System_Sync').getRecordTypeId();
    public static final Id DOWNSTREAM_REQUEST_PLATFORM_SYNC_RECORD_TYPE_ID = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Platform_Sync').getRecordTypeId();

    private static User createBypassUser(String uniqueSuffix) {
        User bypassUser = Crt_Test_Factory_User.generateSysAdminUser(uniqueSuffix + '@bypass.test.com');
        bypassUser.Crt_Bypass_Automations__c = true;
        bypassUser.Crt_Bypass_Validation_Rules__c = true;    
        insert bypassUser;
        System.runAs(bypassUser) {
            Crt_Test_Factory_User.assignSystemAdminPermissionSetGroup(bypassUser.Id);
        }  
        return bypassUser;
    }

    public static Crt_Downstream_Request__c generateDownstreamRequest_Order(String orderTechRefNumber){
        User bypassUser = createBypassUser('dreq.order');
        Crt_Downstream_Request__c dreq;

        System.runAs(bypassUser) {
            Account accountForContract = Crt_Test_Factory_Account.generate_DirectOperationAccount();
            insert accountForContract;

            Order oToInsert = Crt_Test_Data_Factory.generateOrder(accountForContract.Id , null);
            oToInsert.CurrencyIsoCode = 'EUR';
            oToInsert.Status = 'In Progress';
            oToInsert.Crt_TECH_Reference_Number__c = orderTechRefNumber;
            oToInsert.EffectiveDate = Date.today();
            oToInsert.EndDate = Date.today().addDays(1);
            insert oToInsert;

            dreq = new Crt_Downstream_Request__c();
            dreq.RecordTypeId = DOWNSTREAM_REQUEST_BILLING_RECORD_TYPE_ID;
            dreq.Crt_Status__c = 'New';
            dreq.Crt_Order__c = oToInsert.Id;
            dreq.Crt_Type__c = DOWNSTREAM_REQUEST_TYPE_ORDER_INIT;
        }

        return dreq;
    }


    public static Crt_Downstream_Request__c generateDownstreamRequest_Billing_Contact(String Crt_RD_SA_ID_VALUE_for_DREQ){
        User bypassUser = createBypassUser('dreq.billing');
        Crt_Downstream_Request__c dreq;

        System.runAs(bypassUser) {
            Account accountForContract = Crt_Test_Factory_Account.generate_DirectOperationAccount();
            insert accountForContract;
            Account serviceAccount = Crt_Test_Factory_Account.generate_ServiceAccount(accountForContract.Id);
            insert serviceAccount;

            vlocity_cmt__Subscription__c subscription = Crt_Test_Factory_Subscription.generateSubscription('SUBSCRIPTION_NAME',accountForContract.Id, serviceAccount.Id);
            insert subscription;

            Contact contact1= Crt_Test_Factory_Contact.generate_Contact(CONTACT1_EMAIL);
            Contact contact2= Crt_Test_Factory_Contact.generate_Contact(CONTACT2_EMAIL);
            insert new List<Contact>{contact1, contact2};

            Crt_Subscription_Contact_Relationship__c relationship1 = new Crt_Subscription_Contact_Relationship__c(
                Crt_Contact__c = contact1.Id,
                Crt_Subscription__c = subscription.Id,
                Crt_Integration_Status__c = 'Active'
            );
            Crt_Subscription_Contact_Relationship__c relationship2 = new Crt_Subscription_Contact_Relationship__c(
                Crt_Contact__c = contact2.Id,
                Crt_Subscription__c = subscription.Id,
                Crt_Integration_Status__c = 'Active'
            );

            insert new List<Crt_Subscription_Contact_Relationship__c>{relationship1, relationship2};

            dreq = new Crt_Downstream_Request__c();
            dreq.RecordTypeId = DOWNSTREAM_REQUEST_BILLING_RECORD_TYPE_ID;
            dreq.Crt_Status__c = 'New';
            dreq.Crt_Subscription__c = subscription.Id;
            dreq.Crt_Type__c = DOWNSTREAM_REQUEST_TYPE_SUBSCRIPTION_BILLING_CONTACT;
            dreq.Crt_RD_SA_ID__c = Crt_RD_SA_ID_VALUE_for_DREQ;
        }

        return dreq;
    }


    public static Crt_Downstream_Request__c generateDownstreamRequest_Subscription(String Crt_RD_SA_ID_VALUE_for_DREQ){
        User bypassUser = createBypassUser('dreq.sub');
        Crt_Downstream_Request__c dreq;

        System.runAs(bypassUser) {
            Account accountForContract = Crt_Test_Factory_Account.generate_DirectOperationAccount();
            insert accountForContract;
            Account serviceAccount = Crt_Test_Factory_Account.generate_ServiceAccount(accountForContract.Id);
            insert serviceAccount;

            Account contractedAgency = Crt_Test_Factory_Account.generate_LegalEntityAccount();
            contractedAgency.Name = 'CONTRACTED_AGENCY';
            contractedAgency.Crt_Company_VAT_Number__c = '987';
            contractedAgency.Crt_Company_ID_Number__c = '9633';
            insert contractedAgency;

            Account clientLegalEntity = Crt_Test_Factory_Account.generate_LegalEntityAccount();
            insert clientLegalEntity;

            Contract contract = Crt_Test_Factory_Contract_Contract_Vers.generateContract(contractedAgency.Id, CONTRACT_NAME);
            contract.Crt_Client_Legal_Entity__c = clientLegalEntity.Id;
            insert contract;

            vlocity_cmt__ContractVersion__c contractVersion = Crt_Test_Factory_Contract_Contract_Vers.generateContractVersion(CONTRACT_VERSION_NAME , contract.Id);
            insert contractVersion;

            vlocity_cmt__Subscription__c subscription = Crt_Test_Factory_Subscription.generateSubscription('SUBSCRIPTION_NAME',accountForContract.Id, serviceAccount.Id);
            subscription.Crt_Contracted_Agency__c = contractedAgency.Id;
            subscription.Crt_Contract_Version__c = contractVersion.Id;
            insert subscription;

            dreq = new Crt_Downstream_Request__c();
            dreq.RecordTypeId = DOWNSTREAM_REQUEST_BILLING_RECORD_TYPE_ID;
            dreq.Crt_Contract__c = contract.Id;
            dreq.Crt_Status__c = 'New';
            dreq.Crt_Subscription__c = subscription.Id;
            dreq.Crt_Type__c = DOWNSTREAM_REQUEST_TYPE_SUBSCRIPTION_UPDATE;
            dreq.Crt_RD_SA_ID__c = Crt_RD_SA_ID_VALUE_for_DREQ;
        }

        return dreq;
    }

    public static Crt_Downstream_Request__c generateDownstreamRequest_ServiceAccount(String Crt_RD_SA_ID_VALUE_for_DREQ){
        User bypassUser = createBypassUser('dreq.sa');
        Crt_Downstream_Request__c ds1;

        System.runAs(bypassUser) {
            Account opAccount = Crt_Test_Factory_Account.generate_DirectOperationAccount();
            insert opAccount;

            Account serviceAccount = Crt_Test_Factory_Account.generate_ServiceAccount(opAccount.Id);
            serviceAccount.Crt_Platform_Account_Type__c = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PLATFORM_ACCOUNT_TYPE;
            serviceAccount.Crt_Campaign_Currency__c     = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_CAMPAIGN_CURRENCY;
            serviceAccount.Crt_Platform_Country__c      = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PLATFORM_COUNTRY;
            serviceAccount.Crt_Time_Zone__c             = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_TIME_ZONE;
            serviceAccount.Crt_Platform_ID__c           = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PLATFORM_ID;
            insert serviceAccount;

            Account legalEntity = Crt_Test_Factory_Account.generate_LegalEntityAccount();
            insert legalEntity;

            Crt_Test_Data_Factory.ProductWrapper cmsWrapper = new Crt_Test_Data_Factory.ProductWrapper();
            cmsWrapper.productName   = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_NAME;
            cmsWrapper.productCode   = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_CODE_CMS;
            cmsWrapper.description   = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_DESCRIPTION;
            cmsWrapper.productFamily = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_FAMILY;
            cmsWrapper.productType   = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_TYPE;
            cmsWrapper.subtype       = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_SUBTYPE;
            cmsWrapper.sendToBrim    = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_SEND_TO_BRIM;

            Crt_Test_Data_Factory.ProductWrapper dspWrapper = new Crt_Test_Data_Factory.ProductWrapper();
            dspWrapper.productName   = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_NAME;
            dspWrapper.productCode   = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_CODE_DSP;
            dspWrapper.description   = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_DESCRIPTION;
            dspWrapper.productFamily = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_FAMILY;
            dspWrapper.productType   = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_TYPE;
            dspWrapper.subtype       = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRODUCT_SUBTYPE;
            dspWrapper.sendToBrim    = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_SEND_TO_BRIM;

            Product2 cmsProduct = Crt_Test_Data_Factory.generateProduct(cmsWrapper);
            Product2 dspProduct = Crt_Test_Data_Factory.generateProduct(dspWrapper);

            insert new List<Product2>{cmsProduct, dspProduct};

            PriceBook2 pricebk = new PriceBook2(
                Name        = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRICEBOOK_NAME,
                Description = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PRICEBOOK_DESCRIPTION,
                IsActive    = true
            );
            insert pricebk;

            PricebookEntry standardEntryCMS = new PricebookEntry(Pricebook2Id = Test.getStandardPricebookId(), Product2Id = cmsProduct.Id, UnitPrice = 100, IsActive = true);
            insert standardEntryCMS;
            PricebookEntry pbeCMS = new PricebookEntry(Pricebook2Id = pricebk.Id, Product2Id = cmsProduct.Id, UnitPrice = 100, IsActive = true);
            insert pbeCMS;

            PricebookEntry standardEntryDSP = new PricebookEntry(Pricebook2Id = Test.getStandardPricebookId(), Product2Id = dspProduct.Id, UnitPrice = 100, IsActive = true);
            insert standardEntryDSP;
            PricebookEntry pbeDSP = new PricebookEntry(Pricebook2Id = pricebk.Id, Product2Id = dspProduct.Id, UnitPrice = 100, IsActive = true);
            insert pbeDSP;

            Account objDirectOA = Crt_Test_Data_Factory.generateDirectOperationAccount('CGrowth', 'CGrowth M', 'www.gg.com');
            insert objDirectOA;

            Opportunity cgrowthOpportunity = new Opportunity(
                        RecordTypeId = CGROWTH_OPP_RECORD_ID,
                        Crt_Opportunity_Name_Suffix__c  = 'Loreal',
                        AccountId = objDirectOA.id,
                        StageName = 'Prospect Identified',
                        Crt_Deal_Closed_Date__c = System.today() + 10
            );
            insert cgrowthOpportunity;

            Quote commercialProposal = new Quote(Name = 'Commercial Proposal Q1', OpportunityId = cgrowthOpportunity.Id, Pricebook2Id = pricebk.Id, Status = 'Draft');
            insert commercialProposal;

            QuoteLineItem qliDSP = new QuoteLineItem(
                QuoteId = commercialProposal.Id,
                PricebookEntryId = pbeDSP.Id,
                Quantity = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_QUANTITY,
                UnitPrice = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_UNIT_PRICE,
                Crt_Percentage__c = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PERCENTAGE_DSP
            );

            QuoteLineItem qliCMS = new QuoteLineItem(
                QuoteId = commercialProposal.Id,
                PricebookEntryId = pbeCMS.Id,
                Quantity = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_QUANTITY,
                UnitPrice = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_UNIT_PRICE,
                Crt_Percentage__c = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_PERCENTAGE_CMS,
                CRT_ServiceFeeScope__c = DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_SCOPE_ALL
            );

            insert new List<QuoteLineItem>{qliDSP, qliCMS};

            Contract conWithQuote = Crt_Test_Factory_Contract_Contract_Vers.generateContract(serviceAccount.Id, DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_CONTRACT_NAME_WITH_QUOTE);
            conWithQuote.Status = 'Draft';
            conWithQuote.StartDate = Date.today();
            conWithQuote.Crt_Client_Legal_Entity__c = legalEntity.Id;
            conWithQuote.Crt_Payor__c = legalEntity.Id;
            conWithQuote.Crt_SF1_GUID__c = 'CON-GUID-001';
            insert conWithQuote;

            vlocity_cmt__ContractVersion__c cv = Crt_Test_Factory_Contract_Contract_Vers.generateContractVersion('CV-1', conWithQuote.Id);
            cv.CRT_QuoteId__c = commercialProposal.Id;
            cv.vlocity_cmt__Status__c = 'Active';
            insert cv;

            conWithQuote.vlocity_cmt__ActiveContractVersionId__c = cv.Id;
            conWithQuote.Status = 'Activated';
            update conWithQuote;

            vlocity_cmt__Subscription__c sub1 = Crt_Test_Factory_Subscription.generateSubscription(DOWNSTREAM_REQUEST_SERVICE_ACCOUNT_SUBSCRIPTION_NAME, opAccount.Id, serviceAccount.Id);
            sub1.Crt_SF1_GUID__c = 'SUB-GUID-001';
            insert sub1;

            sub1.vlocity_cmt__CurrentContractId__c = conWithQuote.Id;
            update sub1;

            ds1 = new Crt_Downstream_Request__c(
                RecordTypeId = DOWNSTREAM_REQUEST_PLATFORM_SYNC_RECORD_TYPE_ID,
                Crt_Service_Account__c = serviceAccount.Id,
                Crt_Contract__c = conWithQuote.Id,
                Crt_Subscription__c = sub1.Id,
                Crt_Platform__c = DOWNSTREAM_REQUEST_SERVICE_PLATFORM_VALUE,
                Crt_Type__c = 'Service Account Creation',
                Crt_Status__c = 'New',
                Crt_RD_SA_ID__c = Crt_RD_SA_ID_VALUE_for_DREQ
            );
        }

        return ds1;
    }

    public static Crt_Downstream_Request__c generateDownstreamRequest_Account_Relationship(String Crt_RD_SA_ID_VALUE_for_DREQ){
        Id eClerxSyncRTId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get('Crt_RT_Eclerx_Sync').getRecordTypeId();
        Account clientLegalEntity = Crt_Test_Factory_Account.generate_LegalEntityAccount();
        clientLegalEntity.Name = 'Test_LE_for_Account_KYC';
        clientLegalEntity.Crt_Company_VAT_Number__c = '987';
        clientLegalEntity.Crt_Company_ID_Number__c = '9633';
        insert clientLegalEntity;

        Account operationsAccount = Crt_Test_Factory_Account.generate_DirectOperationAccount();
        operationsAccount.Name = 'Test_DOA_for_Account_KYC';
        insert operationsAccount;

        Account serviceAccount = Crt_Test_Factory_Account.generate_ServiceAccount(operationsAccount.Id);
        serviceAccount.Name = 'Test_SA_for_Account_KYC';
        insert serviceAccount;
        
        Crt_Account_Relationship__c accRel = new Crt_Account_Relationship__c(
            Crt_From_Account__c = operationsAccount.Id,
            Crt_To_Account__c = clientLegalEntity.Id,
            Crt_Relation_Type__c = 'Billed to'
        );
        insert accRel;

        Crt_Downstream_Request__c dsrRecord = new Crt_Downstream_Request__c(
            RecordTypeId = eClerxSyncRTId,
            Crt_RD_SA_ID__c = Crt_RD_SA_ID_VALUE_for_DREQ,
            Crt_LegalEntity__c = accRel.Crt_To_Account__c,
            Crt_Operations_Account__c = accRel.Crt_From_Account__c,
            Crt_Service_Account__c = serviceAccount.Id,
            Crt_Account_Relationship__c = accRel.Id,
            Crt_Object__c = 'Account Relationship',
            Crt_Type__c = 'KYC Verification',
            Crt_Operation__c = 'Send',
            Crt_Status__c = 'In progress'
        );
        
        return dsrRecord;
    }
}