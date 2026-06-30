/**
 * @description       : Test class for Crt_AccountSegmentDownwardSync_Que
 * Jira               : SF1-30003
 **/
@isTest
private class Crt_AccountSegmentDownwardSync_QueTest {

    private static final String SEGMENTATION_DETAIL_RT = 'Crt_RT_AccountDetail_Segmentation_And_SLA';
    private static final String PLATFORM_CGROWTH = 'CGrowth';
    private static final String PLATFORM_CMAX = 'CMax';
    private static final String SEGMENT_CGROWTH_L = 'CGrowth L';
    private static final String SEGMENT_CGROWTH_M = 'CGrowth M';
    private static final String SEGMENT_BRANDS_L = 'Brands L';
    private static final String SEGMENT_BRANDS_M = 'Brands M';
    private static final String SERVICE_LEVEL_PLATINUM = 'Platinum';
    private static final String SERVICE_LEVEL_GOLD = 'Gold';
    private static final Id SEGMENTATION_DETAIL_RT_ID = Schema.SObjectType.Crt_Account_Detail__c.getRecordTypeInfosByDeveloperName().get(SEGMENTATION_DETAIL_RT).getRecordTypeId();

    @TestSetup
    static void makeData() {
        User adminUser = Crt_Test_Factory_User.generateSysAdminUser(UUID.randomUUID() + '@account.segment.downward.test');
        adminUser.Crt_Bypass_Validation_Rules__c = true;
        insert adminUser;
        Crt_Test_Factory_User.assignSystemAdminPermissionSetGroup(adminUser.Id);

        System.runAs(adminUser) {
            Account l3Account = Crt_Test_Data_Factory.generateBusinessAccount('DownwardSync L3', PLATFORM_CGROWTH,'www.l3-downward-sync.test');
            l3Account.Name = 'Business Account L3';
            l3Account.Crt_Account_Level__c = 'L3';
            insert l3Account;

            Account l2Account = Crt_Test_Data_Factory.generateBusinessAccount('DownwardSync L2', PLATFORM_CGROWTH, 'www.l2-downward-sync.test');
            l2Account.Name = 'Business Account L2';
            l2Account.Crt_Account_Level__c = 'L2';
            l2Account.ParentId = l3Account.Id;
            insert l2Account;

            Account l1Account = Crt_Test_Factory_Account.generate_DirectOperationAccount();
            l1Account.Crt_Client_Name__c = 'DownwardSync L1';
            l1Account.Name = 'Direct Operation L1';
            l1Account.ParentId = l2Account.Id;
            insert l1Account;
        }
    }

    @isTest
    static void testSyncL3InsertsMissingL2Detail() {
        Account l2Account = queryL2Account();
        Account l3Account = queryL3Account();

        insertSegmentationDetailsAsBypassAdmin(
            new List<Crt_Account_Detail__c>{
                buildSegmentationDetail(l3Account.Id, PLATFORM_CGROWTH, SEGMENT_CGROWTH_M)
            }
        );

        Test.startTest();
        System.enqueueJob(new Crt_AccountSegmentDownwardSync_Que(new Set<Id>{ l2Account.Id }));
        Test.stopTest();

        System.assertEquals(SEGMENT_CGROWTH_M, querySegmentationDetail(l2Account.Id, PLATFORM_CGROWTH).Crt_Client_Segment__c,'L2 should receive a new segmentation detail when L3 has the platform but L2 does not');
    }

    @isTest
    static void testSyncL3InsertsAdditionalPlatformFromL3() {
        Account l2Account = queryL2Account();
        Account l3Account = queryL3Account();

        insertSegmentationDetailsAsBypassAdmin(
            new List<Crt_Account_Detail__c>{
                buildSegmentationDetail(l2Account.Id, PLATFORM_CMAX, SEGMENT_BRANDS_L),
                buildSegmentationDetail(l3Account.Id, PLATFORM_CGROWTH, SEGMENT_CGROWTH_M),
                buildSegmentationDetail(l3Account.Id, PLATFORM_CMAX, SEGMENT_BRANDS_M)
            }
        );

        Test.startTest();
        new Crt_AccountSegmentDownwardSync_Que(new Set<Id>{ l2Account.Id }).execute(null);
        Test.stopTest();

        System.assertEquals(SEGMENT_CGROWTH_M, querySegmentationDetail(l2Account.Id, PLATFORM_CGROWTH).Crt_Client_Segment__c,'L2 should receive an additional platform detail copied from L3');
        System.assertEquals(SEGMENT_BRANDS_M, querySegmentationDetail(l2Account.Id, PLATFORM_CMAX).Crt_Client_Segment__c,'L2 should have its existing platform detail updated from L3');
    }

