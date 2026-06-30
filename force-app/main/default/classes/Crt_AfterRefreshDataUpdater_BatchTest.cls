@isTest
private class Crt_AfterRefreshDataUpdater_BatchTest {
    private static final String INVALID_SUFFIX = '.invalid';

    private static final String CORRECT_EMAIL = 'correct_email@incredible.email.com';
    private static final String INVALID_EMAIL = 'already_invalid@email.com' + INVALID_SUFFIX;

    

    @testSetup
    static void setupData() {
        List<Contact> contacts = new List<Contact>();
        

        // Add a couple already ending with .invalid → should not change
        contacts.add(new Contact(
            LastName = 'Jean-Daniel',
            Email = CORRECT_EMAIL
        ));
        contacts.add(new Contact(
            LastName = 'Roger',
            Email = INVALID_EMAIL
        ));

        insert contacts;
    }

    @isTest
    static void testBatchUpdatesEmails() {
        // Arrange
        List<SObjectField> emailFields = new List<SObjectField>{ Contact.Email };

        Test.startTest();
        Id jobId = Database.executeBatch(new Crt_AfterRefreshDataUpdater_Batch(Contact.SObjectType, emailFields, INVALID_SUFFIX),100);
        Test.stopTest();

        // Assert

        String updatedEmail = CORRECT_EMAIL + INVALID_SUFFIX;
        Contact valid = [SELECT Email FROM Contact WHERE Email =:updatedEmail];
        Contact invalid = [SELECT Email FROM Contact WHERE Email =:INVALID_EMAIL];

        Assert.areEqual(updatedEmail, valid.Email, 'email should have been updated');
        Assert.areEqual(INVALID_EMAIL, invalid.Email, 'email should NOT have been updated');
    }
}