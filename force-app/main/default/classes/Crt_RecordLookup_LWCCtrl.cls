/**
* @File Name        : Crt_RecordLookup_LWCCtrl.cls
* @Description      : Class to get contact, leads and user records by Name or Email
* @Author           : Kalyani Vairagade (LTIM) 
* @Last Modified By : Kalyani Vairagade
* @Last Modified On : September 8, 2025
* @Modification Log :
*==============================================================================
* Ver | Date           | Author              | Modification
*==============================================================================
* 1.0 | September 8, 2025 | Kalyani Vairagade | Initial Version Created the class as a part of SF1-22286
**/
public without sharing class Crt_RecordLookup_LWCCtrl {
    // Map object types to icons
    public static final Map<String, String> RECORD_ICON_MAP = new Map<String, String>{
                                                                                'Contact' => 'standard:contact',
                                                                                 'Lead'    => 'standard:lead',
                                                                                  'User'    => 'standard:user'
                                                                                };
    
    /**
    * @description : method to get contact, leads and user records by search key passed from lwc
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-22286
    * @param       : searchString - search key from lwc
    * @return      : List<Map<String, String>> return result
    */
    @AuraEnabled
    public static List<Map<String, String>> searchQuery(String searchString) {
        List<Map<String, String>> results = new List<Map<String, String>>();
        
        try {
            if (String.isBlank(searchString)) {
                return results;
            }
            
            String likeStr = '%' + searchString + '%';
            
          
            // Contacts (Name or Email contains search string)
            for (Contact objContact : [ SELECT Id, 
                                               Name, 
                                               Email 
                                        FROM Contact 
                                        WHERE Email != null 
                                        AND (Name LIKE :likeStr OR Email LIKE :likeStr) 
                                        WITH SYSTEM_MODE LIMIT 5 
            ]) {
                results.add(new Map<String, String>{
                    'Id'    => objContact.Id,
                    'Name'  => objContact.Name,
                    'Email' => objContact.Email,
                    'Type'  => 'Contact',
                    'Icon'  => RECORD_ICON_MAP.get('Contact')
                });
            }
            
            // Leads
            for (Lead objLead : [SELECT Id, 
                                        Name, 
                                        Email 
                                FROM Lead 
                                WHERE Email != null 
                                AND (Name LIKE :likeStr OR Email LIKE :likeStr) 
                                WITH SYSTEM_MODE LIMIT 5
            ]) {
                results.add(new Map<String, String>{
                    'Id'    => objLead.Id,
                    'Name'  => objLead.Name,
                    'Email' => objLead.Email,
                    'Type'  => 'Lead',
                    'Icon'  => RECORD_ICON_MAP.get('Lead')
                });
            }
            
            // Users
            for (User objUser : [SELECT Id, 
                                        Name,
                                        Email 
                                FROM User 
                                WHERE IsActive = true 
                                AND Email != null 
                                AND (Name LIKE :likeStr OR Email LIKE :likeStr) 
                                WITH SYSTEM_MODE LIMIT 5
            ]) {
                results.add(new Map<String, String>{
                    'Id'    => objUser.Id,
                    'Name'  => objUser.Name,
                    'Email' => objUser.Email,
                    'Type'  => 'User',
                    'Icon'  => RECORD_ICON_MAP.get('User')
                });
            }
            
        } catch (Exception e) {
            throw new AuraHandledException('Search failed: ' + e.getMessage());
        }
        
        return results;
    }
}