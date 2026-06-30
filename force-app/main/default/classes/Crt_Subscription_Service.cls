/**
* @description       : Service Class for Subscription Trigger that handles subscription-related operations including:
*                      - Publishing user portfolio events for active subscriptions
*                      - Managing subscription contact relationships
*                      - Handling send bill option updates
*                      - Processing subscription contact relationships (SCR) based on billing preferences
* @author            : Madhu Mundra(Salesforce)
* @group             : Subscription Management
* @created on        : 03-13-2025
* @last modified on  : 03-13-2025
* @last modified by  : Madhu Mundra(Salesforce)
* @last modified on  : 12-31-2025
* @last modified by  : Gaurav K(LTIM-QTC)
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | April 22, 2026 |  Subhashish [LTM]  | SF1-28583 - Added calculateAndApplyBillingGroupId 
**/

public inherited sharing class Crt_Subscription_Service {
    private static final String CLASS_NAME = 'Crt_Subscription_Service';
    private static Map<Id, List<AccountTeamMember>> opAccIdToATMList = new Map<Id, List<AccountTeamMember>>();
    private static List<String> uuidList = new List<String>();
    @testVisible private static List<Crt_User_Portfolio_Create_Event__e> createEventsListToPublish = new List<Crt_User_Portfolio_Create_Event__e>();

    private static final Id DIRECT_OPERATIONAL_ACCOUNT_RT_ID  = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
    private static final Id INDIRECT_OPERATIONAL_ACCOUNT_RT_ID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Indirect_Operation_Account').getRecordTypeId();
    private static final Id BILLING_ACCOUNT_LEGAL_ENTITY_RT_ID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Billing_Account_Legal_Entity').getRecordTypeId();
    private static final Id DIRECT_SERVICE_ACCOUNT_RT_ID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Service_Account').getRecordTypeId();

    private static final String CLIENT_ONLY     = 'Client only';
    private static final String AGENCY_ONLY     = 'Agency Only';
    private static final String CLIENT_N_AGENCY = 'Client & Agency';
    private static final String SUBS_STATUS_ACTIVE = 'Active';
    private static final String SUBS_STATUS_TERMINATED = 'Terminated';

    public static void publishUserPortfolioEventForActiveSubs(Map<Id,vlocity_cmt__Subscription__c> oldMap, List<vlocity_cmt__Subscription__c> newList){
        List<vlocity_cmt__Subscription__c> activeSubList = new List<vlocity_cmt__Subscription__c>();
        Map<Id,Id> idVsOpAccIdMap = new Map<Id,Id>();
        Set<Id> serviceAccIds = new Set<Id>();
        
        for(vlocity_cmt__Subscription__c sub : newList){
            Boolean isValidSub = oldMap.get(sub.Id).Crt_Integration_Status__c!= Label.Crt_Integration_Status_Active &&
                sub.Crt_Integration_Status__c == Label.Crt_Integration_Status_Active && 
                sub.vlocity_cmt__Status__c != Label.Crt_Subscription_Status_Terminated &&
                sub.vlocity_cmt__Status__c != Label.Crt_Subscription_Status_Cancelled; 
            
            if(isValidSub){
                activeSubList.add(sub);
                idVsOpAccIdMap.put(sub.Id,sub.vlocity_cmt__AccountId__c);
                serviceAccIds.add(sub.Crt_Service_Account__c);
            }
        }
        
        if(!activeSubList.isEmpty()){
            List<AccountTeamMember> atmRelatedFieldRecords = Crt_Helper_Subscription.getAccountTeamMemberList(idVsOpAccIdMap.values());
            for(AccountTeamMember atm: atmRelatedFieldRecords){
                if (!opAccIdToATMList.containsKey(atm.AccountId)) {
                    opAccIdToATMList.put(atm.AccountId , new List<AccountTeamMember>());
                }
                opAccIdToATMList.get(atm.AccountId).add(atm);
            }
            
            if(!opAccIdToATMList.isEmpty()) {
                Map<Id, Account> serviceAccIdToRecordMap = new Map<Id, Account>([SELECT Id, Crt_Platform__c , Crt_Platform_ID__c, ParentId 
                                                                                 FROM Account
                                                                                 WHERE Id IN :serviceAccIds WITH SYSTEM_MODE]);
                prepareDataForUserPortfolioEvent(activeSubList,serviceAccIdToRecordMap);
            }
        }
    }
    
    public static void  prepareDataForUserPortfolioEvent(List<vlocity_cmt__Subscription__c> activeSubList,Map<Id, Account> serviceAccIdToRecordMap){
        for(vlocity_cmt__Subscription__c sub : activeSubList){
            for(AccountTeamMember atm: opAccIdToATMList.get(sub.vlocity_cmt__AccountId__c)){
                Crt_User_Portfolio_Create_Event__e eventRecord = Crt_Helper_AccountTeamMember.createEvent(atm, serviceAccIdToRecordMap.get(sub.Crt_Service_Account__c));
                eventRecord.Crt_Operation__c = 'Create';
                createEventsListToPublish.add(eventRecord);
                uuidList.add(eventRecord.EventUuid);
            }
        }
        publishCreateEventList(createEventsListToPublish);
    }
    
    public static void publishCreateEventList(List<Crt_User_Portfolio_Create_Event__e> createEventsListToPublish){
        List<Database.SaveResult> results = new list<Database.SaveResult>();
        try {
            if(!createEventsListToPublish.isEmpty()) {
                results = EventBus.publish(createEventsListToPublish);
            }
            Crt_Util_AccountTeammember.processResults(results,CLASS_NAME,String.join(uuidList, ','));
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(uuidList, ','));
        }
    }
    
    public static void handleSendBillOptionUpdate(List<vlocity_cmt__Subscription__c> newList, Map<Id,vlocity_cmt__Subscription__c> oldMap){
        List<vlocity_cmt__Subscription__c> eligibleSubscriptions = new List<vlocity_cmt__Subscription__c>();
        
        for (vlocity_cmt__Subscription__c sub : newList) {
            
            Boolean isStatusValid = sub.vlocity_cmt__Status__c != Label.Crt_Subscription_Status_Terminated 
                && sub.vlocity_cmt__Status__c != Label.Crt_Subscription_Status_Cancelled;
            Boolean isIntegrationStatusActive = sub.Crt_Integration_Status__c == Label.Crt_Integration_Status_Active;
            
            if(isStatusValid && isIntegrationStatusActive && sub.vlocity_cmt__Status__c != oldMap.get(sub.Id).vlocity_cmt__Status__c){
                eligibleSubscriptions.add(sub);
            }
            if (isStatusValid && isIntegrationStatusActive && sub.Crt_Send_Bill_Option__c != oldMap.get(sub.Id).Crt_Send_Bill_Option__c) {
                eligibleSubscriptions.add(sub);
            }
        }
        
        if (!eligibleSubscriptions.isEmpty()) {
            processSCRForSubscriptions(eligibleSubscriptions);
        }
    }
    
    public static void processSCRForSubscriptions(List<vlocity_cmt__Subscription__c> eligibleSubscriptions) {
        List<Crt_Subscription_Contact_Relationship__c> scrToDelete = new List<Crt_Subscription_Contact_Relationship__c>();
        
        Set<Id> subIds = new Set<Id>();        
        
        Set<Id> accountIdSet = new Set<Id>();
        //Set<String> contractedOAAgencySet = new Set<String>();
        Map<Id,List<Id>> accVsSubListMap = new  Map<Id,List<Id>>();
        List<Id> subIdsForLogs = new List<Id>();
        List<vlocity_cmt__Subscription__c> subs = [
            SELECT Id, Name, vlocity_cmt__AccountId__c, Crt_Send_Bill_Option__c, Crt_Integration_Status__c,
                   vlocity_cmt__Status__c, Crt_Contract_Version__c,Crt_Contract_Version__r.CRT_QuoteId__r.AccountId,
                   Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c,
                   Crt_Contracted_OA_Agency__c, Crt_Contracted_Agency__c,Crt_Contract_Version__r.Crt_Send_Bill_Option__c,vlocity_cmt__BillingAccountId__c,
                   Crt_Service_Account__c,Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c
            FROM vlocity_cmt__Subscription__c
            WHERE Id IN :new Map<Id, vlocity_cmt__Subscription__c>(eligibleSubscriptions).keySet()
        ];
        // Step 2: Process based on Crt_Send_Bill_Option__c
        
        for (vlocity_cmt__Subscription__c sub : subs) {
            if (sub.Crt_Send_Bill_Option__c == CLIENT_ONLY || sub.Crt_Send_Bill_Option__c == CLIENT_N_AGENCY) {
                subIds.add(sub.Id);
                accountIdSet.add(sub.vlocity_cmt__AccountId__c);
                accountIdSet.add(sub.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId);
                createAccVsSubListMap(accVsSubListMap,sub.vlocity_cmt__AccountId__c,sub.Id);
                createAccVsSubListMap(accVsSubListMap,sub.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId,sub.Id);
                Id clientLE = sub.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c;
                Id clientAccId = (clientLE != null) ? clientLE : sub.vlocity_cmt__AccountId__c; // fallback OA
                if (clientAccId != null) {
                    accountIdSet.add(clientAccId);
                    createAccVsSubListMap(accVsSubListMap, clientAccId, sub.Id);
                }
            }
            
            if (sub.Crt_Send_Bill_Option__c == AGENCY_ONLY || sub.Crt_Send_Bill_Option__c == CLIENT_N_AGENCY) {
                subIds.add(sub.Id);
                accountIdSet.add(sub.Crt_Contracted_OA_Agency__c);
                accountIdSet.add(sub.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c);
                createAccVsSubListMap(accVsSubListMap,sub.Crt_Contracted_OA_Agency__c,sub.Id);
                createAccVsSubListMap(accVsSubListMap,sub.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c,sub.Id);
                Id agencyLE = sub.Crt_Contracted_Agency__c;
                Id agencyAccId = (agencyLE != null) ? agencyLE : sub.Crt_Contracted_OA_Agency__c; // fallback OA
                if (agencyAccId  != null) {
                    accountIdSet.add(agencyAccId );
                    createAccVsSubListMap(accVsSubListMap, agencyAccId, sub.Id);
                }
            }
        }
        // Step 1: Delete existing SCRs
        Crt_SubContactRelation_Service.skipBillContactDRCreation = true; // Set flag to skip unnecessary downstream request creation for billing contact role in SCR processing
        scrToDelete = [SELECT Id FROM Crt_Subscription_Contact_Relationship__c WHERE Crt_Subscription__c IN :subIds];
        deleteExistingSCRs(scrToDelete);
        Set<AccountContactRelation> relevantACRList = getAccountContactRelation(accountIdSet);
        Map<Id, AccountContactRelation> relevantACRMap = new Map<Id, AccountContactRelation>();
        for (AccountContactRelation acr : relevantACRList) relevantACRMap.put(acr.Id, acr);
        //Crt_Service_AccountContactRelation.processACRForBillContactRole(relevantACRMap,null);
        buildAndInsertSCRList(relevantACRList,accVsSubListMap,subIdsForLogs);
        Crt_SubContactRelation_Service.skipBillContactDRCreation = false; // Reset flag after SCR processing is done
        
    }
    // Check for SCR duplicates in the map
    private static void createAccVsSubListMap(Map<Id,List<Id>> accVsSubListMap, Id accountOrAgencyId,Id subId) {
        if (!accVsSubListMap.containsKey(accountOrAgencyId)) {
            accVsSubListMap.put(accountOrAgencyId, new List<Id>());
        }
        accVsSubListMap.get(accountOrAgencyId).add(subId);
    }
    
    private static void deleteExistingSCRs(List<Crt_Subscription_Contact_Relationship__c> scrToDelete) {
        List<Database.DeleteResult> results = Database.delete(scrToDelete , false);
        for(Database.DeleteResult loopResult : results){
            if(!loopResult.isSuccess()){
                Crt_Helper_LogManager.pushDataBaseError(loopResult.getErrors(), CLASS_NAME, loopResult.getId());
            }
        }
    }
    
    
    private static Set<AccountContactRelation> getAccountContactRelation(Set<Id> accountIdSet) {
        Set<AccountContactRelation> relevantACRList = new Set<AccountContactRelation>();
        if (accountIdSet == null || accountIdSet.isEmpty()) return relevantACRList;

        Set<Id> allowedRtIds = new Set<Id>{
                DIRECT_OPERATIONAL_ACCOUNT_RT_ID,
                INDIRECT_OPERATIONAL_ACCOUNT_RT_ID,
                BILLING_ACCOUNT_LEGAL_ENTITY_RT_ID,
                DIRECT_SERVICE_ACCOUNT_RT_ID
        };

        if (!accountIdSet.isEmpty()) {
            Set<AccountContactRelation> accountACRs = Crt_Helper_Subscription.getACRListByAccRT(accountIdSet,allowedRtIds);
            relevantACRList.addAll(accountACRs); 
        }
        /*
        if (!contractedOAAgencySet.isEmpty()) {
            Set<AccountContactRelation> agencyACRs = Crt_Helper_Subscription.getACRList(contractedOAAgencySet, INDIRECT_OPERATIONAL_ACCOUNT_RT_ID);
            relevantACRList.addAll(agencyACRs); 
        }
        */
        
        return relevantACRList;
    }
    
    private static void buildAndInsertSCRList(Set<AccountContactRelation> relevantACRList, Map<Id,List<Id>> accVsSubListMap, List<Id> subIdsForLogs){
        List<Crt_Subscription_Contact_Relationship__c> scrToInsert = new List<Crt_Subscription_Contact_Relationship__c>();
        // Use a Set to track unique (ContactId, SubscriptionId) pairs
        Set<String> uniqueContactSubPairs = new Set<String>();
        Set<Id> subsIds = new Set<Id>();
        for(Id accId : accVsSubListMap.keySet()){
            subsIds.addAll(accVsSubListMap.get(accId));
        }
        Map<Id,vlocity_cmt__Subscription__c> subsAccountData = new Map<Id,vlocity_cmt__Subscription__c> ([SELECT Id,Crt_Contract_Version__r.Crt_Send_Bill_Option__c,
                                                                                                          Crt_Contracted_Agency__c,Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c,
                                                                Crt_Contract_Version__r.CRT_QuoteId__r.AccountId,Crt_Service_Account__c,Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c
                                                                 FROM vlocity_cmt__Subscription__c WHERE Id IN :subsIds]);
        // Create SCR records for each subscription related to the OA (Client And/Or Agency)

        for (AccountContactRelation acr : relevantACRList) {
            List<Id> subsForAcc = accVsSubListMap.get(acr.AccountId);
            if (subsForAcc == null || subsForAcc.isEmpty()) continue;
            for (Id subId : subsForAcc) {
                String pairKey = String.valueOf(acr.ContactId) + ':' + String.valueOf(subId);
                if (!uniqueContactSubPairs.contains(pairKey)) {
                    uniqueContactSubPairs.add(pairKey);
                    subIdsForLogs.add(subId);
                    String sourceValues = '';
                    for(AccountContactRelation acrMerge : relevantACRList){
                        if(acrMerge.ContactId == acr.ContactId){
                                vlocity_cmt__Subscription__c sub = subsAccountData.get(subId);
                                String whoReceivesAbill = sub.Crt_Contract_Version__r.Crt_Send_Bill_Option__c;
                                if(acrMerge.AccountId == sub.Crt_Contracted_Agency__c
                                  && (whoReceivesAbill == 'Agency Only' || whoReceivesAbill == 'Client & Agency') ){
                                    sourceValues = addMultiPicklistValues(sourceValues,'Agency LE');
                                }
                                if(acrMerge.AccountId == sub.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c
                                  && (whoReceivesAbill == 'Client only' || whoReceivesAbill == 'Client & Agency')){
                                    sourceValues = addMultiPicklistValues(sourceValues,'Client LE');
                                }
                                if(acrMerge.AccountId == sub.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId 
                                  && (whoReceivesAbill == 'Client only' || whoReceivesAbill == 'Client & Agency')){
                                    sourceValues = addMultiPicklistValues(sourceValues,'Direct OA');
                                }
                                if(acrMerge.AccountId == sub.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c
                                  && (whoReceivesAbill == 'Agency Only' || whoReceivesAbill == 'Client & Agency')){
                                    sourceValues = addMultiPicklistValues(sourceValues,'Indirect OA');
                                }
                        }
                                
                    }
                    if(sourceValues != ''){
                        scrToInsert.add(new Crt_Subscription_Contact_Relationship__c(
                        Crt_Contact__c = acr.ContactId,
                        Crt_Subscription__c = subId,
                        Crt_Integration_Status__c = 'New',
                        Crt_Source__c = addMultiPicklistValues(null, sourceValues)
                    ));
                    }   
                    
                }
            }
        }

        try {
            List<Database.SaveResult> scrResults = new list<Database.SaveResult>();
            scrResults = Database.Insert(scrToInsert);
            processResults(scrResults,CLASS_NAME,String.join(subIdsForLogs, ','));
        } catch (DmlException ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,String.join(subIdsForLogs, ','));
        }
        
    }
    
    @TestVisible
    private static String addMultiPicklistValues(String fieldValue, String values) {
            if (String.isBlank(values)) {
                return fieldValue;
            }
            Set<String> existing = new Set<String>();
            List<String> result = new List<String>();

            if (!String.isBlank(fieldValue)) {
                for (String v : fieldValue.split(';')) {
                    String trimmed = v.trim();
                    if (!existing.contains(trimmed)) {
                        existing.add(trimmed);
                        result.add(trimmed);
                    }
                }
            }
                    for (String v : values.split(';')) {
                        String trimmed = v.trim();
                        if (!existing.contains(trimmed)) {
                            existing.add(trimmed);
                            result.add(trimmed);
                        }
                    }
            return String.join(result, ';');
        }

    private static void processResults(list<Database.SaveResult> results, String className, String entityId) {
        for (Database.SaveResult sr : results) {
            if(!sr.isSuccess()) {
                for(Database.Error err : sr.getErrors()) {
                    Crt_Helper_LogManager.pushError('Status Code :'+err.getStatusCode() +'; Error Fields : '+err.getFields() +'; Error Message : '+err.getMessage(), className, entityId);
                }
            }   
        }
    }
    
    /*
    * SF1-22969 - Method to populate billing Group Id on after Insert - Start
    */
    /*public static void applyDefaultBillingGroupIdOnCreate(List<vlocity_cmt__Subscription__c> newSubs) {
        List<vlocity_cmt__Subscription__c> subcriptionListToUpdate = new List<vlocity_cmt__Subscription__c>();
        for (vlocity_cmt__Subscription__c sub : newSubs) {
            if (sub.Crt_BillingGroupID__c == null &&
                !String.isBlank(sub.Crt_BillingGroupNumber__c)) {
               subcriptionListToUpdate.add(new vlocity_cmt__Subscription__c(Id = sub.Id, 
               Crt_BillingGroupID__c = sub.Crt_BillingGroupNumber__c));
            }
        }
        
        try {
                if (!subcriptionListToUpdate.isEmpty()) {
                    update subcriptionListToUpdate;
                }
            } catch (Exception e) {
                Crt_Helper_LogManager.pushError(e, 'Crt_Subscription_Service.applyDefaultBillingGroupIdOnCreate', null);
            }
         }*/
    //SF1-22969 - Method to populate billing Group Id on after Insert - End

    

    // SF1-28583
    public static void calculateAndApplyBillingGroupId(List<vlocity_cmt__Subscription__c> newSubs, Map<Id,vlocity_cmt__Subscription__c> oldMap, Crt_TriggerContext context) {

        
        // Filter subscriptions based on trigger context
        List<vlocity_cmt__Subscription__c> subsToProcess = newSubs;
        
        if (context?.isUpdate) {
            // For updates, filter to only subscriptions with relevant billing field changes
            subsToProcess = updateBillingGroupIdIfNeeded(newSubs, oldMap);
            system.debug('**subsToProcess**'+subsToProcess);
            
            // If no subscriptions have changed billing-related fields, exit early
            if (subsToProcess?.isEmpty()) {
                return;
            }
        }
        // For inserts (context.isInsert == true), proceed with all newSubs
        
        
        List<vlocity_cmt__Subscription__c> subcriptionListToUpdate = new List<vlocity_cmt__Subscription__c>();
        List<vlocity_cmt__Subscription__c> groupedSubs = new List<vlocity_cmt__Subscription__c>();
        
        for (vlocity_cmt__Subscription__c sub : subsToProcess) {
            system.debug('**sub**'+sub);

            if (sub.Crt_Grouping_Option__c == 'Not grouped' && !String.isBlank(sub.Crt_BillingGroupNumber__c)){
                
               subcriptionListToUpdate.add(new vlocity_cmt__Subscription__c(Id = sub.Id, 
               Crt_BillingGroupID__c = sub.Crt_BillingGroupNumber__c));
            } 
            else if (sub.Crt_Grouping_Option__c != 'Not grouped'){
                groupedSubs.add(sub);
            }
        }
        //Resolve Client Legal Entity coming from relationship field
        Set<Id> contractVersionIds = new Set<Id>();
        for (vlocity_cmt__Subscription__c sub : groupedSubs) {
            if (sub.Crt_Contract_Version__c != null) {
                contractVersionIds.add(sub.Crt_Contract_Version__c);
            }
        }
        Map<Id, vlocity_cmt__ContractVersion__c> contractVersionMap = new Map<Id, vlocity_cmt__ContractVersion__c>(
                [SELECT Id, vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c FROM vlocity_cmt__ContractVersion__c WHERE Id IN :contractVersionIds]
            );
        Set<String> clientLEs      = new Set<String>();
        Set<String> agencyLEs      = new Set<String>();
        Set<String> billingGroupAttrs = new Set<String>();
        Set<String> groupingOptions   = new Set<String>();
        Set<String> techGroupings     = new Set<String>();
        Set<String> payors            = new Set<String>();
        Set<String> sendBillOptions   = new Set<String>();

        Map<String, List<vlocity_cmt__Subscription__c>> compositeKeyToSubListMap = new Map<String, List<vlocity_cmt__Subscription__c>>();
        Set<Id> groupedSubIds = new Set<Id>();
        system.debug('groupedSubs'+groupedSubs);
        for(vlocity_cmt__Subscription__c sub : groupedSubs) {
            groupedSubIds.add(sub.Id);
            String compositeKey = generateBillingGroupCompositeKey(sub, contractVersionMap);
            system.debug('**TriggerContext compositeKey**'+sub.Name+'-'+compositeKey);
            if (!compositeKeyToSubListMap.containsKey(compositeKey)) {
                compositeKeyToSubListMap.put(compositeKey, new List<vlocity_cmt__Subscription__c>());
            }

            //clientLEs.add(sub.Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c);
            clientLEs.add(resolveClientLegalEntityRelationship(sub, contractVersionMap));
            agencyLEs.add(sub.Crt_Contracted_Agency__c);
            billingGroupAttrs.add(sub.Crt_BillingGroupingAttribute__c);
            groupingOptions.add(sub.Crt_Grouping_Option__c);
            techGroupings.add(sub.Crt_TechnicalGrouping__c);
            payors.add(sub.Crt_whoispayor__c);
            sendBillOptions.add(sub.Crt_Send_Bill_Option__c);
        }
        
        Date dtToday = Date.today();
        Date dtTerminateCutOff = dtToday.addMonths(-6);
        

        List<vlocity_cmt__Subscription__c> potentialMatchingSubs = [
                SELECT Id,Name, Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c,
                    Crt_Contracted_Agency__c, Crt_BillingGroupingAttribute__c,
                    Crt_Grouping_Option__c, Crt_TechnicalGrouping__c,
                    Crt_whoispayor__c, Crt_Send_Bill_Option__c, Crt_BillingGroupID__c
                FROM vlocity_cmt__Subscription__c
                WHERE Id NOT IN :groupedSubIds
                AND (vlocity_cmt__Status__c = :SUBS_STATUS_ACTIVE OR (vlocity_cmt__Status__c = :SUBS_STATUS_TERMINATED AND vlocity_cmt__EndDate__c >= :dtTerminateCutOff))
                AND Crt_Contract_Version__r.vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c IN :clientLEs
                AND Crt_Contracted_Agency__c IN :agencyLEs
                AND Crt_BillingGroupingAttribute__c IN :billingGroupAttrs
                AND Crt_Grouping_Option__c IN :groupingOptions
                AND Crt_TechnicalGrouping__c IN :techGroupings
                AND Crt_whoispayor__c IN :payors
                AND Crt_Send_Bill_Option__c IN :sendBillOptions
        ];

		
        system.debug('**potentialMatchingSubs Size**'+potentialMatchingSubs.size());
        for (vlocity_cmt__Subscription__c sub : potentialMatchingSubs) {
            String compositeKey = generateBillingGroupCompositeKey(sub);
            system.debug('**MSubs compositeKey**'+sub.Name+'-'+compositeKey);
            if (compositeKeyToSubListMap.containsKey(compositeKey)) {
                compositeKeyToSubListMap.get(compositeKey).add(sub);
            }
        }

        for(vlocity_cmt__Subscription__c sub : groupedSubs){
            String compositeKey = generateBillingGroupCompositeKey(sub, contractVersionMap);

            List<vlocity_cmt__Subscription__c> matchingSubs = compositeKeyToSubListMap.get(compositeKey);
            
            String billingGroupId;
            if(matchingSubs != null && !matchingSubs.isEmpty()){
                billingGroupId = findLowestBillingGroupId(matchingSubs);
                system.debug('Lowest billingGroupId:'+billingGroupId);
            } else {
                Integer billingGroupNumber = Integer.valueOf(sub.Crt_BillingGroupNumber__c);
                Integer newVal = billingGroupNumber + 100000;
                billingGroupId = String.valueof(newVal);
                system.debug('Default billingGroupId:'+billingGroupId);
            }
            vlocity_cmt__Subscription__c subtoAdd = new vlocity_cmt__Subscription__c(
                    Id = sub.Id, 
                    Crt_BillingGroupID__c = billingGroupId);
            if(sub.Crt_Integration_Status__c == 'Active' && sub.vlocity_cmt__Status__c != 'Terminated' && sub.vlocity_cmt__Status__c != 'Cancelled' && !Test.isRunningTest()){
                
                subtoAdd.Crt_Last_Modified_Date_for_BRIM__c = Datetime.now();
            } 
            subcriptionListToUpdate.add(subtoAdd);

        }
        system.debug('**subcriptionListToUpdate**'+subcriptionListToUpdate);
        try {
            if (!subcriptionListToUpdate.isEmpty()) {
                update subcriptionListToUpdate;
            }
        } catch (Exception e) {
            Crt_Helper_LogManager.pushError(e, 'Crt_Subscription_Service.calculateAndApplyBillingGroupId', null);
        }
        
    }


    //composite key for Subscriptions without relationship fields e.g. from beforeInsert context
    private static String generateBillingGroupCompositeKey( vlocity_cmt__Subscription__c sub, Map<Id, vlocity_cmt__ContractVersion__c> cvMap) {
        String clientLE = resolveClientLegalEntityRelationship(sub, cvMap);
        return buildBillingGroupCompositeKey(clientLE, sub);
    }
    
    @TestVisible
    private static String generateBillingGroupCompositeKey(vlocity_cmt__Subscription__c sub) {
        try {
            Id cleId = sub?.Crt_Contract_Version__r?.vlocity_cmt__ContractId__r?.Crt_Client_Legal_Entity__c;
            String clientLE = (cleId != null) ? String.valueOf(cleId) : '';
            return buildBillingGroupCompositeKey(clientLE, sub);
        } catch (Exception e) {
            // Return a safe composite key if relations are not available
            System.debug('Error generating billing group composite key: ' + e.getMessage());
            return '';
        }
    }
    
    @TestVisible
    private static String buildBillingGroupCompositeKey(String clientLE, vlocity_cmt__Subscription__c sub) {
        try {
            String agencyLE      = (sub?.Crt_Contracted_Agency__c != null) ? String.valueOf(sub.Crt_Contracted_Agency__c) : '';
            String billingGrpAtt = (sub?.Crt_BillingGroupingAttribute__c != null) ? sub.Crt_BillingGroupingAttribute__c : '';
            String groupingOpt   = (sub?.Crt_Grouping_Option__c != null) ? sub.Crt_Grouping_Option__c : '';
            String techGrouping  = (sub?.Crt_TechnicalGrouping__c != null) ? sub.Crt_TechnicalGrouping__c : '';
            String whoIsPayor    = (sub?.Crt_whoispayor__c != null) ? sub.Crt_whoispayor__c : '';
            String sendBillOpt   = (sub?.Crt_Send_Bill_Option__c != null) ? sub.Crt_Send_Bill_Option__c : '';
            return clientLE + '|' + agencyLE + '|' + billingGrpAtt + '|' +
                   groupingOpt + '|' + techGrouping + '|' + whoIsPayor + '|' + sendBillOpt;
        } catch (Exception e) {
            System.debug('Error building billing group composite key: ' + e.getMessage());
            return '';
        }
    }
    
    @TestVisible
    private static String findLowestBillingGroupId(List<vlocity_cmt__Subscription__c> matchingSubs){

        vlocity_cmt__Subscription__c smallestBillingGroupIdSub;
        Decimal smallestBillingGroupID;

        for (vlocity_cmt__Subscription__c rec : matchingSubs) {
            if (rec.Crt_BillingGroupID__c != null) {
                try {
                    Decimal currentValue = Decimal.valueOf(rec.Crt_BillingGroupID__c);

                    if (smallestBillingGroupID == null || currentValue < smallestBillingGroupID) {
                        smallestBillingGroupID = currentValue;
                        smallestBillingGroupIdSub = rec;
                    }
                } catch (Exception e) {
                    // Skip records where the value is not a valid number
                }
            }
        }
        return String.valueOf(smallestBillingGroupID);
    }

    /**
    * @description     Filters subscriptions where specific billing-related fields have changed.
    *                  Checks for changes in: Crt_Contract_Version__c, Crt_Contracted_Agency__c,
    *                  Crt_Grouping_Option__c, Crt_Send_Bill_Option__c, Crt_Custom_Billing_Group__c
    *                  SF1-28583
    * @param           newSubs - List of updated subscription records
    * @param           oldMap - Map of previous subscription values
    * @return          List<vlocity_cmt__Subscription__c> - Subscriptions with any of the specified fields changed
    */
    public static List<vlocity_cmt__Subscription__c> updateBillingGroupIdIfNeeded(
        List<vlocity_cmt__Subscription__c> newSubs, 
        Map<Id, vlocity_cmt__Subscription__c> oldMap
    ) {
        List<vlocity_cmt__Subscription__c> changedSubscriptions = new List<vlocity_cmt__Subscription__c>();
        
        if (newSubs == null || newSubs.isEmpty()) {
            return changedSubscriptions;
        }
        
        for (vlocity_cmt__Subscription__c newSub : newSubs) {
            vlocity_cmt__Subscription__c oldSub = oldMap?.get(newSub.Id);
            
            // Check if any of the billing-related fields have changed
            Boolean hasContractVersionChanged = 
                newSub.Crt_Contract_Version__c != oldSub?.Crt_Contract_Version__c;
            Boolean hasAgencyChanged = 
                newSub.Crt_Contracted_Agency__c != oldSub?.Crt_Contracted_Agency__c;
            Boolean hasGroupingOptionChanged = 
                newSub.Crt_Grouping_Option__c != oldSub?.Crt_Grouping_Option__c;
            Boolean hasSendBillOptionChanged = 
                newSub.Crt_Send_Bill_Option__c != oldSub?.Crt_Send_Bill_Option__c;
            Boolean hasCustomBillingGroupChanged = 
                newSub.Crt_Custom_Billing_Group__c != oldSub?.Crt_Custom_Billing_Group__c;
            
            // If any field changed, add to filtered list
            if (hasContractVersionChanged || hasAgencyChanged || hasGroupingOptionChanged || 
                hasSendBillOptionChanged || hasCustomBillingGroupChanged) {
                changedSubscriptions.add(newSub);
            }
        }
        system.debug('**changedSubscriptions**'+changedSubscriptions);
        return changedSubscriptions;
    }

    private static String resolveClientLegalEntityRelationship(vlocity_cmt__Subscription__c sub, Map<Id, vlocity_cmt__ContractVersion__c> cvMap) {
        if (sub.Crt_Contract_Version__c == null || !cvMap.containsKey(sub.Crt_Contract_Version__c)) {
            return null;
        }
        Id cleId = cvMap.get(sub.Crt_Contract_Version__c)
                        .vlocity_cmt__ContractId__r.Crt_Client_Legal_Entity__c;
        return (cleId != null) ? String.valueOf(cleId) : '';
    }
}