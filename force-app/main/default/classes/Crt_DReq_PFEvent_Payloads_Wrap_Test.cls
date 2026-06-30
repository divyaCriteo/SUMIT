@IsTest
private class Crt_DReq_PFEvent_Payloads_Wrap_Test {
    
    @IsTest
    static void testOrderDTO() {
        Crt_DReq_PFEvent_Payloads_Wrap.Order_DTO dto = new Crt_DReq_PFEvent_Payloads_Wrap.Order_DTO();
        dto.Order.OrderGUID = 'TEST-GUID';
        dto.Order.OrderNumber = 'ORD-001';
        dto.Order.OrderStatus = 'Active';
        dto.Order.StartDate = '2024-01-01';
        dto.Order.EndDate = '2024-12-31';
        dto.Order.OrderCurrency = 'USD';
        
        System.assertNotEquals(null, dto, 'Order_DTO should not be null');
        System.assertNotEquals(null, dto.Subscription, 'OrderSubscription should not be null');
        System.assertNotEquals(null, dto.Product, 'Product list should not be null');
    } 
    
    @IsTest
    static void testSubscriptionDTO() {
        Crt_DReq_PFEvent_Payloads_Wrap.Subscription_DTO dto = new Crt_DReq_PFEvent_Payloads_Wrap.Subscription_DTO();
        
        System.assertNotEquals(null, dto, 'Subscription_DTO should not be null');
        System.assertEquals(null, dto.Base, 'Base should be null by default');
        System.assertEquals(null, dto.Contract, 'Contract should be null by default');
        System.assertEquals(null, dto.BillingSetup, 'BillingSetup should be null by default');
        System.assertEquals(null, dto.PM, 'PM should be null by default');
        System.assertEquals(null, dto.Client, 'Client should be null by default');
        System.assertEquals(null, dto.Agency, 'Agency should be null by default');
        System.assertEquals(null, dto.BuBillingAddress, 'BuBillingAddress should be null by default');
        System.assertEquals(null, dto.OA, 'OA should be null by default');
    }
    
    @IsTest
    static void testServiceAccountDTO() {
        Crt_DReq_PFEvent_Payloads_Wrap.ServiceAccount_DTO dto = new Crt_DReq_PFEvent_Payloads_Wrap.ServiceAccount_DTO();
        dto.AccountName = 'Test Account';
        dto.AccountType = 'Seller';
        dto.Crt_Currency = 'EUR';
        dto.Country = 'FR';
        dto.TimeZone = 'UTC';
        dto.ContractGUID = 'CONTRACT-GUID';
        dto.Platform = 'CMAX';
        dto.SAGuid = 'SA-GUID';
        dto.PlatformID = '123456';
        dto.Multipayor = false;
        dto.Segment = 'Enterprise';
        
        System.assertNotEquals(null, dto, 'ServiceAccount_DTO should not be null');
        System.assertEquals(null, dto.Fees, 'Fees should be null by default');
    }
    
    @IsTest
    static void testBillingContactDTO() {
        Crt_DReq_PFEvent_Payloads_Wrap.BillingContact_DTO dto = new Crt_DReq_PFEvent_Payloads_Wrap.BillingContact_DTO();
        
        System.assertNotEquals(null, dto, 'BillingContact_DTO should not be null');
        System.assertNotEquals(null, dto.Subscription, 'Subscription should not be null');
        System.assertNotEquals(null, dto.SubscriptionContactRelationship, 'SubscriptionContactRelationship list should not be null');
    }
    
    @IsTest
    static void testOrderSubscription() {
        Crt_DReq_PFEvent_Payloads_Wrap.OrderSubscription obj = new Crt_DReq_PFEvent_Payloads_Wrap.OrderSubscription();
        obj.SubscriptionGUID = 'SUB-GUID';
        
        System.assertNotEquals(null, obj, 'OrderSubscription should not be null');
    }
    
    @IsTest
    static void testOrderProductInfo() {
        Crt_DReq_PFEvent_Payloads_Wrap.OrderProductInfo obj = new Crt_DReq_PFEvent_Payloads_Wrap.OrderProductInfo();
        obj.OrderProductName = 'Product 1';
        obj.BillingFrequency = 'Monthly';
        obj.StartDate = '2024-01-01';
        obj.EndDate = '2024-12-31';
        obj.Amount = 1000.00;
        obj.Percentage = 10.5;
        
        System.assertNotEquals(null, obj, 'OrderProductInfo should not be null');
    }
    
