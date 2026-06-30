/**
* @description       : Get Data for the sales field while lead conversion
* @author            : Priyanka Gupta(LTI)
* @group             : 
* Test Class         : Crt_FetchUserDetailsTest
* @last modified on  : 20-06-2025
* @last modified by  :
* Modifications Log
* Ver   Date         Author                            Modification
**/
global without sharing class Crt_FetchUserDetails implements vlocity_cmt.VlocityOpenInterface, system.Callable{
    public static final string GET_SALES_USERS = 'getSalesUsers';
    public static final List<String> JOB_FUNCTION  = new List<String> {'Sales', 'Sales\' Manager','Account Strategist','Account Strategist\' Manager','Agency Manager','Reseller Sales','Reseller Account Strategist'};
        
    public Object call(String action, Map<String, Object> args) {
        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');
        
        return invokeMethod(action, input, output, options);
    }
    
    // This method will be exposed as a remote action
    public static Boolean invokeMethod(String methodName,Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options) {
        try{
            if(methodName.equalsIgnoreCase(GET_SALES_USERS)) {
                getSalesUsers(inputMap,outMap,options);
            } 
        }catch(Exception ex){
            return false;
        }
        return true;
    }
    public static void getSalesUsers(Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options) {   
        List<userwrapper> userwrappers = new List<userwrapper>();
        List<User> users = [
            SELECT Id, Name
            FROM User 
            WHERE Crt_Job_Function__c IN :JOB_FUNCTION
        ];
        if(users != null && !users.isEmpty()){
            for(User ur: users){
                userwrapper userap = new userwrapper();
                userap.Id = ur.Id;
                userap.Name = ur.Name;
                userwrappers.add(userap);
            }
        }
        
        outMap.put('SalesUsers', userwrappers);
        
    }
    Public class userwrapper{
        public     String Id;
        public    String Name;
    }
    
}