    @isTest
    static void testSyncL2SegmentToL3WhenL3SegmentIsNull() {
        Account l2Account = queryL2Account();
        Account l3Account = queryL3Account();

        insertSegmentationDetailsAsBypassAdmin(
            new List<Crt_Account_Detail__c>{
                buildSegmentationDetail(l2Account.Id, PLATFORM_CGROWTH, SEGMENT_CGROWTH_L),
                buildSegmentationDetail(l3Account.Id, PLATFORM_CGROWTH, null)
            }
        );

        Test.startTest();
        System.enqueueJob(new Crt_AccountSegmentDownwardSync_Que(new Set<Id>{ l2Account.Id }));
        Test.stopTest();

        Crt_Account_Detail__c l3Detail = [
            SELECT Crt_Client_Segment__c
            FROM Crt_Account_Detail__c
            WHERE Crt_Account__c = :l3Account.Id
            AND Crt_Platform__c = :PLATFORM_CGROWTH
            AND RecordTypeId = :SEGMENTATION_DETAIL_RT_ID
            LIMIT 1
        ];
        System.assertEquals(SEGMENT_CGROWTH_L, l3Detail.Crt_Client_Segment__c,'L3 segment should be populated from L2 when the L3 detail exists with a null segment');
    }

    @isTest
    static void testSyncL2InsertsMissingL3Detail() {
        Account l2Account = queryL2Account();
        Account l3Account = queryL3Account();

        insertSegmentationDetailsAsBypassAdmin(
            new List<Crt_Account_Detail__c>{buildSegmentationDetail(l2Account.Id, PLATFORM_CMAX, SEGMENT_BRANDS_L)}
        );

        Test.startTest();
        System.enqueueJob(new Crt_AccountSegmentDownwardSync_Que(new Set<Id>{ l2Account.Id }));
        Test.stopTest();

        List<Crt_Account_Detail__c> l3Details = [
            SELECT Crt_Platform__c, Crt_Client_Segment__c
            FROM Crt_Account_Detail__c
            WHERE Crt_Account__c = :l3Account.Id
            AND RecordTypeId = :SEGMENTATION_DETAIL_RT_ID
            AND Crt_Platform__c = :PLATFORM_CMAX
        ];
        System.assertEquals(1, l3Details.size(), 'A segmentation detail should be inserted on L3 for the L2-only platform');
        System.assertEquals(SEGMENT_BRANDS_L, l3Details[0].Crt_Client_Segment__c, 'Inserted L3 detail should copy segment values from L2');
    }

    @isTest
    static void testInsertsMissingL2DetailWhenInsertingL3Detail() {
        Account l3Account = queryL3Account();
        Account primaryL2Account = queryL2Account();
        Account siblingL2Account = createSiblingL2Account(
            l3Account.Id,
            'DownwardSync L2 Missing Detail',
            'Business Account L2 Missing Detail'
        );

        insertSegmentationDetailsAsBypassAdmin(
            new List<Crt_Account_Detail__c>{
                buildSegmentationDetail(primaryL2Account.Id, PLATFORM_CMAX, SEGMENT_BRANDS_L)
            }
        );

        Test.startTest();
        System.enqueueJob(new Crt_AccountSegmentDownwardSync_Que(new Set<Id>{ primaryL2Account.Id }));
        Test.stopTest();

        System.assertEquals(
            SEGMENT_BRANDS_L,
            querySegmentationDetail(siblingL2Account.Id, PLATFORM_CMAX).Crt_Client_Segment__c,
            'Sibling L2 without the platform detail should have one created from the source L2 detail'
        );
        System.assertEquals(
            SEGMENT_BRANDS_L,
            querySegmentationDetail(l3Account.Id, PLATFORM_CMAX).Crt_Client_Segment__c,
            'L3 detail should also be inserted from the triggering L2 detail'
        );
    }

    @isTest
    static void testUpdatesAllL2DetailsWhenInsertingL3Detail() {
        Account l3Account = queryL3Account();
        Account primaryL2Account = queryL2Account();
        Account siblingL2Account = createSiblingL2Account(
            l3Account.Id,
            'DownwardSync L2 Sibling',
            'Business Account L2 Sibling'
        );

        insertSegmentationDetailsAsBypassAdmin(
            new List<Crt_Account_Detail__c>{
                buildSegmentationDetail(primaryL2Account.Id, PLATFORM_CMAX, SEGMENT_BRANDS_L),
                buildSegmentationDetail(siblingL2Account.Id, PLATFORM_CMAX, SEGMENT_BRANDS_M)
            }
        );

        Test.startTest();
        System.enqueueJob(new Crt_AccountSegmentDownwardSync_Que(new Set<Id>{ primaryL2Account.Id }));
        Test.stopTest();

        List<Crt_Account_Detail__c> l2Details = [
            SELECT Crt_Account__c, Crt_Client_Segment__c
            FROM Crt_Account_Detail__c
            WHERE Crt_Account__c IN :new Set<Id>{ primaryL2Account.Id, siblingL2Account.Id }
            AND Crt_Platform__c = :PLATFORM_CMAX
            AND RecordTypeId = :SEGMENTATION_DETAIL_RT_ID
        ];
        System.assertEquals(2, l2Details.size(), 'Both L2 accounts should have CMax segmentation details');
        for (Crt_Account_Detail__c detail : l2Details) {
            System.assertEquals(
                SEGMENT_BRANDS_L,
                detail.Crt_Client_Segment__c,
                'All L2 details under the L3 should align to the segment used for the L3 insert'
            );
        }
    }

