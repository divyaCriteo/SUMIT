@isTest
public class Crt_Sales_Team_Org_Upd_JobTest {
    private static final Integer USER_COUNT_TO_SIMULATE = 100;
    private static final String BASE_USERNAME = 'barbar_le_costaud@napoleon.fr';


    @TestSetup
    static void makeData(){
        Crt_Trigger_Service.bypassTrigger = true;

        Profile sysAdminProfile = Crt_Test_Factory_User.sysAdminProfile();        
        List<User> uList = new List<User>();
        for(Integer i = 0 ; i < USER_COUNT_TO_SIMULATE ; i++){
            
            // create users
            String username = generateTestUserName(i);
            User userToInsert = Crt_Test_Factory_User.generateUser(username, sysAdminProfile.Id);
            userToInsert.FederationIdentifier = username;
            uList.add(userToInsert);
        }
        insert uList;
        Crt_Trigger_Service.bypassTrigger = false;
    }


    



   @isTest
   public static void largeAmountOfUsers(){
        List<Map<String, Object>> LARGE_FAKE_DATASET_TO_RETURN_BY_MOCK_HTTP = new  List<Map<String, Object>>();

        // Generate the fake answer of API
        for(Integer i = 0 ; i < USER_COUNT_TO_SIMULATE ; i++){
            String userName =  generateTestUserName(i);
            // Create fake http return
            Map<String , Object> stoModelInfo = new Map<String , Object>();
            stoModelInfo.put('so_sto_level_1_name', 'so_sto_level_1_name');
            stoModelInfo.put('so_sto_level_2_name','so_sto_level_2_name');
            stoModelInfo.put('so_sto_level_3_name','so_sto_level_3_name');
            stoModelInfo.put('so_sto_level_4_name','so_sto_level_4_name');
            stoModelInfo.put('so_sto_level_5_name','so_sto_level_5_name');
            stoModelInfo.put('employee_ad_login', userName);

            LARGE_FAKE_DATASET_TO_RETURN_BY_MOCK_HTTP.add(stoModelInfo);
        }



        Test.startTest();
        Crt_Helper_DaaPTest.setupMockExternalService();


        String resultAsAJSON = Crt_Helper_DaaPTest.generateSuccessJSONResponse(LARGE_FAKE_DATASET_TO_RETURN_BY_MOCK_HTTP);

        // Mock HTTP response setup
        HttpResponse response = new HttpResponse();
        response.setStatusCode(200);
        response.setBody(resultAsAJSON);

        // Set up the HTTP mock
        Test.setMock(HttpCalloutMock.class, new Crt_Helper_DaaPTest.MockHttpResponseGenerator(response));

        Database.executeBatch(new Crt_Sales_Team_Org_Upd_Job());

        Test.stopTest();


        // Now do the necessary verifications
        // the fields should have been updated
        // Crt_STO_Level1_Desc__c -> the string so_sto__level_1_name
        // Crt_STO_Level2_Desc__c -> the string so_sto__level_2_name
        // Crt_STO_Level3_Desc__c -> the string so_sto__level_3_name
        // Crt_STO_Level4_Desc__c -> the string so_sto__level_4_name
        // Crt_STO_Level5_Desc__c -> the string so_sto__level_5_name

        String usernameLike = '%' + BASE_USERNAME;
        for(User loopUserToVerify : [SELECT Id , UserName, Crt_STO_Level1_Desc__c , Crt_STO_Level2_Desc__c, Crt_STO_Level3_Desc__c, Crt_STO_Level4_Desc__c, Crt_STO_Level5_Desc__c FROM User WHERE UserName LIKE :usernameLike]){
            Assert.areEqual('so_sto_level_1_name', loopUserToVerify.Crt_STO_Level1_Desc__c, 'Invalid value of Crt_STO_Level1_Desc__c for user ' + loopUserToVerify.UserName);
            Assert.areEqual('so_sto_level_2_name', loopUserToVerify.Crt_STO_Level2_Desc__c, 'Invalid value of Crt_STO_Level2_Desc__c for user ' + loopUserToVerify.UserName);
            Assert.areEqual('so_sto_level_3_name', loopUserToVerify.Crt_STO_Level3_Desc__c, 'Invalid value of Crt_STO_Level3_Desc__c for user ' + loopUserToVerify.UserName);
            Assert.areEqual('so_sto_level_4_name', loopUserToVerify.Crt_STO_Level4_Desc__c, 'Invalid value of Crt_STO_Level4_Desc__c for user ' + loopUserToVerify.UserName);
            Assert.areEqual('so_sto_level_5_name', loopUserToVerify.Crt_STO_Level5_Desc__c, 'Invalid value of Crt_STO_Level5_Desc__c for user ' + loopUserToVerify.UserName);
        }

   }


   @isTest
   public static void errorTest(){

       Integer level1LenghtFieldSize =User.Crt_STO_Level1_Desc__c.getDescribe().getLength();


        List<Map<String, Object>> DATASET_TO_RETURN_BY_MOCK_HTTP = new  List<Map<String, Object>>();
        Map<String , Object> stoModelInfo = new Map<String , Object>();
        String userName = generateTestUserName(1);
        stoModelInfo.put('employee_ad_login', userName);
        String tooLongValue = generateRandomStringOfLenght(level1LenghtFieldSize + 1);
        stoModelInfo.put('so_sto_level_1_name', tooLongValue);

        DATASET_TO_RETURN_BY_MOCK_HTTP.add(stoModelInfo);
        
        Test.startTest();
        Crt_Helper_DaaPTest.setupMockExternalService();
        String resultAsAJSON = Crt_Helper_DaaPTest.generateSuccessJSONResponse(DATASET_TO_RETURN_BY_MOCK_HTTP);

        // Mock HTTP response setup
        HttpResponse response = new HttpResponse();
        response.setStatusCode(200);
        response.setBody(resultAsAJSON);

        // Set up the HTTP mock
        Test.setMock(HttpCalloutMock.class, new Crt_Helper_DaaPTest.MockHttpResponseGenerator(response));

        Database.executeBatch(new Crt_Sales_Team_Org_Upd_Job());

        Test.stopTest();

        // check user was not updated because field is too long
        User notUpdatedUser = [SELECT Id, Crt_STO_Level1_Desc__c FROM USER WHERE Username = :userName];
        Assert.areNotEqual(tooLongValue, notUpdatedUser.Crt_STO_Level1_Desc__c, 'An error should have been raised and so the field should not have the value');
        
        // check a logs are created
        List<Criteo_Log__c> logs = [SELECT Id FROM Criteo_Log__c];
        Assert.isFalse(logs.isEmpty() , 'Logs should have been generated');
   }
    
    


    private static String generateTestUserName(Integer prefix){
        return prefix + BASE_USERNAME;
    }

    private static String generateRandomStringOfLenght(Integer expectedLenght){
        String strToReturn = '';
        for(Integer i = 0 ; i < expectedLenght; i++){
            strToReturn +='a';
        }
        return strToReturn;
    }
}