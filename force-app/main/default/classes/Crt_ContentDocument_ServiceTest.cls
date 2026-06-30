@isTest
public class Crt_ContentDocument_ServiceTest {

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
       

        User userWithoutAccess = Crt_Test_Factory_User.generateUser('testConteDocUser@example.com', 'Criteo IT Read Only');
        insert userWithoutAccess;
        
        PermissionSetLicense psl = [SELECT Id FROM PermissionSetLicense WHERE DeveloperName = 'vlocity_cmt_MediaCloudPsl' LIMIT 1];
        insert new PermissionSetLicenseAssign(PermissionSetLicenseId = psl.Id, AssigneeId = userWithoutAccess.Id);

        PermissionSetGroup psg = [select Id, Status from PermissionSetGroup where DeveloperName='CRT_PSG_IT_Read_Only' LIMIT 1];
         if(psg.Status != 'Updated'){
            Test.calculatePermissionSetGroup(psg.Id);
        }
        insert new PermissionSetAssignment(PermissionSetGroupId = psg.Id, AssigneeId = userWithoutAccess.Id);

        System.runAs(adminUser){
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
        /*ContentVersion contentVersion = new ContentVersion(
            Title = 'Penguins',
            PathOnClient = 'Penguins.jpg',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true

        );
        insert contentVersion; 
        ContentVersion contentVersion2 = new ContentVersion(
            Title = 'Penguins2',
            PathOnClient = 'Penguins2.jpg',
            VersionData = Blob.valueOf('Test Content2'),
            IsMajorVersion = true
        );
        insert contentVersion2;*/
        vlocity_cmt__ContractVersion__c contractVersion = new vlocity_cmt__ContractVersion__c(
            Name = 'Test Contract Version',
            vlocity_cmt__ContractId__c = con.Id,
            Crt_Has_File__c = true
        );
        insert contractVersion;
        }
    }

    @isTest
    public static void testUpdateHasFileFieldUponDelete() {
        User testUser = [SELECT Id, Email, Crt_Criteo_ID__c FROM User WHERE Username LIKE '%@test%' LIMIT 1]; // Get a test user
         ContentVersion contentVersion = new ContentVersion(
            Title = 'Penguins',
            PathOnClient = 'Penguins.jpg',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true

        );
        insert contentVersion; 
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument LIMIT 1];
      
        System.runAs(testUser){
        
        vlocity_cmt__ContractVersion__c cnv = [SELECT Id,Name,Crt_Has_File__c FROM vlocity_cmt__ContractVersion__c WHERE Crt_Has_File__c = true LIMIT 1];
        // Create ContentDocumentLink and associate with the ContractVersion
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = documents[0].Id,
            LinkedEntityId = cnv.Id,
            ShareType = 'V'
        );
        insert cdl;
        Map<Id,ContentDocument>  cdMap = new Map<Id,ContentDocument>();
        cdMap.put(documents[0].Id,documents[0]);
        System.assertEquals(true, cnv.Crt_Has_File__c, 'Crt_Has_File__c inituial value is true');
        Test.startTest();
        Crt_ContentDocument_Service.updateHasFileFieldUponDelete(cdMap);
        vlocity_cmt__ContractVersion__c cnvAfterDelete = [SELECT Id,Name,Crt_Has_File__c FROM vlocity_cmt__ContractVersion__c WHERE Crt_Has_File__c = false LIMIT 1];
        Test.stopTest();
        System.assertEquals(false, cnvAfterDelete.Crt_Has_File__c, 'Crt_Has_File__c is set to false');
        }
    }

    @isTest
    public static void testUpdateHasFileFieldUnchanged() {
        User testUser = [SELECT Id, Email, Crt_Criteo_ID__c FROM User WHERE Username LIKE '%@test%' LIMIT 1]; // Get a test user
          ContentVersion contentVersion = new ContentVersion(
            Title = 'Penguins',
            PathOnClient = 'Penguins.jpg',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true

        );
        insert contentVersion; 
         ContentVersion contentVersion2 = new ContentVersion(
            Title = 'Penguins2',
            PathOnClient = 'Penguins2.jpg',
            VersionData = Blob.valueOf('Test Content2'),
            IsMajorVersion = true
        );
        insert contentVersion2;
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument LIMIT 2];
        System.debug('contentDoc'+documents);
     
        System.runAs(testUser){
        vlocity_cmt__ContractVersion__c cnv = [SELECT Id,Name,Crt_Has_File__c FROM vlocity_cmt__ContractVersion__c WHERE Crt_Has_File__c = true LIMIT 1];
        cnv.Crt_Has_File__c = true;
        update cnv;
        List<ContentDocumentLink> cdList = new List<ContentDocumentLink>();
        // Create ContentDocumentLink and associate with the ContractVersion
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = documents[0].Id,
            LinkedEntityId = cnv.Id,
            ShareType = 'V'
        );
        cdList.add(cdl);
        ContentDocumentLink cdl2 = new ContentDocumentLink(
            ContentDocumentId = documents[1].Id,
            LinkedEntityId = cnv.Id,
            ShareType = 'V'
        );
        cdList.add(cdl2);
        insert cdList;
        Map<Id,ContentDocument>  cdMap = new Map<Id,ContentDocument>();
        cdMap.put(documents[0].Id,documents[0]);
        cdMap.put(documents[1].Id,documents[1]);
        Test.startTest();
        Crt_ContentDocument_Service.updateHasFileFieldUponDelete(cdMap);
        vlocity_cmt__ContractVersion__c cnvAfterDelete = [SELECT Id,Name,Crt_Has_File__c FROM vlocity_cmt__ContractVersion__c WHERE Crt_Has_File__c = true LIMIT 1];
        Test.stopTest();
        System.assertEquals(true, cnvAfterDelete.Crt_Has_File__c, 'Crt_Has_File__c doesnt change');
        }
    }
}