/**
 * @description       : 
 * @author            : Vasantha Shanmukha(Salesforce)
 * @group             : 
 * @last modified on  : 06-11-2024
 * @last modified by  : Vasantha Shanmukha(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   06-11-2024   Vasantha Shanmukha(Salesforce)   Initial Version
**/
global with sharing class Crt_LeadDuplicateRemoteClass implements vlocity_cmt.VlocityOpenInterface,System.Callable
{
    private static final String METHOD_GET_DUPLICATE_LEADS           = 'getDuplicateLeads';
    private static final String METHOD_UPDATE_LEAD                   = 'updateLead';
    private static final String NODE_LEAD_DETAILS                    = 'LeadDetails';
    private static final String NODE_LEAD_EMAIL                      = 'Email';
    private static final String NODE_EMAIL_STATUS					 = 'EmailStatus';
    private static final String NODE_INVALID_EMAIL_REASON			 = 'InvalidEmailAddressReason';
    private static final String NODE_LEAD_ID          				 = 'LeadId';
    
    
    
    public Object call(String action, Map<String,Object> args)
    {
        Map<String,Object> inputMap = (Map<String,Object>)args.get('input');
        Map<String,Object> outMap = (Map<String,Object>)args.get('output');
        Map<String,Object> options = (Map<String,Object>)args.get('options');
        
        return invokeMethod(action, inputMap, outMap, options); 
    }
    public Boolean invokeMethod(String methodName,Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options){
        
        If(methodName == METHOD_GET_DUPLICATE_LEADS) {
            return getDuplicateLeads(inputMap,outMap,options);
        }else if(methodName == METHOD_UPDATE_LEAD){
            return updateLead(inputMap,outMap,options);
        }
        return null;
        
    }
    private boolean getDuplicateLeads(Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options){
        Map<String, Object> leadDetails = ( Map<String, Object>)inputMap.get(NODE_LEAD_DETAILS);
        System.debug('leadDetails=='+leadDetails);
        Lead l = new Lead();
        l.Email = String.valueOf(leadDetails.get(NODE_LEAD_EMAIL));
        
        
        List<Lead> leadList = new List<Lead>();
        leadList.add(l);
        
        List< Map<String,Object>> duplicateResponseList= Crt_Helper_DuplicateRule.getDuplicateResults(leadList);
        List< Map<String,Object>> hardDuplicateResponseList = new List< Map<String,Object>>();
        List< Map<String,Object>> softDuplicateResponseList = new List< Map<String,Object>>();
        for(Map<String,Object> duplicateResponse:duplicateResponseList){
            List<SObject> matchedResult = (List<SObject>)duplicateResponse.get('MatchedRecords');
            if(!matchedResult.isEmpty()){
                if(!Boolean.valueOf(duplicateResponse.get('AllowSave'))){
                    hardDuplicateResponseList.add(duplicateResponse);
                }
                else{
                    softDuplicateResponseList.add(duplicateResponse);
                }
            }
        }
        if(hardDuplicateResponseList.size()>0){
            softDuplicateResponseList.clear();
        }
        outMap.put('HardDuplicateResponse',hardDuplicateResponseList);
        outMap.put('SoftDuplicateResponse',softDuplicateResponseList);
        outMap.put('DuplicateResponse',duplicateResponseList);
        return true;
    }
    
    private boolean updateLead(Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options){
        System.debug('InputMap:: ' + String.valueOf(inputMap.get(NODE_EMAIL_STATUS)));
        Map<String, Object> leadDetails = ( Map<String, Object>)inputMap.get(NODE_LEAD_DETAILS);
        Lead l = new Lead();
        l.email                                 = String.valueOf(leadDetails.get(NODE_LEAD_EMAIL));
        l.Id                                    = String.valueOf(inputMap.get(NODE_LEAD_ID));
        l.Crt_Email_Status__c                   = String.valueOf(inputMap.get(NODE_EMAIL_STATUS));
        l.Crt_Invalid_Email_Address_Reason__c   = String.valueOf(inputMap.get(NODE_INVALID_EMAIL_REASON));
        l.Crt_Email_Last_Verification_Date__c 	= Date.today();
        Map<String,Object> dbResponse =Crt_Helper_DuplicateRule.upsertDuplicateRecords(l,false);
        outMap.put('InsertResponse',dbResponse);
        return true;
    }

}