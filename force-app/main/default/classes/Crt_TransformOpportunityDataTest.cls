@IsTest
private class Crt_TransformOpportunityDataTest {

    @IsTest
    static void testTransformOpps() {

        // Account
        Account acc = new Account(
            Name = 'Test Account'
        );
        insert acc;

        // Parent Opportunity
        Opportunity parentOpp = new Opportunity(
            Name = 'Parent Opp',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            AccountId = acc.Id
        );
        insert parentOpp;

        // Standard Pricebook
        Id stdPbId = Test.getStandardPricebookId();

        // Product
        Product2 prod = new Product2(
            Name = 'Product A',
            IsActive = true
        );
        insert prod;

        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = stdPbId,
            Product2Id = prod.Id,
            UnitPrice = 100,
            IsActive = true
        );
        insert pbe;

        // Parent Opportunity Line
        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = parentOpp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100,
            CRT_Retailer_OA__c = 'Retailer123'
        );
        insert oli;

        // Product payload from OmniStudio
        Map<String,Object> productMap = new Map<String,Object>{
            'ProductName' => 'Product A',
            'ProductId' => prod.Id,
            'PBEId' => pbe.Id,
            'ProductType' => 'Product',
            'ProductSubType' => 'Amount',
            'CanUseRevenueSchedule' => true
        };

        List<Object> products = new List<Object>();
        products.add(productMap);

        Map<String,Object> oppCPInfo = new Map<String,Object>();

        Map<String,Object> opportunityDetailsAccountCurrency =
            new Map<String,Object>{
                'Products' => products,
                'OppCPInfo' => oppCPInfo
            };

        Map<String,Object> inputMap = new Map<String,Object>{
            'OpportunityDetailsAccountCurrency' => opportunityDetailsAccountCurrency,
            'parentOppId' => parentOpp.Id
        };

        Map<String,Object> outMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();

        Test.startTest();

        Crt_TransformOpportunityData service =
            new Crt_TransformOpportunityData();

        Boolean result =
            service.transformOpps(inputMap, outMap, options);

        Test.stopTest();

        System.assertEquals(true, result);

        Map<String,Object> returnedOppCPInfo =
            (Map<String,Object>)outMap.get('OppCPInfo');

        List<Object> oppLines =
            (List<Object>)returnedOppCPInfo.get('OppLines');

        System.assertEquals(1, oppLines.size());

        Map<String,Object> generatedLine =
            (Map<String,Object>)oppLines[0];

        System.assertEquals(prod.Id,
            generatedLine.get('ProductId'));

        System.assertEquals('Retailer123',
            generatedLine.get('Retailer'));

        System.assertEquals('Order Item',
            generatedLine.get('ProductScope'));

        System.assertEquals(0,
            generatedLine.get('EstimatedAmount'));

        System.assertEquals(0,
            generatedLine.get('RevenueUnitPrice'));
    }
}