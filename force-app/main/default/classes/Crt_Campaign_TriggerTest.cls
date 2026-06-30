/**
 * @description       : Test Class for Campaign Trigger 
 * @author            : Vasantha Shanmukha(Salesforce)
 * @group             : 
 * @last modified on  : 29-11-2024
 * @last modified by  : Vasantha Shanmukha(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   29-11-2024   Vasantha Shanmukha(Salesforce)   Initial Version
**/

@isTest
public class Crt_Campaign_TriggerTest {
    
    @isTest
    static void campaignInsertTest() {
        
        Id campaignRecTypeId = SObjectType.Campaign.getRecordTypeInfosByDeveloperName().get('MobilePhoneCampaign').getRecordTypeId();
        Campaign  campaignRec = new Campaign (RecordTypeId = campaignRecTypeId,
                                          Name = 'testCampaign');
        Insert campaignRec;
        System.Assert.areEqual('testCampaign',campaignRec.Name,'Test Campaign is Created');
        
    }

}