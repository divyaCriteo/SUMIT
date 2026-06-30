/**
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
* Class Name      : Crt_ContractRenewalReminderBatch
* Author          : Jyotishna Choudhury
* Created Date    : Mar 19, 2026
* Last Modified By: Jyotishna Choudhury
* Last Modified On: Mar 19, 2026
* Description     : This class sends email to contract for Natural Termination 
*  
* Change History  :
*  Date          │   Author            │   Change
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*  Mar 19, 2026  │ Jyotishna Choudhury │ Initial version
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*/
global class Crt_ContractRenewalReminderBatch extends Crt_Common_Job_Abstract implements Database.Batchable<SObject>, Database.Stateful {
    
    private Boolean hasErrors = false;
    Map<String, String> mapOfRegionToGroup;
    
    public Crt_ContractRenewalReminderBatch() {
        mapOfRegionToGroup = new Map<String, String>();
        
        for (Crt_UserGroupByRegion__mdt m : [
            SELECT Crt_User_Region__c, Crt_User_Group__c
            FROM Crt_UserGroupByRegion__mdt
        ]) {
            mapOfRegionToGroup.put(m.Crt_User_Region__c, m.Crt_User_Group__c);
        }
    }
    
    private static final String SOBJ_CONTRACT = 'Contract';
    private static final String CONTRACT_CYIELD_RECORD_TYPE = 'CRT_RT_Contract_Operational_CYield';
    private static final String CYIELD_RENEWAL_REMINDER_TEMPLATE = 'CYield_Renewal_Reminder_Template';
    private static final OrgWideEmailAddress OWEA_NO_REPLY = [
        SELECT Id, Address
        FROM OrgWideEmailAddress
        WHERE Address = 'no_reply@criteo.com'
        LIMIT 1
    ];
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        startTaskRun(bc.getJobId());
        Crt_Helper_LogManager.info('Starting batch to send contract renewal reminders', getApexScheduledClassName(), getCurrentTaskRunID());
        
        Date today = Date.today();
        Date next7Months = today.addMonths(7);
        
        return Database.getQueryLocator([
            SELECT Id, Name, AccountId, OwnerId, EndDate,
            Crt_Renewal_Reminder_Sent__c ,
            Owner.FirstName, Owner.Crt_STO_Level2_Desc__c
            FROM Contract
            WHERE RecordType.DeveloperName = 'CRT_RT_Contract_Operational_CYield'
            AND Crt_Termination_Process__c = 'Natural expiration'
            AND EndDate != NULL
            AND EndDate >= :today
            AND EndDate <= :next7Months
            AND Crt_Renewal_Reminder_Sent__c = FALSE
        ]);
    }
    
    global void execute(Database.BatchableContext bc, List<Contract> scope) {

        try{
            Set<Id> setOfAccountIds = new Set<Id>();
            Set<String> setOfRegions = new Set<String>();
            system.debug('scope '+scope);
            
            for (Contract c : scope) {
                setOfAccountIds.add(c.AccountId);
                String normalizedRegion = c.Owner.Crt_STO_Level2_Desc__c == null ? 'OTHER' : c.Owner.Crt_STO_Level2_Desc__c;
                setOfRegions.add(normalizedRegion);
            }
            
            List<Crt_Account_Team_Membership__c> listOfAccountTeamMembers = [SELECT Crt_Account__c, Crt_User__c, Crt_Team_Role__c, Crt_User__r.ManagerId
                                                                            FROM Crt_Account_Team_Membership__c
                                                                            WHERE Crt_Account__c IN :setOfAccountIds
                                                                            AND Crt_IsActive__c = true
                                                                            AND Crt_User__r.isActive = true
                                                                            AND Crt_Team_Role__c IN ('Sales','Account Strategist')
                                                                            ];
            
            Map<Id, Set<Id>> accountToUsers = new Map<Id, Set<Id>>();
            
            for (Crt_Account_Team_Membership__c accTeamMember : listOfAccountTeamMembers) {
                if (!accountToUsers.containsKey(accTeamMember.Crt_Account__c)) {
                    accountToUsers.put(accTeamMember.Crt_Account__c, new Set<Id>());
                }
                
                accountToUsers.get(accTeamMember.Crt_Account__c).add(accTeamMember.Crt_User__c);
                
                if (accTeamMember.Crt_User__r.ManagerId != null) {
                    accountToUsers.get(accTeamMember.Crt_Account__c).add(accTeamMember.Crt_User__r.ManagerId);
                }
            }
            
            Set<String> setOfPublicGroupName = new Set<String>();
            
            for (String region : setOfRegions) {
                String groupName = getPublicGroupName(region);
                if(groupName != NULL){
                    setOfPublicGroupName.add(groupName);
                }
            }
            
            Map<String, Id> mapOfPublicGroupToId = new Map<String, Id>();
            
            for (Group g : [
                SELECT Id, Name
                FROM Group
                WHERE Name IN :setOfPublicGroupName
            ]) {
                mapOfPublicGroupToId.put(g.Name, g.Id);
            }
            
            Map<String, Id> regionToGroupId = new Map<String, Id>();
            Set<Id> groupIds = new Set<Id>();
            
            for (String region : setOfRegions) {
                String devName = getPublicGroupName(region);
                
                if (devName != null && mapOfPublicGroupToId.containsKey(devName)) {
                    
                    Id groupId = mapOfPublicGroupToId.get(devName);
                    regionToGroupId.put(region, groupId);
                    groupIds.add(groupId);
                }
            }
            
            Map<Id, Set<Id>> groupIdToUsers = new Map<Id, Set<Id>>();
            if (!groupIds.isEmpty()) {
                for (GroupMember gm : [SELECT GroupId, UserOrGroupId FROM GroupMember WHERE GroupId IN :groupIds]) {
                    if (!groupIdToUsers.containsKey(gm.GroupId)) {
                        groupIdToUsers.put(gm.GroupId, new Set<Id>());
                    }
                    groupIdToUsers.get(gm.GroupId).add(gm.UserOrGroupId);
                }
            }
            
            Map<String, Set<Id>> regionToGroupUsers = new Map<String, Set<Id>>();
            
            for (String region : regionToGroupId.keySet()) {
                
                Id groupId = regionToGroupId.get(region);
                
                if (groupIdToUsers.containsKey(groupId)) {
                    regionToGroupUsers.put(region, groupIdToUsers.get(groupId));
                }
            }
            
            Set<Id> allUserIds = new Set<Id>();
            
            for (Set<Id> ids : accountToUsers.values()) {
                allUserIds.addAll(ids);
            }
            
            for (Set<Id> ids : regionToGroupUsers.values()) {
                allUserIds.addAll(ids);
            }
            
            Map<Id, User> userMap = new Map<Id, User>([
                SELECT Id, Email
                FROM User
                WHERE Id IN :allUserIds AND IsActive = true
            ]);
            
            EmailTemplate emailTemplateObj = [SELECT Id, DeveloperName, Subject, HtmlValue FROM EmailTemplate WHERE DeveloperName =: CYIELD_RENEWAL_REMINDER_TEMPLATE LIMIT 1];
            
            List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
            List<Contract> contractsToUpdate = new List<Contract>();
            
            for (Contract objContract : scope) {
                
                String emailBody = emailTemplateObj.HtmlValue;
                String emailSubject = emailTemplateObj.Subject;
                
                String link = Url.getOrgDomainUrl().toExternalForm() + '/' + objContract.Id;
                
                emailBody = emailBody.replace('{!Contract.OwnerFirstName}', objContract.Owner.FirstName != null ? objContract.Owner.FirstName : '');
                emailBody = emailBody.replace('{!Contract.Name}', objContract.Name != null ? objContract.Name : '');
                emailBody = emailBody.replace('{!Contract.Link}', link);
                emailBody = emailBody.replace('{!Contract.EndDate}', objContract.EndDate != null ? objContract.EndDate.format() : '');
                
                Set<String> emailSet = new Set<String>();
                
                if (accountToUsers.containsKey(objContract.AccountId)) {
                    for (Id uid : accountToUsers.get(objContract.AccountId)) {
                        if (userMap.containsKey(uid)) {
                            emailSet.add(userMap.get(uid).Email);
                        }
                    }
                }
                
                String normalizedRegion = objContract.Owner.Crt_STO_Level2_Desc__c == null ? 'OTHER' : objContract.Owner.Crt_STO_Level2_Desc__c;
                
                // Deal desk users
                if (regionToGroupUsers.containsKey(normalizedRegion)) {
                    for (Id uid : regionToGroupUsers.get(normalizedRegion)) {
                        if (userMap.containsKey(uid)) {
                            emailSet.add(userMap.get(uid).Email);
                        }
                    }
                }
                
                if (!emailSet.isEmpty()) {
                    
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    
                    mail.setToAddresses(new List<String>(emailSet));
                    mail.setSubject(emailSubject);
                    mail.setHtmlBody(emailBody);
                    mail.setWhatId(objContract.Id);
                    mail.setSaveAsActivity(false);
                    mail.setOrgWideEmailAddressId(OWEA_NO_REPLY.Id);
                    
                    emails.add(mail);
                    
                    objContract.Crt_Renewal_Reminder_Sent__c = true;
                    contractsToUpdate.add(objContract);
                }
            }
            
            if (!emails.isEmpty()) {
                Messaging.sendEmail(emails);
            }
            
            if (!contractsToUpdate.isEmpty()) {
                update contractsToUpdate;
            }
        }catch(Exception e){
            Crt_Helper_LogManager.pushError(e, getApexScheduledClassName(), getCurrentTaskRunID());
            hasErrors = true;
        }finally{
            Crt_Helper_LogManager.flush();
        }
        
        
    }
    
    global void finish(Database.BatchableContext bc) {
        Crt_Common_Job_Status.Status finalStatus = hasErrors ? Crt_Common_Job_Status.Status.Error : Crt_Common_Job_Status.Status.Finished;
        Crt_Helper_LogManager.info('Finished batch to send contract renewal reminders with status: ' + finalStatus, getApexScheduledClassName(), getCurrentTaskRunID());
        endTaskRun(finalStatus);
    }
    
    private String getPublicGroupName(String contractRegion) {
        
        if (contractRegion == null) {
            return mapOfRegionToGroup.get('OTHER');
        }
        
        String regionLower = contractRegion.toLowerCase();
        
        for (String metaRegion : mapOfRegionToGroup.keySet()) {
            
            if (metaRegion != 'OTHER' &&
                regionLower.contains(metaRegion.toLowerCase())) {
                    
                    return mapOfRegionToGroup.get(metaRegion);
                }
        }
        return mapOfRegionToGroup.get('OTHER');        
    }

    public override String getApexScheduledClassName() {
        return Crt_ContractRenewalReminderScheduler.COMPONENT_NAME;
    }
}