    @isTest
    static void testSyncL2SegmentToL1DirectOperationAccounts_UpdatesL1FromL2() {
        Account l2Account = queryL2Account();
        Account l1Account = queryL1Account();

        insertSegmentationDetailsAsBypassAdmin(
            new List<Crt_Account_Detail__c>{
                buildSegmentationDetail(l2Account.Id, PLATFORM_CGROWTH, SEGMENT_CGROWTH_M, SERVICE_LEVEL_PLATINUM),
                buildSegmentationDetail(l1Account.Id, PLATFORM_CGROWTH, SEGMENT_CGROWTH_L, SERVICE_LEVEL_GOLD)
            }
        );

        Test.startTest();
        System.enqueueJob(new Crt_AccountSegmentDownwardSync_Que(new Set<Id>{ l2Account.Id }));
        Test.stopTest();

        Crt_Account_Detail__c l1Detail = querySegmentationDetail(l1Account.Id, PLATFORM_CGROWTH);
        System.assertEquals(
            SEGMENT_CGROWTH_M,
            l1Detail.Crt_Client_Segment__c,
            'L1 client segment should be updated from parent L2 segmentation detail'
        );
    }

    private static Account queryL2Account() {
        return [SELECT Id, ParentId FROM Account WHERE Crt_Client_Name__c = 'DownwardSync L2' LIMIT 1];
    }

    private static Account queryL3Account() {
        return [SELECT Id FROM Account WHERE Crt_Client_Name__c = 'DownwardSync L3' LIMIT 1];
    }

    private static Account queryL1Account() {
        return [SELECT Id, ParentId FROM Account WHERE Crt_Client_Name__c = 'DownwardSync L1' LIMIT 1];
    }

    private static Crt_Account_Detail__c querySegmentationDetail(Id accountId, String platform) {
        return [
            SELECT Crt_Client_Segment__c, Crt_Service_Level__c
            FROM Crt_Account_Detail__c
            WHERE Crt_Account__c = :accountId
            AND Crt_Platform__c = :platform
            AND RecordTypeId = :SEGMENTATION_DETAIL_RT_ID
            LIMIT 1
        ];
    }

    private static Account createSiblingL2Account(Id l3AccountId, String clientName, String accountName) {
        Account siblingL2Account;
        System.runAs(queryBypassAdmin()) {
            siblingL2Account = Crt_Test_Data_Factory.generateBusinessAccount(clientName, PLATFORM_CGROWTH, 'www.' + clientName.replace(' ', '-').toLowerCase() + '.test');
            siblingL2Account.Name = accountName;
            siblingL2Account.Crt_Account_Level__c = 'L2';
            siblingL2Account.ParentId = l3AccountId;
            insert siblingL2Account;
        }
        return siblingL2Account;
    }

    private static User queryBypassAdmin() {
        return [
            SELECT Id
            FROM User
            WHERE Crt_Bypass_Validation_Rules__c = TRUE
            AND Username LIKE '%@account.segment.downward.test'
            LIMIT 1
        ];
    }

    private static Crt_Account_Detail__c buildSegmentationDetail(Id accountId, String platform, String clientSegment) {
        return buildSegmentationDetail(accountId, platform, clientSegment, null);
    }

    private static Crt_Account_Detail__c buildSegmentationDetail(
        Id accountId,
        String platform,
        String clientSegment,
        String serviceLevel
    ) {
        return new Crt_Account_Detail__c(
            Crt_Account__c = accountId,
            RecordTypeId = SEGMENTATION_DETAIL_RT_ID,
            Crt_Platform__c = platform,
            Crt_Client_Segment__c = clientSegment,
            Crt_Service_Level__c = serviceLevel
        );
    }

    private static void insertSegmentationDetailsAsBypassAdmin(List<Crt_Account_Detail__c> details) {
        System.runAs(queryBypassAdmin()) {
            insert details;
        }
    }
}