    @IsTest
    static void testFees() {
        Crt_DReq_PFEvent_Payloads_Wrap.Fees obj = new Crt_DReq_PFEvent_Payloads_Wrap.Fees();
        obj.DspFeeAmount = '100';
        obj.ManageServiceFeeAmount = '50';
        obj.ManagedServicesFeesScope = 'All';
        obj.ManageServicesFeesScopeOnsite = true;
        obj.ManageServicesFeesScopeDisplay = false;
        obj.ManageServicesFeesScopeoffsite = true;
        
        System.assertNotEquals(null, obj, 'Fees should not be null');
    }
    
    @IsTest
    static void testSubscriptionBase() {
        Crt_DReq_PFEvent_Payloads_Wrap.SubscriptionBase obj = new Crt_DReq_PFEvent_Payloads_Wrap.SubscriptionBase();
        obj.GUID = 'SUB-BASE-GUID';
        obj.Name = 'Subscription Base';
        
        System.assertNotEquals(null, obj, 'SubscriptionBase should not be null');
    }
    
    @IsTest
    static void testSubscriptionContactRelationship() {
        Crt_DReq_PFEvent_Payloads_Wrap.SubscriptionContactRelationship obj = new Crt_DReq_PFEvent_Payloads_Wrap.SubscriptionContactRelationship();
        obj.ContactGUID = 'CONTACT-GUID';
        obj.FirstName = 'John';
        obj.LastName = 'Doe';
        obj.Email = 'john.doe@test.com';
        obj.ContactStatus = 'Active';
        obj.LastModifiedDateForBRIM = '2024-01-01';
        obj.SCRGUID = 'SCR-GUID';
        
        System.assertNotEquals(null, obj, 'SubscriptionContactRelationship should not be null');
    }
    
    @IsTest
    static void testSubscriptionBaseForBillingContact() {
        Crt_DReq_PFEvent_Payloads_Wrap.SubscriptionBaseForBillingContact obj = new Crt_DReq_PFEvent_Payloads_Wrap.SubscriptionBaseForBillingContact();
        obj.GUID = 'SUB-BC-GUID';
        
        System.assertNotEquals(null, obj, 'SubscriptionBaseForBillingContact should not be null');
    }
    
    @IsTest
    static void testOAInformations() {
        Crt_DReq_PFEvent_Payloads_Wrap.OAInformations obj = new Crt_DReq_PFEvent_Payloads_Wrap.OAInformations();
        
        System.assertNotEquals(null, obj, 'OAInformations should not be null');
        System.assertNotEquals(null, obj.SA, 'SA should not be null');
        System.assertNotEquals(null, obj.Billing, 'Billing should not be null');
        System.assertNotEquals(null, obj.Analytics, 'Analytics should not be null');
        System.assertNotEquals(null, obj.Tech, 'Tech should not be null');
    }
    
    @IsTest
    static void testAgency() {
        Crt_DReq_PFEvent_Payloads_Wrap.Agency obj = new Crt_DReq_PFEvent_Payloads_Wrap.Agency();
        
        System.assertNotEquals(null, obj, 'Agency should not be null');
        System.assertNotEquals(null, obj.Base, 'Base should not be null');
        System.assertNotEquals(null, obj.BillingAddress, 'BillingAddress should not be null');
        System.assertNotEquals(null, obj.ShippingAddress, 'ShippingAddress should not be null');
        System.assertNotEquals(null, obj.Tech, 'Tech should not be null');
        System.assertNotEquals(null, obj.DB, 'DB should not be null');
    }
    
    @IsTest
    static void testClient() {
        Crt_DReq_PFEvent_Payloads_Wrap.Client obj = new Crt_DReq_PFEvent_Payloads_Wrap.Client();
        
        System.assertNotEquals(null, obj, 'Client should not be null');
        System.assertNotEquals(null, obj.Base, 'Base should not be null');
        System.assertNotEquals(null, obj.BillingAddress, 'BillingAddress should not be null');
        System.assertNotEquals(null, obj.ShippingAddress, 'ShippingAddress should not be null');
        System.assertNotEquals(null, obj.Credit, 'Credit should not be null');
        System.assertNotEquals(null, obj.DB, 'DB should not be null');
        System.assertNotEquals(null, obj.Tech, 'Tech should not be null');
    }
    
