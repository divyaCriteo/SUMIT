/**
 * @description       : Class used to get the DefaultValue of each Decision Matrix and 
 *                      Contract Term Catalog(Api Name : vlocity_cmt__ContractTypeTerm__c) information 
 *                      (from : CRT_CreateContract v22 Integration Procedure)
 * @author            : Ranjith Kumar M(LTIM)
 * @group             : 
 * @last modified on  : 10-19-2025
 * @last modified by  : Ranjith Kumar M(LTIM)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   10-19-2025   Ranjith Kumar M(LTIM)             Initial Version 
**/
global with sharing class CRT_ConfigureTerms_RemoteClass implements vlocity_cmt.VlocityOpenInterface,System.Callable
{
    private static final String GET_TERMTYPE_VALUEMAP            = 'getTermTypeValueMap';
    
    public Object call(String action, Map<String,Object> args)
    {
        Map<String,Object> inputMap = (Map<String,Object>)args.get('input');
        Map<String,Object> outMap = (Map<String,Object>)args.get('output');
        Map<String,Object> options = (Map<String,Object>)args.get('options');
        
        return invokeMethod(action, inputMap, outMap, options); 
    }
    public Boolean invokeMethod(String methodName,Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options){
        
        If(methodName == GET_TERMTYPE_VALUEMAP) {
            return getTermTypeValueMap(inputMap,outMap,options);
        }
        return false;
    }
    
    //Description : get the pick list label compare with decision matrix defaultValue, catalog term name and catalog Id
    private boolean getTermTypeValueMap(Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options){
        String termlabel = null;
		list<object> lstObject =new list<object>();
        
        Map<String, Map<String, String>> termTypeValueMap = CRT_ConfigureTerms_Controller.getTermTypeValueMap();
        
		//inputMap.keySet() is the Additional input of CRT_CreateContract IP Remote action
        for (String strTermName : inputMap.keySet()) {
             String termId= '';
            if (inputMap.get(strTermName) != null && inputMap.get(strTermName) != '') {
                                
                Map<String, Object> terms = null;
                terms = (Map<String, Object>) inputMap.get(strTermName);
                
                String strDefaultValue = terms != null ?(String) terms.get('DefaultValue') : null;
                
                Map<String, String> mappingsForterm = termTypeValueMap != null ? termTypeValueMap.get(strTermName) : null;//LegalTerms1
                
                if (mappingsForterm != null) {
                    String label = mappingsForterm.get(strDefaultValue);
                    
                    terms.put('DefaultValueLabel', label);
                    
                }else{
                    terms.put('DefaultValueLabel', strDefaultValue);
                }
                //get Value from additional output from IP
                Map<String, Object> contractTermCatalog = (Map<String, Object>) terms.get('ContractTermCatalog');
                terms.put('Name', (String)contractTermCatalog.get('Name'));
                terms.put('CatalogId',(String) contractTermCatalog.get('Id'));
                
                for (String str : terms.keySet()) {
                    if (terms.get(str) == 'EMPTY_VALUE'){
                        terms.put(str, '');
                    } 
                }
                outMap.put(strTermName, terms);
				system.debug('terms'+terms);        
                lstObject.add(terms);
            }
        }
        outMap.put('outmap', lstObject);        
        return true;          
    }
    
    
}