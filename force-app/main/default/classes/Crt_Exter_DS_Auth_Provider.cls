/**
* @File Name : Crt_Exter_DS_Auth_Provider.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : June 4, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | June 4, 2025 |Niladri Chakraborty(Salesforce)   | Initial Version
**/

/**
* 
* The aim of this class is to implement a full custom Auth Provider.
* /!\/!\/!\/!\/!\/!\  --->>>>> BE CAREFUL for the naming of the Auth provider : it should be the same as the value of this class AUTH_PROVIDER_NAME value OTHERWISE,IT DOESNT WORK ^^ <<<<<<-----  /!\/!\/!\/!\/!\/!\/!\
* Once deployed in a Salesforce Org, it will be listed in:
* - Setup
* - Auth. Provider
* - Click on new
* - It is in the list of provider type (it appears as this class's name)
* 
* This class provides "client credential" flow for the Azure App Registration
* It uses an External Services record (of the Crt_External_Service_Integration__mdt custom metadata type) refering a Named credential that contains client ID / client secret
* The External Services record itself contains the Scope
*
* DOCUMENTATION -> https://criteo.atlassian.net/wiki/spaces/SF1/pages/3859251754/External+datasource+for+external+objects+custom+Auth+provider
*/

public class Crt_Exter_DS_Auth_Provider extends Auth.AuthProviderPluginClass{
    
    // constants
    private static final Integer ABBREVIATE_STRING_FOR_SECURITY_LOGGING_LENGHT = 10;
    private static final String CLASS_NAME = 'Crt_Exter_DS_Auth_Provider';
    private static final String CUSTOM_METADATA_TYPE = 'Crt_External_Service_Integration__mdt';
    private static final String AUTH_PROVIDER_NAME = 'Crt_Ext_DS_Azure_ClientCredentia';
    private static final String USERNAME = 'Azure Dummy User';

    // declarations
    private IRefreshTokenGenerator generator = new DefaultRefreshTokenGenerator();

    public Crt_Exter_DS_Auth_Provider() {
    }
    public Crt_Exter_DS_Auth_Provider(IRefreshTokenGenerator gen) {
        this.generator = gen;
    }

    public String getCustomMetadataType() {
        return CUSTOM_METADATA_TYPE;
    }

    public PageReference initiate(Map<String, String> authProviderConfiguration, String stateToPropagate) {
        final String baseUrl = URL.getOrgDomainURL().toExternalForm();
        final String url = baseUrl + '/services/authcallback/' + AUTH_PROVIDER_NAME + '?state=' + stateToPropagate;
        String message = 'Preparing to redirect to the following URL: ' + url.abbreviate(ABBREVIATE_STRING_FOR_SECURITY_LOGGING_LENGHT);
        Crt_Helper_LogManager.debug(message , CLASS_NAME, null);
        return new PageReference(url);
    }

    public Auth.AuthProviderTokenResponse handleCallback(
        Map<String, String> config,
        Auth.AuthProviderCallbackState callbackState
    ) {
       
        // get access token
        final String access_token = this.retrieveToken(config);
        final String refresh_token = this.generateRefreshToken();
        final String state = callbackState.queryParameters.get('state');
        
        String message = 'Handling callback with these info';
        message += '[access_token]' + access_token?.abbreviate(ABBREVIATE_STRING_FOR_SECURITY_LOGGING_LENGHT);
        message += '[refresh_token]' + refresh_token?.abbreviate(ABBREVIATE_STRING_FOR_SECURITY_LOGGING_LENGHT);
        message += '[state]' + state?.abbreviate(ABBREVIATE_STRING_FOR_SECURITY_LOGGING_LENGHT);
        Crt_Helper_LogManager.debug(message , CLASS_NAME, null);
        
        return new Auth.AuthProviderTokenResponse(AUTH_PROVIDER_NAME, access_token, refresh_token, state);
    }

    public Auth.UserData getUserInfo(
        Map<String, String> authProviderConfiguration,
        Auth.AuthProviderTokenResponse response
    ) {
        return new Auth.UserData(
            null,
            null,
            null,
            null,
            null,
            null,
            USERNAME,
            null,
            AUTH_PROVIDER_NAME,
            null,
            new Map<String, String>()
        );
    }

    public override Auth.OAuthRefreshResult refresh(Map<String, String> config, String refreshToken) {
        // generate dummy refresh token and get new access token
        final String newRefreshToken = this.generateRefreshToken();
        final String access_token = this.retrieveToken(config);
        return new Auth.OAuthRefreshResult(access_token, newRefreshToken);
    }

    private String retrieveToken(Map<String, String> config) {
        try{
          String appRegistrationMicrosoftToken = Crt_Helper_APIUtils.getAPIMToken(AUTH_PROVIDER_NAME);
          return appRegistrationMicrosoftToken;    
        }
        catch(Exception ex){
            String message = 'An error occured when calling authentication on Azure App registration, see error: ' + ex.getMessage();
            Crt_Helper_LogManager.error(message , CLASS_NAME, null);
            throw ex;
        }
        
    }    

    private String generateRefreshToken() {
        return this.generator.generate();
    }

    /**
     * Interface to allow us to override refresh token generation when testing.
     */
    public interface IRefreshTokenGenerator {
        String generate();
    }

    /**
     * Default implementation for runtime.
     */
    public class DefaultRefreshTokenGenerator implements IRefreshTokenGenerator {
        public String generate() {
            final String refreshToken = EncodingUtil.base64Encode(Crypto.generateAesKey(128));
            return refreshToken;
        }
    }
}