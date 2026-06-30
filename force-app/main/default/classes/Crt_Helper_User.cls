public with sharing class Crt_Helper_User {
    
    // Static cache for lazy loading within transaction context
    private static User cachedUser;
    private static Id cachedUserId;
    
    public static User getUserInfo(Id userId){
        // Lazy load: if same user requested, return cached value
        if (cachedUserId == userId && cachedUser != null) {
            return cachedUser;
        }
        
        // Execute SOQL only when needed (first time or different user)
        cachedUser = [
            SELECT
                Id,
                Name,
                Username,
                Profile.Name,
                Crt_Bypass_Automations__c,
                Crt_Bypass_Validation_Rules__c,
                Crt_Bypass_Integration__c
            FROM
                User
            WHERE
                Id = :userId
        ];
        cachedUserId = userId;
        
        return cachedUser;
    }

    public static User getCurrentUser(){
        return getUserInfo(UserInfo.getUserId());
    }
}