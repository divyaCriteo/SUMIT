/**
 * @description       : Test Class for Case Trigger and Record Trigger Flow
 * @author            : Pelika Gupta(Salesforce)
 * @group             : 
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   29-11-2024   Pelika Gupta(Salesforce)         Initial Version
 * 2.0   24-04-2025   Kalyani Vairagade (LTIM)         SF1-321 - Added method to the class to cover flow AUTO][Request][Account Creation/Update][Before C/U]
**/
@isTest
public class Crt_Case_TriggerTest {

    private static final Id BUSINESS_ACCOUNT_RECORDTYPE_ID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Business_Account').getRecordTypeId(); 
    private static final Id DIRECT_OPERATIONAL_ACCOUNT_RECORDTYPEID = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Crt_RT_Account_Direct_Operation_Account').getRecordTypeId();
    private static final Id REQUEST_ACCOUNT_CREATION_UPDATE_RECORDTYPEID = SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Crt_RT_Request_Account_Creation_Update').getRecordTypeId();
   
   
             
    @TestSetup
    static void makeData(){ 
   	
        Case caseRec = new Case(
            Crt_Account_Level__c='L2',
            Crt_New_Account_Name__c='Business Account l2 test',
            Crt_Client_Type__c='Advertiser',
            Crt_Region__c = 'APAC',
            Crt_Country__c = 'IN',
            Crt_Sector__c = '1',
            Crt_Vertical__c = '200009',
            Crt_Sub_Vertical__c = '159',
            Crt_Requestor__c=userinfo.getUserId(),
            RecordTypeId = REQUEST_ACCOUNT_CREATION_UPDATE_RECORDTYPEID);
        
        Insert caseRec;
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
        
    }
    
    @isTest
    static void requestCreationTest() {
        
      List<Case> caseList = [Select id from Case ];
      System.assertEquals(true, caseList.size() > 0,'Case is created');
    }
    
    //method to test flow CRT_AUTO_Request_Account_Creation_Update_Before_C_U
    @isTest
    static void flowRequestAccountCreationUpdateTest() {
      Case objCase = [Select id from Case where recordtypeId=:REQUEST_ACCOUNT_CREATION_UPDATE_RECORDTYPEID limit 1];
      Account acc=[select id,ParentId,Parent.ParentId from account where recordtypeId=:DIRECT_OPERATIONAL_ACCOUNT_RECORDTYPEID limit 1];
        objCase.Reason='Account verification';
        objCase.Crt_Account_ID_L2__c=acc.ParentId;
        objCase.status='On Hold';
        update objCase;
        Case objCaseUpdate = [Select id,Crt_Account_ID_L3__c from Case where recordtype.developerName='Crt_RT_Request_Account_Creation_Update' limit 1];
        System.assertEquals(acc.Parent.ParentId, objCaseUpdate.Crt_Account_ID_L3__c,'Business Account L3 updated on request');
    }
 
    
}