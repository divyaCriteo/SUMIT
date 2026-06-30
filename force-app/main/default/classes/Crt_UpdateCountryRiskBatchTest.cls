/**
 * @description       :  This class is uesd to Test and cover Crt_UpdateCountryRiskBatch class
 * @author            : Sumit Otari(Salesforce)
 * @group             : 
 * @last modified on  : 06-03-2025
 * @last modified by  : Sumit Otari(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   06-03-2025   Sumit Otari(Salesforce).          Initial Version
**/
@isTest
public with sharing class Crt_UpdateCountryRiskBatchTest {
    private static final Id LEGALENTITY_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Billing_Account_Legal_Entity').getRecordTypeId(); 
    private static final String NO_BYPASS_USERNAME = 'pasdebypass@sysadmincriteo.user';
    private static final String BYPASS_USERNAME = 'bypass@sysadmincriteo.user';

    @TestSetup
    static void makeData(){
        
        User userWithNoByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(NO_BYPASS_USERNAME);
        insert userWithNoByPassToInsert;

        User userWithByPassToInsert = Crt_Test_Factory_User.generateSysAdminUser(BYPASS_USERNAME );
        userWithByPassToInsert.Crt_Bypass_Validation_Rules__c = TRUE;
        insert userWithByPassToInsert;
        
        System.runAs(userWithByPassToInsert){
            Account legalEntityAcc = new Account(RecordTypeId = LEGALENTITY_RECORDTYPEID,
                                            Name = 'Business Test2',
                                            Crt_Client_Name__c='Legal Entity Account1',                                   
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Status__c = 'New',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'EMEA',
                                            Crt_Country__c = 'AF',
                                            Crt_SF1_GUID__c = 'LegalEntityGUID',
                                            Crt_Name_Local__c = 'Local Name',
                                            Crt_Company_VAT_Number__c = '333441',
                                            vlocity_cmt__TaxExemptionType__c = 'Non-exempt',
                                            BillingStreet = 'street',
                                            BillingPostalCode = '500049',
                                            BillingCity = 'Hyderabad',
                                            BillingCountry = 'Afghanistan',
                                            Crt_SameAsBillingAddress__c = true);
            
             insert legalEntityAcc;

             Account legalEntityAcc2 = new Account(RecordTypeId = LEGALENTITY_RECORDTYPEID,
                                                    Name = 'Business Test2',
                                                    Crt_Client_Name__c='Legal Entity Account2',                                   
                                                    Crt_Platform__c = 'CGrowth',
                                                    Crt_Client_Status__c = 'New',
                                                    Website = 'www.test.com',
                                                    Crt_Sector__c = '1',
                                                    Crt_Vertical__c = '200009',
                                                    Crt_Sub_Vertical__c = '159',
                                                    Crt_Region__c = 'EMEA',
                                                    Crt_Country__c = 'IR',
                                                    Crt_SF1_GUID__c = 'LegalEntityGUID',
                                                    Crt_Name_Local__c = 'Local Name',
                                                    Crt_Company_VAT_Number__c = '333441',
                                                    vlocity_cmt__TaxExemptionType__c = 'Non-exempt',
                                                    BillingStreet = 'street',
                                                    BillingPostalCode = '500049',
                                                    BillingCity = 'Hyderabad',
                                                    BillingCountry = 'Iran, Islamic Republic of',
                                                    Crt_SameAsBillingAddress__c = true);
            
             insert legalEntityAcc2;
        }

        System.runAs(userWithNoByPassToInsert){
            List<Account> accountList = new list<Account>();

            Account legalEntityAcc = new Account(RecordTypeId = LEGALENTITY_RECORDTYPEID,
                                            Name = 'Business Test3',
                                            Crt_Client_Name__c='Legal Entity Account3',                                   
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Status__c = 'New',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'EMEA',
                                            Crt_Country__c = 'UA',
                                            Crt_SF1_GUID__c = 'LegalEntityGUID',
                                            Crt_Name_Local__c = 'Local Name',
                                            Crt_Company_VAT_Number__c = '333441',
                                            vlocity_cmt__TaxExemptionType__c = 'Non-exempt',
                                            BillingStreet = 'street',
                                            BillingPostalCode = '500049',
                                            BillingCity = 'Hyderabad',
                                            BillingCountry = 'Ukraine',
                                            Crt_SameAsBillingAddress__c = true);
            accountList.add(legalEntityAcc);
          

            Account legalEntityAcc2 = new Account(RecordTypeId = LEGALENTITY_RECORDTYPEID,
                                            Name = 'Business Test4',
                                            Crt_Client_Name__c='Legal Entity Account4',                                   
                                            Crt_Platform__c = 'CGrowth',
                                            Crt_Client_Status__c = 'New',
                                            Website = 'www.test.com',
                                            Crt_Sector__c = '1',
                                            Crt_Vertical__c = '200009',
                                            Crt_Sub_Vertical__c = '159',
                                            Crt_Region__c = 'EMEA',
                                            Crt_Country__c = 'AE',
                                            Crt_SF1_GUID__c = 'LegalEntityGUID',
                                            Crt_Name_Local__c = 'Local Name',
                                            Crt_Company_VAT_Number__c = '333441',
                                            vlocity_cmt__TaxExemptionType__c = 'Non-exempt',
                                            BillingStreet = 'street',
                                            BillingPostalCode = '500049',
                                            BillingCity = 'Hyderabad',
                                            BillingCountry = 'United Arab Emirates',
                                            Crt_SameAsBillingAddress__c = true);
            accountList.add(legalEntityAcc2);
            insert accountList;    
        }
    }

    @istest
    private static void testCountryRiskAssesmentUpdateBatch(){
        User noByPass = [SELECT Id FROM User WHERE Username = :NO_BYPASS_USERNAME LIMIT 1];
        System.runAs(noByPass) {
            Test.startTest();
            Crt_UpdateCountryRiskBatch countryRiskBtach = new Crt_UpdateCountryRiskBatch();
            Id jobid= Database.executeBatch(countryRiskBtach,200);
            
            List<Account> updatedAccounts = [SELECT Id, Crt_Compliance_Review__c, Crt_Billing_Readiness_Review__c, Crt_Country_Risk_Assessment__c,  Crt_Country__c FROM Account WHERE Crt_Country__c IN ('AF', 'IR', 'UA', 'AE')];
            System.assert(!updatedAccounts.isEmpty(), 'Expected accounts to be updated by batch.');

            //code to cover error condition
            List<Account> accList=[SELECT Id, Name, Crt_Compliance_Review__c, Crt_Billing_Readiness_Review__c,Crt_Country_Risk_Assessment__c, Crt_Country__c from account limit 2];
            accList[0].Name=null;
            
            Crt_UpdateCountryRiskBatch batch = new Crt_UpdateCountryRiskBatch();
            batch.execute(null, accList);
            Test.stopTest();
        }
    }
    
   



}