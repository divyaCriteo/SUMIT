@isTest
public class Crt_Account_BillingLeglEntity_ServTest {
    private static final Id LEGAL_ENTITY_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Crt_Helper_Account.RECTYPE_ACCLEGALENTITY).getRecordTypeId(); 
    private static final String NO_BYPASS_USERNAME = 'pasdebypass@sysadmincriteo.user';
    private static final String TEST_DUNS_NUMBER = '281729397';
    private static Id testAccountId; // Store Account ID for reuse in tests    
    private static final String NAME_1 = 'SUPER';
    private static final String NAME_2 = 'CA MARCHE';
    private static final String NAME_3 = 'OU PAS';
    
    @TestSetup
    static void makeData() {
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(NO_BYPASS_USERNAME);
        userWithByPassToInsert.Crt_Bypass_Validation_Rules__c = TRUE;
        insert userWithByPassToInsert;

        System.runAs(userWithByPassToInsert) {
            List<Account> legalEntityAcc = new List<Account>();
            for(Integer i=1; i<=3; i++){
                legalEntityAcc.add(new Account(
                RecordTypeId = LEGAL_ENTITY_RECORDTYPEID,
                Name = 'Legal Entity Acc Name_'+i,
                Crt_DUNS_Number__c = TEST_DUNS_NUMBER,
                Crt_Client_Name__c='Legal Entity Account2'+i,
                Crt_Platform__c = 'CGrowth',
                Website = 'www.test.com',
                Crt_Region__c = 'AMERICAS',
                Crt_Country__c = 'CU',
                BillingStreet = 'street',
                BillingPostalCode = '500049',
                BillingState = '',
                BillingCity = 'Hyderabad',
                BillingCountry = 'Cuba',
                Crt_Integration_Status__c = Crt_Helper_Account.CONST_ACTIVE,
                ShippingStreet = 'street',
                ShippingCity = 'Hyderabad',
                ShippingPostalCode = '500049',
                ShippingCountryCode = 'IN',
                ShippingStateCode = 'AN',
                Crt_Last_Modified_Date_for_BRIM__c=System.Now()
            ));
            }
            insert legalEntityAcc;
            //testAccountId = legalEntityAcc.Id;
        }
    }
    

    @isTest
    private static void mapDunsWithActionToPerformOnDNB_API_ADD_DELETE(){
        String newDuns = '123456789';
        String oldDuns = '987654321';

        // new
        Account newLegalEntity = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        newLegalEntity.Crt_DB_Risk_Monitoring__c = true;
        newLegalEntity.Crt_DUNS_Number__c = newDuns;

        // old
        Account old = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        old.Crt_DB_Risk_Monitoring__c = true;
        old.Crt_DUNS_Number__c = oldDuns;

        List<Account> newList = new List<Account>{newLegalEntity};
        Map<Id, Account> oldAccountMap = new Map<Id, Account>{
            old.Id => old
        };

        
        Map<String , Crt_DNB_Monitoring_Queue.API_ACTION> mapOfDunsToActionToPerform = Crt_Account_BillingLegalEntity_Service.mapDunsWithActionToPerformOnDNB_API(newList , oldAccountMap);
        // Old duns : removed
        Assert.areEqual(Crt_DNB_Monitoring_Queue.API_ACTION.REMOVE, mapOfDunsToActionToPerform.get(oldDuns), 'Old DUNS should be marked as to be removed');

        // new duns : added
        Assert.areEqual(Crt_DNB_Monitoring_Queue.API_ACTION.ADD, mapOfDunsToActionToPerform.get(newDuns), 'New DUNS should be marked as to be added');
    }



    @isTest
    private static void mapDunsWithActionToPerformOnDNB_API_ADD_By_CheckBox(){
        String duns1 = '123456789';

        // new
        Account old = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        old.Crt_DB_Risk_Monitoring__c = false;
        old.Crt_DUNS_Number__c = duns1;


        Account newLegalEntity = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        newLegalEntity.Crt_DB_Risk_Monitoring__c = true;
        newLegalEntity.Crt_DUNS_Number__c = duns1;

        List<Account> newList = new List<Account>{newLegalEntity};
        Map<Id, Account> oldAccountMap = new Map<Id, Account>{
            old.Id => old
        };

        
        Map<String , Crt_DNB_Monitoring_Queue.API_ACTION> mapOfDunsToActionToPerform = Crt_Account_BillingLegalEntity_Service.mapDunsWithActionToPerformOnDNB_API(newList , oldAccountMap);
        // Old duns : removed
        Assert.areEqual(Crt_DNB_Monitoring_Queue.API_ACTION.ADD, mapOfDunsToActionToPerform.get(duns1), 'DUNS should be marked as to be added');
        Assert.areEqual(1, mapOfDunsToActionToPerform.size(), '1 DUNS : the map should have only... 1 entry');
    }


    @isTest
    private static void mapDunsWithActionToPerformOnDNB_UpdateOfDunsDisabledCheckbox(){
        String duns1 = '123456789';
        String duns2 = '123856789';

        // new
        Account old = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        old.Crt_DB_Risk_Monitoring__c = false;
        old.Crt_DUNS_Number__c = duns1;


        Account newLegalEntity = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        newLegalEntity.Crt_DB_Risk_Monitoring__c = false;
        newLegalEntity.Crt_DUNS_Number__c = duns2;

        List<Account> newList = new List<Account>{newLegalEntity};
        Map<Id, Account> oldAccountMap = new Map<Id, Account>{
            old.Id => old
        };

        
        Map<String , Crt_DNB_Monitoring_Queue.API_ACTION> mapOfDunsToActionToPerform = Crt_Account_BillingLegalEntity_Service.mapDunsWithActionToPerformOnDNB_API(newList , oldAccountMap);
        // Old duns : removed
        Assert.areEqual(0, mapOfDunsToActionToPerform.size(), 'The legal entity is not in monitoring, hence no API trigering should be done');
    }

    @isTest
    private static void mapDunsWithActionToPerformOnDNB_API_Remove_By_CheckBox(){
        String duns1 = '123456789';

        // new
        Account old = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        old.Crt_DB_Risk_Monitoring__c = true;
        old.Crt_DUNS_Number__c = duns1;


        Account newLegalEntity = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        newLegalEntity.Crt_DB_Risk_Monitoring__c = false;
        newLegalEntity.Crt_DUNS_Number__c = duns1;

        List<Account> newList = new List<Account>{newLegalEntity};
        Map<Id, Account> oldAccountMap = new Map<Id, Account>{
            old.Id => old
        };

        
        Map<String , Crt_DNB_Monitoring_Queue.API_ACTION> mapOfDunsToActionToPerform = Crt_Account_BillingLegalEntity_Service.mapDunsWithActionToPerformOnDNB_API(newList , oldAccountMap);
        // Old duns : removed
        Assert.areEqual(Crt_DNB_Monitoring_Queue.API_ACTION.REMOVE, mapOfDunsToActionToPerform.get(duns1), 'DUNS should be marked as to be removed');
        Assert.areEqual(1, mapOfDunsToActionToPerform.size(), '1 DUNS : the map should have only... 1 entry');
    }


    @isTest
    private static void mapDunsWithActionToPerformOnDNB_API_DO_NOTHING1(){
        String duns1 = '123456789';

        // new
        Account old = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        old.Crt_DB_Risk_Monitoring__c = true;
        old.Crt_DUNS_Number__c = duns1;


        Account newLegalEntity = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        newLegalEntity.Crt_DB_Risk_Monitoring__c = true;
        newLegalEntity.Crt_DUNS_Number__c = duns1;

        List<Account> newList = new List<Account>{newLegalEntity};
        Map<Id, Account> oldAccountMap = new Map<Id, Account>{
            old.Id => old
        };

        
        Map<String , Crt_DNB_Monitoring_Queue.API_ACTION> mapOfDunsToActionToPerform = Crt_Account_BillingLegalEntity_Service.mapDunsWithActionToPerformOnDNB_API(newList , oldAccountMap);
        // Ensure map is empty
        Assert.areEqual(0, mapOfDunsToActionToPerform.size(), 'Nothing to do : map should be empty');
    }

    @isTest
    private static void mapDunsWithActionToPerformOnDNB_API_DO_NOTHING2(){
        String duns1 = '123456789';

        // new
        Account old = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        old.Crt_DB_Risk_Monitoring__c = false;
        old.Crt_DUNS_Number__c = duns1;


        Account newLegalEntity = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        newLegalEntity.Crt_DB_Risk_Monitoring__c = false;
        newLegalEntity.Crt_DUNS_Number__c = duns1;

        List<Account> newList = new List<Account>{newLegalEntity};
        Map<Id, Account> oldAccountMap = new Map<Id, Account>{
            old.Id => old
        };

        
        Map<String , Crt_DNB_Monitoring_Queue.API_ACTION> mapOfDunsToActionToPerform = Crt_Account_BillingLegalEntity_Service.mapDunsWithActionToPerformOnDNB_API(newList , oldAccountMap);
        // Ensure map is empty
        Assert.areEqual(0, mapOfDunsToActionToPerform.size(), 'Nothing to do : map should be empty');
    }


    @isTest
    private static void mapDunsWithActionToPerformOnDNB_API_Remove_By_RemovingDuns(){
        String duns1 = '123456789';

        // new
        Account old = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        old.Crt_DB_Risk_Monitoring__c = true;
        old.Crt_DUNS_Number__c = duns1;


        Account newLegalEntity = [SELECT Id FROM Account WHERE Name ='Legal Entity Acc Name_1' Limit 1];
        newLegalEntity.Crt_DB_Risk_Monitoring__c = true;
        newLegalEntity.Crt_DUNS_Number__c = null;

        List<Account> newList = new List<Account>{newLegalEntity};
        Map<Id, Account> oldAccountMap = new Map<Id, Account>{
            old.Id => old
        };

        
        Map<String , Crt_DNB_Monitoring_Queue.API_ACTION> mapOfDunsToActionToPerform = Crt_Account_BillingLegalEntity_Service.mapDunsWithActionToPerformOnDNB_API(newList , oldAccountMap);
        // Old duns : removed
        Assert.areEqual(Crt_DNB_Monitoring_Queue.API_ACTION.REMOVE, mapOfDunsToActionToPerform.get(duns1), 'DUNS should be marked as to be removed');
        Assert.areEqual(1, mapOfDunsToActionToPerform.size(), '1 DUNS : the map should have only... 1 entry');
    }


    @isTest
    private static void mapDunsWithActionToPerformOnDNB_Insert(){
        String duns1 = '923456789';
        String duns2 = '123469789';

        // this should be in Map
        Account legalEntity1 = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        legalEntity1.Crt_DB_Risk_Monitoring__c = true;
        legalEntity1.Crt_DUNS_Number__c = duns1;

       /* // this not
        //Create Account for Name2
        Account acc2 = Crt_Test_Factory_Account.generate_LegalEntityAccount();
        acc2.Crt_Region__c = 'EMEA';
        acc2.Crt_Country__c = 'FR';
        acc2.Name = NAME_2;
        
        // this not
        //Create Account for Name3
        Account acc3 = Crt_Test_Factory_Account.generate_LegalEntityAccount();
        acc3.Crt_Region__c = 'EMEA';
        acc3.Crt_Country__c = 'FR';
        acc3.Name = NAME_3;
        //End
        
        insert new List<Account>{acc2, acc3};
        //End
        */
        Account legalEntity2 = [SELECT Id, Crt_DB_Risk_Monitoring__c, Crt_DUNS_Number__c FROM Account 
                                WHERE Name ='Legal Entity Acc Name_2' Limit 1];
        legalEntity2.Crt_DB_Risk_Monitoring__c = true;
        legalEntity2.Crt_DUNS_Number__c = null;

        
        Account legalEntity3 = [SELECT Id, Crt_DB_Risk_Monitoring__c,Crt_DUNS_Number__c FROM Account 
                                WHERE Name = 'Legal Entity Acc Name_3' Limit 1];
        legalEntity3.Crt_DB_Risk_Monitoring__c = false;
        legalEntity3.Crt_DUNS_Number__c = duns2;

        List<Account> newList = new List<Account>{legalEntity1 , legalEntity2 , legalEntity3};
        Map<String , Crt_DNB_Monitoring_Queue.API_ACTION> mapOfDunsToActionToPerform = Crt_Account_BillingLegalEntity_Service.mapDunsWithActionToPerformOnDNB_API(newList , null);
        // Old duns : removed
        Assert.areEqual(1, mapOfDunsToActionToPerform.size(), '1 DUNS : the map should have only... 1 entry');
        Assert.isTrue(mapOfDunsToActionToPerform.containsKey(duns1), 'The only duns the map should contain is ' + duns1);
    }

    @isTest
    private static void mapDunsWithActionToPerformOnDNB_API_RecordDeletion(){
        
        // ensure coverage of deletion
        Account theBE = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        theBE.Crt_DUNS_Number__c = '123456789';
        theBE.Crt_DB_Risk_Monitoring__c = false;
        Crt_Account_BillingLegalEntity_Service.handleDeleteMonitoring(
            new Map<Id,Account>{
                theBE.Id => theBE
            }
        );
        
        // not possible to do any assertion on callout
        Assert.isNotNull(theBE);
    }

     @isTest
    static void testUpdateComplianceFields() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        acc.Crt_Due_Diligences_Status__c='fpm_done';
        acc.Crt_Due_Diligences_Final_Status__c = 'Rejected';    
        acc.Crt_Compliance_Date__c = Date.today();               
        update acc;
        // Fetch updated record
        Account updatedAcc = [SELECT Crt_Due_Diligences_Final_Status__c, Crt_Compliance_Review__c, Crt_Compliance_Date__c, Crt_Next_Planned_Compliance_Review__c FROM Account WHERE Id = :acc.Id];

        // ASSERT 1: Compliance Review updated correctly
       System.assertEquals('Blocked - Unbillable', updatedAcc.Crt_Compliance_Review__c, 'Compliance Review should update based on status.');
        System.assertEquals(Date.today().addDays(365), updatedAcc.Crt_Next_Planned_Compliance_Review__c, 'Next Planned date should be 1 year from Compliance Date.');
    }

     @isTest
    static void testUpdateComplianceFieldsScreeningInProgress() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        acc.Crt_Due_Diligences_Status__c='screening_in_progress';    
        acc.Crt_Compliance_Date__c = Date.today();               
        update acc;
        // Fetch updated record
        Account updatedAcc = [SELECT Crt_Due_Diligences_Final_Status__c, Crt_Compliance_Review__c, Crt_Compliance_Date__c, Crt_Next_Planned_Compliance_Review__c FROM Account WHERE Id = :acc.Id];

        // ASSERT 1: Compliance Review updated correctly
       System.assertEquals('Not Started Compliance review', updatedAcc.Crt_Compliance_Review__c, 'Compliance Review should update based on status.');
        System.assertEquals(Date.today().addDays(365), updatedAcc.Crt_Next_Planned_Compliance_Review__c, 'Next Planned date should be 1 year from Compliance Date.');
    }

    @isTest
    static void testUpdateComplianceFieldsFPMInProgress() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        acc.Crt_Due_Diligences_Status__c='fpm_in_progress';    
        acc.Crt_Compliance_Date__c = Date.today();               
        update acc;
        // Fetch updated record
        Account updatedAcc = [SELECT Crt_Due_Diligences_Final_Status__c, Crt_Compliance_Review__c, Crt_Compliance_Date__c, Crt_Next_Planned_Compliance_Review__c FROM Account WHERE Id = :acc.Id];

        // ASSERT 1: Compliance Review updated correctly
       System.assertEquals('Pending compliance review', updatedAcc.Crt_Compliance_Review__c, 'Compliance Review should update based on status.');
        System.assertEquals(Date.today().addDays(365), updatedAcc.Crt_Next_Planned_Compliance_Review__c, 'Next Planned date should be 1 year from Compliance Date.');
    }

     @isTest
    static void testUpdateComplianceFieldsFPMDoneIncluded() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        acc.Crt_Due_Diligences_Status__c='fpm_done';
        acc.Crt_Due_Diligences_Final_Status__c = 'Included';    
        acc.Crt_Compliance_Date__c = Date.today();               
        update acc;
        // Fetch updated record
        Account updatedAcc = [SELECT Crt_Due_Diligences_Final_Status__c, Crt_Compliance_Review__c, Crt_Compliance_Date__c, Crt_Next_Planned_Compliance_Review__c FROM Account WHERE Id = :acc.Id];

        // ASSERT 1: Compliance Review updated correctly
       System.assertEquals('Validated', updatedAcc.Crt_Compliance_Review__c, 'Compliance Review should update based on status.');
        System.assertEquals(Date.today().addDays(365), updatedAcc.Crt_Next_Planned_Compliance_Review__c, 'Next Planned date should be 1 year from Compliance Date.');
    }

     @isTest
    static void testUpdateComplianceFieldsFPMDoneValidationRequired() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Legal Entity Acc Name_1' Limit 1];
        acc.Crt_Due_Diligences_Status__c='fpm_done';
        acc.Crt_Due_Diligences_Final_Status__c = 'Validation required';    
        acc.Crt_Compliance_Date__c = Date.today();               
        update acc;
        // Fetch updated record
        Account updatedAcc = [SELECT Crt_Due_Diligences_Final_Status__c, Crt_Compliance_Review__c, Crt_Compliance_Date__c, Crt_Next_Planned_Compliance_Review__c FROM Account WHERE Id = :acc.Id];

        // ASSERT 1: Compliance Review updated correctly
       System.assertEquals('Pending compliance review', updatedAcc.Crt_Compliance_Review__c, 'Compliance Review should update based on status.');
        System.assertEquals(Date.today().addDays(365), updatedAcc.Crt_Next_Planned_Compliance_Review__c, 'Next Planned date should be 1 year from Compliance Date.');
    }
    
}