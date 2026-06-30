/**
 * @description       : Create Cloned Commercial Proposal with all the details from existing Commercial Proposal
 *                      of Contract version record
 * @author            : Ranjith Kumar M(LTIM)
 * @group             : 
 * @last modified on  : 08-19-2025
 * @last modified by  : Ranjith Kumar M(LTIM)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   08-19-2025   Ranjith Kumar M(LTIM)             Initial Version 
 * 2.0	 10-27-2025	  Sourabh Patel (LTIM)				Create Cloned Commercial Proposal for CYield
 * 2.0   10-27-2025   Gaurav K(LTIM)                    Added CP Origin field while creating the new CP(82)
 * 3.0   01-13-2026   Ayushman Mishra(LTIM)             SF1-24925, Added New Field to Query in getClonedPayorCP() and added new fields to populate during quote creation   
 * 3.0   01-16-2026   Ranjith(LTIM)                     SF1-25045, Added Quote Name Change in getClonedPayorCP() method
**/
global with sharing class Crt_Create_ClonedPayorCP implements vlocity_cmt.VlocityOpenInterface,System.Callable
{
    private static final String GET_CLONED_PAYOR_CP            = 'getClonedPayorCP';
    private static final String CONTRACT_VERSION_ID            = 'ContractVersionId';
    
    public Object call(String action, Map<String,Object> args)
    {
        Map<String,Object> inputMap = (Map<String,Object>)args.get('input');
        Map<String,Object> outMap = (Map<String,Object>)args.get('output');
        Map<String,Object> options = (Map<String,Object>)args.get('options');
        
        return invokeMethod(action, inputMap, outMap, options); 
    }
    public Boolean invokeMethod(String methodName,Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options){
        
        If(methodName == GET_CLONED_PAYOR_CP) {
            return getClonedPayorCP(inputMap,outMap,options);
        }
        return null;
    }
    
	private boolean getClonedPayorCP(Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options){
        string strCvId = String.valueOf(inputMap.get(CONTRACT_VERSION_ID)); 
        system.debug('strCvId---'+strCvId);
         system.debug('inputMap:'+inputMap);
        system.debug('outMap:'+outMap);
        system.debug('options:'+options);   
        // Query ContractVersion with related Quote fields
        vlocity_cmt__ContractVersion__c cv = [
            SELECT Id,
            CRT_QuoteId__c,
            CRT_QuoteId__r.Name,
            CRT_QuoteId__r.OpportunityId,
            CRT_QuoteId__r.OwnerId,
            CRT_QuoteId__r.Crt_IsStandard__c,
            CRT_QuoteId__r.Crt_NonStandardReason__c,
            CRT_QuoteId__r.RecordTypeId,
            CRT_QuoteId__r.RecordType.Name,
            CRT_QuoteId__r.ContractId,
            CRT_QuoteId__r.Crt_Frame_Contract__c,
            CRT_QuoteId__r.vlocity_cmt__RenewalSourceContractId__c,
            CRT_QuoteId__r.Crt_EcommerceSales__c,
            CRT_QuoteId__r.Crt_ImplementationTimeline__c,
            CRT_QuoteId__r.Crt_AnyLimitationsSellTo__c,
            CRT_QuoteId__r.Pricebook2Id,
            
            CRT_QuoteId__r.Crt_Contracted_Agency__c, //SF1-24310 get CYield Record Details
            CRT_QuoteId__r.Crt_Duration__c,
			CRT_QuoteId__r.Crt_Exclusivity__c,
			CRT_QuoteId__r.Crt_Scope__c,
			CRT_QuoteId__r.Crt_Client_Overview__c,
			CRT_QuoteId__r.Crt_DealObjective__c,
			CRT_QuoteId__r.Crt_Competition__c,
			CRT_QuoteId__r.Crt_IsCustomProductOrService__c,
			CRT_QuoteId__r.Crt_RetailerSoldPerc__c,
			CRT_QuoteId__r.Crt_IsClientStaffedDriveDemand__c,
			CRT_QuoteId__r.Crt_HeadcountForecast__c,
			CRT_QuoteId__r.Crt_AdditionalConisderations__c,
			CRT_QuoteId__r.Crt_RevenueForecast_Last12mths__c,
			CRT_QuoteId__r.Crt_RevenueForecast_Year1__c,
			CRT_QuoteId__r.Crt_RevenueForecast_Year2__c,
			CRT_QuoteId__r.Crt_RevenueForecast_Year3__c,
			//Added as part of CPF-24925 - Start
            CRT_QuoteId__r.Crt_IsTerminationStandard__c,
            CRT_QuoteId__r.Crt_Termination_Clause__c,
            CRT_QuoteId__r.Crt_CustomTerminationClauseDescription__c,
            CRT_QuoteId__r.Crt_Custom_Exclusivity_ClauseDescription__c
            //Added as part of CPF-24925 - End
            FROM vlocity_cmt__ContractVersion__c
            WHERE Id =: strCvId
            LIMIT 1
        ];
        // Step 1 Fetching ContentDocumentId Where we are Storing File 
        List<ContentDocumentLink> docLinks = [
    		SELECT ContentDocumentId
    		FROM ContentDocumentLink
    		WHERE LinkedEntityId = :cv.CRT_QuoteId__c
		];
        
        if (cv.CRT_QuoteId__c == null) {
            throw new AuraHandledException('No related Quote found on this ContractVersion');
        }
        Quote newQuote = new Quote();
            newQuote.Name = !cv.CRT_QuoteId__r.Name.contains('[Payor Change]') ? '[Payor Change] ' + cv.CRT_QuoteId__r.Name : cv.CRT_QuoteId__r.Name;
            newQuote.Status = 'Draft';
            newQuote.OpportunityId = cv.CRT_QuoteId__r.OpportunityId;
            newQuote.OwnerId = cv.CRT_QuoteId__r.OwnerId;
            newQuote.Crt_Contracted_Agency__c = cv.CRT_QuoteId__r.Crt_Contracted_Agency__c;
            newQuote.Crt_IsStandard__c = cv.CRT_QuoteId__r.Crt_IsStandard__c;
            newQuote.Crt_NonStandardReason__c = cv.CRT_QuoteId__r.Crt_NonStandardReason__c;
            newQuote.RecordTypeId = cv.CRT_QuoteId__r.RecordTypeId;
            //newQuote.ContractId = cv.CRT_QuoteId__r.ContractId;
            //newQuote.Crt_Frame_Contract__c = cv.CRT_QuoteId__r.Crt_Frame_Contract__c;
            newQuote.vlocity_cmt__RenewalSourceContractId__c = cv.CRT_QuoteId__r.vlocity_cmt__RenewalSourceContractId__c;
            newQuote.Crt_EcommerceSales__c = cv.CRT_QuoteId__r.Crt_EcommerceSales__c;
            newQuote.Crt_ImplementationTimeline__c = cv.CRT_QuoteId__r.Crt_ImplementationTimeline__c;
            newQuote.Crt_AnyLimitationsSellTo__c = cv.CRT_QuoteId__r.Crt_AnyLimitationsSellTo__c;
            newQuote.Pricebook2Id = cv.CRT_QuoteId__r.Pricebook2Id;
        
        	newQuote.Crt_Contracted_Agency__c         = cv.CRT_QuoteId__r.Crt_Contracted_Agency__c; //SF1-24310 Create Cloned Commercial Proposal CYield
        	newQuote.Crt_Duration__c                  = cv.CRT_QuoteId__r.Crt_Duration__c;
        	newQuote.Crt_Exclusivity__c               = cv.CRT_QuoteId__r.Crt_Exclusivity__c;
        	newQuote.Crt_Scope__c                     = cv.CRT_QuoteId__r.Crt_Scope__c;
        	newQuote.Crt_Client_Overview__c           = cv.CRT_QuoteId__r.Crt_Client_Overview__c;
        	newQuote.Crt_DealObjective__c             = cv.CRT_QuoteId__r.Crt_DealObjective__c;
        	newQuote.Crt_Competition__c               = cv.CRT_QuoteId__r.Crt_Competition__c;
        	newQuote.Crt_IsCustomProductOrService__c  = cv.CRT_QuoteId__r.Crt_IsCustomProductOrService__c;
            newQuote.Crt_RetailerSoldPerc__c          = cv.CRT_QuoteId__r.Crt_RetailerSoldPerc__c;
			newQuote.Crt_IsClientStaffedDriveDemand__c= cv.CRT_QuoteId__r.Crt_IsClientStaffedDriveDemand__c;
			newQuote.Crt_HeadcountForecast__c         = cv.CRT_QuoteId__r.Crt_HeadcountForecast__c;
			newQuote.Crt_AdditionalConisderations__c  = cv.CRT_QuoteId__r.Crt_AdditionalConisderations__c;
        	newQuote.Crt_RevenueForecast_Last12mths__c= cv.CRT_QuoteId__r.Crt_RevenueForecast_Last12mths__c;
        	newQuote.Crt_RevenueForecast_Year1__c     = cv.CRT_QuoteId__r.Crt_RevenueForecast_Year1__c;
			newQuote.Crt_RevenueForecast_Year2__c     = cv.CRT_QuoteId__r.Crt_RevenueForecast_Year2__c;
        	newQuote.Crt_RevenueForecast_Year3__c     = cv.CRT_QuoteId__r.Crt_RevenueForecast_Year3__c;
			
			//Added as part of CPF-24925 - Start
            newQuote.Crt_IsTerminationStandard__c = cv.CRT_QuoteId__r.Crt_IsTerminationStandard__c;
            newQuote.Crt_Termination_Clause__c = cv.CRT_QuoteId__r.Crt_Termination_Clause__c;
            newQuote.Crt_CustomTerminationClauseDescription__c = cv.CRT_QuoteId__r.Crt_CustomTerminationClauseDescription__c;
            newQuote.Crt_Custom_Exclusivity_ClauseDescription__c = cv.CRT_QuoteId__r.Crt_Custom_Exclusivity_ClauseDescription__c;
            //Added as part of CPF-24925 - End
			
			newQuote.Crt_CP_Origin__c = 'Change Payor';
        insert newQuote;
        
          system.debug('Quote is created:');      
        
		// Step 2: Prepare new ContentDocumentLinks for the new Commercial Proposal 
		List<ContentDocumentLink> newLinks = new List<ContentDocumentLink>();
        
			for (ContentDocumentLink oldLink : docLinks) {
    			ContentDocumentLink newLink = new ContentDocumentLink();
    			newLink.ContentDocumentId = oldLink.ContentDocumentId;
    			newLink.LinkedEntityId = newQuote.Id; // Attach to new Quote
    			newLinks.add(newLink);
			}


			// Step 3: Insert Files
		if (!newLinks.isEmpty()) {
    		insert newLinks;
		}

		outMap.put('NewQuoteId', newQuote.Id);
        outMap.put('NewQuoteRecType', cv.CRT_QuoteId__r.RecordType.Name);
        outMap.put('NewOppId', newQuote.OpportunityId);
        outMap.put('NewQuoteName', newQuote.Name);
        return true;

    }
}