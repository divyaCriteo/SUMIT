public inherited sharing class Crt_Util_AccountTeammember {
    public static final String TYPE_STRING = 'String';
    public static final String TYPE_BOOLEAN = 'Boolean';
    public static final String TYPE_NUMBER = 'Number';
    private static Map<String, Object> queryBinds;
    
	public static Object reduceNode(String type, Object value) {
        Object returnValue;
        if(type == TYPE_STRING) {
            returnValue = (value != null ? value : '');
        } else if(type == TYPE_NUMBER) {
            returnValue = (value != null ? value : 0);
        } 
        return returnValue;
    }
    
    
    public static void processResults(list<Database.SaveResult> results, String className, String entityId) {
        for (Database.SaveResult sr : results) {
            if(!sr.isSuccess()) {
                for(Database.Error err : sr.getErrors()) {
                    Crt_Helper_LogManager.pushError('Status Code: '+err.getStatusCode() +'; Error Fields : '+err.getFields() +'; Error Message : '+err.getMessage(), className, entityId);
                }
            }   
        }
    }
    
    public static User getUserInfo(Id userId){
        return [
            SELECT
                Id,
                Crt_Bypass_Integration__c 
            FROM
                User
            WHERE
                Id = :userId WITH SYSTEM_MODE
        ];
    }
}