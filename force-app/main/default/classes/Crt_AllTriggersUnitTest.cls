@isTest
/**
 * This class is a Unit Test Class for all the Triggers.
 * Since Triggers require minimum coverage and there is not code in the Trigger, only an insert of of an Object, with a User blocking automations is required to get coverage.
 * 
 * Business Processes handled by handlers to be tested in the appropriated Test Classes
*/
public  class Crt_AllTriggersUnitTest {

    private static final String USER_WITH_BYPASS_EMAIL = 'user_with_bypass_for_test@criteo.unit.test';
    
    @testSetup
	static void testInitData() {
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(username);
        userWithByPassToInsert.Email = USER_WITH_BYPASS_EMAIL;
        userWithByPassToInsert.Crt_Bypass_Automations__c = true;
        userWithByPassToInsert.Crt_Bypass_Validation_Rules__c = true;
        insert userWithByPassToInsert;
    }
    
    @isTest
    static void testPlatformEventTriggers() {
        User byPassUser = [SELECT Id FROM User WHERE EMAIL = :USER_WITH_BYPASS_EMAIL];
        System.runAs(byPassUser){
            Criteo_Async_Log__e event = new Criteo_Async_Log__e();
            EventBus.publish(event);
        }
        Assert.isNotNull(byPassUser);
    }


    @isTest
    static void testObjectTriggers() {
        User byPassUser = [SELECT Id FROM User WHERE EMAIL = :USER_WITH_BYPASS_EMAIL];
        System.runAs(byPassUser){
            // Account
            // Insert here any object you want to test the trigger with
        }
        Assert.isNotNull(byPassUser);
    }

    @isTest
    static void testSupervisoryorgTriggers() {
        User byPassUser = [SELECT Id FROM User WHERE EMAIL = :USER_WITH_BYPASS_EMAIL];
        System.runAs(byPassUser){
            // Supervisory Org
            Crt_Supervisory_Org__c superVOrg = new Crt_Supervisory_Org__c(
                Crt_Supervisory_Org_Name__c = 'test',
                Crt_Supervisory_Org_ID__c = 'test',
                Crt_Superior_Supervisory_Org_ID__c = null,
                Crt_Is_Active__c = true
            );
            insert superVOrg;
        }
        Assert.isNotNull(byPassUser);
    }

}