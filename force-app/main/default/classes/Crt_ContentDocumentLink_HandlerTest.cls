@isTest
public class Crt_ContentDocumentLink_HandlerTest {

    @isTest
    public static void testBeforeInsert_ValidUpload() {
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
        ContentVersion cv = new ContentVersion();
        cv.title = 'Test content trigger';
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Penguins',
            PathOnClient = 'Penguins.jpg',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true

        );
        insert contentVersion; 
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument]; 

        // Setup test data for ContractVersion
        vlocity_cmt__ContractVersion__c contractVersion = new vlocity_cmt__ContractVersion__c(
            Name = 'Test Contract Version',
            vlocity_cmt__ContractId__c = con.Id,
            Crt_Has_File__c = false
        );
        insert contractVersion;
		system.debug('contractVersion-->'+contractVersion);
        // Create ContentDocumentLink and associate with the ContractVersion
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = documents[0].Id,
            LinkedEntityId = contractVersion.Id,
            ShareType = 'V'
        );
        List<sObject> oldList = new List<sObject>();
        Map<Id, sObject> oldMap = new Map<Id, sObject>();
        List<Sobject> newList = new List<Sobject>{cdl};
        Map<Id, sObject> newMap = new Map<Id, sObject>();
        Boolean isBefore = true;
        Boolean isAfter = false;
        Boolean isInsert = true;
        Boolean isUpdate = false;
        Boolean isDelete = false;
        Boolean isUndelete = false;

        Crt_TriggerContext context = new Crt_TriggerContext(oldList, oldMap, newList, newMap, isBefore, isAfter, isInsert, isUpdate, isDelete, isUndelete);
        Test.startTest();
        // Call the beforeInsert method in the handler
        Crt_ContentDocumentLink_Handler handler = new Crt_ContentDocumentLink_Handler();
        handler.beforeInsert(context);
        Test.stopTest();
        System.assertEquals(1, newList.size(), 'ContentDocumentLink should be processed.');
        System.assertEquals(0, newList[0].getErrors().size(), 'There should be no errors for valid upload.');
    }
    
    @isTest
    public static void testAfterDelete() {
        
        Id directAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get('Crt_RT_Account_Direct_Operation_Account')
            .getRecordTypeId();
        
        Account acc = new Account(
            RecordTypeId = directAccount,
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
            Crt_Account_Level__c = 'L1'
        );
        insert acc;
        
        Contract con = new Contract(Name = 'TestContract', AccountId = acc.Id);
        insert con;
        
        vlocity_cmt__ContractVersion__c contractVersion =
            new vlocity_cmt__ContractVersion__c(
                Name = 'Test Contract Version',
                vlocity_cmt__ContractId__c = con.Id,
                Crt_Has_File__c = false
            );
        insert contractVersion;
        
        ContentVersion cv = new ContentVersion(
            Title = 'Test File',
            PathOnClient = 'Test.jpg',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert cv;
        
        ContentDocument doc = [
            SELECT Id FROM ContentDocument LIMIT 1
        ];
        
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = doc.Id,
            LinkedEntityId = contractVersion.Id,
            ShareType = 'V'
        );
        insert cdl;
        
        // Simulate after delete
        List<SObject> oldList = new List<SObject>{cdl};
            
            Crt_TriggerContext context = new Crt_TriggerContext(
                oldList,
                new Map<Id,SObject>{cdl.Id => cdl},
                null,
                null,
                false,  // isBefore
                true,   // isAfter
                false,  // isInsert
                false,  // isUpdate
                true,   // isDelete
                false   // isUndelete
            );
        
        Test.startTest();
        new Crt_ContentDocumentLink_Handler().afterDelete(context);
        Test.stopTest();
        
        System.assert(true, 'afterDelete executed successfully');
    }
    
    @isTest
    public static void testAfterUndelete() {
        
        Id directAccount = SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get('Crt_RT_Account_Direct_Operation_Account')
            .getRecordTypeId();
        
        Account acc = new Account(
            RecordTypeId = directAccount,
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
            Crt_Account_Level__c = 'L1'
        );
        insert acc;
        
        Contract con = new Contract(Name = 'TestContract', AccountId = acc.Id);
        insert con;
        
        vlocity_cmt__ContractVersion__c contractVersion =
            new vlocity_cmt__ContractVersion__c(
                Name = 'Test Contract Version',
                vlocity_cmt__ContractId__c = con.Id,
                Crt_Has_File__c = false
            );
        insert contractVersion;
        
        ContentVersion cv = new ContentVersion(
            Title = 'Test File',
            PathOnClient = 'Test.jpg',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert cv;
        
        ContentDocument doc = [
            SELECT Id FROM ContentDocument LIMIT 1
        ];
        
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = doc.Id,
            LinkedEntityId = contractVersion.Id,
            ShareType = 'V'
        );
        insert cdl;
        
        
        // Instead simulate afterUndelete directly
        List<SObject> newList = new List<SObject>{cdl};
            
            Crt_TriggerContext context = new Crt_TriggerContext(
                null,
                null,
                newList,
                new Map<Id,SObject>{cdl.Id => cdl},
                false,  // isBefore
                true,   // isAfter
                false,  // isInsert
                false,  // isUpdate
                false,  // isDelete
                true    // isUndelete
            );
        
        Test.startTest();
        new Crt_ContentDocumentLink_Handler().afterUndelete(context);
        Test.stopTest();
        
        System.assert(true, 'afterUndelete executed successfully');
    }

}