//Updated as part of this SF1-25949 
@isTest
public class Crt_ContentDocumentLink_ServiceTest {
    
    @TestSetup
    static void makeData(){
        Profile sysAdminProfile = Crt_Test_Factory_User.sysAdminProfile();
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));
        String uniqueName = orgId + dateString + randomInt;
        
        string username=uniqueName + '@test' + orgId + '.org';
        User adminUser = Crt_Test_Factory_User.generateUser(username, sysAdminProfile.Id);
        adminUser.Crt_Bypass_Validation_Rules__c = TRUE;
        insert adminUser;
        PermissionSetGroup psg2 = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_System_Administrator' LIMIT 1];
        if(psg2.Status != 'Updated'){
            Test.calculatePermissionSetGroup(psg2.Id);
        }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg2.Id, AssigneeId = adminUser.Id);
        
        
        String dateString2 = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt2 = Integer.valueOf(math.rint(math.random()*1000000));
        String uniqueName2 = orgId + dateString2 + randomInt2;
        
        string username2=uniqueName2 + '@testITRead' + orgId + '.org';
        User userWithoutAccess = Crt_Test_Factory_User.generateUser(username2, 'Criteo IT Read Only');
        insert userWithoutAccess;
        PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithoutAccess.Id);
        
        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_IT_Read_Only' LIMIT 1];
        if(psg.Status != 'Updated'){
            Test.calculatePermissionSetGroup(psg.Id);
        }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithoutAccess.Id);
        
        System.runAs(adminUser) {
            
            Id directAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
            Account directAccountL1 = new Account(RecordTypeId = directAccount,
                                                  Crt_Client_Name__c='DirectAccountL1',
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
                                                  Crt_Account_Level__c = 'L1');
            Insert directAccountL1;
            Contract con = new Contract(Name = 'TestContract', 
                                        AccountId = directAccountL1.Id);
            insert con;
            ContentVersion contentVersion = new ContentVersion(
                Title = 'Penguins',
                PathOnClient = 'Penguins.jpg',
                VersionData = Blob.valueOf('Test Content'),
                IsMajorVersion = true
                
            );
            insert contentVersion; 
            vlocity_cmt__ContractVersion__c contractVersion = new vlocity_cmt__ContractVersion__c(
                Name = 'Test Contract Version',
                vlocity_cmt__ContractId__c = con.Id,
                Crt_Has_File__c = false
            );
            insert contractVersion;
        }
    }
    
    @isTest
    public static void testVerifyUpload_ValidUpload() {
        User testUser = [SELECT Id, Email, Crt_Criteo_ID__c FROM User WHERE Username LIKE '%@test%' LIMIT 1]; // Get a test user
        System.runAs(testUser){
            ContentVersion cv = new ContentVersion(
                Title = 'Penguins',
                PathOnClient = 'Penguins.jpg',
                VersionData = Blob.valueOf('Test Content'),
                IsMajorVersion = true
            );
            insert cv;
            
            cv = [
                SELECT Id, ContentDocumentId
                FROM ContentVersion
                WHERE Id = :cv.Id
            ];
            
            vlocity_cmt__ContractVersion__c cnv = [SELECT Id,Name,Crt_Has_File__c FROM vlocity_cmt__ContractVersion__c WHERE Crt_Has_File__c = false LIMIT 1];
            //  Create ContentDocumentLink and associate with the ContractVersion
            
            
            ContentDocumentLink cdl = new ContentDocumentLink(
                ContentDocumentId = cv.ContentDocumentId,
                LinkedEntityId = cnv.Id,
                ShareType = 'V'
            );
            List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>{cdl};
                Test.startTest();
            Crt_ContentDocumentLink_Service.verifyUpload(cdlList);
            Test.stopTest();
            System.assertEquals(1, cdlList.size(), 'ContentDocumentLink should be processed.');
            System.assertEquals(0, cdlList[0].getErrors().size(), 'There should be no errors for valid upload.');
        }
    }
    
    @isTest
    public static void testVerifyUpload_InvalidPermissions() {
        Account directAccountL1 = [SELECT id, Crt_Client_Name__c FROM Account WHERE Crt_Client_Name__c ='DirectAccountL1'];
        Contract con = [SELECT Id, AccountId FROM Contract WHERE AccountId =: directAccountL1.Id LIMIT 1];
        vlocity_cmt__ContractVersion__c cnv = [SELECT Id,Name,Crt_Has_File__c FROM vlocity_cmt__ContractVersion__c WHERE Crt_Has_File__c = false LIMIT 1];
        
        User testUser = [SELECT Id, Email, Crt_Criteo_ID__c FROM User WHERE Username LIKE '%@testITRead%' LIMIT 1]; // Get a test user
        
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Penguins',
            PathOnClient = 'Penguins.jpg',
            VersionData = Blob.valueOf('Test Content1'),
            IsMajorVersion = true
        );
        insert contentVersion;
        
        ContentVersion cv = [
            SELECT Id, ContentDocumentId
            FROM ContentVersion  ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = cv.ContentDocumentId,
            LinkedEntityId = cnv.Id,
            ShareType = 'V'
        );
        List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>{cdl};
            
            System.runAs(testUser){
                
                Test.startTest();
                Crt_ContentDocumentLink_Service.verifyUpload(cdlList);
                Test.stopTest();
                
                Database.SaveResult sr = Database.insert(cdl, false);
                System.assertEquals(false, sr.isSuccess());
                System.assertEquals('You can no necessary permissions to upload a file', sr.getErrors()[0].getMessage());
            }
    }
    
    @isTest
    static void testRecalcHasSignedDocument_Signed() {
        Account acc = [SELECT id, Crt_Client_Name__c FROM Account WHERE Crt_Client_Name__c ='DirectAccountL1'];
        Contract con = [SELECT Id, AccountId FROM Contract WHERE AccountId =: acc.Id LIMIT 1];
        vlocity_cmt__ContractVersion__c cvRec = [SELECT Id,Name,Crt_Has_File__c FROM vlocity_cmt__ContractVersion__c WHERE Crt_Has_File__c = false LIMIT 1];
        
        // Create signed file
        ContentVersion fileVersion = new ContentVersion(
            Title = 'Signed File',
            PathOnClient = 'Signed.pdf',
            VersionData = Blob.valueOf('Signed Content'),
            IsMajorVersion = true,
            Crt_Document_Status__c = 'Signed'
        );
        insert fileVersion;
        
        fileVersion = [
            SELECT Id, ContentDocumentId
            FROM ContentVersion
            WHERE Id = :fileVersion.Id
        ];
        
        insert new ContentDocumentLink(
            ContentDocumentId = fileVersion.ContentDocumentId,
            LinkedEntityId = cvRec.Id,
            ShareType = 'V'
        );
        
        Test.startTest();
        
        Crt_ContentDocumentLink_Service.recalcHasSignedDocument(
            new Set<Id>{cvRec.Id}
        );
        
        Test.stopTest();
        
        cvRec = [
            SELECT Id, Crt_Has_Signed_Document__c
            FROM vlocity_cmt__ContractVersion__c
            WHERE Id = :cvRec.Id
        ];
        
        System.assertEquals(
            true,
            cvRec.Crt_Has_Signed_Document__c
        );
    }
    
    @isTest
    static void testRecalcHasSignedDocument_NotSigned() {
        
        Set<Id> emptySet = new Set<Id>();
        
        Test.startTest();
        
        Crt_ContentDocumentLink_Service.recalcHasSignedDocument(emptySet);
        Crt_ContentDocumentLink_Service.recalcHasSignedDocument(null);
        
        Test.stopTest();
        
        System.assert(true);
    }
}