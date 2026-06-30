/**
 * @description       : Trigger handler service for EmailMessage Object
 * @author            : Sunny Singh (Salesforce)
 * @last modified on  : 28-08-2025
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   28-08-2025   Sunny Singh (Salesforce)   		SF1-24131
**/

public class Crt_EmailMessage_Service {
    
    public static void addWarningMessage(List<EmailMessage> emailMessages) {
        String warningMessage = Label.Crt_ThreadID_Warning_Message;
        Id queueId; for (Group q : [SELECT Id FROM Group WHERE Type = 'Queue' AND Name = 'Retail Media Planning Case Queue' LIMIT 1]) queueId = q.Id;
        Set<Id> caseIds = new Set<Id>(); for (EmailMessage e : emailMessages) if (!e.Incoming && e.ParentId != null) caseIds.add(e.ParentId);
        Set<Id> queueCaseIds = queueId == null ? new Set<Id>() : new Map<Id, Case>([SELECT Id FROM Case WHERE Id IN :caseIds AND OwnerId = :queueId]).keySet();

        for (EmailMessage em : emailMessages) {
            try {
                if(em.Incoming) continue; //skip threadId addition on inbound emails
                if (queueCaseIds.contains(em.ParentId) && !String.valueOf(em.CcAddress).containsIgnoreCase('retailmediaplanners@criteo.com')) em.CcAddress = String.isBlank(em.CcAddress) ? 'retailmediaplanners@criteo.com' : em.CcAddress + '; retailmediaplanners@criteo.com';
                
                String threadId = System.EmailMessages.getFormattedThreadingToken(em.ParentId);
            
                if(em.HtmlBody != null && String.isNotBlank(threadId)) { //Add warning message with threadId if threadId is present
                    if (em.HtmlBody.contains(threadId)) {
                        if(em.HtmlBody.contains(warningMessage)){
                            em.HtmlBody = em.HtmlBody.replace(warningMessage, '');
                        }
                        String htmlWarningMessage = '<p><b>' + warningMessage + '</b> ' + threadId+ '</p>';
                        system.debug('htmlWarningMessage %%%% '+htmlWarningMessage);
                        em.HtmlBody = em.HtmlBody.replace(threadId, htmlWarningMessage);
                        system.debug('em.HtmlBody %%%% '+em.HtmlBody);
                    } else if(!em.HtmlBody.contains(warningMessage) && !em.HtmlBody.contains(threadId)){ //Add just warning message if threadId is missing, threadId will be auto-added by Salesforce
                        String htmlWarningMessage = '<br /><b>' + warningMessage + '</b>';
                        Integer bodyIndex = em.HtmlBody.indexOf('</body>');
                        if (bodyIndex != -1) {
                            em.HtmlBody = em.HtmlBody.substring(0, bodyIndex) + htmlWarningMessage + em.HtmlBody.substring(bodyIndex);
                        } else {
                            em.HtmlBody += htmlWarningMessage;
                        }
                    }
                }
                
                if(em.TextBody != null && String.isNotBlank(threadId)) {
                    if (em.TextBody.contains(threadId)) {
                        if(em.TextBody.contains(warningMessage)){
                            em.TextBody = em.TextBody.replace(warningMessage, '');
                        }
                        String textWarningMessage = '\n' + warningMessage +' '+ threadId + '\n';
                        em.TextBody = em.TextBody.replace(threadId, textWarningMessage);
                    } else if (!em.TextBody.contains(warningMessage) && !em.TextBody.contains(threadId)) {
                        String textWarningMessage = '\n' + warningMessage + '\n';
                        em.TextBody += textWarningMessage;
                    }
                }
            } catch(Exception e) {
                Crt_Helper_LogManager.pushError(e , 'Crt_EmailMessage_Service', null);
            }
        }
    }
}