/**
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
* Class Name      : Crt_MonthlyExpiringContractReminderBatch
* Author          : Ayushman Mishra
* Jira Ticket     : SF1-27383
* Created Date    : Mar 25, 2026
* Last Modified By: Ayushman Mishra
* Last Modified On: Mar 25, 2026
* Description     : Optimized batch class to send consolidated renewal reminder emails.
*                   Each contract owner receives ONE email with ALL their expiring contracts.
*                   Each manager receives ONE email with ALL contracts of their subordinates.
*  
* Change History  :
*  Date          │   Author            │   Change
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
*  Mar 25, 2026  │ Ayushman Mishra   │ Optimized with consolidated email grouping
* ――――――――――――――――――――――――――――――――――――――――――――――――――――――― ―― ―― ―― ―― ―― ―― ―― ―― ――
*/
global class Crt_MonthlyExpiringContractReminderBatch extends Crt_Common_Job_Abstract implements Database.Batchable<SObject> , Database.Stateful{
    private Boolean ERRORS = false;
    
    Map<String, String> mapOfRegionToGroup;
    
    public Crt_MonthlyExpiringContractReminderBatch() {
        mapOfRegionToGroup = new Map<String, String>();
        
        for (Crt_UserGroupByRegion__mdt m : [
            SELECT Crt_User_Region__c, Crt_User_Group__c
            FROM Crt_UserGroupByRegion__mdt
        ]) {
            mapOfRegionToGroup.put(m.Crt_User_Region__c, m.Crt_User_Group__c);
        }
    }
    
    private static final String CYIELD_RENEWAL_REMINDER_TEMPLATE = 'CYIELD_Monthly_Recap_Expiring_Contracts_Template';
    private static final OrgWideEmailAddress OWEA_NO_REPLY = [
        SELECT Id, Address
        FROM OrgWideEmailAddress
        WHERE Address = 'no_reply@criteo.com'
        LIMIT 1
    ];
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        // Track status
        startTaskRun(bc.getJobId());

        Date today = Date.today();
        Date next7Months = today.addMonths(7);
        
        return Database.getQueryLocator([
            SELECT Id, Name, AccountId, OwnerId, EndDate,ContractNumber,
            Crt_Renewal_Reminder_Sent__c,
            Owner.FirstName, Owner.Email, Owner.Crt_STO_Level2_Desc__c, Owner.ManagerId,
            vlocity_cmt__ActiveContractVersionId__c,vlocity_cmt__ActiveContractVersionId__r.Name,Crt_Termination_Process__c,vlocity_cmt__QuoteId__r.Crt_Termination_Clause__c,
            CreatedById,CreatedBy.Name,Crt_Renewal_Contract__c,Crt_Renewal_Contract__r.Status,Crt_Renewal_Contract__r.ContractNumber
            FROM Contract
            WHERE RecordType.DeveloperName = 'CRT_RT_Contract_Operational_CYield'
            AND EndDate != NULL
            AND EndDate > :today
            AND EndDate <= :next7Months
            ORDER By EndDate ASC
        ]);
    }
    
    global void execute(Database.BatchableContext bc, List<Contract> scope) {
        
        Set<Id> setOfAccountIds = new Set<Id>();
        Set<String> setOfRegions = new Set<String>();
        Set<Id> setOfOwnerIds = new Set<Id>();
        Set<Id> setOfManagerIds = new Set<Id>();
        
        // Removed debug logs for production compliance
        
        // Collect IDs for subsequent queries
        for (Contract c : scope) {
            setOfAccountIds.add(c.AccountId);
            setOfOwnerIds.add(c.OwnerId);
            
            if (c.Owner.ManagerId != null) {
                setOfManagerIds.add(c.Owner.ManagerId);
            }
        }
        
        // Get account team members
        List<Crt_Account_Team_Membership__c> listOfAccountTeamMembers = [
            SELECT Crt_Account__c, Crt_User__c, Crt_Team_Role__c, Crt_User__r.ManagerId
            FROM Crt_Account_Team_Membership__c
            WHERE Crt_Account__c IN :setOfAccountIds
            AND Crt_IsActive__c = true
            AND Crt_User__r.isActive = true
            AND Crt_Team_Role__c IN ('Sales','Account Strategist')
        ];
        
        // Map accounts to their team members
        Map<Id, Set<Id>> accountToUsers = new Map<Id, Set<Id>>();
        Map<Id,Id> userManagerMap = New Map<Id,Id>();
        for (Crt_Account_Team_Membership__c accTeam : listOfAccountTeamMembers) {
            if (!accountToUsers.containsKey(accTeam.Crt_User__c)) {
                userManagerMap.put(accTeam.Crt_User__c,accTeam.Crt_User__r.ManagerId);
            }
            
        }
        
        for (Crt_Account_Team_Membership__c accTeamMember : listOfAccountTeamMembers) {
            if (!accountToUsers.containsKey(accTeamMember.Crt_Account__c)) {
                accountToUsers.put(accTeamMember.Crt_Account__c, new Set<Id>());
            }
            
            accountToUsers.get(accTeamMember.Crt_Account__c).add(accTeamMember.Crt_User__c);
            setOfManagerIds.add(accTeamMember.Crt_User__r.ManagerId);
        }
        
        // Get all user emails
        Set<Id> allUserIds = new Set<Id>();
        
        for (Set<Id> ids : accountToUsers.values()) {
            allUserIds.addAll(ids);
        }
        allUserIds.addAll(setOfManagerIds);
        
        
        Map<Id, User> userMap = new Map<Id, User>([
            SELECT Id, Email, FirstName
            FROM User
            WHERE Id IN :allUserIds AND IsActive = true
            WITH SECURITY_ENFORCED
        ]);
        
        List<EmailTemplate> templateList = [
            SELECT Id, DeveloperName, Subject, HtmlValue 
            FROM EmailTemplate 
            WHERE DeveloperName =:CYIELD_RENEWAL_REMINDER_TEMPLATE 
            LIMIT 1
        ];
        if (templateList.isEmpty()) {
            return;
        }
        EmailTemplate emailTemplateObj = templateList[0];
        
        // ===================================================================
        // NEW LOGIC: Group contracts by Owner to send consolidated emails
        // ===================================================================
        
        Map<Id, List<Contract>> ownerToContracts = new Map<Id, List<Contract>>();
        Map<Id, Set<Contract>> managerToSubordinateContracts = new Map<Id, Set<Contract>>();
        
        // Group contracts by owner
        for (Contract c : scope) {
            if (!ownerToContracts.containsKey(c.OwnerId)) {
                ownerToContracts.put(c.OwnerId, new List<Contract>());
            }
            ownerToContracts.get(c.OwnerId).add(c);
            
            // Also group by manager for manager emails
            if (c.Owner.ManagerId != null) {
                if (!managerToSubordinateContracts.containsKey(c.Owner.ManagerId)) {
                    managerToSubordinateContracts.put(c.Owner.ManagerId, new Set<Contract>());
                }
                managerToSubordinateContracts.get(c.Owner.ManagerId).add(c);
            }
        }
        
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        
         // ===================================================================
        // Send consolidated emails to Team Members (Sales/Account Strategists)
        // Group contracts by team members from accountToUsers map and email once per user
        // ===================================================================

        if (!accountToUsers.isEmpty()) {
            // Build a map: TeamMember(UserId) -> List<Contract>
            Map<Id, Set<Contract>> teamUserToContracts = new Map<Id, Set<Contract>>();
            for (Contract c : scope) {
                Set<Id> teamMembers = accountToUsers.get(c.AccountId);
                if (teamMembers == null || teamMembers.isEmpty()) continue;
                for (Id userId : teamMembers) {
                    if (!teamUserToContracts.containsKey(userId)) {
                        teamUserToContracts.put(userId, new Set<Contract>());
                    }
                    teamUserToContracts.get(userId).add(c);
                    if (!managerToSubordinateContracts.containsKey(userManagerMap.get(userId))) {
                    managerToSubordinateContracts.put(userManagerMap.get(userId), new Set<Contract>());
                  }
                    managerToSubordinateContracts.get(userManagerMap.get(userId)).add(c);
                }
            }

            // Create one email per team member
            String baseUrlTeam = Url.getOrgDomainUrl().toExternalForm();
            for (Id userId : teamUserToContracts.keySet()) {
                User tm = userMap.get(userId);
                Set<Contract> tmContracts = teamUserToContracts.get(userId);
                if (tm == null || tm.Email == null || tmContracts.isEmpty()) continue;

                // Build email body from template and inject a table with caption (table name)
                String tmEmailBody = emailTemplateObj.HtmlValue;
                String tmEmailSubject = 'Monthly Recap – CYield Contracts Expiring in the Next 7 Months';

                String tmTable = '<table border="1" cellpadding="6" cellspacing="0" style="border-collapse: collapse; width:100%;">'
                    + '<caption style="font-weight:bold; text-align:left; padding:6px 0;">Expiring Contracts</caption>'
                    + '<thead style="background:#f3f3f3;"><tr>'
                    + '<th align="left">Contract ID</th>'
                    + '<th align="left">Contract Version Name</th>'
                    + '<th align="left">Effective End Date</th>'
                    + '<th align="left">Termination Process</th>'
                    + '<th align="left">Termination Clause</th>'
                    + '<th align="left">Created By</th>'
                    + '<th align="left">Renewal Contract</th>'
                    + '<th align="left">Renewal Contract Status</th>'
                    + '</tr></thead><tbody>';

                for (Contract c : tmContracts) {
                    String contractLink = baseUrlTeam + '/' + c.Id;
                    String contractIdCell = '<a href="' + contractLink + '">' + String.valueOf(c.ContractNumber) + '</a>';

                    String verCell = '';
                    if (c.vlocity_cmt__ActiveContractVersionId__c != null) {
                        String verLink = baseUrlTeam + '/' + String.valueOf(c.vlocity_cmt__ActiveContractVersionId__c);
                        verCell = '<a href="' + verLink + '">' + String.valueOf(c.vlocity_cmt__ActiveContractVersionId__r.Name) + '</a>';
                    }

                    String effEnd = c.EndDate != null ? c.EndDate.format() : '';
                    String termProc = (c.get('Crt_Termination_Process__c') != null) ? String.valueOf(c.get('Crt_Termination_Process__c')) : '';
                    String termClause = (c.vlocity_cmt__QuoteId__r != null) ? String.valueOf(c.vlocity_cmt__QuoteId__r.Crt_Termination_Clause__c) : null;
                    String createdByName = (c.CreatedById != null) ? c.CreatedBy.Name : '';
                    

                    String renewalCell = '';
                    String renewalStatus = '';
                    if (c.Crt_Renewal_Contract__c != null) {
                        String rLink = baseUrlTeam + '/' + String.valueOf(c.Crt_Renewal_Contract__c);
                        renewalCell = '<a href="' + rLink + '">' + String.valueOf(c.Crt_Renewal_Contract__r.ContractNumber) + '</a>';
                        renewalStatus = String.valueOf(c.getSObject('Crt_Renewal_Contract__r') != null ? c.getSObject('Crt_Renewal_Contract__r').get('Status') : '');
                    }

                    tmTable += '<tr>'
                        + '<td>' + contractIdCell + '</td>'
                        + '<td>' + verCell + '</td>'
                        + '<td>' + effEnd + '</td>'
                        + '<td>' + termProc + '</td>'
                        + '<td>' + termClause + '</td>'
                        + '<td>' + createdByName + '</td>'
                        + '<td>' + renewalCell + '</td>'
                        + '<td>' + renewalStatus + '</td>'
                        + '</tr>';
                }
                tmTable += '</tbody></table>';
                tmEmailBody = tmEmailBody.replace('{!table}', tmTable);

                Messaging.SingleEmailMessage tmMail = new Messaging.SingleEmailMessage();
                tmMail.setToAddresses(new List<String>{tm.Email});
                tmMail.setSubject(tmEmailSubject);
                tmMail.setHtmlBody(tmEmailBody);
                tmMail.setSaveAsActivity(false);
                tmMail.setOrgWideEmailAddressId(OWEA_NO_REPLY.Id);

                emails.add(tmMail);
            }
        }
        
        // ===================================================================
        // Send consolidated emails to managers with subordinate contracts
        // ===================================================================
        
        for (Id managerId : managerToSubordinateContracts.keySet()) {
            Set<Contract> subordinateContracts = managerToSubordinateContracts.get(managerId);
            User manager = userMap.get(managerId);
            
            if (manager?.Email == null || subordinateContracts.isEmpty()) {
                continue;
            }
            
            // Build manager email body with table of subordinate contracts
            String managerEmailBody = emailTemplateObj.HtmlValue;
            String managerEmailSubject = 'Monthly Recap – CYield Contracts Expiring in the Next 7 Months';
            
            String baseUrlMgr = Url.getOrgDomainUrl().toExternalForm();
            String mgrTable = '<table border="1" cellpadding="6" cellspacing="0" style="border-collapse: collapse; width:100%;">'
                + '<caption style="font-weight:bold; text-align:left; padding:6px 0;">Your Team\'s Expiring Contracts</caption>'
                + '<thead style="background:#f3f3f3;"><tr>'
                + '<th align="left">Contract ID</th>'
                + '<th align="left">Contract Version Name</th>'
                + '<th align="left">Effective End Date</th>'
                + '<th align="left">Termination Process</th>'
                + '<th align="left">Termination Clause</th>'
                + '<th align="left">Created By</th>'
                + '<th align="left">Renewal Contract </th>'
                + '<th align="left">Renewal Contract Status</th>'
                + '</tr></thead><tbody>';
            for (Contract c : subordinateContracts) {
                String contractLink = baseUrlMgr + '/' + c.Id;
                String contractIdCell = '<a href="' + contractLink + '">' + String.valueOf(c.ContractNumber) + '</a>';
                
                String verCell = '';
                if (c.vlocity_cmt__ActiveContractVersionId__c != null) {
                    String verLink = baseUrlMgr + '/' + String.valueOf(c.vlocity_cmt__ActiveContractVersionId__c);
                    verCell = '<a href="' + verLink + '">' + String.valueOf(c.vlocity_cmt__ActiveContractVersionId__r.Name) + '</a>';
                }
                
                String effEnd = c.EndDate != null ? c.EndDate.format() : '';
                String termProc = (c.get('Crt_Termination_Process__c') != null) ? String.valueOf(c.get('Crt_Termination_Process__c')) : '';
                String termClause = (c.vlocity_cmt__QuoteId__r != null) ? String.valueOf(c.vlocity_cmt__QuoteId__r.Crt_Termination_Clause__c) : null;
                String createdByName = (c.CreatedById != null) ? c.CreatedBy.Name : '';
                
                String renewalCell = '';
                String renewalStatus = '';
                if (c.Crt_Renewal_Contract__c != null) {
                    String rLink = baseUrlMgr + '/' + String.valueOf(c.Crt_Renewal_Contract__c);
                    renewalCell = '<a href="' + rLink + '">' + String.valueOf(c.Crt_Renewal_Contract__r.ContractNumber) + '</a>';
                    renewalStatus = String.valueOf(c.getSObject('Crt_Renewal_Contract__r') != null ? c.getSObject('Crt_Renewal_Contract__r').get('Status') : '');
                }
                
                mgrTable += '<tr>'
                    + '<td>' + contractIdCell + '</td>'
                    + '<td>' + verCell + '</td>'
                    + '<td>' + effEnd + '</td>'
                    + '<td>' + termProc + '</td>'
                    + '<td>' + termClause + '</td>'
                    + '<td>' + createdByName + '</td>'
                    + '<td>' + renewalCell + '</td>'
                    + '<td>' + renewalStatus + '</td>'
                    + '</tr>';
            }
            mgrTable += '</tbody></table>';
            managerEmailBody = managerEmailBody.replace('{!table}', mgrTable);
            
            Messaging.SingleEmailMessage managerMail = new Messaging.SingleEmailMessage();
            
            managerMail.setToAddresses(new List<String>{manager.Email});
            managerMail.setSubject(managerEmailSubject);
            managerMail.setHtmlBody(managerEmailBody);
            managerMail.setSaveAsActivity(false);
            managerMail.setOrgWideEmailAddressId(OWEA_NO_REPLY.Id);
            
            emails.add(managerMail);
        }
       
        // ===================================================================
        // Deal Desk OTHER: Single consolidated email to all members with ALL expiring contracts
        // Adds Owner Region column (Owner.Crt_STO_Level2_Desc__c)
        // ===================================================================

        try {
            Group ddGroup = [
                SELECT Id
                FROM Group
                WHERE DeveloperName = 'Crt_DealDesk_OTHER'
                LIMIT 1
            ];

            // Collect direct user members
            Set<Id> ddUserIds = new Set<Id>();
            for (GroupMember gm : [
                SELECT UserOrGroupId
                FROM GroupMember
                WHERE GroupId = :ddGroup.Id
            ]) {
                ddUserIds.add(gm.UserOrGroupId);
            }

            // Filter to active Users and get emails
            Map<Id, User> dealDeskUsers = new Map<Id, User>([
                SELECT Id, Email
                FROM User
                WHERE Id IN :ddUserIds AND IsActive = true
                WITH SECURITY_ENFORCED
            ]);

            // Build recipient list (deduped, non-null)
            Set<String> ddEmails = new Set<String>();
            for (User u : dealDeskUsers.values()) {
                if (u.Email != null) ddEmails.add(u.Email);
            }

            if (!ddEmails.isEmpty() && !scope.isEmpty()) {
                String baseUrlDD = Url.getOrgDomainUrl().toExternalForm();

                // Build a single table over ALL contracts in current scope
                String ddTable = '<table border="1" cellpadding="6" cellspacing="0" style="border-collapse: collapse; width:100%;">'
                    + '<caption style="font-weight:bold; text-align:left; padding:6px 0;">Expiring CYield Contracts</caption>'
                    + '<thead style="background:#f3f3f3;"><tr>'
                    + '<th align="left">Contract ID</th>'
                    + '<th align="left">Contract Version Name</th>'
                    + '<th align="left">Effective End Date</th>'
                    + '<th align="left">Termination Process</th>'
                    + '<th align="left">Termination Clause</th>'
                    + '<th align="left">Created By</th>'
                    + '<th align="left">Renewal Contract</th>'
                    + '<th align="left">Renewal Contract Status</th>'
                    + '<th align="left">Owner Region</th>'
                    + '</tr></thead><tbody>';

                for (Contract c : scope) {
                    String contractLink = baseUrlDD + '/' + c.Id;
                    String contractIdCell = '<a href="' + contractLink + '">' + String.valueOf(c.ContractNumber) + '</a>';

                    String verCell = '';
                    if (c.vlocity_cmt__ActiveContractVersionId__c != null) {
                        String verLink = baseUrlDD + '/' + String.valueOf(c.vlocity_cmt__ActiveContractVersionId__c);
                        verCell = '<a href="' + verLink + '">' + String.valueOf(c.vlocity_cmt__ActiveContractVersionId__r.Name) + '</a>';
                    }

                    String effEnd = c.EndDate != null ? c.EndDate.format() : '';
                    String termProc = (c.get('Crt_Termination_Process__c') != null) ? String.valueOf(c.get('Crt_Termination_Process__c')) : '';
                    String termClause = (c.vlocity_cmt__QuoteId__r != null) ? String.valueOf(c.vlocity_cmt__QuoteId__r.Crt_Termination_Clause__c) : null;
                    String createdByName = (c.CreatedById != null) ? c.CreatedBy.Name : '';

                    String renewalCell = '';
                    String renewalStatus = '';
                    if (c.Crt_Renewal_Contract__c != null) {
                        String rLink = baseUrlDD + '/' + String.valueOf(c.Crt_Renewal_Contract__c);
                        renewalCell = '<a href="' + rLink + '">' + String.valueOf(c.Crt_Renewal_Contract__r.ContractNumber) + '</a>';
                        renewalStatus = String.valueOf(c.getSObject('Crt_Renewal_Contract__r') != null ? c.getSObject('Crt_Renewal_Contract__r').get('Status') : '');
                    }

                    String ownerRegion = (c.Owner != null) ? (c.Owner.Crt_STO_Level2_Desc__c != null) ? String.valueOf(c.Owner.Crt_STO_Level2_Desc__c) : '' : '';

                    ddTable += '<tr>'
                        + '<td>' + contractIdCell + '</td>'
                        + '<td>' + verCell + '</td>'
                        + '<td>' + effEnd + '</td>'
                        + '<td>' + termProc + '</td>'
                        + '<td>' + termClause + '</td>'
                        + '<td>' + createdByName + '</td>'
                        + '<td>' + renewalCell + '</td>'
                        + '<td>' + renewalStatus + '</td>'
                        + '<td>' + ownerRegion + '</td>'
                        + '</tr>';
                }
                ddTable += '</tbody></table>';

                String ddBody = emailTemplateObj.HtmlValue.replace('{!table}', ddTable);
                String ddSubject = 'Monthly Recap – CYield Contracts Expiring in the Next 7 Months';

                Messaging.SingleEmailMessage ddMail = new Messaging.SingleEmailMessage();
                ddMail.setToAddresses(new List<String>(ddEmails)); 
                ddMail.setSubject(ddSubject);
                ddMail.setHtmlBody(ddBody);
                ddMail.setSaveAsActivity(true);
                ddMail.setOrgWideEmailAddressId(OWEA_NO_REPLY.Id);

                emails.add(ddMail);    
            }
        } catch (Exception ex) {
           Crt_Helper_LogManager.pushError('Error Computing email' + ex.getMessage(), getApexScheduledClassName(), getCurrentTaskRunID());
           ERRORS = true;
        }

        // Send all emails
        if (!emails.isEmpty()) {
            try{
                Messaging.sendEmail(emails);
            }catch(Exception ex){
                Crt_Helper_LogManager.pushError('Error Sending email' + ex.getMessage(), getApexScheduledClassName(), getCurrentTaskRunID());
                ERRORS = true;

            }finally{
                Crt_Helper_LogManager.flush();
            }
        }

    }
    
    global void finish(Database.BatchableContext bc) {
       Crt_Common_Job_Status.Status finalStatus = ERRORS ? Crt_Common_Job_Status.Status.Error : Crt_Common_Job_Status.Status.Finished;
       Crt_Helper_LogManager.pushInfo('Finished processing monthly expiring contract reminders with status: ' + finalStatus, getApexScheduledClassName(), getCurrentTaskRunID());
       Crt_Helper_LogManager.flush();
       endTaskRun(finalStatus);
    }

    public override String getApexScheduledClassName() {
        return Crt_MonthlyExpiringContractScheduler.COMPONENT_NAME;
    }
    
}