    @IsTest
    static void testContract() {
        Crt_DReq_PFEvent_Payloads_Wrap.Contract obj = new Crt_DReq_PFEvent_Payloads_Wrap.Contract();
        obj.StartDate = '2024-01-01';
        obj.EndDate = '2024-12-31';
        obj.PayorGUID = 'PAYOR-GUID';
        obj.Crt_Currency = 'USD';
        obj.APPaymentTerm = 'Net 30';
        obj.ARPaymentTerm = 'Net 60';
        obj.ManualFinanceSetupRequired = false;
        obj.AccountType = 'Standard';
        obj.POnumber = 'PO-123';
        obj.GlobalContractReference = 'GCR-001';
        
        System.assertNotEquals(null, obj, 'Contract should not be null');
    }
    
    @IsTest
    static void testBillingSetup() {
        Crt_DReq_PFEvent_Payloads_Wrap.BillingSetup obj = new Crt_DReq_PFEvent_Payloads_Wrap.BillingSetup();
        obj.GroupingOption = 'Standard';
        obj.SubcriptionStatus = 'Active';
        obj.SendBillOption = 'Email';
        obj.CustomBillingGroup = 'Custom Group';
        obj.SplitOption = 'No Split';
        obj.BillingGroupName = 'Group 1';
        
        System.assertNotEquals(null, obj, 'BillingSetup should not be null');
    }
    
    @IsTest
    static void testPaymentMethod() {
        Crt_DReq_PFEvent_Payloads_Wrap.PaymentMethod obj = new Crt_DReq_PFEvent_Payloads_Wrap.PaymentMethod();
        obj.PaymentMethod = 'Credit Card';
        obj.StripeID = 'STRIPE-123';
        
        System.assertNotEquals(null, obj, 'PaymentMethod should not be null');
    }
    
    @IsTest
    static void testClientLegalEntity() {
        Crt_DReq_PFEvent_Payloads_Wrap.ClientLegalEntity obj = new Crt_DReq_PFEvent_Payloads_Wrap.ClientLegalEntity();
        
        System.assertNotEquals(null, obj, 'ClientLegalEntity should not be null');
        System.assertEquals(null, obj.Base, 'Base should be null by default');
    }
    
    @IsTest
    static void testClientBase() {
        Crt_DReq_PFEvent_Payloads_Wrap.ClientBase obj = new Crt_DReq_PFEvent_Payloads_Wrap.ClientBase();
        obj.GUID = 'CLIENT-GUID';
        obj.Name = 'Client Name';
        obj.LocalName = 'Local Client';
        obj.AccountValidated = 'Validated';
        obj.VATNumber = 'VAT123';
        obj.CompanyId = 'CID123';
        obj.PoMandatory = 'Yes';
        obj.ItalianRecipientCode = 'IRC123';
        obj.IRCNotApplicable = false;
        
        System.assertNotEquals(null, obj, 'ClientBase should not be null');
    }
    
    @IsTest
    static void testAgencyBase() {
        Crt_DReq_PFEvent_Payloads_Wrap.AgencyBase obj = new Crt_DReq_PFEvent_Payloads_Wrap.AgencyBase();
        obj.GUID = 'AGENCY-GUID';
        obj.Name = 'Agency Name';
        obj.LocalName = 'Local Agency';
        obj.AccountValidated = 'Validated';
        obj.VATNumber = 'VAT456';
        obj.CompanyId = 'CID456';
        obj.PoMandatory = 'No';
        obj.IRCNotApplicable = true;
        
        System.assertNotEquals(null, obj, 'AgencyBase should not be null');
    }
    
    @IsTest
    static void testCredit() {
        Crt_DReq_PFEvent_Payloads_Wrap.Credit obj = new Crt_DReq_PFEvent_Payloads_Wrap.Credit();
        obj.CreditSegment = 'High';
        obj.LastCreditRiskReviewDate = '2024-01-01';
        
        System.assertNotEquals(null, obj, 'Credit should not be null');
    }
    
