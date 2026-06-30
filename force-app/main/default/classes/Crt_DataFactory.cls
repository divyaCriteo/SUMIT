//Test Data Factory
@IsTest
public class Crt_DataFactory {
    private static final Id LEGALENTITY_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Crt_Helper_Account.RECTYPE_ACCLEGALENTITY).getRecordTypeId();
    private static final String NO_BYPASS_USERNAME = 'pasdebypass@sysadmincriteo.user';
    private static final String TEST_DUNS_NUMBER = '281729397';
    
    public static List<Account> createRecords(Integer count, Boolean withDnB){
        
        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(NO_BYPASS_USERNAME);
        userWithByPassToInsert.Crt_Bypass_Validation_Rules__c = TRUE;
        insert userWithByPassToInsert;
        
        List<Account> accounts = new List<Account>();
        System.runAs(userWithByPassToInsert) {
            for(Integer i = 0; i<count; i++){
                accounts.add(new Account(
                    RecordTypeId = LEGALENTITY_RECORDTYPEID,
                    Name = 'Legal Entity Acc Name'+i,
                    Crt_DUNS_Number__c = withDnB ? generateDuns(i) : null,
                    Crt_Client_Name__c='Legal Entity Account2',
                    Crt_Platform__c = 'CGrowth',
                    Website = 'www.test.com',
                    Crt_Region__c = 'AMERICAS',
                    Crt_Country__c = 'CU',
                    BillingStreet = 'street',
                    BillingPostalCode = '500049',
                    BillingState = '',
                    BillingCity = 'Hyderabad',
                    BillingCountry = 'Cuba',
                    Crt_Integration_Status__c = Crt_Helper_Account.CONST_ACTIVE,
                    ShippingStreet = 'street',
                    ShippingCity = 'Hyderabad',
                    ShippingPostalCode = '500049',
                    ShippingCountryCode = 'IN',
                    ShippingStateCode = 'AN',
                    Crt_Last_Modified_Date_for_BRIM__c=System.Now()
                ));
            }
            insert accounts;
        }
        return accounts;
        
    }
    private static String generateDuns(Integer index){
        return string.valueOf(index).leftpad(9,'0');
    }
}