/**
* @File Name : Crt_ContractTerminationController.cls
* @Description : Controller class for lwc crtTerminateContract to terminate the contract
* @Author : Kalyani Vairagade [LTIM]
* @Last Modified By : Kalyani Vairagade [LTIM]
* @Last Modified On : December 16, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 16, 2025 |  Kalyani Vairagade   | Initial Version
* 1.1 | December 30, 2025 |  Kalyani Vairagade   | sendNotification method is added to send nofication as a part of SF1-26376
* 1.2 | December 21, 2026 |  Kalyani Vairagade   | evaluateCancellation method is added as a part of SF1-26960
* 1.3 | March    18, 2026 |  Jyotishna Choudhury | updateContractTerminationDetails method is updated as a part of SF1-22904
* 1.4 | March    31, 2026 |  Ayushman Mishra     | added new Method terminationProcessAsync to call queuable class as part of SF1-27310
**/

public without sharing class Crt_ContractTerminationController {

     public static final String TERMINATION_REASON_TERMINATION = 'Termination';
     public static final String PRINCIPAL_CONTRACT_RECORD_TYPE = 'CRT_RT_Contract_Principal';
     public static final String OPERATIONAL_CONTRACT_RECORD_TYPE = 'CRT_RT_Contract_Operational';
     public static final String ACCOUNT_TEAM_CORE_RECORD_TYPE = 'Crt_RT_Account_Team_Core';
     public static final String OPERATIONAL_CONTRACT_TERMINATION_TEMPLATE = 'Crt_Operational_Contract_Termination_Template';
     public static final String PRINCIPAL_CONTRACT_TERMINATION_TEMPLATE = 'Crt_Principal_Contract_Termination_Template';
     public static final String OPERATIONAL_CONTRACT_TERMINATION_NOTIFICATION = 'Crt_Operational_Contract_Termination';
	 public static final String ORDER_STATUS_SUBMITTED = 'Submitted';
     public static final String ORDER_STATUS_COMPLETED = 'Completed';
     public static final string CYIELD_CONTRACT_RECORD_TYPE = 'CRT_RT_Contract_Operational_CYield';
     public static final string EARLY_TERMINATION = 'Early Termination';


	 /**
    * @description : method terminate contract on click terminate
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-22999
    * @param       : contractObjString - email contents from lwc , files - files attached
    * @return      : return String message 
    */    
    @AuraEnabled
    public static String updateContractTerminationDetails(String contractObjString) {
        
        //deserializing the input
        ContractWrapper contractDetails = (ContractWrapper) JSON.deserialize(contractObjString, ContractWrapper.class);
        
        Contract contractRec = [SELECT id, RecordType.DeveloperName 
                               FROM Contract 
                               WHERE Id =:contractDetails.contractId
                               LIMIT 1];       
        try {
           // update contract
            Contract objContract = new Contract();
            objContract.Id = contractDetails.contractId;
			objContract.vlocity_cmt__TerminationReason__c = contractDetails.terminationReason;
			objContract.EndDate = contractDetails.endDate;
			objContract.Crt_WhoInitiatedTermination__c = contractDetails.whoInitiatedTermination;
			objContract.Crt_TerminationSubmittedBy__c = UserInfo.getUserId();
            if(contractRec.RecordType.DeveloperName == CYIELD_CONTRACT_RECORD_TYPE){
                objContract.Crt_Termination_Process__c = EARLY_TERMINATION;
            }
            if(objContract != null){
                update as System objContract;
                updateTerminatedCVs(objContract);
            }
            if(contractDetails.terminationReason == TERMINATION_REASON_TERMINATION){
                sendNotification(objContract.Id);
                //SF1-27310 - Enqueue the contract termination cascading process to handle the order and subscription updates asynchronously -Start
                terminationProcessAsync(objContract.Id);
                //SF1-27310 - Enqueue the contract termination cascading process to handle the order and subscription updates asynchronously -End
            }
			return 'Contract updated successfully!!'+objContract.Id;
           
           
        } catch (exception e) {
           throw new AuraHandledException('Failed to update the contract: ' +e.getMessage());
        }
	}
    //SF1-27310 - Enqueue the contract termination cascading process to handle the order and subscription updates asynchronously -Start
    public static void terminationProcessAsync(Id contractId){
        System.enqueueJob(new Crt_ContractTerminationCascadeQueue(contractId));
    }
    //SF1-27310 - Enqueue the contract termination cascading process to handle the order and subscription updates asynchronously -End
	Class ContractWrapper{
		public String contractId;
        public String terminationReason;
        public Date endDate;
		public String whoInitiatedTermination;

	}

    /**
    * @description : method send notification to core account team member on contract termination process start
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-26376
    * @param       : contractId - contract Id
    * @return      : return void
    */    
    public static void sendNotification(String contractId){
       //get contract details
       Contract objContract = [SELECT Id,
                                      Recordtype.DeveloperName,
                                      AccountId,
                                      Name,
                                      ContractNumber 
                                FROM Contract WHERE ID =: contractId WITH SYSTEM_MODE];
       
       List<Id> membersId = new List<Id>();
       //get members
       for(Crt_Account_Team_Membership__c objMembers :[SELECT Id,
                                                              Crt_User__c
                                                       FROM Crt_Account_Team_Membership__c 
                                                       WHERE recordtype.developername =: ACCOUNT_TEAM_CORE_RECORD_TYPE 
                                                       AND Crt_Account__c =: objContract.AccountId 
                                                       AND Crt_IsActive__c = true 
                                                       AND Crt_User__r.IsActive = true 
                                                       WITH SYSTEM_MODE]){
          membersId.add(objMembers.Crt_User__c);
       }
       //operational contract
       if(objContract.Recordtype.DeveloperName.contains(OPERATIONAL_CONTRACT_RECORD_TYPE)){
            Map<String,String> mergeFields = new Map<String,String>{
            '{!Contract.Name}' => objContract.Name,
            '{!Contract.ContractNumber}' => objContract.ContractNumber
            };
           //bell notification
            Crt_Helper_BellNotifications.sendNotification(
                membersId,
                OPERATIONAL_CONTRACT_TERMINATION_NOTIFICATION,
                System.Label.CRT_Contract_Termination_Notification_Subject,
                Crt_Helper_EmailNotifications.mergeTemplateBody(System.Label.CRT_Contract_Termination_Notification_Body, mergeFields),
                contractId
            );

            //email notification
           sendEmailNotifications(membersId,OPERATIONAL_CONTRACT_TERMINATION_TEMPLATE,objContract);

        }//Principal contract email notifications
        else if(objContract.Recordtype.DeveloperName == PRINCIPAL_CONTRACT_RECORD_TYPE){
            sendEmailNotifications(membersId,PRINCIPAL_CONTRACT_TERMINATION_TEMPLATE,objContract);
        }
   }

    /**
    * @description : query email template to email send notification to core account team member on contract termination process start
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-26376
    * @param       : membersId - core team members,templateName - String template name, objContract - Contract Details
    * @return      : return void 
    */  
    public static void sendEmailNotifications(List<Id> membersId,String templateName,Contract objContract) {
       String link = Url.getOrgDomainUrl().toExternalForm() + '/' + objContract.Id;
    
       Map<String,String> mergeFields = new Map<String,String>{
            '{!Contract.Name}' => objContract.Name,
            '{!Contract.ContractNumber}' => objContract.ContractNumber,
            '{!Contract.Link}' => link
       };
        
       EmailTemplate emailTemplateObj = [SELECT Id, 
                                                DeveloperName, 
                                                Subject, 
                                                Body
                                         FROM EmailTemplate
                                         WHERE DeveloperName =: templateName WITH SYSTEM_MODE];

         Crt_Helper_EmailNotifications.sendSingleEmail(
                membersId,
                Crt_Helper_EmailNotifications.mergeTemplateBody(emailTemplateObj.Subject, mergeFields),
                Crt_Helper_EmailNotifications.mergeTemplateBody(emailTemplateObj.Body, mergeFields),
                objContract.Id
            );
       
    }

    public class TerminationResults {
        @AuraEnabled public Boolean isBlocked;
        @AuraEnabled public Date calculatedEndDate;
        @AuraEnabled public String message;
    }

    /**
    * @description : blocked submitted/completed order in cancellation and calculate latest satrt date on other orders
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-26960
    * @param       : contractId - contract id
    * @return      : TerminationResults -return wrp 
    */  
    @AuraEnabled
    public static TerminationResults evaluateTermination(Id contractId) {

        TerminationResults result = new TerminationResults();

        List<Order> orders = [
            SELECT Id, Status, EffectiveDate
            FROM Order
            WHERE ContractId = :contractId
        ];

        if (orders.isEmpty()) {
            result.isBlocked = false;
            return result;
        }

        Boolean hasBlockingOrders = false;
        Date latestOrderStartDate;

        for (Order order : orders) {
            if (order.Status == ORDER_STATUS_SUBMITTED || order.Status == ORDER_STATUS_COMPLETED) {
                hasBlockingOrders = true;
                break;
            }
            if (latestOrderStartDate == null || order.EffectiveDate > latestOrderStartDate) {
                latestOrderStartDate = order.EffectiveDate;
            }
        }
        //Display the message if Contract have Submitted or Completed Order
        if (hasBlockingOrders) {
            result.isBlocked = true;
            result.message = System.Label.CRT_Termination_Block_Error_Message;
            return result;
        }

        // Allowed with date adjustment
        result.isBlocked = false;
        result.calculatedEndDate = latestOrderStartDate;
        return result;
    }

    private static void updateTerminatedCVs(Contract contract){
        List<vlocity_cmt__ContractVersion__c> cvsToUpdate = [
            SELECT Id, Name, vlocity_cmt__ContractId__c 
            FROM vlocity_cmt__ContractVersion__c 
            WHERE vlocity_cmt__ContractId__c = :contract.Id 
            WITH SYSTEM_MODE
        ];
        for(vlocity_cmt__ContractVersion__c cv : cvsToUpdate){
            cv.Crt_Effective_End_Date__c = contract.EndDate;
        }
        Database.SaveResult[] results = Database.update(cvsToUpdate, false);

        for (Database.SaveResult sr : results) {
            if (!sr.isSuccess()) {
                for (Database.Error err : sr.getErrors()) {
                    System.debug('Error: ' + err.getMessage());
                }
            }
        }
    }
}