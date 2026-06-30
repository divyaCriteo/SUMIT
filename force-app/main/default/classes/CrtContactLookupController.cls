/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : CrtContactLookupController
 * Author          : M.Ranjith Kumar
 * Created Date    : Mar 17, 2026
 * Description     : Searches active contacts based on the provided search term 
 *                   and returns a limited list of matching results for lookup usage.
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Mar 17, 2026  │ Ranjith Kumar M   │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */
public with sharing class CrtContactLookupController {
    
    /**
    * @description : Searches active contacts based on the provided search with name or email (LWC: CrtNewSubscriptionContact)
    * @param : searchTerm,limitSize
    * @return : List<ContactLookupResult>
    */
    @AuraEnabled(cacheable=true)
    public static List<ContactLookupResult> searchActiveContacts(String searchTerm, Integer limitSize) {
        String term = (searchTerm == null) ? '' : searchTerm.trim();
        if (term.length() < 2) return new List<ContactLookupResult>();

        Integer lim = (limitSize == null || limitSize <= 0 || limitSize > 20) ? 20 : limitSize;

        String likeTerm = '%' + String.escapeSingleQuotes(term) + '%';

        List<Contact> contacts = [
            SELECT Id, Name, Email, vlocity_cmt__Status__c, CRT_Contact_Type__c
            FROM Contact
            WHERE vlocity_cmt__Status__c = 'Active'
              AND (Name LIKE :likeTerm OR Email LIKE :likeTerm)
            ORDER BY Name
            LIMIT :lim
        ];

        List<ContactLookupResult> out = new List<ContactLookupResult>();
        for (Contact c : contacts) {
            out.add(new ContactLookupResult(
                c.Id,
                c.Name,
                c.Email,
                String.valueOf(c.vlocity_cmt__Status__c),
                String.valueOf(c.CRT_Contact_Type__c)
            ));
        }
        return out;
    }

    public class ContactLookupResult {
        @AuraEnabled public String id;
        @AuraEnabled public String name;
        @AuraEnabled public String email;
        @AuraEnabled public String status;
        @AuraEnabled public String type;

        public ContactLookupResult(String id, String name, String email, String status, String type) {
            this.id = id;
            this.name = name;
            this.email = email;
            this.status = status;
            this.type = type;
        }
    }
}