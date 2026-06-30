@isTest
public class Crt_Supervisory_Org_ServiceTest {

    private static final String USER_ROLE_DEVELOPER_NAME_PREFIX = 'SUPERV_ORG_ID_';
    private static final String BIG_BOSS = 'BIG_BOSS';
    private static final String MANAGER = 'MANAGER';
    private static final String TRAINEE = 'TRAINEE';

    @TestSetup
    static void makeData(){
        Crt_Supervisory_Org__c bigBossSOrg = new Crt_Supervisory_Org__c(
            Crt_Supervisory_Org_Name__c = BIG_BOSS,
            Crt_Supervisory_Org_ID__c = BIG_BOSS,
            Crt_Superior_Supervisory_Org_ID__c = null,
            Crt_Is_Active__c = true
        );

        Crt_Supervisory_Org__c managerSOrg = new Crt_Supervisory_Org__c(
            Crt_Supervisory_Org_Name__c = MANAGER,
            Crt_Supervisory_Org_ID__c = MANAGER,
            Crt_Superior_Supervisory_Org_ID__c = BIG_BOSS,
            Crt_Is_Active__c = true
        );

        Crt_Supervisory_Org__c traineeSOrg = new Crt_Supervisory_Org__c(
            Crt_Supervisory_Org_Name__c = TRAINEE,
            Crt_Supervisory_Org_ID__c = TRAINEE,
            Crt_Superior_Supervisory_Org_ID__c = MANAGER,
            Crt_Is_Active__c = true
        );

        insert new List<Crt_Supervisory_Org__c>{bigBossSOrg ,managerSOrg , traineeSOrg};
    }

    @isTest
    private static void noRoleShouldDoNothing(){
        Test.startTest();
        String traineeRoleDeveloperName = USER_ROLE_DEVELOPER_NAME_PREFIX + TRAINEE;
        Crt_Supervisory_Org__c traineeSOrg = [SELECT Id FROM Crt_Supervisory_Org__c WHERE Crt_Tech_Role_Developer_Name__c = :traineeRoleDeveloperName];
        traineeSOrg.Crt_Supervisory_Org_Name__c = 'blablabla';
        update traineeSOrg;
        Test.stopTest();

        List<UserRole> userRoles = [SELECT Id FROM UserRole WHERE DeveloperName = :traineeRoleDeveloperName];
        Assert.isTrue(Crt_Helper_CommonUtils.isEmptyList(userRoles), 'The role should not exist');

    }


    @isTest
    private static void existingRoleShouldCreateFullHierarchyAndUpdateName(){
        String newOrgNameForTheTraineeRole = 'Super Trainee';
        
        Test.startTest();
        String traineeRoleDeveloperName = USER_ROLE_DEVELOPER_NAME_PREFIX + TRAINEE;
        String managerRoleDeveloperName = USER_ROLE_DEVELOPER_NAME_PREFIX + MANAGER;
        String bigBossRoleDeveloperName = USER_ROLE_DEVELOPER_NAME_PREFIX + BIG_BOSS;

        UserRole traineeRole = new UserRole(Name = TRAINEE , DeveloperName = traineeRoleDeveloperName);
        insert traineeRole;

        User runAsUser = Crt_Test_Factory_User.generateSysAdminUser('totolafrite@wakawaka.biz');
        insert runAsUser;

        System.runAs(runAsUser){
            Crt_Supervisory_Org__c traineeSOrg = [SELECT Id FROM Crt_Supervisory_Org__c WHERE Crt_Tech_Role_Developer_Name__c = :traineeRoleDeveloperName];
            traineeSOrg.Crt_Supervisory_Org_Name__c = newOrgNameForTheTraineeRole;
            update traineeSOrg;
        }       
        Test.stopTest();


        UserRole traineeUserRole = [SELECT Id, ParentRoleId, Name FROM UserRole WHERE DeveloperName = :traineeRoleDeveloperName];
        UserRole managerUserRole = [SELECT Id, ParentRoleId, Name FROM UserRole WHERE DeveloperName = :managerRoleDeveloperName];
        
        // verify manager role was created correctly and assign as parent to trainee
        Assert.areEqual(managerUserRole.Id, traineeUserRole.ParentRoleId, 'Incorrect value of parent role');
        Assert.areEqual(null, managerUserRole.ParentRoleId, 'Incorrect value of parent role');
        Assert.areEqual(MANAGER, managerUserRole.Name, 'Incorrect value for the name');
        
        // Verify update of the trainee role is correct
        Assert.areEqual(newOrgNameForTheTraineeRole, traineeUserRole.Name, 'The name of the trainee role should have been updated when updating the name in the supervisory org');


    }

    @isTest
    private static void testError(){
        Test.startTest();
        Boolean errorIsTested = false;
        Map<String , UserRole> result = Crt_Supervisory_Org_Service.createUserRoleFromSupervisoryOrg(null, null);
        Test.stopTest();
        Assert.isTrue(result.isEmpty());
    }
}