public class Crt_User_Handler extends Crt_Trigger_Handler {
    

    public override void beforeInsert(Crt_TriggerContext context) {
        List<User> newList = (List<User>) context.newList;

        Crt_User_UserRoleManagementService.manageExistingRolesAssignment(newList);
    }

    public override void afterInsert(Crt_TriggerContext context) {
        List<User> newList = (List<User>) context.newList;

        Crt_User_UserRoleManagementService.manageNonExistingRolesAssignment(newList);
    }
	
    public override void beforeUpdate(Crt_TriggerContext context) {
        Map<Id,User> oldMap = (Map<Id,User>) context.oldMap;
        List<User> newList = (List<User>) context.newList;
        Crt_User_UserRoleManagementService.manageExistingRolesAssignment(oldMap , newList);
    }

	
    public override void afterUpdate(Crt_TriggerContext context) {
        Map<Id,User> oldMap = (Map<Id,User>) context.oldMap;
        List<User> newList = (List<User>) context.newList;

        Crt_User_UserRoleManagementService.manageNonExistingRolesAssignment(oldMap , newList);
    }
}