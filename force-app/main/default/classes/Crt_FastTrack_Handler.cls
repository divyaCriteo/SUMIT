/**
* @File Name : Crt_FastTrack_HandlerTest.cls
* @Description : Delete the Contract Version created in fasttrack step when user click previous and chagnes frame contract.
* @Author :
* @Last Modified By :
* @Last Modified On : October 1, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | October 1, 2025 | Subhashish  | Initial Version
**/

global with sharing class Crt_FastTrack_Handler implements vlocity_cmt.VlocityOpenInterface,System.Callable
{
    private static final String DELETE_OLD_CONTRACTVERSION            = 'deleteOldContractVersion';
    private static final String CONTRACT_VERSION_ID            = 'ContractVersionId';
    
    
    
    public Object call(String action, Map<String,Object> args)
    {
        Map<String,Object> inputMap = (Map<String,Object>)args.get('input');
        Map<String,Object> outMap = (Map<String,Object>)args.get('output');
        Map<String,Object> options = (Map<String,Object>)args.get('options');
        
        return invokeMethod(action, inputMap, outMap, options); 
    }
    public Boolean invokeMethod(String methodName,Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options){
        
        If(methodName == DELETE_OLD_CONTRACTVERSION) {
            return deleteOldContractVersion(inputMap,outMap,options);
        }
        return null;
    }
    
	private boolean deleteOldContractVersion(Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options){
        //string strCvId = String.valueOf(inputMap.get(CONTRACT_VERSION_ID)); 
        string strCvId = String.valueOf(options.get(CONTRACT_VERSION_ID)); 
        system.debug('strCvId---'+strCvId);
        try{
            Delete [SELECT Id FROM vlocity_cmt__ContractVersion__c WHERE Id =: strCvId];
        }catch(exception ex){
            system.debug('return exception==>'+ex.getMessage());
        }

        return true;

    }
}