public inherited sharing class Crt_Supervisory_Org_Service {

    public static final List<String> LIST_OF_SUPERVISORY_ORGS_FIELDS_TO_MONITOR = new List<String>{
        Schema.Crt_Supervisory_Org__c.Crt_Supervisory_Org_Name__c.getDescribe().getName(),
        Schema.Crt_Supervisory_Org__c.Crt_Superior_Supervisory_Org_ID__c.getDescribe().getName()
    };
    
    private static final String CLASS_NAME = 'Crt_Supervisory_Org_Service';

    public static final String USER_ROLE_DEVELOPER_NAME_PREFIX = 'SUPERV_ORG_ID_';
    private static Set<String> ALL_ROLES_DEVELOPER_NAMES;

    private static  String BOARD_SUPERVISORY_ORG_TECH_ID;

    private static final Integer USER_ROLE_NAME_MAX_LENGHT = UserRole.Name.getDescribe().getLength();

    public static void onSupervisoryOrgUpdateFrom_Scheduled_Apex(Map<Id, Crt_Supervisory_Org__c> supervisoryOrgUpdated , Crt_Common_Job_Status.Crt_Common_Job_Status_Reporter jobUpdater){
        updateExistingRolesAccordingToSupervisoryOrgUpdate(supervisoryOrgUpdated , jobUpdater);
    }

    public static void onSupervisoryOrgUpdateFrom_TriggerHandler(Map<Id, Crt_Supervisory_Org__c> oldSupervisoryOrgs ,Map<Id, Crt_Supervisory_Org__c> supervisoryOrgUpdated){
        String logMessage = generateLogInfoMessage(oldSupervisoryOrgs, supervisoryOrgUpdated.values());
        if(System.isQueueable()){
            logMessage = 'The logic is not executed in trigger handler during scheduled job. For info, updated Supervisory Orgs (not necessarely matching User Roles): ' + logMessage;
            Crt_Helper_LogManager.pushInfo(logMessage, CLASS_NAME, null);
            return;
        }
        
        Crt_Helper_LogManager.pushInfo(logMessage, CLASS_NAME, null);
        updateExistingRolesAccordingToSupervisoryOrgUpdate(supervisoryOrgUpdated, null);
    }
    
    private static void updateExistingRolesAccordingToSupervisoryOrgUpdate(Map<Id, Crt_Supervisory_Org__c> supervisoryOrgUpdated, Crt_Common_Job_Status.Crt_Common_Job_Status_Reporter jobUpdater){

        // Now, filter to get ONLY supervisory org matching with existing roles
        List<Crt_Supervisory_Org__c> superVOrgsToUpdateRoles = [
            SELECT
                Id,
                Crt_Tech_Role_Developer_Name__c,
                Crt_Tech_Parent_Role_Developer_Name__c,
                Crt_Supervisory_Org_Name__c
            FROM
                Crt_Supervisory_Org__c
            WHERE
                Id IN :supervisoryOrgUpdated.keySet()
                AND
                Crt_Tech_Role_Developer_Name__c IN :allRoleDeveloperNames()
        ];
        // Log
        Set<String> rolesMatchingSupervisoryOrgs =  Crt_Helper_FieldUtils.extractStringsFromListOfSObjects(superVOrgsToUpdateRoles, 'Crt_Tech_Role_Developer_Name__c');
        String logMessage = 'Identified ' + superVOrgsToUpdateRoles.size() + ' superv. org matching roles: ' + String.join(rolesMatchingSupervisoryOrgs, ',');
        Crt_Helper_LogManager.pushInfo(logMessage, CLASS_NAME, null);
        
        // Update
        ExistingRoleUpdaterBasedOnSupervOrg roleUpdate = new ExistingRoleUpdaterBasedOnSupervOrg(superVOrgsToUpdateRoles, jobUpdater);
        try{
            System.enqueueJob(roleUpdate);
        }
        catch(Exception e){
            Crt_Helper_LogManager.pushError(e, CLASS_NAME , null);
            if(jobUpdater != null){
                jobUpdater.endTaskRun(Crt_Common_Job_Status.Status.Error);
            }
        }
        
    }

    private static UserRole generateUserRoleFromSupervisoryOrg(Crt_Supervisory_Org__c supervisoryOrg, Id parentRoleId){
        UserRole userRoleToReturn = new UserRole();
        userRoleToReturn.DeveloperName = supervisoryOrg.Crt_Tech_Role_Developer_Name__c;
        userRoleToReturn.Name = supervisoryOrg.Crt_Supervisory_Org_Name__c.abbreviate(USER_ROLE_NAME_MAX_LENGHT);
        userRoleToReturn.ParentRoleId = parentRoleId;
        return userRoleToReturn;
    }

    public static Map<String , UserRole> createUserRoleFromSupervisoryOrg(List<Crt_Supervisory_Org__c> supervisoryOrgToCreateRoleFrom){
        return createUserRoleFromSupervisoryOrg(supervisoryOrgToCreateRoleFrom , null);
    }

    public static Map<String , UserRole> createUserRoleFromSupervisoryOrg(List<Crt_Supervisory_Org__c> supervisoryOrgToCreateRoleFrom, Crt_Common_Job_Status.Crt_Common_Job_Status_Reporter jobUpdater){
        try{
            Map<String , UserRole> toReturn = createUserRole(supervisoryOrgToCreateRoleFrom);
            return toReturn;
        }
        catch(Exception e){
            String error = 'An error occured during creation of the supervisory orgs: [' + supervisoryOrgToCreateRoleFrom + ']';
            error += 'Technical error: ' + e.getMessage();
            Crt_Helper_LogManager.pushError(error, CLASS_NAME, null);
            if(jobUpdater != null){
                jobUpdater.endTaskRun(Crt_Common_Job_Status.Status.Error);
            }
            return new Map<String , UserRole>();
        }
    }
    

    /**
     * 
     * Creates the roles corresponding to the list of supevisory orgs given in parameter
     * 
     */
    public static Map<String , UserRole> createUserRole(List<Crt_Supervisory_Org__c> supervisoryOrgToCreateRoleFrom){
        Map<String , UserRole> userRolesCreatedDuringRecursion = new Map<String , UserRole>();
        
        Set<String> parentRoles = Crt_Helper_FieldUtils.extractStringsFromListOfSObjects(supervisoryOrgToCreateRoleFrom, 'Crt_Tech_Parent_Role_Developer_Name__c');
        
        Map<String, SObject> existingParentRoles = Crt_Helper_FieldUtils.mapListOfSOBjectToExternalIdField([
            SELECT
                Id,
                DeveloperName
            FROM
                UserRole
            WHERE
                DeveloperName IN :parentRoles
        ], 'DeveloperName');

        List<Crt_Supervisory_Org__c> supervisoryOrgsOfNonExistingParentRoles = [
            SELECT
                Id,
                Crt_Tech_Role_Developer_Name__c,
                Crt_Tech_Parent_Role_Developer_Name__c,
                Crt_Superior_Supervisory_Org_ID__c,
                Crt_Supervisory_Org_Name__c
            FROM
                Crt_Supervisory_Org__c
            WHERE
                 Crt_Tech_Role_Developer_Name__c IN :parentRoles
                 AND
                 Crt_Tech_Role_Developer_Name__c NOT IN :existingParentRoles.keySet()
        ];
        Map<String, SObject> allParentRoles = new Map<String, SObject>();
        allParentRoles.putAll(existingParentRoles);

        if(!Crt_Helper_CommonUtils.isEmptyList(supervisoryOrgsOfNonExistingParentRoles)){
            Map<String , UserRole> createdRolesToAddToMap = createUserRole(supervisoryOrgsOfNonExistingParentRoles);
            allParentRoles.putAll(createdRolesToAddToMap);
            userRolesCreatedDuringRecursion.putAll(createdRolesToAddToMap);
        }

        Map<String , UserRole> rolesToCreate = new Map<String , UserRole>();
        // now create the roles
        for(Crt_Supervisory_Org__c loopSupervisoryOrg : supervisoryOrgToCreateRoleFrom){
            Boolean roleIsTheBoardRole = loopSupervisoryOrg.Crt_Tech_Role_Developer_Name__c == getBoardSupervisoryOrgTechIdentifier();
            Boolean roleHasAlreadyBeenCreatedInrecusivity = userRolesCreatedDuringRecursion.containsKey(loopSupervisoryOrg.Crt_Tech_Role_Developer_Name__c);
            Boolean previouslyExistingRole = allRoleDeveloperNames().contains(loopSupervisoryOrg.Crt_Tech_Role_Developer_Name__c);

            // Skip role creation if it's the board or already created in parent creation or already existing
            Boolean skipRoleCreation = roleIsTheBoardRole || roleHasAlreadyBeenCreatedInrecusivity ||previouslyExistingRole;
            if(skipRoleCreation){
                continue;
            }
            UserRole loopUserRoleToCreate;
            // If the parent supervisory org is the board, then assign null as a parent
            if(loopSupervisoryOrg.Crt_Tech_Parent_Role_Developer_Name__c == getBoardSupervisoryOrgTechIdentifier()){
                loopUserRoleToCreate = generateUserRoleFromSupervisoryOrg(loopSupervisoryOrg , null);
            }
            else{
                // else, find parent role and assign it's ID to the role
                UserRole parentRole = (UserRole) allParentRoles.get(loopSupervisoryOrg.Crt_Tech_Parent_Role_Developer_Name__c);
                loopUserRoleToCreate = generateUserRoleFromSupervisoryOrg(loopSupervisoryOrg , parentRole.Id);
            }
            rolesToCreate.put(loopUserRoleToCreate.DeveloperName , loopUserRoleToCreate);
        }
        insert rolesToCreate.values();
        userRolesCreatedDuringRecursion.putAll(rolesToCreate);
        return userRolesCreatedDuringRecursion;
    }

    private static String generateLogInfoMessage(Map<Id, Crt_Supervisory_Org__c> oldSupervisoryOrgs , List<Crt_Supervisory_Org__c> supervisoryOrgUpdated){
        String message = 'All updates of superv. orgs:\n';
        String changesInfo;
        for(Crt_Supervisory_Org__c newOrg : supervisoryOrgUpdated){
            Boolean relevantFieldValueChanged = Crt_Helper_FieldUtils.fieldValueChanged(oldSupervisoryOrgs, newOrg, LIST_OF_SUPERVISORY_ORGS_FIELDS_TO_MONITOR);
            if(! relevantFieldValueChanged){
                continue;
            }
            Crt_Supervisory_Org__c oldOrg = oldSupervisoryOrgs.get(newOrg.Id);
            changesInfo = 'OrgId[' + newOrg.Crt_Tech_Role_Developer_Name__c + ']';
            changesInfo += 'OldName:[' + oldOrg.Crt_Supervisory_Org_Name__c + ']=>NewName:[' + newOrg.Crt_Supervisory_Org_Name__c + '] ';
            changesInfo += 'OldParent:[' + oldOrg.Crt_Tech_Parent_Role_Developer_Name__c +']=>NewParent:[' + newOrg.Crt_Tech_Parent_Role_Developer_Name__c + ']';
            changesInfo +='\n';
        }
        message += changesInfo;
        return message;
    }

    private class ExistingRoleUpdaterBasedOnSupervOrg implements Queueable{
        private List<Crt_Supervisory_Org__c> superVOrgsToUpdateRoles;
        private Crt_Common_Job_Status.Crt_Common_Job_Status_Reporter jobUpdater;
        
        public ExistingRoleUpdaterBasedOnSupervOrg(List<Crt_Supervisory_Org__c> superVOrgsToUpdateRoles , Crt_Common_Job_Status.Crt_Common_Job_Status_Reporter jobUpdater){
            this.superVOrgsToUpdateRoles = superVOrgsToUpdateRoles;   
            this.jobUpdater = jobUpdater;
        }

        public void execute(QueueableContext context) {
            try{
                launchRolesUpdates();
                if(jobUpdater != null){
                    jobUpdater.endTaskRun(Crt_Common_Job_Status.Status.Finished);
                }
                
            }catch(Exception e){
                Crt_Helper_LogManager.pushError(e, CLASS_NAME, null);
                if(jobUpdater != null){
                    jobUpdater.endTaskRun(Crt_Common_Job_Status.Status.Error);
                }
            }
            finally{
                Crt_Helper_LogManager.flush();
            }
        }

        private void launchRolesUpdates() {
            Set<String> parentRoleDeveloperNames = Crt_Helper_FieldUtils.extractStringsFromListOfSObjects(superVOrgsToUpdateRoles , 'Crt_Tech_Parent_Role_Developer_Name__c');
            Set<String> roleDeveloperNames = Crt_Helper_FieldUtils.extractStringsFromListOfSObjects(superVOrgsToUpdateRoles , 'Crt_Tech_Role_Developer_Name__c');
            
            // Create missing parent roles recursively
            List<Crt_Supervisory_Org__c> parentRolesSupervisoryOrgsToBeCreated = [
                SELECT
                    Id,
                    Crt_Tech_Role_Developer_Name__c,
                    Crt_Tech_Parent_Role_Developer_Name__c,
                    Crt_Supervisory_Org_Name__c,
                    Crt_Superior_Supervisory_Org_ID__c
                FROM
                    Crt_Supervisory_Org__c
                WHERE
                     Crt_Tech_Role_Developer_Name__c IN :parentRoleDeveloperNames
                     AND
                     Crt_Tech_Role_Developer_Name__c NOT IN :allRoleDeveloperNames()
            ];
            if(!Crt_Helper_CommonUtils.isEmptyList(parentRolesSupervisoryOrgsToBeCreated)){
                createUserRoleFromSupervisoryOrg(parentRolesSupervisoryOrgsToBeCreated , jobUpdater);
            }

            Map<String , SObject> rolesToBeUpdatedOrUsedAsParentRole =  Crt_Helper_FieldUtils.mapListOfSOBjectToExternalIdField([
                SELECT
                    Id,
                    DeveloperName
                FROM
                    UserRole
                WHERE
                    DeveloperName IN :roleDeveloperNames
                    OR
                    DeveloperName IN :parentRoleDeveloperNames
            ], 'DeveloperName');

            List<UserRole> rolesToBeUpdated = new List<UserRole>();
            for(Crt_Supervisory_Org__c loopSupervisoryOrgToUpdateCorrespondingRole : superVOrgsToUpdateRoles){
                UserRole correspondingRoleToBeUpdated = (UserRole) rolesToBeUpdatedOrUsedAsParentRole.get(loopSupervisoryOrgToUpdateCorrespondingRole.Crt_Tech_Role_Developer_Name__c);
                UserRole correspondingParentRole = (UserRole) rolesToBeUpdatedOrUsedAsParentRole.get(loopSupervisoryOrgToUpdateCorrespondingRole.Crt_Tech_Parent_Role_Developer_Name__c);
                
                correspondingRoleToBeUpdated.Name = loopSupervisoryOrgToUpdateCorrespondingRole.Crt_Supervisory_Org_Name__c;
                correspondingRoleToBeUpdated.ParentRoleId = correspondingParentRole?.Id;

                rolesToBeUpdated.add(correspondingRoleToBeUpdated);
            }
            Crt_Helper_LogManager.pushInfo('Roles to be updated : ' + rolesToBeUpdated , CLASS_NAME, null);
            update rolesToBeUpdated;
        }
    }

    private static Set<String> allRoleDeveloperNames(){
        if(ALL_ROLES_DEVELOPER_NAMES == null){
            ALL_ROLES_DEVELOPER_NAMES = Crt_Helper_FieldUtils.extractStringsFromListOfSObjects([SELECT DeveloperName FROM UserRole],'DeveloperName');
        }
        return ALL_ROLES_DEVELOPER_NAMES;
        
    }

    private static String getBoardSupervisoryOrgTechIdentifier(){
        if(String.isBlank(BOARD_SUPERVISORY_ORG_TECH_ID)){
            try{
                BOARD_SUPERVISORY_ORG_TECH_ID = [SELECT Crt_Tech_Role_Developer_Name__c FROM Crt_Supervisory_Org__c WHERE Crt_Superior_Supervisory_Org_ID__c = null].Crt_Tech_Role_Developer_Name__c;
            }
            catch(Exception e){
                BOARD_SUPERVISORY_ORG_TECH_ID = null;
            }
        }
        return BOARD_SUPERVISORY_ORG_TECH_ID;
    }
}