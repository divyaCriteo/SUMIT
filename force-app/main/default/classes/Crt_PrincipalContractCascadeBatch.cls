/**
* @File Name : Crt_PrincipalContractCascadeBatch.cls
* @Description : Batch to process Principal Contracts and cascade logic to child contracts.Fetch the Principal Contracts which have ApplicationStatus = 'To be Applied' and ApplicationDate = Today and its child operational contracts and its child CVs. 
                 Clone the CVs and its related Terms and Contract Contact Relationships  
* @Author : Subhashish [LTIM]
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | February 10, 2026 |  Subhashish [LTIM]  | SF1-25690
* 1.1 | February 18, 2026 |  Kalyani [LTIM]  | SF1-24709
*/
public with sharing class Crt_PrincipalContractCascadeBatch extends Crt_Common_Job_Abstract implements Schedulable,Database.Batchable<SObject>, Database.Stateful {

    private static final String COMPONENT_NAME = 'Crt_PrincipalContractCascadeBatch';
    private Boolean SCHEDULED_JOB_HAS_ERROR = false;

/***************************** SCHEDULE **********************************************************/
    public void execute(SchedulableContext sc) {
        try {
            Date dt = Date.today();
            Crt_PrincipalContractCascadeBatch batch = new Crt_PrincipalContractCascadeBatch(dt);
            Integer scopeSize = 50;
            Database.executeBatch(batch, scopeSize);
        } catch (Exception ex) {
            Crt_Helper_LogManager.pushError(ex,getApexScheduledClassName(),null);
        }
        finally{
            Crt_Helper_LogManager.flush();
        }
    }

    //SF1-25690 time to run batch once a day 10:00 PM UTC
    //Login with SF1 Migration User and run this script from execute anonymous svc_default_run_user.sf1@criteo.com.sf1
    /*
    String jobName = 'Crt_PrincipalContractCascadeBatch_2200UTC';
    String cron = '0 0 22 * * ?';
    System.schedule(jobName, cron, new Crt_PrincipalContractCascadeBatch());
    */

/***********************************BATCH ************************************************************/

    /* Direct Batch Run
    Date dt = Date.today();
    Crt_PrincipalContractCascadeBatch batch = new Crt_PrincipalContractCascadeBatch(dt);
    Integer scopeSize = 50;
    Database.executeBatch(batch, scopeSize);*/


    private static final String PC_RT_DEVELOPER_NAME = 'CRT_RT_Contract_Principal';
    private static final String PC_APP_STATUS_TO_BE_APPLIED = 'To be Applied';
    private static final String PC_APP_STATUS_APPLIED = 'Applied';
    private static final String PC_APP_STATUS_ACTIVATED = 'Activated';
    private static final String SUB_STATUS_ACTIVE = 'Active';
	private static final String CV_STATUS_INACTIVE = 'Inactive';
    public List<vlocity_cmt__ContractVersion__c> opCVsToClone;
    
    public Map<Id,vlocity_cmt__ContractVersion__c> principalContractCVMap;
    public Map<Id, Id> sourceToCloneVersionId;
    public Map<String,vlocity_cmt__ContractTerm__c> pcCatalogKeyTermMap;
    public List<Contract> opContractsToMarkApplied;
	public Map<Id,Id> opCVIdContractId;
	public List<vlocity_cmt__ContractVersion__c> opCVsToMarkInActive;
	public Map<Id,Contract> opCIdContractMap;
    private List<String> errors = new List<String>();
    private Set<Id> appliedOperContractIds = new Set<Id>();
    private static final String EMAIL_TEMPLATE_NAME='Crt_Principal_Contract_Validated';
    private static final OrgWideEmailAddress OWEA_NO_REPLY = [
        SELECT Id, Address
        FROM OrgWideEmailAddress
        WHERE Address = 'no_reply@criteo.com'
        LIMIT 1
    ];

    // Immutable processing date; defaults to today if not provided
    private final Date processingDate;
    public Crt_PrincipalContractCascadeBatch() {
        this(Date.today());
    }
    public Crt_PrincipalContractCascadeBatch(Date runDate) {
        processingDate = (runDate == null) ? Date.today() : runDate;
    }

    /**
     * Returns the Operational Contract records having status to be applied and parent principal contract present and to process.
     */
    public Database.QueryLocator start(Database.BatchableContext bc) {
        startTaskRun(bc.getJobId());
        Crt_Helper_LogManager.info('Starting batch job processingDate::'+ processingDate, getApexScheduledClassName(), getCurrentTaskRunID());
        
        
        String opContracts = 'SELECT Id,vlocity_cmt__ParentContractId__c ' +
                      'FROM Contract ' +
                      'WHERE vlocity_cmt__ParentContractId__c != null ' + 
                      'AND vlocity_cmt__ParentContractId__r.Status = :PC_APP_STATUS_ACTIVATED ' +
                      'AND Crt_PrincipalContractApplicationStatus__c = :PC_APP_STATUS_TO_BE_APPLIED ' +
                      'AND Crt_PrincipalContractApplicationDate__c <= :processingDate ' +
                      'AND Id IN ( ' +
                        'SELECT vlocity_cmt__CurrentContractId__c ' +
                        'FROM vlocity_cmt__Subscription__c ' +
                        'WHERE vlocity_cmt__Status__c = :SUB_STATUS_ACTIVE ' +
                      ') ' +
                      'WITH SECURITY_ENFORCED';
                      
        return Database.getQueryLocator(opContracts);
    }

    
    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        Crt_Helper_LogManager.pushDebug('Execute '+scope, getApexScheduledClassName(), getCurrentTaskRunID());
        if (scope == null || scope.isEmpty()) {return;}

        try{

            Set<Id> parentPCIds = new Set<Id>();
            
            
            opCIdContractMap = new Map<Id,Contract>(); 
            
            for (SObject sob : scope) {
                Contract opContract = (Contract) sob;
                if (opContract.Id != null) {
                    
                    opCIdContractMap.put(opContract.Id,opContract);
                    parentPCIds.add(opContract.vlocity_cmt__ParentContractId__c);
                    
                }
            }
            
            System.debug('parentPCIds**'+parentPCIds);
            

            if (opCIdContractMap.keyset().isEmpty()) {return;}
            if (parentPCIds.isEmpty()) {return;}
            

            // Collected parentPCIds above from scope and formed Maps for Principal CV and related records
            Set<Id> tempPCVIds = new Set<Id>();
            principalContractCVMap = new Map<Id,vlocity_cmt__ContractVersion__c>();
            
            // Retrieve the Active principal CV for the principal Contracts in parentPCIds 
            List<vlocity_cmt__ContractVersion__c> principalCVLst = new List<vlocity_cmt__ContractVersion__c>();
            principalCVLst = [Select Id,vlocity_cmt__ContractId__c,Crt_Effective_Start_Date__c,vlocity_cmt__Status__c FROM vlocity_cmt__ContractVersion__c 
                                                                                WHERE vlocity_cmt__ContractId__c IN :parentPCIds 
                                                                                AND vlocity_cmt__Status__c = 'Active' order by createdDate ASC];
            
            pcCatalogKeyTermMap = new Map<String,vlocity_cmt__ContractTerm__c>();
            
            for(vlocity_cmt__ContractTerm__c pcvt: [SELECT Id, Name, vlocity_cmt__ContractVersionId__c,vlocity_cmt__ContractVersionId__r.vlocity_cmt__ContractId__c,Crt_Contract_Term_Catalog__c,
                                                        Crt_Contract_Term_Value__c,Crt_Principal_Contract_Term_Value__c,Crt_ValidatedDate__c,Crt_Contract_Term_ApiName_Value__c
                                                        FROM vlocity_cmt__ContractTerm__c
                                                        WHERE vlocity_cmt__ContractVersionId__c IN :principalCVLst
                                                        WITH SECURITY_ENFORCED]){

                    
                    String pcIdCatalogIdKey = pcvt.vlocity_cmt__ContractVersionId__r?.vlocity_cmt__ContractId__c+'-'+pcvt.Crt_Contract_Term_Catalog__c;
                    pcCatalogKeyTermMap.put(pcIdCatalogIdKey,pcvt);
                    
            }
            system.debug('**pcCatalogKeyTermMap**'+pcCatalogKeyTermMap);

            

            //Query ALL Operational Contract Versions for these Operational Contracts (no status filter)
            
            List<SObject> opCVsSObject = getAllFieldsRecords('vlocity_cmt__ContractVersion__c',opCIdContractMap.keyset()); 
            List<vlocity_cmt__ContractVersion__c> OperationalContractVersions = !opCVsSObject.isEmpty() ? (List<vlocity_cmt__ContractVersion__c>) opCVsSObject : new List<vlocity_cmt__ContractVersion__c>();
            system.debug('OperationalContractVersions-->'+OperationalContractVersions);

            if (OperationalContractVersions.isEmpty()) {return;}

            // Bifurcate CVs based on its Contracts. Checking within these contracts if there are no on-going(Draft CVs) and only 1 Signed/Active CV , return that CV to be cloned.
            Map<Id, List<vlocity_cmt__ContractVersion__c>> opContractCVsMap = new Map<Id, List<vlocity_cmt__ContractVersion__c>>(); // Map of Operational Contract with its list of Operational CVs 
            opCVsToClone = new List<vlocity_cmt__ContractVersion__c>(); 
            
            
			opCVIdContractId = new Map<Id,Id>(); //opCVIdContractIdMap
            for (vlocity_cmt__ContractVersion__c cv : OperationalContractVersions) {
                Id cId = cv.vlocity_cmt__ContractId__c;
                if (cId == null) continue;
                List<vlocity_cmt__ContractVersion__c> listRef = opContractCVsMap.get(cId);
                if (listRef == null) {
                    listRef = new List<vlocity_cmt__ContractVersion__c>();
                    opContractCVsMap.put(cId, listRef);
                }
                listRef.add(cv);
            }

            for (Id cId : opContractCVsMap.keySet()) {
                List<vlocity_cmt__ContractVersion__c> versions = opContractCVsMap.get(cId);
                if (versions == null || versions.isEmpty()) {
                    continue;
                }

                Integer draftCount = 0;
                List<vlocity_cmt__ContractVersion__c> signedActive = new List<vlocity_cmt__ContractVersion__c>();

                for (vlocity_cmt__ContractVersion__c v : versions) {
                    String statusVal = String.valueOf(v.vlocity_cmt__Status__c);
                    if (statusVal == 'Draft') {
                        draftCount++;
                    } else if (statusVal == 'Signed' || statusVal == 'Active') {
                        signedActive.add(v);
                    }
                }
                system.debug('draftCount-->'+draftCount+'--signedActive.size()-->'+signedActive.size());
                if (draftCount == 0 && signedActive.size() == 1) {
                    opCVsToClone.add(signedActive[0]); // only the single Signed/Active version
                    
                    
					opCVIdContractId.put(signedActive[0].Id,cId);
                }
            }
            system.debug('opCVsToClone-->'+opCVsToClone);
            //system.debug('opContractsToMarkApplied-->'+opContractsToMarkApplied);

            if (opCVsToClone.isEmpty()) {
                return;
            }

            
            cloneContractVersion(); // Clone vlocity_cmt__ContractVersion__c
            
            cloneContractTerms(); // Clone vlocity_cmt__ContractTerm__c for each selected Contract Version opCVsToClone

            cloneContractContactRelationship(); //Clone Crt_Contract_Contact_Relationship__c for each selected CV opCVsToClone

            updateSubscriptions(); // Update Subscriptions : query Active subsriptions related to CVs selected for Clone and update the CV which got created 
            
            UpdateOperationalContractsApplied(); // Update Operational Contracts to Applied
			
			UpdateClonedContractVersionsToInactive(); // Update the Cloned CV to Inactive after the new clone CV created.

        } catch(Exception ex){
            Crt_Helper_LogManager.pushError(ex,getApexScheduledClassName(),getCurrentTaskRunID());
            SCHEDULED_JOB_HAS_ERROR = true;
        }finally{
            Crt_Helper_LogManager.flush();
        }
    }


    public void finish(Database.BatchableContext BC) {
        Boolean hasErrors = SCHEDULED_JOB_HAS_ERROR || !errors.isEmpty();
        Crt_Common_Job_Status.Status status = hasErrors ? Crt_Common_Job_Status.Status.Error : Crt_Common_Job_Status.Status.Finished;
        endTaskRun(status);
        Crt_Helper_LogManager.pushInfo('Finished the schedule with ' + errors.size() + ' errors (before sending mails).', getApexScheduledClassName(), getCurrentTaskRunID());
        Crt_Helper_LogManager.flush();
        if (appliedOperContractIds.isEmpty()) {
            return;
        }

        // Get Contracts details for applied contracts
        List<Contract> contractList = [SELECT Id, 
                                        AccountId,
                                        vlocity_cmt__ParentContractId__r.AccountId,
                                        vlocity_cmt__ParentContractId__r.Account.Name
                                        FROM Contract
                                        WHERE Id IN :appliedOperContractIds
                                      ];

        Set<Id> accountIdSet = new Set<Id>();
        if(!contractList.isEmpty()){
            for (Contract objContract : contractList) {
                if (objContract.AccountId != null) {
                    accountIdSet.add(objContract.AccountId);
                }
            }
        }

        if (accountIdSet.isEmpty()) {
            return;
        }

        // Get Account Team Members
        List<Crt_Account_Team_Membership__c> accountTeamMembersList = [
                                                                        SELECT Id, 
                                                                        Crt_User__r.Email,
                                                                        Crt_User__c,
                                                                        Crt_Account__c
                                                                        FROM Crt_Account_Team_Membership__c
                                                                        WHERE Crt_Account__c IN :accountIdSet
                                                                        AND Crt_IsActive__c = true
                                                                        AND Crt_Team_Role__c IN ('Account Strategist','Agency Manager','Agency Partner')
                                                                      ];

        //Map Account → Emails
        Map<Id, Set<String>> accountToEmails = new Map<Id, Set<String>>();
       
        for (Crt_Account_Team_Membership__c accountTeamMember : accountTeamMembersList) {
            if (accountTeamMember.Crt_User__r.Email != null) {
                if (!accountToEmails.containsKey(accountTeamMember.Crt_Account__c)) {
                    accountToEmails.put(accountTeamMember.Crt_Account__c, new Set<String>());
                }
                accountToEmails.get(accountTeamMember.Crt_Account__c)
                            .add(accountTeamMember.Crt_User__r.Email);
            }
        }

        if (accountToEmails.isEmpty()) {
            return;
        }


        // Get Email Template
        EmailTemplate template = [
            SELECT Id,Subject,Body
            FROM EmailTemplate
            WHERE DeveloperName = : EMAIL_TEMPLATE_NAME
            LIMIT 1
        ];

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        //send mail to members of each contract
        for (Contract contractObj : contractList) {
            if (!accountToEmails.containsKey(contractObj.AccountId)) {
                continue;
            }
            
            //business account link
            String link = Url.getOrgDomainUrl().toExternalForm() + '/' + contractObj.vlocity_cmt__ParentContractId__r.AccountId;
            Map<String,String> mergeFields = new Map<String,String>{
                    '{!Contract.Account}' => contractObj.vlocity_cmt__ParentContractId__r.Account.Name,
                    '{!Contract.Link}' => link
            };
            //account team members mail
            List<String> toEmails = new List<String>(accountToEmails.get(contractObj.AccountId));
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(toEmails);
            mail.setWhatId(contractObj.Id);
            mail.setSubject(template.subject);
            mail.setHtmlBody(mergeTemplateBody(template.Body, mergeFields));
            mail.setOrgWideEmailAddressId(OWEA_NO_REPLY.Id);
            mail.setTargetObjectId(UserInfo.getUserId());
            mail.setSaveAsActivity(true);
            mail.setTreatTargetObjectAsRecipient(false);
            emails.add(mail);
        }
        
        try {
           if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
         	}
        } catch (Exception ex) {
            SCHEDULED_JOB_HAS_ERROR = true;
            Crt_Helper_LogManager.error(ex, getApexScheduledClassName(), getCurrentTaskRunID());
        }
        
        // reevaluate final status after attempting to send emails
        hasErrors = SCHEDULED_JOB_HAS_ERROR || !errors.isEmpty();
        status = hasErrors ? Crt_Common_Job_Status.Status.Error : Crt_Common_Job_Status.Status.Finished;
        endTaskRun(status);
        Crt_Helper_LogManager.flush();
    }

    //this method is to merge template body with fields
    private static String mergeTemplateBody(String body, Map<String, String> mergeFields) {
        if (String.isBlank(body) || mergeFields == null || mergeFields.isEmpty()) {
            return body;
        }
        String result = body;
        for (String key : mergeFields.keySet()) {
            String mergeValue = '';
            if(mergeFields.get(key) != null) {
                mergeValue = mergeFields.get(key);
            }
            result = result.replace(key, mergeValue);
        }
        return result;
    }



    public void cloneContractVersion(){

        
        List<vlocity_cmt__ContractVersion__c> opCVClones = new List<vlocity_cmt__ContractVersion__c>();// Stores the cloned op CVs 
        for (vlocity_cmt__ContractVersion__c scv : opCVsToClone) {
            vlocity_cmt__ContractVersion__c cloneCVRec = scv.clone(false,  // preserveId = false
                                                                 true,   // isDeepClone
                                                                 false,  // preserveReadonlyTimestamps = false
                                                                 false); // preserveAutonumber = false
            cloneCVRec.vlocity_cmt__ContractId__c = scv.vlocity_cmt__ContractId__c;
            cloneCVRec.vlocity_cmt__Status__c = 'Active';
			cloneCVRec.vlocity_cmt__Type__c = 'Amend';
            Date dtPCVEffStartDate1 = scv?.vlocity_cmt__ContractId__r?.vlocity_cmt__ParentContractId__r?.vlocity_cmt__ActiveContractVersionId__r.Crt_Effective_Start_Date__c;
            
            if(dtPCVEffStartDate1 != null){
            cloneCVRec.Crt_Effective_Start_Date__c = scv.Crt_Effective_Start_Date__c >= dtPCVEffStartDate1 ? scv.Crt_Effective_Start_Date__c : dtPCVEffStartDate1;
            }else{
                cloneCVRec.Crt_Effective_Start_Date__c = scv.Crt_Effective_Start_Date__c;
            }
            opCVClones.add(cloneCVRec);
        }

        if (opCVClones.isEmpty()) {
            return;
        }

        // Insert operational Contract Version clones in SYSTEM mode
        Database.SaveResult[] opCVClonesInsertResults = Database.insert(opCVClones, false);

        
        sourceToCloneVersionId = new Map<Id, Id>(); // Map of source op CVId to the inserted cloned CV Id
		opContractsToMarkApplied = new List<Contract>();
		opCVsToMarkInActive = new List<vlocity_cmt__ContractVersion__c>();
        for (Integer i = 0; i < opCVClonesInsertResults.size(); i++) {
            if (opCVClonesInsertResults[i].isSuccess()) {
                sourceToCloneVersionId.put(opCVsToClone[i].Id, opCVClonesInsertResults[i].getId());
				Id cIdMarkApplied = opCVIdContractId.get(opCVsToClone[i].Id);
				opContractsToMarkApplied.add(opCIdContractMap.get(cIdMarkApplied));
				opCVsToMarkInActive.add(opCVsToClone[i]);
            } else {
                SCHEDULED_JOB_HAS_ERROR = true;
                Crt_Helper_LogManager.pushDataBaseError(opCVClonesInsertResults[i].getErrors(), 'Crt_PrincipalContractCascadeBatch CVClones', getCurrentTaskRunID());
                for (Database.Error e : opCVClonesInsertResults[i].getErrors()) {
                    errors.add('Update error OrderItems ' + '' + ': ' + e.getMessage());
                } 
            }
        }
        system.debug('sourceToCloneVersionId**'+sourceToCloneVersionId);
		system.debug('opContractsToMarkApplied**'+opContractsToMarkApplied);
		system.debug('opCVsToMarkInActive**'+opCVsToMarkInActive);
        if (sourceToCloneVersionId.isEmpty()) {
            return;
        }
    }

    public void cloneContractTerms(){
        
        
        List<SObject> opCVTermsSObject = getAllFieldsRecords('vlocity_cmt__ContractTerm__c',sourceToCloneVersionId.keyset());
        List<vlocity_cmt__ContractTerm__c> opCVTermsToClone = !opCVTermsSObject.isEmpty() ? (List<vlocity_cmt__ContractTerm__c>) opCVTermsSObject : new List<vlocity_cmt__ContractTerm__c>();
        
        
        
        if (!opCVTermsToClone.isEmpty()) {
            List<vlocity_cmt__ContractTerm__c> opNewCVTermClones = new List<vlocity_cmt__ContractTerm__c>(); // Stores the cloned terms 
            for (vlocity_cmt__ContractTerm__c term : opCVTermsToClone) {
                Id newParentVersionId = sourceToCloneVersionId.get(term.vlocity_cmt__ContractVersionId__c);
                if (newParentVersionId == null) continue;
                vlocity_cmt__ContractTerm__c tClone = term.clone(false, true, false, false);
                tClone.vlocity_cmt__ContractVersionId__c = newParentVersionId; // repoint parent

                /* SF1-28296
                If the term is already 'Inherited from MSA' then clear the flag, 
                so it will be marked as 'Inherited from MSA' only if new Principal Contract Version includes this Contract Term.
                By doing this, we ensure than Terms present only in old PCV (and not in new one) will not be marked as Inherited anymore.
                */
                if (tClone.Crt_InheritedFromMSA__c == true){
                    tClone.Crt_Reason_for_deviation__c = '';
                    tClone.Crt_InheritedFromMSA__c = false;
                }

                Id pcId = term.vlocity_cmt__ContractVersionId__r.vlocity_cmt__ContractId__r.vlocity_cmt__ParentContractId__c;
                
                String keyhere = pcId+'-'+term.Crt_Contract_Term_Catalog__c;
                if(pcCatalogKeyTermMap.containskey(keyhere)){// terms matching those on the PCV
                    
                    tClone.Crt_Contract_Term_Value__c = pcCatalogKeyTermMap.get(keyhere).Crt_Contract_Term_Value__c;
                    tClone.Crt_InheritedFromMSA__c = true;
                    tClone.Crt_Validated__c = true;
                    tClone.Crt_ValidatedDate__c = pcCatalogKeyTermMap.get(keyhere).Crt_ValidatedDate__c;
                    tClone.Crt_Reason_for_deviation__c = 'Inherited from MSA';
                    tClone.Crt_IsStandard_term__c = 'Non Standard';
                    tClone.Crt_Contract_Term_ApiName_Value__c = pcCatalogKeyTermMap.get(keyhere).Crt_Contract_Term_ApiName_Value__c;
                }

                opNewCVTermClones.add(tClone);
            }
            if (!opNewCVTermClones.isEmpty()) {
                
                Database.SaveResult[] clonedTermsSRList = Database.insert(opNewCVTermClones, false);
                for (Database.SaveResult sr : clonedTermsSRList) {
                    if(!sr.isSuccess()){
                        SCHEDULED_JOB_HAS_ERROR = true;
                        Crt_Helper_LogManager.pushDataBaseError(sr.getErrors(), 'Crt_PrincipalContractCascadeBatch TermClones', getCurrentTaskRunID());
                        for (Database.Error e : sr.getErrors()) {
                            errors.add('clone error Terms ' + sr.getId() + ': ' + e.getMessage());
                        } 
                    }
                }
            }
        }

    }

    public void cloneContractContactRelationship(){
        
        

        List<SObject> opCVCCRsSObject = getAllFieldsRecords('Crt_Contract_Contact_Relationship__c',sourceToCloneVersionId.keyset()); 
        List<Crt_Contract_Contact_Relationship__c> contractContRelToClone = !opCVCCRsSObject.isEmpty() ? (List<Crt_Contract_Contact_Relationship__c>) opCVCCRsSObject : new List<Crt_Contract_Contact_Relationship__c>();
       
        
        if (!contractContRelToClone.isEmpty()) {
            List<Crt_Contract_Contact_Relationship__c> contractContRelClones = new List<Crt_Contract_Contact_Relationship__c>(); // Stores the cloned CCRs  
            for (Crt_Contract_Contact_Relationship__c ccr : contractContRelToClone) {
                Id newParentVersionId = sourceToCloneVersionId.get(ccr.Crt_Contract_Version__c);
                if (newParentVersionId == null) continue;
                Crt_Contract_Contact_Relationship__c ccrClone = ccr.clone(false, true, false, false);
                ccrClone.Crt_Contract_Version__c = newParentVersionId; // repoint to cloned version
                contractContRelClones.add(ccrClone);
            }
            if (!contractContRelClones.isEmpty()) {
                
                Database.SaveResult[] clonedCCRsSRList = Database.insert(contractContRelClones, false);
                for (Database.SaveResult sr : clonedCCRsSRList) {
                    if(!sr.isSuccess()){
                        Crt_Helper_LogManager.pushDataBaseError(sr.getErrors(), 'Crt_PrincipalContractCascadeBatch CCRClones', getCurrentTaskRunID());
                        for (Database.Error e : sr.getErrors()) {
                            errors.add('clone error CCR ' + sr.getId() + ': ' + e.getMessage());
                        } 
                        SCHEDULED_JOB_HAS_ERROR = true;
                    } else {system.debug('**CCR Clone Success**');}
                }
            }
        }

    }

    public void updateSubscriptions(){
         
        List<vlocity_cmt__Subscription__c> subsToUpdate = new List<vlocity_cmt__Subscription__c>();
        for(vlocity_cmt__Subscription__c subscription : [SELECT Id, Crt_Contract_Version__c FROM vlocity_cmt__Subscription__c 
                                                            WHERE Crt_Contract_Version__c IN :opCVsToClone 
                                                            AND Crt_Integration_Status__c = 'Active' AND vlocity_cmt__Status__c = 'Active']){
            
            Id newParentVersionId = sourceToCloneVersionId.get(subscription.Crt_Contract_Version__c);
            if (newParentVersionId == null) continue;
            subscription.Crt_Contract_Version__c = newParentVersionId;
            subsToUpdate.add(subscription);

        }
        
        if(!subsToUpdate.isEmpty()){
            
            Database.SaveResult[] subsUpdateSRList = Database.update(subsToUpdate, false);
            for (Database.SaveResult sr : subsUpdateSRList) {
                if(!sr.isSuccess()){
                    SCHEDULED_JOB_HAS_ERROR = true;
                    Crt_Helper_LogManager.pushDataBaseError(sr.getErrors(), 'Crt_PrincipalContractCascadeBatch SubscriptonsUpdate', getCurrentTaskRunID());
                    for (Database.Error e : sr.getErrors()) {
                        errors.add('update error subscription ' + sr.getId() + ': ' + e.getMessage());
                    } 

                } 
            }
        }

    }

    public void UpdateOperationalContractsApplied(){
          
        for(Contract c : opContractsToMarkApplied){
            c.Crt_PrincipalContractApplicationStatus__c = PC_APP_STATUS_APPLIED;
            appliedOperContractIds.add(c.Id);
        }
        
        if(!opContractsToMarkApplied.isEmpty()){
            
            Database.SaveResult[] opContractUpdateSRList = Database.update(opContractsToMarkApplied, false);
            for (Database.SaveResult sr : opContractUpdateSRList) {
                if(!sr.isSuccess()){
                    SCHEDULED_JOB_HAS_ERROR = true;
                    Crt_Helper_LogManager.pushDataBaseError(sr.getErrors(), 'Crt_PrincipalContractCascadeBatch OpContractUpdateApplied', sr.getId());
                    for (Database.Error e : sr.getErrors()) {
                        errors.add('update error op Contract Applied ' + sr.getId() + ': ' + e.getMessage());
                    } 

                }
            }
        }

    }

    public static List<SObject> getAllFieldsRecords(String objectApiName,Set<Id> recordIds) {

        
        if (String.isBlank(objectApiName)) {throw new IllegalArgumentException('Object API Name cannot be blank');}

        if (recordIds == null || recordIds.isEmpty()) {return new List<SObject>();}

        // Get SObjectType from API name
        Schema.SObjectType sObjectType = Schema.getGlobalDescribe().get(objectApiName);

        if (sObjectType == null) { throw new IllegalArgumentException('Invalid Object API Name');}

        Schema.DescribeSObjectResult describeResult = sObjectType.getDescribe();

        // Get all fields
        Map<String, Schema.SObjectField> fieldsMap = describeResult.fields.getMap();
        String fieldList = String.join(fieldsMap.keySet(), ',');
        List<String> fieldNames = new List<String>();
        for (Schema.SObjectField field : fieldsMap.values()) {
            fieldNames.add(field.getDescribe().getName());    
        }
        
        String additionalFields = '';
        String recordIdsWhereClause;
        
        switch on objectApiName {
            when 'vlocity_cmt__ContractVersion__c' {
                System.debug('vlocity_cmt__ContractVersion__c');
                recordIdsWhereClause = 'WHERE vlocity_cmt__ContractId__c IN :recordIds';
                additionalFields = ',vlocity_cmt__ContractId__r.vlocity_cmt__ParentContractId__r.vlocity_cmt__ActiveContractVersionId__r.Crt_Effective_Start_Date__c,vlocity_cmt__ContractId__r.vlocity_cmt__ParentContractId__c';
            }
            when 'vlocity_cmt__ContractTerm__c' {
                System.debug('vlocity_cmt__ContractTerm__c');
                recordIdsWhereClause ='WHERE vlocity_cmt__ContractVersionId__c IN :recordIds';
                additionalFields = ',vlocity_cmt__ContractVersionId__r.vlocity_cmt__ContractId__r.vlocity_cmt__ParentContractId__c';
            }
            when 'Crt_Contract_Contact_Relationship__c' {
                System.debug('Crt_Contract_Contact_Relationship__c');
                recordIdsWhereClause ='WHERE Crt_Contract_Version__c IN :recordIds';
            }
            when else {
                System.debug('Unknown status');
            }
        }

        String query = 'SELECT ' + String.join(fieldNames, ',') + additionalFields +
                       ' FROM ' + objectApiName +' '+recordIdsWhereClause;
        return Database.query(query);               

    }
	
	public void UpdateClonedContractVersionsToInactive(){
          
        for(vlocity_cmt__ContractVersion__c cv : opCVsToMarkInActive){
            cv.vlocity_cmt__Status__c = CV_STATUS_INACTIVE;
			cv.Crt_IsUserUpdated__c = true;
        }
        
        if(!opCVsToMarkInActive.isEmpty()){
            
            Database.SaveResult[] opCVUpdateSRList = Database.update(opCVsToMarkInActive, false);
            for (Database.SaveResult sr : opCVUpdateSRList) {
                if(!sr.isSuccess()){
                    SCHEDULED_JOB_HAS_ERROR = true;
                    Crt_Helper_LogManager.pushDataBaseError(sr.getErrors(), 'Crt_PrincipalContractCascadeBatch OpCVUpdateInactive', sr.getId());
                    for (Database.Error e : sr.getErrors()) {
                        errors.add('update error op Contract Version Inactive ' + sr.getId() + ': ' + e.getMessage());
                    } 
                }
            }
        }

    }

    public override String getApexScheduledClassName() {
        return COMPONENT_NAME;
    }
}