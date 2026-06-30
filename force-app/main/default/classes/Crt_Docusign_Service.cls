public class Crt_Docusign_Service {

    private static final String DOCUSIGN_SERVICE_CLASS_NAME = 'Crt_Docusign_Service';


    // For information on how to build the URLs, check the documentation : https://support.docusign.com/s/document-item?language=fr&bundleId=srl1586134368658&topicId=nxl1649872087756.html&_LANG=frfr
    public static String computeRecipientParameter(Map<Id , String> mapOfContactIds_UserIds_To_SignerRole){
        List<User> users = [
            SELECT
                Id,
                FirstName,
                LastName,
                Email
            FROM
                User
            WHERE
                Id IN :mapOfContactIds_UserIds_To_SignerRole.keySet()
        ];


        List<Contact> contacts = [
            SELECT
                Id,
                FirstName,
                LastName,
                Email
            FROM
                Contact
            WHERE
                Id IN :mapOfContactIds_UserIds_To_SignerRole.keySet()
        ];

        // 1 List of contacts and Users
        List<SOBject> contactSAndUsers = new List<SOBject>();
        contactSAndUsers.addAll(contacts);
        contactSAndUsers.addAll(users);

        Set<String> signerConfigurations = new Set<String>();
        for(SOBject contactOrUserSOBject : contactSAndUsers){
            String signerRole = mapOfContactIds_UserIds_To_SignerRole.get(contactOrUserSOBject.Id);
            
            // Since the field names are the same on contact and User, we can use it as key
            String firstName = (String)contactOrUserSOBject.get('FirstName');
            String lastName = (String)contactOrUserSOBject.get('LastName');
            String email = (String)contactOrUserSOBject.get('Email');

            String signerConfigToAddToSet = 'Email~' + email + ';FirstName~' + firstName + ';LastName~' + lastName + ';Role~' + signerRole;
            signerConfigurations.add(signerConfigToAddToSet);
        }
        String fullConfigToReturn = String.join(signerConfigurations , ',');
        return fullConfigToReturn;
    }
}