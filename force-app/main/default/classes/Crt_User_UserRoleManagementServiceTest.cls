@isTest
public class Crt_User_UserRoleManagementServiceTest {

    private static final String BOARD_SUPERVISORY_ROLE_ID = 'board123';
    private static final String NON_EXISTING_ROLE_SUPERVISORY_ROLE_ID = 'notExist123';
    private static final String EXISTING_ROLESUPERVISORY_ROLE_ID = 'exist456';
    
    @TestSetup
    static void makeData(){
        Crt_Supervisory_Org__c board = new Crt_Supervisory_Org__c();
        board.Crt_Supervisory_Org_Name__c = 'BOARD';
        board.Crt_Superior_Supervisory_Org_ID__c = null;
        board.Crt_Supervisory_Org_ID__c = BOARD_SUPERVISORY_ROLE_ID;

        Crt_Supervisory_Org__c existingRole = new Crt_Supervisory_Org__c();
        existingRole.Crt_Supervisory_Org_Name__c = EXISTING_ROLESUPERVISORY_ROLE_ID;
        existingRole.Crt_Superior_Supervisory_Org_ID__c = BOARD_SUPERVISORY_ROLE_ID;
        existingRole.Crt_Supervisory_Org_ID__c = EXISTING_ROLESUPERVISORY_ROLE_ID;


        Crt_Supervisory_Org__c notExistingRole = new Crt_Supervisory_Org__c();
        notExistingRole.Crt_Supervisory_Org_Name__c = NON_EXISTING_ROLE_SUPERVISORY_ROLE_ID;
        notExistingRole.Crt_Superior_Supervisory_Org_ID__c = BOARD_SUPERVISORY_ROLE_ID;
        notExistingRole.Crt_Supervisory_Org_ID__c = NON_EXISTING_ROLE_SUPERVISORY_ROLE_ID;

        insert new List<Crt_Supervisory_Org__c>{board , existingRole, notExistingRole};

    }
    
    
    @isTest
    private static void testWhenRoleExist(){
        UserRole role = new UserRole();
        role.Name = EXISTING_ROLESUPERVISORY_ROLE_ID;
        role.DeveloperName = Crt_User_UserRoleManagementService.transformSupervisoryOrgsIdsInUserRoleDeveloperName(EXISTING_ROLESUPERVISORY_ROLE_ID);
        insert role;
        
        User mario = Crt_Test_Factory_User.generateSysAdminUser('mariosbros@nintendo.france');
        mario.Crt_Supervisory_Org_ID__c = EXISTING_ROLESUPERVISORY_ROLE_ID;

        insert mario;

        mario = [SELECT Id, UserRoleId FROM User WHERE Id = :mario.Id];

        Assert.areEqual(role.Id, mario.UserRoleId, 'The role just created should have been assigned to the user');

    }

    @isTest
    private static void testWhenRoleDoesntExist(){
        
        User luigi = Crt_Test_Factory_User.generateSysAdminUser('luigi@nintendo.france');
        luigi.Crt_Supervisory_Org_ID__c = NON_EXISTING_ROLE_SUPERVISORY_ROLE_ID;

        insert luigi;

        luigi = [SELECT Id, UserRole.DeveloperName FROM User WHERE Id = :luigi.Id];

        String expectedRoleDeveloperName = Crt_User_UserRoleManagementService.transformSupervisoryOrgsIdsInUserRoleDeveloperName(NON_EXISTING_ROLE_SUPERVISORY_ROLE_ID);
        Assert.areEqual(expectedRoleDeveloperName, luigi.UserRole.DeveloperName, 'The role just created should have been assigned to the user');

    }


    @isTest
    private static void testWhenRoleSetToNull(){
        
        User luigi = Crt_Test_Factory_User.generateSysAdminUser('luigi@nintendo.france');
        luigi.Crt_Supervisory_Org_ID__c = NON_EXISTING_ROLE_SUPERVISORY_ROLE_ID;

        insert luigi;

        luigi.Crt_Supervisory_Org_ID__c = null;
        update luigi;

        luigi = [SELECT Id, UserRoleId FROM User WHERE Id = :luigi.Id];

        Assert.isNull(luigi.UserRoleId, 'Role should have been removed');

    }


    @isTest
    private static void testWhenDoesntMatchSupervisoryOrg(){
        
        User luigi = Crt_Test_Factory_User.generateSysAdminUser('luigi@nintendo.france');
        luigi.Crt_Supervisory_Org_ID__c = 'random stuff';

        insert luigi;

        luigi = [SELECT Id, UserRoleId FROM User WHERE Id = :luigi.Id];

        Assert.isNull(luigi.UserRoleId, 'Role should be null');

    }


    @isTest
    private static void testOnRoleUpdate(){
        
        User luigi = Crt_Test_Factory_User.generateSysAdminUser('luigi@nintendo.france');
        luigi.Crt_Supervisory_Org_ID__c = NON_EXISTING_ROLE_SUPERVISORY_ROLE_ID;

        insert luigi;
        // Verify role
        luigi = [SELECT Id, UserRole.DeveloperName FROM User WHERE Id = :luigi.Id];

        String expectedRoleDeveloperName = Crt_User_UserRoleManagementService.transformSupervisoryOrgsIdsInUserRoleDeveloperName(NON_EXISTING_ROLE_SUPERVISORY_ROLE_ID);
        Assert.areEqual(expectedRoleDeveloperName, luigi.UserRole.DeveloperName, 'Role developerName should match');

        luigi.Crt_Supervisory_Org_ID__c = EXISTING_ROLESUPERVISORY_ROLE_ID;
        update luigi;

        luigi = [SELECT Id, UserRole.DeveloperName FROM User WHERE Id = :luigi.Id];

        // verify after update
        expectedRoleDeveloperName = Crt_User_UserRoleManagementService.transformSupervisoryOrgsIdsInUserRoleDeveloperName(EXISTING_ROLESUPERVISORY_ROLE_ID);
        Assert.areEqual(expectedRoleDeveloperName, luigi.UserRole.DeveloperName, 'Role developerName should match');

    }
}