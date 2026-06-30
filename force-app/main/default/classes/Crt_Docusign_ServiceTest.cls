@isTest
public class Crt_Docusign_ServiceTest {


   

    private static final String TEST_CONTACT_EMAIL = 'kylian.mbappe@jejoueaufoot.com';

    private static final String SYSADMIN_USERNAME = 'jean-pierre.papin@jejoueaufoot.com';

    

    @TestSetup
    static void makeData(){

        User aUser = Crt_Test_Factory_User.generateSysAdminUser(SYSADMIN_USERNAME);
        insert aUser;

        Contact contactToInsert = Crt_Test_Factory_Contact.generate_Contact(TEST_CONTACT_EMAIL);
        insert contactToInsert;
    }

    @isTest
    static void signatureParameter(){
        Contact contact = [SELECT Id FROM Contact WHERE Email = :TEST_CONTACT_EMAIL];
        User sysAdmin = [SELECT Id FROM User WHERE Username = :SYSADMIN_USERNAME];

        Map<Id , String> recipientAndRole = new Map<Id , String>{
            contact.Id => 'Signer1',
            sysAdmin.Id => 'Signer2'
        };
        
        String parameter = Crt_Docusign_Service.computeRecipientParameter(recipientAndRole);
        // expected result
        String expectedResult = 'Email~kylian.mbappe@jejoueaufoot.com;FirstName~Test;LastName~Contact;Role~Signer1,Email~test@example.com;FirstName~Test;LastName~User;Role~Signer2';
        Assert.areEqual(expectedResult, parameter);
    }
}