/**
* @description       : 
* @author            : Sumit Otari(Salesforce)
* @group             : 
* @last modified on  : 01-09-2025
* @last modified by  : Sumit Otari(Salesforce)         : 
* Modifications Log
* Ver   Date         Author                            Modification
* 1.0   01-09-2024   Sumit Otari(Salesforce)           Initial Version
* 2.0   25-03-2025   Kalyani Vairagade (LTIM)          Added method to the class to calculate credit segment as part of SF1-1038 
* 3.0	21-05-2025	 Dipayan Chowdhury (LTIM)		   Added method to the class to calculate credit segment value based on OMR value and client segment value
* 4.0	16-05-2025	 Kalyani Vairagade (LTIM)  		   Added method to the class to calculate revenue channel on direct oa based on indirect OA sub type
**/

public with sharing class Crt_AccountRelationship_Service {
    
    public static final String ACCOUNTRECORDTYPE_DIRECT_OPERATION       = 'Crt_RT_Account_Direct_Operation_Account';
    public static final String ACCOUNTRECORDTYPE_INDIRECT_OPERATION     = 'Crt_RT_Account_Indirect_Operation_Account';
    public static final String ACCOUNTRECORDTYPE_BILLING_LEGAL_ENTITY  = 'Crt_RT_Account_Billing_Account_Legal_Entity';
    
    public static final List<String> ACCOUNTRECORDTYPE_OPERATION_LIST   = new List<String>{ACCOUNTRECORDTYPE_DIRECT_OPERATION,ACCOUNTRECORDTYPE_INDIRECT_OPERATION};
    
    public static final String ACCOUNT_TEAM_RECORD_TYPE_CORE            = 'Crt_RT_Account_Team_Core';
    public static final String RELATIONTYPE_MANAGED_BY                  = 'Managed by';
    public static final String RELATION_STATUS_TERMINATED               = 'Terminated';
    public static final String RELATION_STATUS_ACTIVE                   = 'Active';
    public static final String RELATION_STATUS_AWAITING_START           = 'Awaiting Start';
    public static final String ACCOUNT_SUB_TYPE_HOLDCO                  = 'HoldCo’s';
    public static final String ACCOUNT_SUB_TYPE_INDEP_AGENCY            = 'Indep Agencies';
    public static final String ACCOUNT_REVENUE_CHANNEL_DIRECT           = 'Direct';
    public static final String ACCOUNT_REVENUE_CHANNEL_HOLDCO           = 'HoldCo';
    public static final String ACCOUNT_REVENUE_CHANNEL_INDEP_AGENCY     = 'Independent Agency';
    private static final String ACCOUNT_RELATION_TYPE_BILLED_TO         = 'Billed to';
    private static final String DSR_RECORD_TYPE_MARKETING_MANAGEMENT    = 'Crt_RT_Marketing_Management';
    private static final String DSR_RECORD_TYPE_ECLERX_SYNC              = 'Crt_RT_Eclerx_Sync';
    private static final String ACCOUNT_RECORD_TYPE_LEGAL_ENTITY        = 'Crt_RT_Account_Billing_Account_Legal_Entity';
    private static final String CLASS_NAME                              = 'Crt_AccountRelationship_Service';


    /**
    * @description : Method is called on before Insert on Account Relationship to set Relation Status
    * @param : List of Account Relationship Records
    * @return : void
    */
    public static void updateRelationStatusOnInsert(List<Crt_Account_Relationship__c> newAccountRelationshipList){
        
        for(Crt_Account_Relationship__c accRelObj : newAccountRelationshipList){
            if(accRelObj.Crt_End_Date__c < Date.today()){
                accRelObj.Crt_Relation_Status__c = RELATION_STATUS_TERMINATED;
            }
            
            if(accRelObj.Crt_Start_Date__c < Date.today() && accRelObj.Crt_End_Date__c >  Date.today()){
                accRelObj.Crt_Relation_Status__c = RELATION_STATUS_ACTIVE;
            }
        }
        
        
    }
    /**
    * @description : Method is called on before Insert on Account Relationship to set Relation Status based on start date and End date
    * @param : List of Account Relationship Records, Map of old Account Relationship Records
    * @return : void
    */
    public static void updateRelationStatusOnUpdate(List<Crt_Account_Relationship__c> newList,Map<Id,Crt_Account_Relationship__c> oldMap){
        
        
        for(Crt_Account_Relationship__c accRelObj : newList){
            
            Boolean isEndDateChanged             = accRelObj.Crt_End_Date__c != oldMap.get(accRelObj.Id).Crt_End_Date__c;
            Boolean isStartDateChanged           = accRelObj.Crt_Start_Date__c != oldMap.get(accRelObj.Id).Crt_Start_Date__c;
            if(isEndDateChanged && accRelObj.Crt_End_Date__c < Date.today()){
                accRelObj.Crt_Relation_Status__c = RELATION_STATUS_TERMINATED;
            }
            
            if((isStartDateChanged || isEndDateChanged) && (accRelObj.Crt_Start_Date__c < Date.today() && accRelObj.Crt_End_Date__c >  Date.today())){
                accRelObj.Crt_Relation_Status__c = RELATION_STATUS_ACTIVE;
            }
            
        }
        
        
        
    }
    
    
    /**
    * @description : Method is called on After  Insert on Account Relationship to copy Account Team from From Account to To Account
    * @param : List of Account Relationship Records, Map of old Account Relationship Records
    * @return : void
    */
    public static void copyCustATMtoFormAccount(List<Crt_Account_Relationship__c> newAccountRelationshipList){
        
        Set<Id> toAccountIdSet = new Set<Id>();
        Map<Id,Id> toFromAccountMap = new Map<Id,Id>();
        for(Crt_Account_Relationship__c accRelObj : [Select Id,
        Crt_Relation_Type__c,
        Crt_To_Account__c,
        Crt_From_Account__c,
        Crt_From_Account__r.RecordType.DeveloperName,
        Crt_To_Account__r.RecordType.DeveloperName
        From 
        Crt_Account_Relationship__c 
        Where 
        Id IN : newAccountRelationshipList 
        AND 
        Crt_Relation_Type__c = : RELATIONTYPE_MANAGED_BY 
        AND 
        Crt_To_Account__r.RecordType.DeveloperName IN: ACCOUNTRECORDTYPE_OPERATION_LIST
        AND 
        Crt_From_Account__r.RecordType.DeveloperName IN: ACCOUNTRECORDTYPE_OPERATION_LIST WITH SYSTEM_MODE]){{
            
            toAccountIdSet.add(accRelObj.Crt_To_Account__c);
            toFromAccountMap.put(accRelObj.Crt_To_Account__c,accRelObj.Crt_From_Account__c);
            
            
            
        }
    }
    
    Map<Id,List<Crt_Account_Team_Membership__c>> toAccountCustAccTeamMap = Crt_Helper_AccountRelationship.checkDuplicateCustAccTeamList(toAccountIdSet);
    
    List<Crt_Account_Team_Membership__c> newCustAccTeamList = new List<Crt_Account_Team_Membership__c>();
    for(Id toAccId : toAccountCustAccTeamMap.keySet()){
        List<Crt_Account_Team_Membership__c> custAccTeamList = toAccountCustAccTeamMap.get(toAccId); 
        if(custAccTeamList.size() == 1){
            Crt_Account_Team_Membership__c toAccCustAccTeamObj = custAccTeamList[0];
            Crt_Account_Team_Membership__c newAccCustTeamObj   = new Crt_Account_Team_Membership__c(
            RecordTypeId                   = toAccCustAccTeamObj.RecordTypeId,
            Crt_User__c                    = toAccCustAccTeamObj.Crt_User__c,
            Crt_Account__c                 = toFromAccountMap.get(toAccId),
            Crt_Team_Role__c               = toAccCustAccTeamObj.Crt_Team_Role__c,
            Crt_IsValidFor__c              = toAccCustAccTeamObj.Crt_IsValidFor__c,
            Crt_Platfrom__c                = toAccCustAccTeamObj.Crt_Platfrom__c,
            Crt_IsActive__c                = toAccCustAccTeamObj.Crt_IsActive__c,
            Crt_Start_Date__c              = system.Today(),
            Crt_Managed_Agency_Reseller__c = toAccId
            
            );
            newCustAccTeamList.add(newAccCustTeamObj);
        }
        
    }
    try{
        insert as System newCustAccTeamList;
    }catch (Exception e){
        Crt_Helper_LogManager.pushError(e , 'Crt_AccountRelationship_Service', null);
    }
    
}


/**
* @description : Method is called on After  Update on Account Relationship to change the status on account team records 
* @param : List of Account Relationship Records, Map of old Account Relationship Records
* @return : void
*/
public static void updateEndDateOnCustAccTeam(List<Crt_Account_Relationship__c> newList,Map<Id,Crt_Account_Relationship__c> oldMap){
    
    List<Id> updatedAccReltoAccList = new List<Id>();
    List<Id> updatedAccRelFromAccList = new List<Id>();
    
    for(Crt_Account_Relationship__c accRelObj : newList){
        Boolean isRealStatusChanged = accRelObj.Crt_Relation_Status__c != oldMap.get(accRelObj.Id).Crt_Relation_Status__c;
        Boolean isRelStatusIsTerminated = accRelObj.Crt_Relation_Status__c == RELATION_STATUS_TERMINATED;
        
        if(isRealStatusChanged  && isRelStatusIsTerminated){
            updatedAccReltoAccList.add(accRelObj.Crt_To_Account__c);
            updatedAccRelFromAccList.add(accRelObj.Crt_From_Account__c);
            
        }
    }
    
    List<Crt_Account_Team_Membership__c> updateAccTeamList = new List<Crt_Account_Team_Membership__c>();
    for(Crt_Account_Team_Membership__c custaccTeamObj : [Select Id,
    Crt_IsActive__c,
    Crt_End_Date__c
    From 
    Crt_Account_Team_Membership__c 
    Where 
    Crt_Account__c IN: updatedAccRelFromAccList
    AND  
    Crt_Managed_Agency_Reseller__c IN: updatedAccReltoAccList
    AND  
    RecordType.DeveloperName =: ACCOUNT_TEAM_RECORD_TYPE_CORE WITH SYSTEM_MODE]){
        
        custaccTeamObj.Crt_End_Date__c = System.Today();
        updateAccTeamList.add(custaccTeamObj);
        
    }
    try{
        
        update as System updateAccTeamList;
    }catch (Exception e){
        Crt_Helper_LogManager.pushError(e , 'Crt_AccountRelationship_Service', null);
    }
    
    
    
}

	/**
    * @description : Adding this inner class so that credit segmentation could be updated when sales user create a contract version and a link is created between OA and Legal entity 
    * 
    */
    public without sharing class CreditSegmentationUpdater{
        
/**
* @description : SF1-1038 - Method is called on After  Insert update and delete of Account Relationship record to update credit segment on billing legal entity account based on OA client segment
* @param : List of Account Relationship Records, Map of old Account Relationship Records and List of Deleted Account Relationship Records
* @return : void
*/
public void updateLegalEntityCreditSegment(List<Crt_Account_Relationship__c> newList,Map<Id,Crt_Account_Relationship__c> oldMap, List<Crt_Account_Relationship__c> deletedRecords){
    List<Account> legalEntityToUpdate = new List<Account>(); //billing account list to update
    Set<Id> legalEntityIds = getLegalEntityIdsFromRel(newList,oldMap,deletedRecords);
    if (legalEntityIds.isEmpty()) {
        return;
    }
    Boolean isTerminatedBlock=False;
    Map<Id, List<String>> legalEntityToSegments = new Map<Id, List<String>>();
    Map<Id, Decimal> omrMap=new Map<Id,Decimal>();
    for (Crt_Account_Relationship__c ar : [ SELECT  Id,
                                                    Crt_To_Account__c,
                                                    Crt_From_Account__r.Crt_Client_Segment__c,
                                                    Crt_To_Account__r.Crt_Custom_Credit_Segmentation__c,
                                                    Crt_To_Account__r.Crt_Observed_Monthly_Revenue__c
                                            FROM 
                                                    Crt_Account_Relationship__c 
                                            WHERE 
                                                    Crt_To_Account__c IN :legalEntityIds
                                            AND 
                                                    Crt_From_Account__r.RecordType.DeveloperName in: ACCOUNTRECORDTYPE_OPERATION_LIST 
                                            AND
                                                    Crt_To_Account__r.RecordType.DeveloperName  =: ACCOUNTRECORDTYPE_BILLING_LEGAL_ENTITY
                                            AND 
                                                    Crt_Relation_Status__c !=: RELATION_STATUS_TERMINATED
                                           	AND 		
                                           			Crt_To_Account__r.Crt_Custom_Credit_Segmentation__c=:null
    ]) {
        if (!legalEntityToSegments.containsKey(ar.Crt_To_Account__c)) {
            legalEntityToSegments.put(ar.Crt_To_Account__c, new List<String>());
        }
        if(!omrMap.containsKey(ar.Crt_To_Account__c)){
            omrMap.put(ar.Crt_To_Account__c,ar.Crt_To_Account__r.Crt_Observed_Monthly_Revenue__c);
        }
        // Add Client Segment if available
        if (ar.Crt_From_Account__r?.Crt_Client_Segment__c != null) {
            legalEntityToSegments.get(ar.Crt_To_Account__c).add(ar.Crt_From_Account__r.Crt_Client_Segment__c);
        }
    }
    if(!legalEntityToSegments.isEmpty() && legalEntityToSegments.size()>0){
        isTerminatedBlock=true;
        legalEntityToUpdate = prepareLegalEntityForUpdate(legalEntityToUpdate,legalEntityToSegments,omrMap);
    }
    if(!deletedRecords.isEmpty()){
        list<Crt_Account_Relationship__c> arList=[ SELECT  Id,
                                                        Crt_To_Account__c,
                                                        Crt_From_Account__r.Crt_Client_Segment__c,
                                                        Crt_To_Account__r.Crt_Custom_Credit_Segmentation__c,
                                                        Crt_To_Account__r.Crt_Observed_Monthly_Revenue__c
                                                FROM 
                                                        Crt_Account_Relationship__c 
                                                WHERE 
                                                        Crt_To_Account__c IN :legalEntityIds
                                                AND 
                                                        Crt_From_Account__r.RecordType.DeveloperName in: ACCOUNTRECORDTYPE_OPERATION_LIST 
                                                AND
                                                        Crt_To_Account__r.RecordType.DeveloperName  =: ACCOUNTRECORDTYPE_BILLING_LEGAL_ENTITY
                                                  ];
        if(arList.isEmpty()){
            for(Account acc: [SELECT id,Crt_Credit_Segmentation__c,Crt_Observed_Monthly_Revenue__c,Crt_Custom_Credit_Segmentation__c FROM Account WHERE Id IN:legalEntityIds]){
                acc.Crt_Credit_Segmentation__c=null;
                legalEntityToUpdate.add(acc);
            }
        }
    }if(!isTerminatedBlock){
        for(Account acc: [SELECT id,Crt_Credit_Segmentation__c,Crt_Observed_Monthly_Revenue__c,Crt_Custom_Credit_Segmentation__c FROM Account WHERE Id IN:legalEntityIds]){
            acc.Crt_Credit_Segmentation__c=null;
            legalEntityToUpdate.add(acc);
        }
    }
    try{
        Database.update(legalEntityToUpdate,false,System.AccessLevel.SYSTEM_MODE);
        //update as System legalEntityToUpdate;
    }catch (Exception e){
        Crt_Helper_LogManager.pushError(e , 'Crt_AccountRelationship_Service', null);
    }
}

/**
* @description : SF1-1038 - Method to prepare Legal Entity Account to update credit segment with hightest value
* @param : List of legal entity Account Records, Map of legal entity Account and client segment of Operational account
* @return : List Account
*/
private List<Account> prepareLegalEntityForUpdate(List<Account> legalEntityToUpdate, Map<Id, List<String>> legalEntityToSegments,Map<Id,Decimal> omrMap){
        Map<String, String>  clientSegToCreditSegMap = new Map<String, String>();
        Map<String, Integer> clientSegmentPriorityMap = new Map<String, Integer>();
    	Map<String, String> clientSegmentToDevName= new Map<String, String>();
        for (Crt_ClientSegment_and_CreditSegmentation__mdt mapping : Crt_ClientSegment_and_CreditSegmentation__mdt.getAll().values()){
            clientSegToCreditSegMap.put(mapping.Crt_Client_Segment__c, mapping.Crt_Credit_Segmentation__c);
            clientSegmentPriorityMap.put(mapping.Crt_Client_Segment__c, Integer.valueOf(mapping.Crt_Priority__c));
            clientSegmentToDevName.put(mapping.Crt_Client_Segment__c, mapping.DeveloperName);
        }
        
            for (Id legalEntityId : legalEntityToSegments.keySet()) {
                List<String> segments = legalEntityToSegments.get(legalEntityId);
                String highestSegment = null;
                
                // Determine highest segment based on priority order
                for (String segment : segments) {
                    if (clientSegmentPriorityMap.containsKey(segment)) {
                        if (highestSegment == null || clientSegmentPriorityMap.get(segment) > clientSegmentPriorityMap.get(highestSegment)) {
                            highestSegment = segment;
                        }
                    }
                }
                legalEntityToUpdate.add(new Account(Id = legalEntityId, Crt_Credit_Segmentation__c = determineCreditSegmentation(clientSegmentToDevName.get(highestSegment),omrMap.get(legalEntityId))));
            }
    return legalEntityToUpdate;
}

/**
* @description : SF1-1038 - Method to collect legal Entity Ids after insert, after update and after delete on relation record
* @param : List of New account relationship Records, Map of legal entity Account and client segment of Operational account and List of deleted Account relation Records
* @return : Set of account Id
*/
private Set<Id> getLegalEntityIdsFromRel(List<Crt_Account_Relationship__c> newList,Map<Id,Crt_Account_Relationship__c> oldMap, List<Crt_Account_Relationship__c> deletedRecords){
    Set<Id> legalEntityIds = new Set<Id>();
    // Process after Insert &  after Update records to Capture Billing legal Account IDs
    if(!newList.isEmpty() && newList.size()>0){
        for(Crt_Account_Relationship__c newAccRelObj : newList){
            Crt_Account_Relationship__c oldRec = oldMap.get(newAccRelObj.Id);
            Boolean isNewRecord = oldRec == null && (newAccRelObj.Crt_From_Account__c!=null && newAccRelObj.Crt_To_Account__c!=null);
            Boolean isChangeRelationship = oldRec != null && (newAccRelObj.Crt_Relation_Status__c != oldRec.Crt_Relation_Status__c);
            if(isNewRecord || isChangeRelationship || newAccRelObj.Crt_To_Account__r.Crt_Custom_Credit_Segmentation__c==null){
                legalEntityIds.add(newAccRelObj.Crt_To_Account__c);
            }
        }
    }

    // Process after Delete record to Capture Billing legal Account IDs
    if(!deletedRecords.isEmpty() && deletedRecords.size()>0){
        for (Crt_Account_Relationship__c delRec : deletedRecords) {
            if (delRec.Crt_From_Account__c != null && delRec.Crt_To_Account__c != null) {
                legalEntityIds.add(delRec.Crt_To_Account__c);
            }
        }
    }
    return legalEntityIds;
}
    /**
	* @description : SF1-989 - Method to determine credit segment value based on OMR value and client segment value
	* @param : String clientSegment from OA,OMR value from Legal Entity Account
	* @return : Credit Segment value
	*/
    public String determineCreditSegmentation(String clientSegment, Decimal omrValue){
        Map<String, Crt_Credit_Segmentation_and_OMR_Mapping__mdt> omrMap=Crt_Credit_Segmentation_and_OMR_Mapping__mdt.getAll();
        //Determine match from OMR value
        Crt_Credit_Segmentation_and_OMR_Mapping__mdt omrMatch;
        for(Crt_Credit_Segmentation_and_OMR_Mapping__mdt seg: omrMap.values()){
            if(omrValue>seg.Crt_Min_Value__c && (seg.Crt_Max_Value__c==null || omrValue<=seg.Crt_Max_Value__c)){
                omrMatch=seg;
                break;
            }
        }
        //Load all client segment mappings
        Map<String, Crt_ClientSegment_and_CreditSegmentation__mdt> clientMap=Crt_ClientSegment_and_CreditSegmentation__mdt.getAll();
        //Get Client segment record
        Crt_ClientSegment_and_CreditSegmentation__mdt clientSeg=clientMap.get(clientSegment);
        Crt_Credit_Segmentation_and_OMR_Mapping__mdt clientSegMatch;
        if(clientSeg!=null){
            clientSegMatch=omrMap.get(clientSeg.Crt_Credit_Segmentation__c);
        }
        
        //Compare and return the segmentation with higher priority
        if(omrMatch!=null && clientSegMatch!=null){
            return (omrMatch.Crt_Priority__c>=clientSegMatch.Crt_Priority__c)
                	? omrMatch.Crt_Credit_Segmentation__c
                	:clientSegMatch.Crt_Credit_Segmentation__c;
        }else if(omrMatch!=null){
            return omrMatch.Crt_Credit_Segmentation__c;
        }else if(clientSegMatch!=null){
            return clientSegMatch.Crt_Credit_Segmentation__c;
        }
        return null;
    }
}

/**
* @description : SF1-22748 - Method is called on After Insert update and delete of Account Relationship record to calculate revenue channel on Direct OA
* @param : List of Account Relationship Records, Map of old Account Relationship Records and List of Deleted Account Relationship Records
* @return : void
*/
public static void calculateRevenueChannelOnAccount(List<Crt_Account_Relationship__c> newList,Map<Id, Crt_Account_Relationship__c> oldMap,List<Crt_Account_Relationship__c> deletedRecords) {
    //get from account records
    Set<Id> fromAccountIds = getFormAccountIdFromRelation(newList,oldMap,deletedRecords);

    // if from account records are empty then return back
    if (fromAccountIds.isEmpty()) {
        return;
    }
    
    // Query active manage by relationships to create subtypes and current revenue channel map
    Map<Id, Set<String>> accountSubtypes = new Map<Id, Set<String>>();
    Map<Id, String> currentRevChannels = new Map<Id, String>();
    
    for (Crt_Account_Relationship__c rel : [
                                            SELECT Crt_From_Account__c,
                                            Crt_From_Account__r.Crt_Revenue_Channel__c,
                                            Crt_To_Account__r.Crt_Client_Sub_type__c
                                            FROM Crt_Account_Relationship__c
                                            WHERE Crt_From_Account__c IN :fromAccountIds
                                            AND Crt_Relation_Status__c = : RELATION_STATUS_ACTIVE
                                            AND Crt_Relation_Type__c = : RELATIONTYPE_MANAGED_BY
                                            AND Crt_From_Account__r.RecordType.DeveloperName = : ACCOUNTRECORDTYPE_DIRECT_OPERATION
                                            AND Crt_To_Account__r.RecordType.DeveloperName = : ACCOUNTRECORDTYPE_INDIRECT_OPERATION
                                            WITH SYSTEM_MODE
    ]) {
        if (!accountSubtypes.containsKey(rel.Crt_From_Account__c)) {
            accountSubtypes.put(rel.Crt_From_Account__c, new Set<String>());
            currentRevChannels.put(rel.Crt_From_Account__c, rel.Crt_From_Account__r.Crt_Revenue_Channel__c);
        }
        
        if (rel.Crt_To_Account__r.Crt_Client_Sub_type__c != null) {
            accountSubtypes.get(rel.Crt_From_Account__c).add(rel.Crt_To_Account__r.Crt_Client_Sub_type__c);
        }
    }
   
    // build accounts to update
    List<Account> accountsToUpdate=buildAccountsToUpdateRevChannel(fromAccountIds,accountSubtypes,currentRevChannels);
    
    // update accounts
    if (!accountsToUpdate.isEmpty()) {
        try {
            update as System accountsToUpdate;
        } catch (Exception e) {
            Crt_Helper_LogManager.pushError(e, 'Crt_AccountRelationship_Service', null);
        }
    }
}

/**
* @description : SF1-22748 - Method is to collect from account id from Account Relationship record to calculate revenue channel on Direct OA
* @param : List of Account Relationship Records, Map of old Account Relationship Records and List of Deleted Account Relationship Records
* @return : Id of account relationship records
*/
private static Set<Id> getFormAccountIdFromRelation(List<Crt_Account_Relationship__c> newList,Map<Id, Crt_Account_Relationship__c> oldMap,List<Crt_Account_Relationship__c> deletedRecords){
    Set<Id> fromAccountIds = new Set<Id>();
    
    // for new and update senarios collect from account ids 
    if(!newList.isEmpty()){
        for (Crt_Account_Relationship__c rel : newList) {
            Crt_Account_Relationship__c oldRel = oldMap.get(rel.Id);
            Boolean isNew = oldRel == null;
            Boolean isStatusChanged = oldRel != null && rel.Crt_Relation_Status__c != oldRel.Crt_Relation_Status__c;
            
            if (isNewOrOldManageByReltionship(rel,oldRel)){
                fromAccountIds.add(rel.Crt_From_Account__c);
            }
        }
    }
    
    // for delete senario collect from account ids
    if(!deletedRecords.isEmpty()){
        for (Crt_Account_Relationship__c rel : deletedRecords) {
            if (rel.Crt_From_Account__c != null && rel.Crt_To_Account__c != null && rel.Crt_Relation_Type__c == RELATIONTYPE_MANAGED_BY) {
                fromAccountIds.add(rel.Crt_From_Account__c);
            }
        }
    }
    return fromAccountIds;
}

/**
* @description : SF1-22748 - Method is to check is managed by and new or updated record
* @param :  Account Relationship Records and old Account Relationship Records 
* @return : true or false of account relationship records
*/
private static Boolean isNewOrOldManageByReltionship(Crt_Account_Relationship__c rel, Crt_Account_Relationship__c oldRel) {
    return rel.Crt_Relation_Type__c == RELATIONTYPE_MANAGED_BY && (oldRel == null || rel.Crt_Relation_Status__c != oldRel.Crt_Relation_Status__c);
}

/**
* @description : SF1-22748 - Method is to build accounts to upadate revenue channel
* @param :  From account ids, sub types related to indirect accounts and current revenue channel
* @return : List<Account> to update
*/
private static  List<Account> buildAccountsToUpdateRevChannel(Set<Id> fromAccountIds,Map<Id, Set<String>> accountSubtypes,Map<Id, String> currentRevChannels ) {
    // Build account list to update 
    List<Account> accountsToUpdate = new List<Account>();
    
    for (Id fromId : fromAccountIds) {
        Set<String> subtypes = accountSubtypes.get(fromId);
        String newChannel = ACCOUNT_REVENUE_CHANNEL_DIRECT;// default value as direct 
        
        // if sub types and update revenue channel
        if (subtypes != null) {
            if (subtypes.contains(ACCOUNT_SUB_TYPE_HOLDCO)) { // if sub types contains hold co then update hold co in revenue channel
                newChannel = ACCOUNT_REVENUE_CHANNEL_HOLDCO;
            } else if (subtypes.contains(ACCOUNT_SUB_TYPE_INDEP_AGENCY)) { // if sub types contains indep agency if no hold is there then update indepdent agency in revenue channel
                newChannel = ACCOUNT_REVENUE_CHANNEL_INDEP_AGENCY;
            }
        }
        
        // if current revenue channel value is not equal to calculated channel then only update
        if (currentRevChannels.get(fromId) != newChannel){ 
            accountsToUpdate.add(new Account(Id = fromId, Crt_Revenue_Channel__c = newChannel));
        }
    }
    return accountsToUpdate;
}

/**
* @description  : SF1-28998 - Method is to build the Downstream request for Eclerx to update KYC details when relation is created between legal entity and Direct OA
* @param        : List of Account Relationship Records
* @return       : void
*/
public static void invokeEclerx(List<Crt_Account_Relationship__c> newAccountRelationshipList) {
    List<Database.SaveResult> saveResults = new List<Database.SaveResult>();
    // Input validation
    if (newAccountRelationshipList == null || newAccountRelationshipList.isEmpty()) return;
    
    try {
        // Get applicable records for DSR creation
        List<Crt_Account_Relationship__c> applicableRelationships = filterApplicableRelationships(newAccountRelationshipList);
        if (applicableRelationships.isEmpty()) return;
        // Build downstream requests
        List<Crt_Downstream_Request__c> downstreamRequests = createDownstreamRequests(applicableRelationships);
        // Insert Downstream Requests
        if (!downstreamRequests.isEmpty()) {
            saveResults = Database.insert(downstreamRequests, false);
            processInsertResults(saveResults);
        }
    } catch (Exception ex) {
        Crt_Helper_LogManager.pushError(ex, CLASS_NAME, 'invokeEclerx'); Crt_Helper_LogManager.flush(); 
    }
}

/**
* @description: Filter relationships that are of type 'Billed to' for DSR creation
* @param relationships: List of Account Relationship records
* @return: Filtered list of applicable relationships
*/
private static List<Crt_Account_Relationship__c> filterApplicableRelationships(List<Crt_Account_Relationship__c> relationships) {

    // Collect relationship Ids from input
    Set<Id> relIds = new Set<Id>();
    for (Crt_Account_Relationship__c r : relationships) {
        if (r.Id != null) relIds.add(r.Id);
    }

    if (relIds.isEmpty()) return new List<Crt_Account_Relationship__c>();
    // Return filtered relationships
    return [
        SELECT Id, Crt_From_Account__c, Crt_To_Account__c, Crt_Relation_Type__c,
               Crt_From_Account__r.Crt_Qualification_Status__c, Crt_From_Account__r.RecordType.DeveloperName
        FROM Crt_Account_Relationship__c
        WHERE Id IN :relIds
          AND Crt_Relation_Type__c = :ACCOUNT_RELATION_TYPE_BILLED_TO
          AND Crt_From_Account__r.Crt_Qualification_Status__c = null
          AND Crt_From_Account__r.RecordType.DeveloperName = :ACCOUNTRECORDTYPE_DIRECT_OPERATION
          AND Crt_To_Account__r.RecordType.DeveloperName = :ACCOUNT_RECORD_TYPE_LEGAL_ENTITY
          WITH SYSTEM_MODE
    ];
}

/**
* @description: Build Downstream Request records for eligible relationships
* @param relationships: List of Account Relationship records
* @param accountMap: Map of Account ID to Account record
* @return: List of Crt_Downstream_Request__c records ready for insert
*/
private static List<Crt_Downstream_Request__c> createDownstreamRequests(List<Crt_Account_Relationship__c> relationships) {
    List<Crt_Downstream_Request__c> requests = new List<Crt_Downstream_Request__c>();
    Id eClerxSyncRTId = Schema.SObjectType.Crt_Downstream_Request__c.getRecordTypeInfosByDeveloperName().get(DSR_RECORD_TYPE_ECLERX_SYNC).getRecordTypeId();
    if (eClerxSyncRTId == null) return requests;
    Map<Id, Account> directOAToServiceAccMap = getLatestServiceAccountByOperationAccount(relationships);
    for (Crt_Account_Relationship__c rel : relationships) {
        Crt_Downstream_Request__c dsr = new Crt_Downstream_Request__c(
                                            RecordTypeId = eClerxSyncRTId,
                                            Crt_LegalEntity__c = rel.Crt_To_Account__c,
                                            Crt_Operations_Account__c = rel.Crt_From_Account__c,
                                            Crt_Service_Account__c = directOAToServiceAccMap.get(rel.Crt_From_Account__c)?.Id,
                                            Crt_Account_Relationship__c = rel.Id,
                                            Crt_Object__c = 'Account Relationship',
                                            Crt_Type__c = 'KYC Verification',
                                            Crt_Operation__c = 'Send',
                                            Crt_Status__c = 'In progress'
                                        );
        requests.add(dsr);
    }
    return requests;
}


private static Map<Id, Account> getLatestServiceAccountByOperationAccount(List<Crt_Account_Relationship__c> relationshipList) {

    Map<Id, Account> operationToServiceAccountMap = new Map<Id, Account>();
    Set<Id> operationAccountIds = new Set<Id>();

    for(Crt_Account_Relationship__c relRecord : relationshipList) {
        if (relRecord.Crt_From_Account__c != null) {
            operationAccountIds.add(relRecord.Crt_From_Account__c);
        }
    }

    if (operationAccountIds.isEmpty()) return operationToServiceAccountMap;
    
    List<Account> serviceAccounts = [
        SELECT Id,
                Name,
                ParentId,
                CreatedDate
        FROM Account
        WHERE ParentId IN :operationAccountIds
        ORDER BY ParentId, CreatedDate DESC
    ];
    
    for (Account sa : serviceAccounts) {
        if (!operationToServiceAccountMap.containsKey(sa.ParentId)) {
            operationToServiceAccountMap.put(sa.ParentId, sa);
        }
    }

    return operationToServiceAccountMap;
}

/**
* @description Processes the results from a Database.insert operation and logs any errors.
* @param saveResults List of Database.SaveResult from the insert operation
*/
private static void processInsertResults(List<Database.SaveResult> saveResults) {
    for (Database.SaveResult sr : saveResults) {
        if (!sr.isSuccess()) {
            for (Database.Error err : sr.getErrors()) {
                Crt_Helper_LogManager.pushError('Status Code: ' + err.getStatusCode() +'; Error Fields: ' + String.valueOf(err.getFields()) + '; Error Message: ' + err.getMessage(), CLASS_NAME, sr.getId());
            }
        }
    } Crt_Helper_LogManager.flush();
}

//   /**
//  * @description : Method is called on from Insert of Custom Account Team Memebership to create Customer Account Team Memebership based on Account relationship
//  * @param : Sets of Accont Id, List of Cust account team memebership
//  * @return : void
// */
// public static void insertCustAccTeambyRelationShip(Set<Id> agencyAccIdList, List<Crt_Account_Team_Membership__c> currentCustAccTeamList){
//     try{
//         List<Crt_Account_Team_Membership__c> newCustTeamRelList = new List<Crt_Account_Team_Membership__c>();

//         if(agencyAccIdList.isEmpty()){
//             return;
//         }

//         Map<Id,List<Crt_Account_Team_Membership__c>> toAccountCustAccTeamMap = Crt_Helper_AccountRelationship.checkDuplicateCustAccTeamList(agencyAccIdList);

//         Map<Id,List<Crt_Account_Relationship__c>> toAccountRelListMap        = Crt_Helper_AccountRelationship.getAccountRelationshipList(agencyAccIdList);

//         for(Crt_Account_Team_Membership__c   cusAccTeamObj :currentCustAccTeamList){

//             List<Crt_Account_Team_Membership__c> custAccTeamList = toAccountCustAccTeamMap.get(cusAccTeamObj.Crt_Account__c);

//             if(!toAccountRelListMap.isEmpty() && custAccTeamList != Null && custAccTeamList.size() == 1 && agencyAccIdList.contains(cusAccTeamObj.Crt_Account__c)){
//                 for(Crt_Account_Relationship__c accRelObj : toAccountRelListMap.get(cusAccTeamObj.Crt_Account__c)){
//                         Crt_Account_Team_Membership__c cusAccTeam = new Crt_Account_Team_Membership__c(
//                             RecordTypeId                   = cusAccTeamObj.RecordTypeId,
//                             Crt_User__c                    = cusAccTeamObj.Crt_User__c,
//                             Crt_Account__c                 = accRelObj.Crt_From_Account__c,
//                             Crt_Team_Role__c               = cusAccTeamObj.Crt_Team_Role__c,
//                             Crt_IsValidFor__c              = cusAccTeamObj.Crt_IsValidFor__c,
//                             Crt_Platfrom__c                = cusAccTeamObj.Crt_Platfrom__c,
//                             Crt_IsActive__c                = cusAccTeamObj.Crt_IsActive__c,
//                             Crt_Start_Date__c              = system.Today(),
//                             Crt_Managed_Agency_Reseller__c = cusAccTeamObj.Crt_Account__c

//                         );
//                         newCustTeamRelList.add(cusAccTeam);
//                 }
//             }
//         }
//         Upsert as System newCustTeamRelList;
//     }catch (Exception e){
//         Crt_Helper_LogManager.pushError(e , 'Crt_AccountRelationship_Service', null);
//     }


// }


//   /**
//  * @description : Method is called on from update of Custom Account Team Memebership to update Customer Account Team Memebership based on Account relationship
//  * @param : Sets of Accont Id, List of Cust account team memebership
//  * @return : void
// */
// public static void updateCustAccTeambyRelationShip(Set<Id> inactiveAgencyAccIdList, List<Crt_Account_Team_Membership__c> currentCustAccTeamList){
//     try{


//         List<Crt_Account_Team_Membership__c> updatedManagedAccteamList = new List<Crt_Account_Team_Membership__c>();

//         if(inactiveAgencyAccIdList.isEmpty()){
//             return;
//         }

//         Map<Id,List<Crt_Account_Team_Membership__c>> toAccountCustAccTeamMap = Crt_Helper_AccountRelationship.checkDuplicateCustAccTeamList(inactiveAgencyAccIdList);

//         Map<Id,List<Crt_Account_Team_Membership__c>> managedCustAccTeamMap = new Map<Id,List<Crt_Account_Team_Membership__c>>();

//         for(Crt_Account_Team_Membership__c  managedCustAccTeamObj : [ Select Id,
//                                                                             Crt_IsActive__c,
//                                                                             Crt_End_Date__c,
//                                                                             Crt_Account__c,
//                                                                             Crt_Managed_Agency_Reseller__c
//                                                                         From 
//                                                                             Crt_Account_Team_Membership__c 
//                                                                         Where 
//                                                                             Crt_Managed_Agency_Reseller__c IN: inactiveAgencyAccIdList WITH SYSTEM_MODE]){

//             List<Crt_Account_Team_Membership__c> managedCustAccTeamList = managedCustAccTeamMap.get(managedCustAccTeamObj.Crt_Managed_Agency_Reseller__c) != null ? managedCustAccTeamMap.get(managedCustAccTeamObj.Crt_Managed_Agency_Reseller__c) : new List<Crt_Account_Team_Membership__c>();
//             managedCustAccTeamList.add(managedCustAccTeamObj);
//             managedCustAccTeamMap.put(managedCustAccTeamObj.Crt_Managed_Agency_Reseller__c,managedCustAccTeamList);

//         }
//         for(Crt_Account_Team_Membership__c   cusAccTeamObj :currentCustAccTeamList){
//             List<Crt_Account_Team_Membership__c> custAccTeamList = toAccountCustAccTeamMap.get(cusAccTeamObj.Crt_Account__c);
//             if(custAccTeamList.size() == 1 && inactiveAgencyAccIdList.contains(cusAccTeamObj.Crt_Account__c)){
//                 for(Crt_Account_Team_Membership__c  managedCustAccTeamObj : managedCustAccTeamMap.get(cusAccTeamObj.Crt_Account__c)){
//                     managedCustAccTeamObj.Crt_End_Date__c = system.Today();
//                     updatedManagedAccteamList.add(managedCustAccTeamObj);
//                 }
//             }
//         }

//         Update as System updatedManagedAccteamList;  
//     }catch (Exception e){
//         Crt_Helper_LogManager.pushError(e , 'Crt_AccountRelationship_Service', null);
//     }


// }
}