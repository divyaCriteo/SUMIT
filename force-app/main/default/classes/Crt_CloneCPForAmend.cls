/**
 * @description       : Clone Commercial Proposal for Amendment functionality
 * @author            : Sumit Otari
 * @group             : 
 * Test Class         : Crt_CloneCPForAmend 
 * @last modified on  : 24-04-2026
 * @last modified by  : Sumit Otari
 * Modifications Log
 * Ver   Date              Author                            Modification
 * 1.0   14-05-2025       Sumit Otari                       Initial Version
 * 2.0   14-05-2025       M.Ranjith(LTM)                    SF1-27790, Created TERMINATION_CLAUSE,EXCLUSIVITY_CLAUSE
 * 3.0   24-04-2026       Keerthi yaghash                   SF1-26154, CYield CP amend: clear Vlocity validation on cloned Quote/QLI when Record Type is Crt_RT_CYield_CP only.
**/

public with sharing class Crt_CloneCPForAmend implements vlocity_cmt.VlocityOpenInterface, System.Callable {

    public static final String CLASS_NAME                  = 'Crt_CloneCPForAmend';
    public static Map<String, Object> queryBinds;
    public static final String KEEP_FEE_YES                 = 'Yes';
    public static final String KEEP_TERM_YES                = 'Yes';
    public static final String METHOD_CLONECPANDCPLINES     = 'cloneCPForAmend';
	public static final String STATUS_ACTIVE                = 'Active';
	public static final String STATUS_DRAFT                 = 'Draft';

    public static final String NODE_INPUT                   = 'input';
    public static final String NODE_OUTPUT                  = 'output';
    public static final String NODE_OPTIONS                 = 'options';
	public static final String NODE_CLONED_CP_ID            = 'NewClonedCPId';
    /** CYield Commercial Proposal record type only — validation reset on amend clone */
    private static final String CYIELD_CP_RT_DEV_NAME       = 'Crt_RT_CYield_CP';
    private static final String FLD_VL_VALIDATION_DATE      = 'vlocity_cmt__ValidationDate__c';
    private static final String FLD_VL_VALIDATION_MESSAGE   = 'vlocity_cmt__ValidationMessage__c';
    private static final String FLD_VL_VALIDATION_STATUS    = 'vlocity_cmt__ValidationStatus__c';
    public static final String TERMINATION_CLAUSE           = 'TerminationClause';
    public static final String EXCLUSIVITY_CLAUSE           = 'Exclusivity';
	public static final String NODE_CURRENT_CP_ID           = 'CurrentCommercialProposalId';
	public static final String NODE_KEEP_FEE                = 'keepFee';
	public static final String NODE_KEEP_TERM               = 'keepTerm';
	public static final String NODE_ERROR                   = 'error';
    public static final String CLONED_CP_FIELDS             = System.Label.Crt_Cloned_CP_Fields; // Custom lable is used to get Commercial Proposal fields dynamically for cloning
	public static final List<String> CP_FIELD_LIST          = CLONED_CP_FIELDS.split(',');
	public static final String CLONED_CPLINES_FIELDS        = System.Label.Crt_Cloned_CPLines_Fields; // Custom lable is used to get Commercial Proposal Lines fields dynamically for cloning
    public static final List<String> CPLINE_FIELD_LIST      = CLONED_CPLINES_FIELDS.split(',');
    
	public Object call(String action, Map<String, Object> args) {        
        Map<String, Object> inputMap                        = (Map<String, Object>) args.get(NODE_INPUT);
        Map<String, Object> outMap                          = (Map<String, Object>) args.get(NODE_OUTPUT);
        Map<String, Object> options                         = (Map<String, Object>) args.get(NODE_OPTIONS);
		
        
        return invokeMethod(action, inputMap, outMap, options);
    }

    public Boolean invokeMethod(String methodName, Map<String, Object> inputMap, Map<String, Object> outMap, Map<String, Object> options) {
        if (methodName == METHOD_CLONECPANDCPLINES) {
            return cloneCPForAmend(inputMap, outMap, options);
        }
        return null;
    }

    public static Boolean cloneCPForAmend(Map<String, Object> inputMap, Map<String, Object> outMap, Map<String, Object> options) {
        
		String cpId                                        = (String) inputMap.get(NODE_CURRENT_CP_ID);
		String keepFee                                     = (String) inputMap.get(NODE_KEEP_FEE);
		String keepTerm                                    = (String) inputMap.get(NODE_KEEP_TERM);
		queryBinds                                         = new Map<String, Object>{ 'CpId' => cpId };
        List<String> cpSelectFields                        = new List<String>(CP_FIELD_LIST);
        if (!fieldListContainsIgnoreCase(cpSelectFields, 'RecordTypeId')) {
            cpSelectFields.add('RecordTypeId');
        }
		String cPQuery                                     = 'SELECT ' + String.join(cpSelectFields, ',') + ' FROM Quote WHERE Id = :CpId LIMIT 1';
		String cPLineQuery                                 = 'SELECT ' + String.join(CPLINE_FIELD_LIST, ',') + ' FROM QuoteLineItem WHERE QuoteId = :CpId';
        
        try {
            Quote currentCp                                = (Quote) Database.queryWithBinds(cPQuery, queryBinds, AccessLevel.USER_MODE);
            AggregateResult[] quoteMax                     = [SELECT MAX(Crt_Version__c) MaxVersion,Account.Name AccountName FROM Quote WHERE OpportunityId = :currentCp.OpportunityId WITH SYSTEM_MODE GROUP BY Account.Name] ;
            List<QuoteLineItem> newCPLinesList             = new List<QuoteLineItem>();
		    List<QuoteLineItem> currentCPLineList          = Database.queryWithBinds(cPLineQuery, queryBinds, AccessLevel.USER_MODE);
            // Clone the Quote
            Quote newQuote                                 = currentCp.clone(false, false, false, false);
            newQuote.Status                                = KEEP_FEE_YES.equals(keepFee) ? STATUS_ACTIVE : STATUS_DRAFT;
            newQuote.Crt_KeepFees__c                       = KEEP_FEE_YES.equals(keepFee);
            newQuote.Crt_KeepTerms__c                      = KEEP_TERM_YES.equals(keepTerm);
            newQuote.Crt_Version__c                        = (quoteMax[0].get('MaxVersion') == null ? 1 : Integer.valueOf(quoteMax[0].get('MaxVersion'))) + 1;
            newQuote.Name                                  = quoteMax[0].get('AccountName') + ' - v' + newQuote.Crt_Version__c;
            newQuote.Crt_CP_Origin__c                      = 'Amendment';
            newQuote.Crt_Termination_Clause__c             = currentCp.Crt_Termination_Clause__c != null ? currentCp.Crt_Termination_Clause__c : null;
            newQuote.Crt_Exclusivity__c                    = currentCp.Crt_Exclusivity__c != null ? currentCp.Crt_Exclusivity__c : null;
            if (isCYieldCommercialProposal(newQuote)) {
                clearCYieldVlocityValidationOnQuote(newQuote);
            }
            insert AS USER newQuote;
            
			for (QuoteLineItem curentCPLineObj : currentCPLineList) {
                QuoteLineItem newCPlineObj                 = curentCPLineObj.clone(false, false, false, false);
                newCPlineObj.QuoteId                       = newQuote.Id;
                if (isCYieldCommercialProposal(newQuote)) {
                    clearCYieldVlocityValidationOnQuoteLine(newCPlineObj);
                }
                newCPLinesList.add(newCPlineObj);
            }
            insert AS USER newCPLinesList;
            outMap.put(NODE_CLONED_CP_ID, newQuote.Id);
            outMap.put(TERMINATION_CLAUSE, newQuote.Crt_Termination_Clause__c);
            outMap.put(EXCLUSIVITY_CLAUSE, newQuote.Crt_Exclusivity__c);

        } catch (Exception e) {
           
            Crt_Helper_LogManager.pushError(e,CLASS_NAME, e.getMessage()+'at line:'+e.getLineNumber());
            if (e.getMessage().contains('INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY')) {
                 throw new CloneCPException('Sorry! You are not allowed to do this operation. Your user is not part of Account Team.');
            } else {
					//system.debug('&&&&&'+e.getMessage()+'&&&&&'+e.getLineNumber());
                 throw new CloneCPException(e.getLineNumber()+' - '+e.getMessage());
            }
		}
        return true;
    }

    private static Boolean isCYieldCommercialProposal(Quote q) {
        if (q == null || q.RecordTypeId == null) {
            return false;
        }
        Schema.RecordTypeInfo rti = Quote.SObjectType.getDescribe()
            .getRecordTypeInfosByDeveloperName()
            .get(CYIELD_CP_RT_DEV_NAME);
        return rti != null && rti.getRecordTypeId() == q.RecordTypeId;
    }

    private static void clearCYieldVlocityValidationOnQuote(Quote q) {
        putFieldIfExists(q, FLD_VL_VALIDATION_DATE, null);
        putFieldIfExists(q, FLD_VL_VALIDATION_MESSAGE, null);
        putFieldIfExists(q, FLD_VL_VALIDATION_STATUS, null);
    }

    private static void clearCYieldVlocityValidationOnQuoteLine(QuoteLineItem qli) {
        putFieldIfExists(qli, FLD_VL_VALIDATION_DATE, null);
        putFieldIfExists(qli, FLD_VL_VALIDATION_MESSAGE, null);
        putFieldIfExists(qli, FLD_VL_VALIDATION_STATUS, null);
    }

    private static void putFieldIfExists(SObject row, String fieldApiName, Object value) {
        if (row == null || String.isBlank(fieldApiName)) {
            return;
        }
        Map<String, Schema.SObjectField> fMap = row.getSObjectType().getDescribe().fields.getMap();
        Schema.SObjectField fld = fMap.get(fieldApiName.toLowerCase());
        if (fld != null) {
            row.put(fld.getDescribe().getName(), value);
        }
    }

    private static Boolean fieldListContainsIgnoreCase(List<String> apiNames, String candidate) {
        if (apiNames == null || apiNames.isEmpty() || String.isBlank(candidate)) {
            return false;
        }
        for (String n : apiNames) {
            if (n != null && n.equalsIgnoreCase(candidate)) {
                return true;
            }
        }
        return false;
    }


    public class CloneCPException extends Exception {}
    
}