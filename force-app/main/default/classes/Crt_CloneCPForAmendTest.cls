/**
 * @description       : Crt_CloneCPForAmendTest — CYield CP Quote RT so Crt_CP_Origin__c = Amendment is valid; Callable / invokeMethod coverage.
 * @author            : Sumit Otari
 * @last modified on  : 24-04-2026
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0  14-05-2025   Sumit Otari                        Initial Version
 * 2.0  24-04-2026   CYield Quote RT + CMax Account/Opp/PB (OpportunityTrigger + Crt_Opportunity_Service expect MDT-matched pricebook name).
**/

@isTest
private class Crt_CloneCPForAmendTest {

    private static final String QUOTE_NAME = 'testQuoteCloneAmend';

    private static final String DEV_CYIELD_CP = 'Crt_RT_CYield_CP';
    private static final String DEV_CMAX_OPP = 'CRT_RT_Operational_CMax_Opportunity';

    @TestSetup
    static void setup() {
        Id directAccountRt = SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get('Crt_RT_Account_Direct_Operation_Account')
            .getRecordTypeId();

        Account directAccountL1 = new Account(
            RecordTypeId = directAccountRt,
            Crt_Client_Name__c = 'DirectAccountL1',
            Crt_Platform__c = 'CMax',
            Crt_Client_Type__c = 'Retailer',
            Crt_Client_Sub_type__c = 'Retailer',
            Crt_Client_Status__c = 'New',
            Website = 'www.test.com',
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'IN',
            Crt_Account_Level__c = 'L1'
        );
        insert directAccountL1;

        Pricebook2 pricebk = new Pricebook2(
            Name = 'CMax',
            Description = 'Must match Crt_Opportunity_Record_Type_Data_Mapping__mdt Crt_Price_Book_Name__c for CMax (OpportunityTrigger)',
            IsActive = true
        );
        insert pricebk;

        Product2 product = new Product2(
            Name = 'cGrid-X',
            ProductCode = '100',
            Family = 'cGrid',
            Description = 'Organic data',
            vlocity_cmt__Type__c = 'Service',
            vlocity_cmt__SubType__c = 'Amount',
            Crt_SendtoBRIM__c = 'No'
        );
        insert product;

        insert new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id = product.Id,
            UnitPrice = 1000,
            IsActive = true
        );

        PricebookEntry pbe1 = new PricebookEntry(
            Pricebook2Id = pricebk.Id,
            Product2Id = product.Id,
            UnitPrice = 1020,
            IsActive = true
        );
        insert pbe1;

        Schema.RecordTypeInfo cmaxOppRt = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get(DEV_CMAX_OPP);
        Assert.isNotNull(cmaxOppRt, 'Opportunity record type ' + DEV_CMAX_OPP + ' must exist');
        Id oppRtId = cmaxOppRt.getRecordTypeId();
        Opportunity opp = new Opportunity(
            Name = 'TestOppCloneAmend',
            CloseDate = System.today().addDays(30),
            RecordTypeId = oppRtId,
            Crt_Opportunity_Name_Suffix__c = 'Test',
            AccountId = directAccountL1.Id,
            StageName = 'Prospect Identified',
            Crt_Deal_Closed_Date__c = System.today() + 10
        );
        insert opp;

        Id quoteRtId = resolveQuoteRecordTypeId();
        Assert.isNotNull(quoteRtId, 'Crt_RT_CYield_CP Quote record type must exist for Amendment picklist on clone');

        Quote quoteRec = new Quote(
            RecordTypeId = quoteRtId,
            Crt_IsStandard__c = 'Standard',
            Crt_EcommerceSales__c = 10,
            Crt_AdditionalConisderations__c = 'test',
            Crt_ImplementationTimeline__c = 'Test Implimentation',
            Crt_AnyLimitationsSellTo__c = 'Test Limitations',
            Name = QUOTE_NAME,
            OpportunityId = opp.Id,
            Pricebook2Id = pricebk.Id,
            Status = 'Draft',
            vlocity_cmt__ValidationDate__c = System.now(),
            vlocity_cmt__ValidationMessage__c = 'test-msg'
        );
        insert quoteRec;

