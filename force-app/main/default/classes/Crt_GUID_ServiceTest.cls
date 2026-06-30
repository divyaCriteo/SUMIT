/**
 * @description       : Test Class for GUID Generation
 * @author            : Pelika Gupta
 * @group             : 
 * @last modified on  : 12-09-2024
 * @last modified by  : Pelika Gupta
**/
@isTest
public class Crt_GUID_ServiceTest {

    private static final String KEEP_GUID_USERNAME = 'keepGuidUser@sysadmincriteo.user';
    private static final String BYPASS_GUID_USERNAME = 'bypassguid@sysadmincriteo.user';
    private static final String BYPASS_AUTOMATION_USERNAME = 'bypassautomation@sysadmincriteo.user';
    private static final String NO_BYPASS_USERNAME = 'pasdebypass@sysadmincriteo.user';

    @TestSetup
    static void makeData(){
        
        // GUID bypass
        User bypassGuid = Crt_Test_Factory_User.generateSysAdminUser(BYPASS_GUID_USERNAME);
        bypassGuid.Crt_Bypass_GUID_logic__c = true;

        // Automation bypass
        User bypassAutomation = Crt_Test_Factory_User.generateSysAdminUser(BYPASS_AUTOMATION_USERNAME);
        bypassAutomation.Crt_Bypass_Automations__c = true;

        // No bypass
        User noByPass = Crt_Test_Factory_User.generateSysAdminUser(NO_BYPASS_USERNAME);

        // Keep
        User keepGuid = Crt_Test_Factory_User.generateSysAdminUser(KEEP_GUID_USERNAME);
        keepGuid.Crt_Keep_Existing_GUID__c = true;
        
        insert new List<User>{bypassGuid , bypassAutomation, noByPass, keepGuid};
    }

    @isTest
    static void insertCampaignWithoutByPass() {
	
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME];
        System.runAs(noByPass) {
            Campaign campaign = new Campaign(Name = 'Camp-1');
            insert campaign;
    
            campaign = [SELECT Id , Crt_SF1_GUID__c FROM Campaign WHERE Id = :campaign.Id];
    
            Assert.isNotNull(campaign.Crt_SF1_GUID__c, 'GUID should not be null');
            Assert.isTrue(isValidGUID(campaign.Crt_SF1_GUID__c), 'The format of the GUID is invalid ' + campaign.Crt_SF1_GUID__c);
        }
    }

    @isTest
    static void updateCampaignWithoutByPass(){
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME];
        System.runAs(noByPass) {
            String tryToUpdateWithThisValue = 'Should not work';
	
        Campaign campaign = new Campaign(Name = 'Camp-1');
            insert campaign;
        
            campaign = [SELECT Id , Crt_SF1_GUID__c FROM Campaign WHERE Id = :campaign.Id];
            String createdGUID = campaign.Crt_SF1_GUID__c;
            Assert.isNotNull(createdGUID, 'GUID should not be null');

            // Now let's try to update
            campaign.Crt_SF1_GUID__c = tryToUpdateWithThisValue;
        update campaign;
        
            campaign = [SELECT Id , Crt_SF1_GUID__c FROM Campaign WHERE Id = :campaign.Id];

            Assert.areNotEqual(tryToUpdateWithThisValue, campaign.Crt_SF1_GUID__c, 'The value should not have been taken into account');
            Assert.areEqual(createdGUID, campaign.Crt_SF1_GUID__c, 'The value initialy created should have been enforced');
        }
    }

    

    @isTest
    static void insertCampaignWithByPass() {
        
        User bypassUser = [SELECT Id FROM User WHERE Username = :BYPASS_GUID_USERNAME];
        System.runAs(bypassUser) {
            Campaign campaign = new Campaign(Name = 'Camp-1');
            insert campaign;
            campaign = [SELECT Id , Crt_SF1_GUID__c FROM Campaign WHERE Id = :campaign.Id];
            Assert.isNull(campaign.Crt_SF1_GUID__c, 'GUID should be null');
        }
    }

    @isTest
    static void updateCampaignWithByPass(){
        User bypassUser = [SELECT Id FROM User WHERE Username = :BYPASS_GUID_USERNAME];
        System.runAs(bypassUser) {
            Campaign campaign = new Campaign(Name = 'Camp-1');
            insert campaign;
            String updatedValueOfGUID = 'Should be updated';
            campaign.Crt_SF1_GUID__c = updatedValueOfGUID;
            update campaign;

            // verify it has been updated
            campaign = [SELECT Id , Crt_SF1_GUID__c FROM Campaign WHERE Id = :campaign.Id];
            Assert.areEqual(updatedValueOfGUID, campaign.Crt_SF1_GUID__c, 'The value of GUID should have been updated to the value since there is a bypass on the user');
        }
    }

    @isTest
    static void bypassAutomationDontByPassGUID(){
        User bypassUser = [SELECT Id FROM User WHERE Username = :BYPASS_AUTOMATION_USERNAME];
        System.runAs(bypassUser) {
            Campaign campaign = new Campaign(Name = 'Camp-1');
            insert campaign;
            campaign = [SELECT Id , Crt_SF1_GUID__c FROM Campaign WHERE Id = :campaign.Id];
            String createdGUID = campaign.Crt_SF1_GUID__c;
            Assert.isNotNull(createdGUID, 'GUID should not be null since the bypass is on automation, not on GUID');
        }
    }


    @isTest
    static void insertCampaignWithKeepingGUID() {
        
        // variable to initialize fake campaigns
        String guidToBeKep = 'a super GUID to be kept';
        String campaignWithGUIDName = 'campaignWithGUIDName';
        String campaignWithOutGUIDName = 'campaignWithOutGUIDName';
        
        User keepGuid = [SELECT Id FROM User WHERE Username = :KEEP_GUID_USERNAME];
        System.runAs(keepGuid) {
            Campaign campaignWithGUID = new Campaign(Name = campaignWithGUIDName, Crt_SF1_GUID__c = guidToBeKep);
            Campaign campaignWithOutGUID = new Campaign(Name = campaignWithOutGUIDName);

            insert new List<Campaign>{campaignWithGUID , campaignWithOutGUID};

            // verify. We expect with GUID to have kept the GUID, without GUID to have generated a GUID in the good format
            campaignWithGUID = [SELECT Id , Crt_SF1_GUID__c FROM Campaign WHERE Id = :campaignWithGUID.Id];
            campaignWithOutGUID = [SELECT Id , Crt_SF1_GUID__c FROM Campaign WHERE Id = :campaignWithOutGUID.Id];

            // verify it's not null
            Assert.isNotNull(campaignWithGUID.Crt_SF1_GUID__c, 'GUID should not be null');
            Assert.isNotNull(campaignWithOutGUID.Crt_SF1_GUID__c, 'GUID should not be null');

            // Verify the good value
            Assert.isTrue(isValidGUID(campaignWithOutGUID.Crt_SF1_GUID__c), 'The format of the GUID is invalid ' + campaignWithOutGUID.Crt_SF1_GUID__c);
            Assert.areEqual(guidToBeKep, campaignWithGUID.Crt_SF1_GUID__c, 'The process should have let the initial GUID');
        }
    }

    private static Boolean isValidGUID(String guid) {

        String regex = '^[a-fA-F0-9]{8}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{12}$';

        Pattern pattern = Pattern.compile(regex);
        Matcher matcher = pattern.matcher(guid);

        return matcher.matches();
    }
}