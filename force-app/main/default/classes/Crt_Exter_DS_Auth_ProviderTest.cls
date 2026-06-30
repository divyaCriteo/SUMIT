/**
* @File Name : Crt_Exter_DS_Auth_ProviderTest.cls
* @Description :
* @Author            :Sumit Otari 
* @Last Modified By :
* @Last Modified On : June 10, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | June 10, 2025 | Sumit Otari  | Initial Version
**/
@IsTest
public class Crt_Exter_DS_Auth_ProviderTest {
	
	// Mock class to simulate token generation
    private class MockRefreshTokenGenerator implements Crt_Exter_DS_Auth_Provider.IRefreshTokenGenerator {
        public String generate() {
            return 'mock_refresh_token';
        }
    }
	
	@isTest
    static void testInitiate() {
		// Setup
        Crt_Exter_DS_Auth_Provider authProvider = new Crt_Exter_DS_Auth_Provider(new MockRefreshTokenGenerator());

        // Mock data
        Map<String, String> authProviderConfig = new Map<String, String>();
        String state = 'testState';

		 // Execute
        Test.startTest();
        PageReference result = authProvider.initiate(authProviderConfig, state);
        Test.stopTest();

		// Assert
        System.assertNotEquals(result, null, 'The initiate method should return a PageReference.');
        System.assert(result.getUrl().contains('state=testState'), 'The redirect URL should contain the state parameter.');

	}
    
    // Test method for handleCallback()
    @isTest
    static void testHandleCallback() {
        // Setup
        Crt_Exter_DS_Auth_Provider authProvider = new Crt_Exter_DS_Auth_Provider(new MockRefreshTokenGenerator());

        // Mock data
        Map<String, String> config = new Map<String, String>();
       	Map<String,String> queryParams = new Map<String,String>(); 
        queryParams.put('code','code'); 
        
        Auth.AuthProviderCallbackState cbState = new Auth.AuthProviderCallbackState(null,null,queryParams);

        // Mock token retrieval
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Execute
        Test.startTest();
        Auth.AuthProviderTokenResponse response = authProvider.handleCallback(config, cbState);
        Auth.UserData userData = authProvider.getUserInfo(queryParams, response);
        Auth.OAuthRefreshResult refreshResult = authProvider.refresh(config,'test');
        String metadataName = authProvider.getCustomMetadataType();
        Test.stopTest();
		
        // Assert
        System.assertNotEquals(null, response, 'The handleCallback method should return a valid AuthProviderTokenResponse.');
        System.assertNotEquals(null, userData, 'The getUserInfo method should return a valid user info.');
        System.assertNotEquals(null, refreshResult, 'The refresh method should return a valid refresh result.');
       
    }
    
    @isTest
    static void testgetUserInfo() {
        Crt_Exter_DS_Auth_Provider.IRefreshTokenGenerator refreshToken = new Crt_Exter_DS_Auth_Provider.DefaultRefreshTokenGenerator();
        String token = refreshToken.generate();
        System.assertNotEquals(null, token, 'The generate method should return a valid token.');
        

    }
    public class MockHttpResponseGenerator implements HttpCalloutMock { 
    	public HTTPResponse respond(HTTPRequest req){
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200); // Simulating a successful response
            res.setBody('{"access_token":"mock_access_token"}');
            return res; 
            
        }
    }
}