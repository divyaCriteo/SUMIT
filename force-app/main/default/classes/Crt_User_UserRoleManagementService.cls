public inherited sharing class Crt_User_UserRoleManagementService {


    private static final String USER_SUPERVISORY_ORG_ID_FIELD_NAME = User.Crt_Supervisory_Org_ID__c.getDescribe().getSObjectField().getDescribe().getName();
    private static final String USER_ROLE_DEVELOPERNAME_FIELD_NAME = UserRole.DeveloperName.getDescribe().getSObjectField().getDescribe().getName();

    
    public static void manageNonExistingRolesAssignment(Map<Id , User> oldUpdatedUsersMap , List<User> newUpdatedUsersList){
        List<User> usersNeedingToUpdateRole = filterUsersNeedingUpdateOfRole(oldUpdatedUsersMap , newUpdatedUsersList);
        manageNonExistingRolesAssignment(usersNeedingToUpdateRole);
    }

    public static void manageNonExistingRolesAssignment(List<User> triggeringUser){
        Set<String> supervisoryOrgIds = Crt_Helper_FieldUtils.extractStringsFromListOfSObjects(triggeringUser, USER_SUPERVISORY_ORG_ID_FIELD_NAME);
        Set<String> roleDeveloperNames = transformSupervisoryOrgsIdsInUserRoleDeveloperName(supervisoryOrgIds);
        Map<String , SObject> mapOfDeveloperNameAndExistingUserRoles = Crt_Helper_FieldUtils.mapListOfSOBjectToExternalIdField(
                [
                    SELECT
                        Id,
                        DeveloperName
                    FROM
                        UserRole
                    WHERE
                        DeveloperName IN :roleDeveloperNames
                ]
        , USER_ROLE_DEVELOPERNAME_FIELD_NAME);
        

        // We manage only the User Roles not existing
        List<User> usersToCreateRoleFor = new List<User>();

        // Let's save the role developerName to retrieve the supervisory orgs
        Set<String> roleDeveloperNamesOfNonExistingRoles = new Set<String>();
        for(User loopUser: triggeringUser){
            String userRoleDeveloperName = transformSupervisoryOrgsIdsInUserRoleDeveloperName(loopUser.Crt_Supervisory_Org_ID__c);
            if(! mapOfDeveloperNameAndExistingUserRoles.containsKey(userRoleDeveloperName)){
                usersToCreateRoleFor.add(loopUser);
                roleDeveloperNamesOfNonExistingRoles.add(userRoleDeveloperName);
            }
        }
        
        List<Crt_Supervisory_Org__c> supervisoryOrgForRoleCreation = [
            SELECT
                Id,
                Crt_Tech_Role_Developer_Name__c,
                Crt_Tech_Parent_Role_Developer_Name__c,
                Crt_Superior_Supervisory_Org_ID__c,
                Crt_Supervisory_Org_Name__c
            FROM
                Crt_Supervisory_Org__c
            WHERE
                 Crt_Tech_Role_Developer_Name__c IN :roleDeveloperNamesOfNonExistingRoles
        ];

        // Now create the roles
        Map<String , UserRole> createdRoles = Crt_Supervisory_Org_Service.createUserRoleFromSupervisoryOrg(supervisoryOrgForRoleCreation, null);

        // Assign roles and update user record
        List<User> userToUpdate = new List<User>();
        for(User loopUserToUpdate : usersToCreateRoleFor){
            String userRoleDeveloperName = transformSupervisoryOrgsIdsInUserRoleDeveloperName(loopUserToUpdate.Crt_Supervisory_Org_ID__c);
            UserRole roleToAssign = createdRoles.get(userRoleDeveloperName);
            userToUpdate.add(new User(Id = loopUserToUpdate.Id, UserRoleId = roleToAssign?.Id));
        }
        update userToUpdate;
    }
    
    
    public static void manageExistingRolesAssignment(Map<Id , User> oldUpdatedUsersMap , List<User> newUpdatedUsersList){
        List<User> usersNeedingToUpdateRole = filterUsersNeedingUpdateOfRole(oldUpdatedUsersMap , newUpdatedUsersList);
        manageExistingRolesAssignment(usersNeedingToUpdateRole);
    }



    public static void manageExistingRolesAssignment(List<User> triggeringUsers){
        Set<String> supervisoryOrgIds = Crt_Helper_FieldUtils.extractStringsFromListOfSObjects(triggeringUsers, USER_SUPERVISORY_ORG_ID_FIELD_NAME);
        Set<String> roleDeveloperNames = transformSupervisoryOrgsIdsInUserRoleDeveloperName(supervisoryOrgIds);
        Map<String , SObject> mapOfDeveloperNameAndExistingUserRoles = Crt_Helper_FieldUtils.mapListOfSOBjectToExternalIdField(
                [
                    SELECT
                        Id,
                        DeveloperName
                    FROM
                        UserRole
                    WHERE
                        DeveloperName IN :roleDeveloperNames
                ]
        , USER_ROLE_DEVELOPERNAME_FIELD_NAME);
        
        // If no user role, no need to go further
        if(mapOfDeveloperNameAndExistingUserRoles.isEmpty()){
            return;
        }
        
        
        for(User loopUser : triggeringUsers){
            Boolean supervisoryOrgIdValueIsSet = String.isNotBlank(loopUser.Crt_Supervisory_Org_ID__c);
            if(! supervisoryOrgIdValueIsSet){
                continue;
            }
            String correspondingRoleDeveloperName = transformSupervisoryOrgsIdsInUserRoleDeveloperName(loopUser.Crt_Supervisory_Org_ID__c);
            UserRole role = (UserRole) mapOfDeveloperNameAndExistingUserRoles.get(correspondingRoleDeveloperName);

            if(role != null){
                loopUser.UserRoleId = role.Id;
            }
        }
    }


    private static Set<String> transformSupervisoryOrgsIdsInUserRoleDeveloperName(Set<String> aSetOfSupervisoryOrgsIds){
        Set<String> aSetofRoleDeveloperNameesToRetun = new Set<String>();
        for(String loopSupervisoryOrgId : aSetOfSupervisoryOrgsIds){
            String transformedString = transformSupervisoryOrgsIdsInUserRoleDeveloperName(loopSupervisoryOrgId);
            aSetofRoleDeveloperNameesToRetun.add(transformedString);
        }
        return aSetofRoleDeveloperNameesToRetun;
    }

    public static String transformSupervisoryOrgsIdsInUserRoleDeveloperName(String supervisoryOrgId){
        String transformedString = Crt_Supervisory_Org_Service.USER_ROLE_DEVELOPER_NAME_PREFIX + supervisoryOrgId;
        return transformedString;
    }


    private static List<User> filterUsersNeedingUpdateOfRole(Map<Id , User> oldUpdatedUsersMap,List<User> newUpdatedUsersList){
        List<User> usersNeedingToUpdateRole = new List<User>();
        for(User loopUser : newUpdatedUsersList){
            Boolean supervisoryOrgIdValueChanged = Crt_Helper_FieldUtils.fieldValueChanged(oldUpdatedUsersMap, loopUser, USER_SUPERVISORY_ORG_ID_FIELD_NAME);
            if(supervisoryOrgIdValueChanged){
                usersNeedingToUpdateRole.add(loopUser);
            }
        }
        return usersNeedingToUpdateRole;
    }
}