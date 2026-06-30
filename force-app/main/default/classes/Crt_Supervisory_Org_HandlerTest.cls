@isTest
public  class Crt_Supervisory_Org_HandlerTest {

    private static final String A_SUPERVISORY_ORG = 'HANDLER_TEST';

    @TestSetup
    static void makeData(){
        Crt_Supervisory_Org__c superVOrg = new Crt_Supervisory_Org__c(
            Crt_Supervisory_Org_Name__c = A_SUPERVISORY_ORG,
            Crt_Supervisory_Org_ID__c = A_SUPERVISORY_ORG,
            Crt_Superior_Supervisory_Org_ID__c = null,
            Crt_Is_Active__c = true
        );
        insert superVOrg;
    }

    @isTest
    private static void afterUpdate(){
        
        Test.startTest();
        String newName = 'WOWOWO';
        Crt_Supervisory_Org__c toUpdate = [SELECT Id FROM Crt_Supervisory_Org__c WHERE Crt_Supervisory_Org_ID__c = :A_SUPERVISORY_ORG];
        toUpdate.Crt_Supervisory_Org_Name__c = newName;
        update toUpdate;

        Test.stopTest();
        Crt_Supervisory_Org__c updated = [SELECT Id, Crt_Supervisory_Org_Name__c FROM Crt_Supervisory_Org__c WHERE Crt_Supervisory_Org_ID__c = :A_SUPERVISORY_ORG];
        Assert.areEqual(newName, updated.Crt_Supervisory_Org_Name__c, 'name should have change');
    }
}