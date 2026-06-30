@IsTest
public class Crt_Case_InsertWithAssignementRulesTest {
    private static final Id BUSINESS_ACCOUNT_RECORDTYPE_ID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Business_Account').getRecordTypeId(); 
    private static final Id DIRECT_OPERATIONAL_ACCOUNT_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
    private static final Id FINANCE_REQUEST_RECORDTYPEID = SObjectType.Case.getRecordTypeInfosByDeveloperName().get('CRT_RT_Request_Finance_Request').getRecordTypeId();

    @IsTest
    static void testCreateCaseWithAssignment() {
        Account businessAccountL3Obj = new Account(RecordTypeId = BUSINESS_ACCOUNT_RECORDTYPE_ID,
                                                    Crt_Account_Level__c='L3',
                                                    Crt_Client_Type__c='Advertiser',
                                                    Crt_Sector__c = '1',
                                                    Crt_Vertical__c = '200009',
                                                    Crt_Sub_Vertical__c = '159',
                                                    Crt_Region__c = 'APAC',
                                                    Name = 'Business Acc Name l3'
                                                    );

        insert businessAccountL3Obj;
            
        Account businessAccountL2Obj = new Account(RecordTypeId = BUSINESS_ACCOUNT_RECORDTYPE_ID,
                                                    Crt_Account_Level__c='L2',
                                                    parentId=businessAccountL3Obj.id,
                                                    Crt_Client_Type__c='Advertiser',
                                                    Crt_Sector__c = '1',
                                                    Crt_Vertical__c = '200009',
                                                    Crt_Sub_Vertical__c = '159',
                                                    Crt_Region__c = 'APAC',
                                                    Name = 'Business Acc Name l2'
                                                    );

        insert businessAccountL2Obj;
           
        Account directAcc = new Account(RecordTypeId = DIRECT_OPERATIONAL_ACCOUNT_RECORDTYPEID,
                                                    parentId=businessAccountL2Obj.id,
                                                    Crt_Client_Name__c='DirectOpAccount',
                                                    Crt_Platform__c = 'CGrowth',
                                                    Crt_Client_Type__c = 'Retailer',
                                                    Crt_Client_Sub_type__c = 'Retailer',
                                                    Crt_Campaign_Currency__c='INR',
                                                    Crt_Client_Status__c = 'New',
                                                    Crt_Client_Segment__c='CGrowth L',
                                                    Website = 'www.test.com',
                                                    Crt_Sector__c = '1',
                                                    Crt_Vertical__c = '200009',
                                                    Crt_Sub_Vertical__c = '159',
                                                    Crt_Region__c = 'APAC',
                                                    Crt_Country__c = 'IN',
                                                    Crt_Account_Level__c = 'L1');
           
            insert directAcc;

        Case testCase = new Case(
            Subject = 'Test Case',
            Status = 'New',
            Origin = 'Manual creation',
            Type = 'Change the contract terms',
            Category__c = 'Setup a dual payor account',
            RecordTypeId = FINANCE_REQUEST_RECORDTYPEID,
            AccountId = directAcc.Id,
            Crt_Requestor__c=userinfo.getUserId()
        );

        Test.startTest();
        Crt_Case_InsertWithAssignementRules.createCaseWithAssignment(new List<Case>{testCase});
        Test.stopTest();
        
        List<Case> insertedCases = [SELECT Id, OwnerId FROM Case WHERE Subject = 'Test Case'];

        System.assertEquals(1, insertedCases.size(), 'One case should have been created.');
    }
}