        insert new QuoteLineItem(
            QuoteId = quoteRec.Id,
            Product2Id = product.Id,
            Crt_OpportunityId__c = opp.Id,
            Crt_IsFeeStandard__c = 'Standard',
            Crt_FeeType__c = 'Tiered',
            Quantity = 1,
            UnitPrice = 0,
            PricebookEntryId = pbe1.Id,
            vlocity_cmt__ValidationDate__c = System.now()
        );
    }

    private static Id resolveQuoteRecordTypeId() {
        Schema.RecordTypeInfo qrt = Schema.SObjectType.Quote.getRecordTypeInfosByDeveloperName().get(DEV_CYIELD_CP);
        Assert.isNotNull(qrt, 'Quote record type ' + DEV_CYIELD_CP + ' must exist');
        Assert.isTrue(qrt.isAvailable(), 'Quote record type ' + DEV_CYIELD_CP + ' must be available to running user');
        return qrt.getRecordTypeId();
    }

    private static Map<String, Object> buildArgs(String cpId, String keepFee, String keepTerm) {
        Map<String, Object> inputMap = new Map<String, Object>();
        if (cpId != null) {
            inputMap.put(Crt_CloneCPForAmend.NODE_CURRENT_CP_ID, cpId);
        }
        if (keepFee != null) {
            inputMap.put(Crt_CloneCPForAmend.NODE_KEEP_FEE, keepFee);
        }
        if (keepTerm != null) {
            inputMap.put(Crt_CloneCPForAmend.NODE_KEEP_TERM, keepTerm);
        }
        Map<String, Object> args = new Map<String, Object>();
        args.put(Crt_CloneCPForAmend.NODE_INPUT, inputMap);
        args.put(Crt_CloneCPForAmend.NODE_OUTPUT, new Map<String, Object>());
        args.put(Crt_CloneCPForAmend.NODE_OPTIONS, new Map<String, Object>());
        return args;
    }

    @IsTest
    static void testCloneCPForAmend() {
        Quote quoteRec = [SELECT Id, Name FROM Quote WHERE Name = :QUOTE_NAME LIMIT 1];

        Test.startTest();
        Map<String, Object> args = buildArgs(quoteRec.Id, 'No', 'No');
        Map<String, Object> outMap = (Map<String, Object>) args.get(Crt_CloneCPForAmend.NODE_OUTPUT);

        new Crt_CloneCPForAmend().call(Crt_CloneCPForAmend.METHOD_CLONECPANDCPLINES, args);

        Id clonedId = (Id) outMap.get(Crt_CloneCPForAmend.NODE_CLONED_CP_ID);
        Assert.isNotNull(clonedId, 'New CP is Created');

        Quote cloned = [
            SELECT
                Id,
                Status,
                Crt_CP_Origin__c,
                RecordType.DeveloperName,
                vlocity_cmt__ValidationDate__c,
                vlocity_cmt__ValidationMessage__c
            FROM Quote
            WHERE Id = :clonedId
        ];
        Assert.areEqual('Draft', cloned.Status);
        Assert.areEqual('Amendment', cloned.Crt_CP_Origin__c);
        Assert.isTrue(DEV_CYIELD_CP.equalsIgnoreCase(cloned.RecordType.DeveloperName), 'Clone keeps CYield CP record type');
        Assert.isNull(cloned.vlocity_cmt__ValidationDate__c, 'CYield cloned CP should clear validation date');
        Assert.isTrue(String.isBlank(cloned.vlocity_cmt__ValidationMessage__c), 'CYield cloned CP should clear validation message');

        QuoteLineItem clonedLine = [
            SELECT Id, vlocity_cmt__ValidationDate__c
            FROM QuoteLineItem
            WHERE QuoteId = :clonedId
            LIMIT 1
        ];
        Assert.isNull(clonedLine.vlocity_cmt__ValidationDate__c, 'CYield cloned line should clear validation date');
        Test.stopTest();
    }

    @IsTest
    static void testInvokeMethodCloneReturnsTrue() {
        Quote quoteRec = [SELECT Id FROM Quote WHERE Name = :QUOTE_NAME LIMIT 1];
        Map<String, Object> args = buildArgs(quoteRec.Id, 'No', 'No');
        Map<String, Object> inputMap = (Map<String, Object>) args.get(Crt_CloneCPForAmend.NODE_INPUT);
        Map<String, Object> outMap = (Map<String, Object>) args.get(Crt_CloneCPForAmend.NODE_OUTPUT);
        Map<String, Object> options = (Map<String, Object>) args.get(Crt_CloneCPForAmend.NODE_OPTIONS);
        Boolean ok = new Crt_CloneCPForAmend().invokeMethod(
            Crt_CloneCPForAmend.METHOD_CLONECPANDCPLINES,
            inputMap,
            outMap,
            options
        );
        Assert.isTrue(ok, 'invokeMethod should return true for clone');
        Assert.isNotNull(outMap.get(Crt_CloneCPForAmend.NODE_CLONED_CP_ID));
    }

    @IsTest
    static void testCallWrongActionReturnsNull() {
        Quote quoteRec = [SELECT Id FROM Quote WHERE Name = :QUOTE_NAME LIMIT 1];
        Map<String, Object> args = buildArgs(quoteRec.Id, 'No', 'No');
        Object result = new Crt_CloneCPForAmend().call('notARealMethod', args);
        Assert.isNull(result, 'call should return null when method not handled');
    }

    @IsTest
    static void testCloneCPForAmendException() {
        Test.startTest();
        Map<String, Object> args = buildArgs(null, 'No', 'No');
        Map<String, Object> outMap = (Map<String, Object>) args.get(Crt_CloneCPForAmend.NODE_OUTPUT);
        try {
            new Crt_CloneCPForAmend().call(Crt_CloneCPForAmend.METHOD_CLONECPANDCPLINES, args);
            Assert.fail('Expected exception');
        } catch (Exception expected) {
            Assert.isTrue(
                expected instanceof Crt_CloneCPForAmend.CloneCPException ||
                    String.isNotBlank(expected.getMessage()),
                'Expected clone failure: ' + expected.getMessage()
            );
        }
        Assert.isNull(outMap.get(Crt_CloneCPForAmend.NODE_CLONED_CP_ID), 'New CP is not Created');
        Test.stopTest();
    }

    @IsTest
    static void testInvokeMethodUnknownReturnsNull() {
        Crt_CloneCPForAmend svc = new Crt_CloneCPForAmend();
        Object result = svc.invokeMethod(
            'notARealMethod',
            new Map<String, Object>(),
            new Map<String, Object>(),
            new Map<String, Object>()
        );
        Assert.isNull(result, 'Unknown method should return null');
    }
}