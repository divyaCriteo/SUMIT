/**
 * @description       : Handler Class for Contact Trigger
 * @author            : Sumith(Salesforce)
 * @group             : 
 * Test Class         : Crt_AccountTeamMember_HandlerTest
 * @last modified on  : 10/03/2025
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   25-03-2025   Dinesh Kumar Voonna(Salesforce)   SF1-766
 * 2.0   16-03-2026   Mallesh G(LTM)   SF1-23781
**/
public without sharing class Crt_AccountTeamMember_Handler extends Crt_Trigger_Handler {
    
    //Check if User needs to bypass Integration or not.
    Boolean isBypassIntegration = Crt_Util_AccountTeammember.getUserInfo(UserInfo.getUserId()).Crt_Bypass_Integration__c;

    public override void afterInsert(Crt_TriggerContext context) {
        if(!isBypassIntegration){
            Crt_AccountTeamMember_Service.updateAccountFields(null, (List<AccountTeamMember>) context.newList); //SF1-766
            Crt_AccountTeamMember_Service.publishUserPortfolioCreatePlatformEvent(null, (List<AccountTeamMember>) context.newList);
            Crt_AccountTeamMember_Service.accountTeamOwnerTransfer(null, (List<AccountTeamMember>) context.newList);
        }   
    }
    
    public override void afterDelete(Crt_TriggerContext context) {
        if(!isBypassIntegration){
            Crt_AccountTeamMember_Service.deleteAccountFields((List<AccountTeamMember>) context.oldList); //SF1-766
            Crt_AccountTeamMember_Service.publishUserPortfolioDeletePlatformEvent((List<AccountTeamMember>) context.oldList);
        }
    }
  
}