    @IsTest
    static void testDnBInfo() {
        Crt_DReq_PFEvent_Payloads_Wrap.DnBInfo obj = new Crt_DReq_PFEvent_Payloads_Wrap.DnBInfo();
        obj.DUNSNumber = 'DUNS123';
        obj.DBStandardRating = 'AAA';
        obj.DBPaydexScore = '90';
        obj.DBFailureScore = '10';
        
        System.assertNotEquals(null, obj, 'DnBInfo should not be null');
    }
    
    @IsTest
    static void testTechnicalInformations() {
        Crt_DReq_PFEvent_Payloads_Wrap.TechnicalInformations obj = new Crt_DReq_PFEvent_Payloads_Wrap.TechnicalInformations();
        obj.SalesforceLastModifiedDate = '2024-01-01T12:00:00Z';
        
        System.assertNotEquals(null, obj, 'TechnicalInformations should not be null');
    }
    
    @IsTest
    static void testBillingAddress() {
        Crt_DReq_PFEvent_Payloads_Wrap.BillingAddress obj = new Crt_DReq_PFEvent_Payloads_Wrap.BillingAddress();
        obj.BillingStreet = '123 Main St';
        obj.BillingPostcode = '12345';
        obj.BillingCity = 'City';
        obj.BillingState = 'State';
        obj.BillingCountry = 'Country';
        
        System.assertNotEquals(null, obj, 'BillingAddress should not be null');
    }
    
    @IsTest
    static void testShippingAddress() {
        Crt_DReq_PFEvent_Payloads_Wrap.ShippingAddress obj = new Crt_DReq_PFEvent_Payloads_Wrap.ShippingAddress();
        obj.SameBillingAddress = true;
        obj.ShippingStreet = '456 Shipping Ave';
        obj.ShippingPostcode = '67890';
        obj.ShippingCity = 'Ship City';
        obj.ShippingState = 'Ship State';
        obj.ShippingCountry = 'Ship Country';
        
        System.assertNotEquals(null, obj, 'ShippingAddress should not be null');
    }
    
    @IsTest
    static void testBuBillingAddress() {
        Crt_DReq_PFEvent_Payloads_Wrap.BuBillingAddress obj = new Crt_DReq_PFEvent_Payloads_Wrap.BuBillingAddress();
        obj.BUname = 'Business Unit';
        obj.BUlocalname = 'Local BU';
        obj.AddressGUID = 'ADDR-GUID';
        obj.BillingStreet = '789 BU St';
        obj.BillingPostcode = '11111';
        obj.BillingCity = 'BU City';
        obj.BillingState = 'BU State';
        obj.BillingCountry = 'BU Country';
        
        System.assertNotEquals(null, obj, 'BuBillingAddress should not be null');
    }
    
    @IsTest
    static void testSA() {
        Crt_DReq_PFEvent_Payloads_Wrap.SA obj = new Crt_DReq_PFEvent_Payloads_Wrap.SA();
        obj.GUID = 'SA-GUID';
        obj.RnDID = 'RND123';
        obj.Name = 'Service Account Name';
        
        System.assertNotEquals(null, obj, 'SA should not be null');
    }
    
    @IsTest
    static void testBilling() {
        Crt_DReq_PFEvent_Payloads_Wrap.Billing obj = new Crt_DReq_PFEvent_Payloads_Wrap.Billing();
        obj.Platform = 'CMAX';
        obj.Country = 'US';
        
        System.assertNotEquals(null, obj, 'Billing should not be null');
    }
    
    @IsTest
    static void testAnalytics() {
        Crt_DReq_PFEvent_Payloads_Wrap.Analytics obj = new Crt_DReq_PFEvent_Payloads_Wrap.Analytics();
        obj.Segment = 'Enterprise';
        obj.OAGUID = 'OA-GUID';
        obj.OAName = 'OA Name';
        obj.Sales = 'Sales Team';
        obj.AS_variable = 'AS Value';
        obj.Channel = 'Direct';
        
        System.assertNotEquals(null, obj, 'Analytics should not be null');
    }
    
}