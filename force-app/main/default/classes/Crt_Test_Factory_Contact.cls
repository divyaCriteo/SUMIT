@isTest
public class Crt_Test_Factory_Contact {
    public static Contact generate_Contact(String email) {
        Contact contactToReturn = new Contact(
            Email = email,
            FirstName = 'Test',
            LastName = 'Contact'
        );
        return contactToReturn;
    }
}