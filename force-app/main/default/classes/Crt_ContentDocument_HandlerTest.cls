@isTest
public class Crt_ContentDocument_HandlerTest {

    @TestSetup
    static void makeData() {

        Profile sysAdminProfile = Crt_Test_Factory_User.sysAdminProfile();

        String orgId = UserInfo.getOrganizationId();

        String dateString = String.valueOf(Datetime.now())
            .replace(' ', '')
            .replace(':', '')
            .replace('-', '');

        Integer randomInt =
            Integer.valueOf(Math.rint(Math.random() * 100000));

        String uniqueName = orgId + dateString + randomInt;

        String username =
            uniqueName + '@test' + orgId + '.org';

        User adminUser = Crt_Test_Factory_User.generateUser(
            username,
            sysAdminProfile.Id
        );

        adminUser.Crt_Bypass_Validation_Rules__c = true;

        insert adminUser;

        PermissionSetGroup psg2 = [
            SELECT Id, Status
            FROM PermissionSetGroup
            WHERE DeveloperName = 'CRT_PSG_System_Administrator'
            LIMIT 1
        ];

        if (psg2.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg2.Id);
        }

        insert new PermissionSetAssignment(
            PermissionSetGroupId = psg2.Id,
            AssigneeId = adminUser.Id
        );

        System.runAs(adminUser) {

            Id directAccount = SObjectType.Account
                .getRecordTypeInfosByDeveloperName()
                .get('Crt_RT_Account_Direct_Operation_Account')
                .getRecordTypeId();

            Account directAccountL1 = new Account(
                RecordTypeId = directAccount,
                Crt_Client_Name__c = 'DirectAccountL1',
                Crt_Platform__c = 'CGrowth',
                Crt_Client_Type__c = 'Retailer',
                Crt_Client_Sub_type__c = 'Retailer',
                Crt_Client_Status__c = 'Live',
                Website = 'www.test.com',
                Crt_Sector__c = '1',
                Crt_Vertical__c = '200009',
                Crt_Sub_Vertical__c = '159',
                Crt_Region__c = 'APAC',
                Crt_Country__c = 'IN',
                Crt_Account_Level__c = 'L1'
            );

            insert directAccountL1;

            Contract con = new Contract(
                Name = 'TestContract',
                AccountId = directAccountL1.Id
            );

            insert con;

           

            vlocity_cmt__ContractVersion__c contractVersion =
                new vlocity_cmt__ContractVersion__c(
                    Name = 'Test Contract Version',
                    vlocity_cmt__ContractId__c = con.Id,
                    Crt_Has_File__c = true
                );

            insert contractVersion;
        }
        
       
    }

    @isTest
    public static void testUpdateHasFileFieldUponDelete() {

        User adminUser = [
            SELECT Id
            FROM User
            WHERE Username LIKE '%@test%'
            LIMIT 1
        ];
        
          ContentVersion contentVersion = new ContentVersion(
                Title = 'Penguins',
                PathOnClient = 'Penguins.jpg',
                VersionData = Blob.valueOf('Test Content'),
                IsMajorVersion = true
            );

            insert contentVersion;
        
            ContentVersion cv = [
                SELECT Id, ContentDocumentId
                FROM ContentVersion
                LIMIT 1
            ];

            ContentDocument document = [
                SELECT Id, Title, LatestPublishedVersionId
                FROM ContentDocument
                WHERE Id = :cv.ContentDocumentId
                LIMIT 1
            ];

        System.runAs(adminUser) {


            vlocity_cmt__ContractVersion__c cnv = [
                SELECT Id, Name, Crt_Has_File__c
                FROM vlocity_cmt__ContractVersion__c
                LIMIT 1
            ];

            ContentDocumentLink cdl = new ContentDocumentLink(
                ContentDocumentId = document.Id,
                LinkedEntityId = cnv.Id,
                ShareType = 'V'
            );

            insert cdl;

            System.assertEquals(
                true,
                cnv.Crt_Has_File__c,
                'Initial value should be true'
            );

            Test.startTest();

            delete document;

            Test.stopTest();

            vlocity_cmt__ContractVersion__c cnvAfterDelete = [
                SELECT Id, Crt_Has_File__c
                FROM vlocity_cmt__ContractVersion__c
                WHERE Id = :cnv.Id
                LIMIT 1
            ];

            System.assertEquals(
                false,
                cnvAfterDelete.Crt_Has_File__c,
                'Crt_Has_File__c should be false after delete'
            );
        }
    }
}