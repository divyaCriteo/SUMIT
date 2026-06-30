/**
* @description       : 
* @author            : ChangeMeIn@UserSettingsUnder.SFDoc
* @group             : 
* @last modified on  : 08-27-2024
* @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@isTest
public with sharing class Crt_Test_Factory_User {
    public static final String PROFILE_NAME_SYS_ADMIN = 'System Administrator';
    
    
    public static User generateUser(String userName, Id profileId){
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'test@example.com',
            Username = userName,
            Alias = 'testuser',
            TimeZoneSidKey = 'GMT',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = profileId,
            Crt_Supervisory_Org__c = 'SUP ORG',
            Crt_Supervisory_Org_ID__c = 'SUP ORG ID',
            Crt_Bypass_Automations__c = false,
            Crt_Bypass_Validation_Rules__c = false
        );
        return testUser;
    }
    
    public static User generateUser(String userName, String profileName){
        Id profileId = [SELECT Id, Name FROM Profile WHERE Name = :profileName].Id;
        return generateUser(userName , profileId);
    }
    
    public static Profile sysAdminProfile(){
        return [SELECT Id, Name FROM Profile WHERE Name = :PROFILE_NAME_SYS_ADMIN];
    }
    
    public static User generateSysAdminUser(String username){
        Profile sysadminProfile = sysadminProfile();
        return generateUser(username , sysadminProfile.Id);
    }
    
    public static void assignSystemAdminPermissionSetGroup(Id userId) {
        
        try {
            
            List<PermissionSetLicense> psls = [
                SELECT Id, DeveloperName
                FROM PermissionSetLicense
                WHERE DeveloperName IN (
                    'MediaCloudBasePsl',
                    'OmniStudioDesigner',
                    'CRMUserPsl',
                    'vlocity_cmt_MediaCloudPsl'
                )
            ];
            
            for (PermissionSetLicense psl : psls) {
                
                try {
                    
                    PermissionSetLicenseAssign psla =
                        new PermissionSetLicenseAssign();
                    
                    psla.AssigneeId = userId;
                    psla.PermissionSetLicenseId = psl.Id;
                    
                    insert psla;
                    
                } catch (DmlException e) {
                    
                    System.debug(
                        'Skipping PSL [' +
                        psl.DeveloperName +
                        ']: ' +
                        e.getMessage()
                    );
                }
            }
            
            List<PermissionSetGroup> psgs = [
                SELECT Id
                FROM PermissionSetGroup
                WHERE DeveloperName = 'CRT_PSG_System_Administrator'
                LIMIT 1
            ];
            
            if (psgs.isEmpty()) {
                System.debug('PSG not found.');
                return;
            }
            
            try {
                
                PermissionSetAssignment psa =
                    new PermissionSetAssignment();
                
                psa.AssigneeId = userId;
                psa.PermissionSetGroupId = psgs[0].Id;
                
                insert psa;
                
            } catch (DmlException e) {
                
                System.debug(
                    'Skipping PSG assignment: ' +
                    e.getMessage()
                );
            }
            
        } catch (Exception e) {
            
            System.debug(
                'Permission initialization failed: ' +
                e.getMessage()
            );
        }
    }
    /*SF1-30374 Fix the assignment of the PSET licence */
    public static User generateSysAdminUserWithPermissionSetGroup(String jobFunctionGroup, String jobFunction){
        String username =  UUID.randomUUID() + '_testuser@apex.unit.testing';
        User sysAdminUser = generateSysAdminUser(username);
        sysAdminUser.Crt_Job_Function_Group__c = jobFunctionGroup;
        sysAdminUser.Crt_Job_Function__c = jobFunction;
        insert sysAdminUser;
        assignSystemAdminPermissionSetGroup(sysAdminUser.Id);
        return sysAdminUser;
    }
    
}