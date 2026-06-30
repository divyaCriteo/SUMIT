public with sharing class ContactController {
    @AuraEnabled(cacheable=true)
    public static List<Contact> searchContacts(String keyword) {
        return [
            SELECT Id, Name, Email, Phone 
            FROM Contact 
            WHERE Name LIKE :('%' + keyword + '%') 
            LIMIT 10
        ];
    }

    @AuraEnabled
    public static Contact createNewContact(String firstName, String lastName, String email, String phone, String accountName) {
        List<Account> accList = [SELECT Id FROM Account WHERE Name = :accountName LIMIT 1];
        
        if (accList.isEmpty()) {
            throw new AuraHandledException('No Account found with name: ' + accountName);
        }
        
        Contact newContact = new Contact(
            FirstName = firstName,
            LastName = lastName,
            Email = email,
            Phone = phone,
            AccountId = accList[0].Id
        );
        insert newContact;
        
        return [SELECT Id, Name, Email, Phone FROM Contact WHERE Id = :newContact.Id];
    }
    
    
}