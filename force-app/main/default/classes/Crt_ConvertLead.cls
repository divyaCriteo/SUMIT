/**
* @description       : Convert Lead to Account, Contact and Opportunity
* @author            : Dinesh Kumar Voonna(Salesforce)
* @group             : 
* Test Class         : Crt_ConvertLeadTest
* @last modified on  : 18-06-2025
* @last modified by  : Vivek Nayak(LTIM)
* Modifications Log
* Ver   Date         Author                            Modification
* 1.0   10-10-2024   Dinesh Kumar Voonna(Salesforce)   Initial Version
* 1.0   19-09-2025   Priyanka Gupta                    SF1-23751      
* 1.0   29-09-2025   Vivek Nayak                       SF1-24408
**/
global without sharing class Crt_ConvertLead implements vlocity_cmt.VlocityOpenInterface,System.Callable{
    
    public static final String CLASS_NAME                               = 'Crt_ConvertLead.';
    public static final String METHOD_CONVERT_LEAD                      = 'convertLead';
    public static final string METHOD_UPDATE_OPP_CON_ROLE               = 'updateOpportunityContactRole';
    public static final string METHOD_UPDATE_LEADCURRENCY               = 'updateLeadCurrency';
    public static final String NODE_LEAD_EXISTING_DETAILS               = 'LeadExistingData'; //SF1-23751
    public static final String NODE_ACCOUNT_DETAILS                     = 'createAccount';
    public static final String NODE_CONTACT_DETAILS                     = 'createContact';
    public static final String NODE_ACR_DETAILS                         = 'createACR';
    public static final String NODE_OPPORTUNITY_DETAILS                 = 'createOpportunity';
    public static final string NODE_OPPCONROLE                          = 'updateOppContactRole';
    public static final String NODE_ACCOUNT_TYPE                        = 'accountType'; 

    public static final String NODE_CONTACTID                           = 'contactId';
    public static final String NODE_CONTACT_FIRST_NAME                  = 'firstName';
    public static final String NODE_CONTACT_LAST_NAME                   = 'lastName';
    public static final String NODE_CONTACT_EMAIL                       = 'email';
    public static final String NODE_ACCOUNTID					        = 'accountId'; 
    public static final String NODE_SALUTATION							= 'salutation';
    public static final String NODE_LANGUAGE							= 'language';
    public static final String NODE_BUSINESS_PHONE						= 'bPhone';
    public static final String NODE_JOB_TITLE							= 'jobTitle';
    public static final String NODE_SENIORITY_LEVEL					    = 'seniorityLevel';
    public static final String NODE_MOBILE_PHONE						= 'mPhone';
    public static final String NODE_NOTES								= 'notes';
    public static final String NODE_MAILING_STREET						= 'maialingStreet';
    public static final String NODE_MAILING_POSTAL_CODE				    = 'mailingPostalCode';
    public static final String NODE_MAILING_CITY						= 'mailingCity';
    public static final String NODE_MAILING_STATE						= 'mailingState';
    public static final String NODE_MAILING_COUNTRY					    = 'mailingCountry';
    public static  final String NODE_EXISTING_CONID                      = 'existingContactId';
    public static final String VALID                                    = 'Valid';
    public static final String ACTIVE                                   = 'Active';
    public static final String SUCCESS_REC_ID                           = 'SuccessRecordId';
    public static final String NODE_LEAD_AGENCY                         = 'leadAgency';
    public static final String NODE_AGENCY_CONTACT                      = 'agencyContact';
    public static final String NODE_AGENCY_STATUS                       = 'leadAgencyStatus';
    public static final String NODE_AQUISITION_CHANNEL                  = 'acquisitionChannel';
    public static final String NODE_WEBSITE_CURRENCY                    = 'websiteCurrency';
    
    public static final String NODE_INFLUENCER_LEVEL                    = 'influencerLevel';
    public static final String NODE_REL_STRENGTH                        = 'relationshipStrength';
    public static final String NODE_ROLES                               = 'roles';
    public static final String NODE_ACR_ID                              = 'acrId';
    
    public static final String NODE_INPUT                               = 'input';
    public static final String NODE_OUTPUT                              = 'output';
    public static final String NODE_OPTIONS                             = 'options';
    
    public static final String NODE_LEADID                              = 'leadId';    
    public static final String NODE_OPPORTUNITYID                       = 'opportunityId';
    public static final String NODE_OPP_NAME                            = 'opportunityName';
    public static final String NODE_ERROR                               = 'leadErrors';
    
    public static final String NODE_EXISTING_ACCID                      = 'ExistingAccountId';
    public static final String NODE_COMPANY_NAME                        = 'companyName';
    public static final String NODE_PARENT                              = 'parent';
    public static final String NODE_CUSTOM_PARENT                       = 'customParent';
    public static final String NODE_PLATFORM                            = 'platform';
    public static final String NODE_SECTOR                              = 'sector';
    public static final String NODE_CLIENT_TYPE                         = 'clientType';
    public static final String NODE_VERTICAL                            = 'vertical';
    public static final String NODE_CLIENT_SUBTYPE                      = 'clientSubType';
    public static final String NODE_CLIENT_SEGMENT                      = 'clientSegment';
    public static final String NODE_SUB_VERTICAL                        = 'subVertical';
    public static final String NODE_REGION                              = 'region';
    public static final String NODE_WEBSITE                             = 'website';
    public static final String NODE_COUNTRY                             = 'country';
    public static final String NODE_CAMP_CURRENCY                       = 'campaignCurrency';
    public static final String NODE_SALES                              = 'sales';  //Added for SF1-65
    public static final String NODE_ACC_LEVEL                           = 'accountLevel';
    public static final String NODE_CLIENT_STATUS                       = 'clientStatus';
    public static final String NODE_ACC_VALIDATION                      = 'accountValidation';
    public static final String NODE_ACC_RECORDTYPE_NAME                 = 'accRecordTypeDeveloperName';
    public static final String NODE_TOTAL_EMPLOYEES                     = 'totalEmployees';
    public static final String NODE_SHIP_STREET                         = 'shippingStreet';
    public static final String NODE_SHIP_STATE                          = 'shippingState';
    public static final String NODE_SHIP_COUNTRY                        = 'shippingCountry';
    public static final String NODE_SHIP_POSTAL                         = 'shippingPostalCode';
    public static final String NODE_SHIP_CITY                           = 'shippingCity';
    public static final String NODE_ANN_REVENUE                         = 'annualRevenue'; /****For SF1-23751 ****/
    public static final String NODE_UNIQ_VISITORS                       = 'uniqueVisitors';
    public static final String NODE_OWNERID                             = 'ownerId';
    public static final String NODE_ACC_SOURCE                          = 'accountSource';
    public static final String NODE_LEAD_UTM_MEDIUM                     = 'UtmMedium';
    public static final String NODE_LEAD_UTM_CAMPAIGN                   = 'UtmCampaign';
    public static final String NODE_LEAD_UTM_SOURCE                     = 'UtmSource';
    public static final String NODE_LEAD_UTM_PAID_MEDIA                 = 'UtmPaidMediaDetail';
    public static final String NODE_LEAD_UTM_CONTENT                    = 'UtmContent';
    public static final String NODE_LEAD_INDUSTRY                       = 'Industry';
    public static final String NODE_LEAD_CLIENT_AGENCY                  = 'ClientAgency';
    public static final String NODE_LEAD_ADVERTISING_BUDGET             = 'AdvertisingBudget';
    public static final String NODE_LEAD_INTERNATIONAL_NETWORK          = 'AgencyInternationalNetwork';
    public static final String NODE_LEAD_OFFICE_AGENCY                  = 'OfficesAgency';
    /**************Added for SF1-24408**************/
    public static final String NODE_LEAD_ACCOUNT_ENGAGEMENT_HARD_BOUNCED= 'AccountEngagementHardBounced'; 
    public static final String NODE_LEAD_AGENCY_PRODUCT_INTEREST        = 'AgencyProductInterest';
    public static final String NODE_LEAD_CONSENT_GROUNDS                = 'ConsentGrounds';
    public static final String NODE_LEAD_CONSENT_GROUNDS_DATE           = 'ConsentGroundsDate';
    public static final String NODE_LEAD_ADDRESS                        = 'Address';
    public static final String NODE_LEAD_DATA_SOURCE_DATE               = 'DataSourceDate';
    public static final String NODE_LEAD_DEPARTMENT                     = 'Department';
    public static final String NODE_LEAD_DEVICE_ID                      = 'DeviceID';
    public static final String NODE_LEAD_EMAIL_STATUS                   = 'EmailStatus'; 
    public static final String NODE_LEAD_FAX                            = 'Fax';
    public static final String NODE_LEAD_MARKETNG_UNIQUE_ID             = 'MarketingUniqueID';
    public static final String NODE_LEAD_MOST_RECENT_CAMPAIGN           = 'MostRecentCampaign';          
    public static final String NODE_LEAD_MQL                            = 'MQL';
    public static final String NODE_LEAD_MQL_MOST_RECENT_DATE           = 'MQLMostRecentDate';
    public static final String NODE_LEAD_MQL_TIMESTAMP                  = 'MQLTimestamp';
    public static final String NODE_LEAD_PRODUCT_INTEREST               = 'ProductInterest';
    public static final String NODE_LEAD_REQUEST_EMAIL_OPT_OUT          = 'RequestEmailOptOut';
    public static final String NODE_LEAD_SELF_ATTRIBUTED_SOURCE         = 'SelfAttributedSource';
    public static final String NODE_LEAD_SELF_ATTRIBUTED_SOURCE_NORMALIZED = 'SelfAttributedSourceNormalized'; 
    public static final String NODE_LEAD_SEND_CONSENT_CONFIRMATION_EMAIL= 'SendConsentConfirmationEmail';
    public static final String NODE_LEAD_UTM_CAMPAIGN_DYNAMIC           = 'UtmCampaignDynamic';
    public static final String NODE_LEAD_UTM_CONTENT_DYNAMIC            = 'UtmContentDynamic';
    public static final String NODE_LEAD_UTM_MEDIUM_DYNAMIC             = 'UtmMediumDynamic';
    public static final String NODE_LEAD_UTM_PAID_MEDIA_DETAIL_DYNAMIC  = 'UtmPaidMediaDetailDynamic';
    public static final String NODE_LEAD_UTM_SOURCE_DYNAMIC             = 'UtmSourceDynamic';
    public static final String NODE_LEAD_UTM_TERM_DYNAMIC               = 'UtmTermDynamic';    
    public static final String NODE_LEAD_PARDOT_SOURCE                  = 'PardotSource' ;
    
    public static final String NODE_LEAD_ReEngagement_Date             = 'Re-engagementDate'; 
    public static final String NODE_LEAD_SOURCE_DETAIL                  = 'LeadSourceDetail';
    public static final String NODE_NEWSLETTERS                          = 'Newsletters';
    public static final String NODE_MARKETING_SOURCE                     = 'MarketingSource';
    public static final String NODE_CRITEO_PRODUCTS                  = 'CriteoProducts';
    public static final String NODE_WEBINARS_EVENTS                  = 'WebinarsAndEvents';
    public static final String NODE_INDUSTRY_INFORMATION                  = 'IndustryInformation';
    
    public static final String NODE_LEAD_EXPECTED_CRITEO_CAMPAIGN_START_DATE     = 'ExpectedCriteoCampaignStartDate';
    public static final String NODE_LEAD_EXPERIENCE_MANAGING_PLATFORM_CAMPAIGNS  = 'ExperienceManagingPlatformCampaigns';
    
    /*************************************************/
    public static final String NODE_MANAGED_AGENCY                      = 'managedAgency';
    public static final String CLIENTSTATUS_NEW                         = 'New';
    public static final String CLIENTSTATUS_PROSPECT                    = 'Prospect';
    public static final String NODE_EXISTING_OPPID                      = 'existingOpportunityId';
    public static final String NODE_DEAL_CLOSED_DATE                    = 'dealClosedDate';
    public static final String NODE_FORECAST_CATEGORY                   = 'forecastCategory';
    public static final String NODE_LEAD_SOURCE                         = 'leadSource';
    public static final String NODE_AGENCY_ID                           = 'managingAgencyId';
    public static final String NODE_OPP_CURRENCYCODE                    = 'oppCurrencyISOCode';
    public static final String NODE_OPP_NAME_SUFFIX                     = 'oppNameSuffix';
    public static final String NODE_OPP_SOURCE                          = 'oppSource';
    public static final String NODE_PROBABILITY                         = 'probability';
    public static final String NODE_STAGE                               = 'stage';
    public static final String NODE_SUB_STAGE                           = 'subStage';
    public static final String NODE_COMPETITORS                         = 'competitors';
    public static final String NODE_OTHERCOMPETITORS                    = 'otherCompetitors';
    public static final String NODE_EXP_LAUNCH_DATE                     = 'expectedLaunchDate';
    public static final String NODE_ESTIMATED_AMOUNT                    = 'estimatedAmount';
    public static final String NODE_PITCH_EFFORT                        = 'pitchEffort';
    public static final String NODE_OPP_CON_ROLE                        = 'contactRole';
    public static final String NODE_OPP_CON_ROLE_ID                     = 'oppContRoleId';
    public static final String ERROR_ACR                                = 'Opportunity Contact not found for this opportunity';
    public static final String ERRORS_KEY                               = 'Errors';
    public static final String ERROR_MESSAGE                            = 'There was an unknown error in converting lead.';
    public static final String NEW_ACCOUNT                              = 'NEW_ACCOUNT'; 

    public Object call(String action, Map<String,Object> args) {        
        Map<String,Object> inputMap = (Map<String,Object>)args.get(NODE_INPUT);
        Map<String,Object> outMap = (Map<String,Object>)args.get(NODE_OUTPUT);
        Map<String,Object> options = (Map<String,Object>)args.get(NODE_OPTIONS);
        
        return invokeMethod(action, inputMap, outMap, options); 
    }
    
    public Boolean invokeMethod(String methodName,Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options) {
        if(methodName == METHOD_CONVERT_LEAD) {
            return convertLead(inputMap,outMap,options);
        } 
        if(methodName == METHOD_UPDATE_OPP_CON_ROLE) {
            return updateOpportunityContactRole(inputMap,outMap,options);
        }
         if(methodName == METHOD_UPDATE_LEADCURRENCY) {
            return updateleadCurrency(inputMap,outMap,options);
        }
        return null;
    } 
    private Boolean updateleadCurrency(Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options) {
        try{
            String leadId = String.valueOf(inputMap.get(NODE_LEADID));
            String oppCurrency = String.valueOf(inputMap.get(NODE_OPP_CURRENCYCODE));
            if(String.isNotBlank(leadId) && String.isNotBlank(oppCurrency)) {
                Lead leadToUpdate = new Lead(Id = leadId, CurrencyIsoCode = oppCurrency);
                update as system leadToUpdate;
            }
            outMap.put(NODE_ERROR,null);
        } catch(Exception ex) {
            outMap.put(NODE_ERROR,ex.getMessage());
            Crt_Helper_LogManager.pushError(ex , CLASS_NAME + ' ' + METHOD_UPDATE_LEADCURRENCY, ex.getStackTraceString());            
        }
        return true;
    }
    
    private Boolean convertLead(Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options) {
        Savepoint sp = Database.setSavepoint();
        final String leadId = String.valueOf(inputMap.get(NODE_LEADID));
        LeadStatus convertStatus = [SELECT Id, ApiName FROM LeadStatus WHERE IsConverted=true WITH SECURITY_ENFORCED LIMIT 1];
        
        try{
            update as system new Lead(id = leadId, Crt_ReEngagement_date__c = null, Crt_Is_Converting__c= true);
            createAccount((Map<String,Object>)inputMap.get(NODE_ACCOUNT_DETAILS),(Map<String,Object>)inputMap.get(NODE_LEAD_EXISTING_DETAILS),outMap, options);
            createContact((Map<String,Object>)inputMap.get(NODE_CONTACT_DETAILS),(Map<String,Object>)inputMap.get(NODE_LEAD_EXISTING_DETAILS),outMap, options);
            updateACR((Map<String,Object>)inputMap.get(NODE_ACR_DETAILS),outMap, options);
            createOpportunity(inputMap,outMap, options);
            String accountType = String.valueOf(inputMap.get(NODE_ACCOUNT_TYPE));

            final Id contactId = String.valueOf(outMap.get(NODE_CONTACTID));
            
            Database.LeadConvert lc = new database.LeadConvert();
            lc.setLeadId(leadId);
            lc.setConvertedStatus(convertStatus.ApiName);
            lc.setAccountId(String.valueOf(outMap.get(NODE_ACCOUNTID)));
            lc.setContactId(contactId);
            lc.setOpportunityId(String.valueOf(outMap.get(NODE_OPPORTUNITYID)));
            
            //SF1-25604 - Update lead is only for New Accounts//
            if(accountType != null && accountType.equalsIgnoreCase(NEW_ACCOUNT)){  
                updateLead(leadId, (Map<String,Object>)inputMap.get(NODE_ACCOUNT_DETAILS),(Map<String,Object>)inputMap.get(NODE_CONTACT_DETAILS),(Map<String,Object>)inputMap.get(NODE_LEAD_EXISTING_DETAILS), outMap, options);
           } 

            
            final Id oppId = lc.getOpportunityId();
            Opportunity opp = [select Id, name, Pricebook2Id, CurrencyIsoCode from opportunity where id=:oppId WITH SECURITY_ENFORCED limit 1];
            
            Database.LeadConvertResult lcr = Database.convertLead(lc,false, AccessLevel.SYSTEM_MODE);
            
            if(lcr.isSuccess()) {  
                if(String.isBlank(String.valueOf(((Map<String,Object>)inputMap.get(NODE_CONTACT_DETAILS))?.get(NODE_EXISTING_CONID)))) {
                    update as system new Contact(Id=contactId,Crt_Tech_Is_Converted__c=FALSE);
                }
                update as system new Opportunity(Id = opp.Id, Pricebook2Id = opp.Pricebook2Id, CurrencyIsoCode = opp.CurrencyIsoCode);
                outMap.put(NODE_OPP_NAME,opp.Name);
                outMap.put(NODE_ERROR,null);
            } else {
                Database.rollback(sp);
                outMap.put(NODE_ERROR,getErrorMessage(lcr.getErrors()));
                Crt_Helper_LogManager.pushDataBaseError(lcr.getErrors() , CLASS_NAME + ' ' + METHOD_CONVERT_LEAD, '');                 
            }
        } catch(Exception ex) {
            Database.rollback(sp);
            outMap.put(NODE_ERROR,ex.getMessage());
            Crt_Helper_LogManager.pushError(ex , CLASS_NAME + ' ' + METHOD_CONVERT_LEAD, ex.getStackTraceString());            
        }
        return true;
    }
    
    private static void createAccount(Map<String,Object> accountDetails,Map<String,Object> leadExistingDetails, Map<String,Object> outMap,Map<String,Object> options) {
        String accountId                            = String.valueOf(accountDetails.get(NODE_EXISTING_ACCID));
        final String clientStatus                   = String.valueOf(accountDetails.get(NODE_CLIENT_STATUS)); 
        String parentAccountId                      = String.valueOf(accountDetails.get(NODE_PARENT));
        String customParentAccountId                = String.valueOf(accountDetails.get(NODE_CUSTOM_PARENT));
        String salesUserId                         = String.valueOf(accountDetails.get(NODE_SALES)); //Added for SF1-65
        if(accountId == null || accountId == '') {         
            Account acc                             = new Account();
            acc.Crt_Client_Name__c                  = String.valueOf(accountDetails.get(NODE_COMPANY_NAME));
            acc.Crt_Platform__c                     = String.valueOf(accountDetails.get(NODE_PLATFORM));
            acc.Crt_Sector__c                       = String.isBlank(String.valueOf(accountDetails.get(NODE_SECTOR))) ? String.valueOf(leadExistingDetails.get(NODE_SECTOR)) : String.valueOf(accountDetails.get(NODE_SECTOR));//SF1-23751; 
            acc.Crt_Client_Type__c                  = String.isBlank(String.valueOf(accountDetails.get(NODE_CLIENT_TYPE))) ? String.valueOf(leadExistingDetails.get(NODE_CLIENT_TYPE)) : String.valueOf(accountDetails.get(NODE_CLIENT_TYPE));//SF1-23751;
            acc.Crt_Vertical__c                     = String.isBlank(String.valueOf(accountDetails.get(NODE_VERTICAL))) ? String.valueOf(leadExistingDetails.get(NODE_VERTICAL)) : String.valueOf(accountDetails.get(NODE_VERTICAL));//SF1-23751
            acc.Crt_Client_Sub_type__c              = String.valueOf(accountDetails.get(NODE_CLIENT_SUBTYPE));
            acc.Crt_Client_Segment__c               = String.valueOf(accountDetails.get(NODE_CLIENT_SEGMENT));
            acc.Crt_Sub_Vertical__c                 = String.isBlank(String.valueOf(accountDetails.get(NODE_SUB_VERTICAL))) ? String.valueOf(leadExistingDetails.get(NODE_SUB_VERTICAL)) : String.valueOf(accountDetails.get(NODE_SUB_VERTICAL));//SF1-23751 ;
            acc.Crt_Region__c                       = String.valueOf(accountDetails.get(NODE_REGION));
            acc.Website                             = String.valueOf(accountDetails.get(NODE_WEBSITE));
            acc.Crt_Country__c                      = String.valueOf(accountDetails.get(NODE_COUNTRY));
            acc.Crt_Campaign_Currency__c            = String.valueOf(accountDetails.get(NODE_CAMP_CURRENCY));
            acc.CurrencyIsoCode                     = String.valueOf(accountDetails.get(NODE_CAMP_CURRENCY));
            acc.Crt_Account_Level__c                = String.valueOf(accountDetails.get(NODE_ACC_LEVEL));
            acc.Crt_Client_Status__c                = clientStatus;
            acc.RecordTypeId                        = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(String.valueOf(accountDetails.get(NODE_ACC_RECORDTYPE_NAME))).getRecordTypeId();
            acc.Crt_No_of_Employees__c              = String.isBlank(String.valueOf(accountDetails.get(NODE_TOTAL_EMPLOYEES))) ? String.valueOf(leadExistingDetails.get(NODE_TOTAL_EMPLOYEES)) : String.valueOf(accountDetails.get(NODE_TOTAL_EMPLOYEES));//SF1-23751;
            acc.Shippingstreet                      = String.valueOf(accountDetails.get(NODE_SHIP_STREET));
            acc.Shippingstate                       = String.valueOf(accountDetails.get(NODE_SHIP_STATE));
            acc.Shippingcountry                     = String.valueOf(accountDetails.get(NODE_SHIP_COUNTRY));
            acc.Shippingpostalcode                  = String.valueOf(accountDetails.get(NODE_SHIP_POSTAL));
            acc.Shippingcity                        = String.valueOf(accountDetails.get(NODE_SHIP_CITY));
            acc.Crt_Acquisition_Channel__c          = (accountDetails.get(NODE_AQUISITION_CHANNEL) != null && !String.isBlank(String.valueOf(accountDetails.get(NODE_AQUISITION_CHANNEL)))) ? String.valueOf(accountDetails.get(NODE_AQUISITION_CHANNEL)) : null;
            //acc.Crt_Website_currency__c             = (accountDetails.get(NODE_WEBSITE_CURRENCY) != null && !String.isBlank(String.valueOf(accountDetails.get(NODE_WEBSITE_CURRENCY)))) ? Decimal.valueOf(String.valueOf(accountDetails.get(NODE_WEBSITE_CURRENCY))) : null; #Old line
			acc.Crt_WebsiteCurrency__c             = (accountDetails.get(NODE_WEBSITE_CURRENCY) != null && !String.isBlank(String.valueOf(accountDetails.get(NODE_WEBSITE_CURRENCY)))) ? String.valueOf(accountDetails.get(NODE_WEBSITE_CURRENCY)) : null;
            if(leadExistingDetails.get(NODE_ANN_REVENUE) != null && leadExistingDetails.get(NODE_ANN_REVENUE) != ''){
                acc.AnnualRevenue                       = (Decimal)leadExistingDetails.get(NODE_ANN_REVENUE);
            }
            
            acc.Crt_Unique_Visitors__c              = String.isBlank(String.valueOf(accountDetails.get(NODE_UNIQ_VISITORS))) ? String.valueOf(leadExistingDetails.get(NODE_UNIQ_VISITORS)) : String.valueOf(accountDetails.get(NODE_UNIQ_VISITORS));//SF1-23751;;
            acc.ownerid                             = String.valueOf(accountDetails.get(NODE_OWNERID));
            acc.Crt_Managed_Agency__c               = String.valueOf(reduceNode('String',accountDetails.get(NODE_MANAGED_AGENCY)));
            acc.AccountSource                       = String.isBlank(String.valueOf(accountDetails.get(NODE_ACC_SOURCE)))  ? String.valueOf(leadExistingDetails.get(NODE_ACC_SOURCE)) : String.valueOf(accountDetails.get(NODE_ACC_SOURCE));//SF1-23751;;;
            //Added for SF1-23751
            acc.Crt_UTM_Medium__c                   = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_MEDIUM));
            acc.Crt_UTM_Campaign__c                 = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_CAMPAIGN));
            acc.Crt_UTM_Source__c                   = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_SOURCE));
            acc.Crt_UTM_Paid_Media_detail__c        = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_PAID_MEDIA));
            acc.Crt_UTM_Content__c                  = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_CONTENT));
            acc.Industry                            = String.valueOf(leadExistingDetails.get(NODE_LEAD_INDUSTRY));
            acc.Crt_No_of_Clients_Agency__c         = String.valueOf(leadExistingDetails.get(NODE_LEAD_CLIENT_AGENCY));
            acc.Crt_Advertising_Budget__c           = String.valueOf(leadExistingDetails.get(NODE_LEAD_ADVERTISING_BUDGET));
            acc.Crt_Agency_International_Network__c = String.valueOf(leadExistingDetails.get(NODE_LEAD_INTERNATIONAL_NETWORK));
            acc.Crt_No_of_Offices_Agency__c         = String.valueOf(leadExistingDetails.get(NODE_LEAD_OFFICE_AGENCY));
            
            IF(!String.isEmpty(parentAccountId)){
                acc.ParentId                          = parentAccountId;
            }
            IF(!String.isEmpty(customParentAccountId)){
                acc.Crt_Custom_Parent_Account__c      = customParentAccountId;
            }
            IF(!String.isEmpty(salesUserId)){
                acc.Crt_Sales__c      = salesUserId; //SF1-65
            }
            Database.DMLOptions dml = new Database.DMLOptions(); 
            dml.DuplicateRuleHeader.allowSave = true;
            Database.SaveResult sr = Database.insert(acc, dml, AccessLevel.SYSTEM_MODE);
            if(sr.isSuccess()) {
                accountId                           = sr.getId();
            } else {
                processErrors(sr.getErrors());
            }
        } else {
            if(clientStatus == CLIENTSTATUS_NEW) {
                Account updateExistingAcc = new Account(Id = accountId,Crt_Client_Status__c = CLIENTSTATUS_PROSPECT);
                update as system updateExistingAcc;
            }
        }
        outMap.put(NODE_ACCOUNTID,accountId);
        // outMap.put('SectorName', sectorName);
        
    }
    
    private static void updateLead(String leadId, Map<String,Object> accountDetails,Map<String,Object> contactDetails,Map<String,Object> leadExistingDetails, Map<String,Object> outMap,Map<String,Object> options) {
        Lead leadToUpdate= new Lead();
        leadToUpdate.Id = leadId;
        leadToUpdate.Crt_Sector__c = String.isBlank(String.valueOf(accountDetails.get(NODE_SECTOR))) ? String.valueOf(leadExistingDetails.get(NODE_SECTOR)) : String.valueOf(accountDetails.get(NODE_SECTOR));//SF1-23751; 
        leadToUpdate.Crt_Vertical__c = String.isBlank(String.valueOf(accountDetails.get(NODE_VERTICAL))) ? String.valueOf(leadExistingDetails.get(NODE_VERTICAL)) : String.valueOf(accountDetails.get(NODE_VERTICAL));//SF1-23751
        leadToUpdate.Company = String.valueOf(accountDetails.get(NODE_COMPANY_NAME));
        leadToUpdate.Crt_Client_Type__c = String.isBlank(String.valueOf(accountDetails.get(NODE_CLIENT_TYPE))) ? String.valueOf(leadExistingDetails.get(NODE_CLIENT_TYPE)) : String.valueOf(accountDetails.get(NODE_CLIENT_TYPE));//SF1-23751;
        leadToUpdate.Crt_Client_Sub_Type__c = String.valueOf(accountDetails.get(NODE_CLIENT_SUBTYPE));
        leadToUpdate.Crt_Sub_Vertical__c = String.isBlank(String.valueOf(accountDetails.get(NODE_SUB_VERTICAL))) ? String.valueOf(leadExistingDetails.get(NODE_SUB_VERTICAL)) : String.valueOf(accountDetails.get(NODE_SUB_VERTICAL));//SF1-23751 ;
        leadToUpdate.Crt_Region__c = String.valueOf(accountDetails.get(NODE_REGION));
        leadToUpdate.Crt_Lead_Country__c = String.valueOf(accountDetails.get(NODE_COUNTRY));
        leadToUpdate.Website = String.valueOf(accountDetails.get(NODE_WEBSITE));
        leadToUpdate.CurrencyIsoCode = String.valueOf(accountDetails.get(NODE_CAMP_CURRENCY));
        IF(!String.isEmpty(String.valueOf(accountDetails.get(NODE_SALES)))){
            leadToUpdate.Crt_Sales__c =  String.valueOf(accountDetails.get(NODE_SALES)); 
        }
        /****************Added for SF1-24408******************/
        
        leadToUpdate.Street= String.valueOf(contactDetails.get(NODE_MAILING_STREET));
        leadToUpdate.City= String.valueOf(contactDetails.get(NODE_MAILING_CITY));
        leadToUpdate.PostalCode=String.valueOf(contactDetails.get(NODE_MAILING_POSTAL_CODE));
        leadToUpdate.State=String.valueOf(contactDetails.get(NODE_MAILING_STATE));
        leadToUpdate.Country=String.valueOf(contactDetails.get(NODE_MAILING_COUNTRY));
        leadToUpdate.Salutation=String.valueOf(contactDetails.get(NODE_SALUTATION));
        leadToUpdate.FirstName=String.valueOf(contactDetails.get(NODE_CONTACT_FIRST_NAME));
        leadToUpdate.LastName=String.valueOf(contactDetails.get(NODE_CONTACT_LAST_NAME));
        leadToUpdate.Title=String.valueOf(contactDetails.get(NODE_JOB_TITLE));
        leadToUpdate.Crt_Main_Language__c=String.valueOf(contactDetails.get(NODE_LANGUAGE));
        leadToUpdate.Phone=String.valueOf(contactDetails.get(NODE_BUSINESS_PHONE));
        leadToUpdate.Crt_Seniority_Level__c=String.valueOf(contactDetails.get(NODE_SENIORITY_LEVEL));    
        /******************************************************/ 
        update leadToUpdate;
    }
    
    private static void createContact(Map<String,Object> contactDetails,Map<String,Object> leadExistingDetails,Map<String,Object> outMap,Map<String,Object> options) {
        String contactId                            = String.valueOf(contactDetails.get(NODE_EXISTING_CONID));
        String accountId                            = String.valueOf(outMap.get(NODE_ACCOUNTID));
        
        if(contactId == null || contactId == '') { 
            Map<String,Map<String,Object>> mapAccountIdToOutputMap = new Map<String,Map<String,Object>>();
            mapAccountIdToOutputMap = Crt_Helper_ConvertLead.setContactAgency(accountId, contactDetails, outMap);
            accountId                               = new List<String> (mapAccountIdToOutputMap.keySet()).get(0);
            outMap                                  = mapAccountIdToOutputMap.values()[0];
            
            Contact con                             = new Contact();
            con.firstName 							= String.valueOf(contactDetails.get(NODE_CONTACT_FIRST_NAME));
            con.LastName 							= String.valueOf(contactDetails.get(NODE_CONTACT_LAST_NAME));
            con.email 								= String.valueOf(contactDetails.get(NODE_CONTACT_EMAIL));
            con.accountId 							= accountId;
            con.salutation 							= String.valueOf(contactDetails.get(NODE_SALUTATION));
            con.Crt_Main_language__c 				= String.valueOf(contactDetails.get(NODE_LANGUAGE));
            con.phone					 			= String.valueOf(contactDetails.get(NODE_BUSINESS_PHONE));
            con.title 								= String.valueOf(contactDetails.get(NODE_JOB_TITLE));
            con.Crt_Seniority_Level__c 				= String.valueOf(contactDetails.get(NODE_SENIORITY_LEVEL));
            con.AssistantPhone 						= String.valueOf(contactDetails.get(NODE_MOBILE_PHONE));
            con.Crt_Notes__c	 					= String.valueOf(contactDetails.get(NODE_NOTES));
            con.MailingStreet 						= String.valueOf(contactDetails.get(NODE_MAILING_STREET));
            con.MailingPostalCode					= String.valueOf(contactDetails.get(NODE_MAILING_POSTAL_CODE));
            con.MailingCity	 						= String.valueOf(contactDetails.get(NODE_MAILING_CITY));
            con.MailingState	 					= String.valueOf(contactDetails.get(NODE_MAILING_STATE));
            con.MailingCountry 						= String.valueOf(contactDetails.get(NODE_MAILING_COUNTRY)); 
            con.ownerId                             = String.valueOf(contactDetails.get(NODE_OWNERID)); 
            /**************Added for SF1-24408**************/
            con.pi__pardot_hard_bounced__c          = Boolean.valueOf(String.valueOf(leadExistingDetails.get(NODE_LEAD_ACCOUNT_ENGAGEMENT_HARD_BOUNCED))); 
          //  con.Crt_Agency_Product_Interest__c      = String.valueOf(leadExistingDetails.get(NODE_LEAD_AGENCY_PRODUCT_INTEREST)); 
            con.Crt_AgencyProductInterest__c        = String.valueOf(leadExistingDetails.get(NODE_LEAD_AGENCY_PRODUCT_INTEREST)); 
            con.Crt_Consent_Grounds__c              = String.valueOf(leadExistingDetails.get(NODE_LEAD_CONSENT_GROUNDS)); 
            con.Crt_Consent_Grounds_Date__c         = leadExistingDetails.get(NODE_LEAD_CONSENT_GROUNDS_DATE) != '' ? Date.valueOf(String.valueOf(leadExistingDetails.get(NODE_LEAD_CONSENT_GROUNDS_DATE))) : null;  
            con.Crt_Marketing_Source_Date__c        = leadExistingDetails.get(NODE_LEAD_DATA_SOURCE_DATE) != '' ? Date.valueOf(String.valueOf(leadExistingDetails.get(NODE_LEAD_DATA_SOURCE_DATE))) : null ;
            con.Crt_Department__c                   = String.valueOf(leadExistingDetails.get(NODE_LEAD_DEPARTMENT)); 
            con.Crt_Device_ID__c                    = String.valueOf(leadExistingDetails.get(NODE_LEAD_DEVICE_ID)); 
            //con.Crt_Email_Status__c                 = String.valueOf(leadExistingDetails.get(NODE_LEAD_EMAIL_STATUS)); 
            con.Fax                                 = String.valueOf(leadExistingDetails.get(NODE_LEAD_FAX)); 
            con.Crt_Marketing_Unique_ID__c          = String.valueOf(leadExistingDetails.get(NODE_LEAD_MARKETNG_UNIQUE_ID)); 
            con.MobilePhone                         = String.valueOf(contactDetails.get(NODE_MOBILE_PHONE));  
            con.Crt_Most_Recent_Campaign__c         = leadExistingDetails.get(NODE_LEAD_MOST_RECENT_CAMPAIGN) != '' ? String.valueOf(leadExistingDetails.get(NODE_LEAD_MOST_RECENT_CAMPAIGN)) :null; 
            con.Crt_MQL__c                          = Boolean.valueOf(String.valueOf(leadExistingDetails.get(NODE_LEAD_MQL))); 
            If(leadExistingDetails.get(NODE_LEAD_MQL_MOST_RECENT_DATE) != ''){
                String MQLRecentDate=String.valueOf(leadExistingDetails.get(NODE_LEAD_MQL_MOST_RECENT_DATE));
                String formattedMQLRecentDate1      = MQLRecentDate.replace('T',' ');
                String formattedMQLRecentDate2      = formattedMQLRecentDate1.remove('.000Z');
                con.Crt_MQL_Most_Recent_Date__c     = Datetime.valueOf(formattedMQLRecentDate2); 
                
            }
            If(leadExistingDetails.get(NODE_LEAD_MQL_TIMESTAMP) != ''){
                String MQLTimestamp=String.valueOf(leadExistingDetails.get(NODE_LEAD_MQL_TIMESTAMP));
                String formattedMQLTimestamp1       = MQLTimestamp.replace('T',' ');
                String formattedMQLTimestamp2       = formattedMQLTimestamp1.remove('.000Z');
                con.Crt_MQL_Timestamp__c            = Datetime.valueOf(formattedMQLTimestamp2); 
                
            }
            
            con.Crt_Product_Interest__c             = String.valueOf(leadExistingDetails.get(NODE_LEAD_PRODUCT_INTEREST));        
            con.Crt_Request_Email_Opt_Out__c        = Boolean.valueOf(String.valueOf(leadExistingDetails.get(NODE_LEAD_REQUEST_EMAIL_OPT_OUT)));
            con.Crt_PardotSource__c                 = String.valueOf(leadExistingDetails.get(NODE_LEAD_PARDOT_SOURCE)); 
            con.Crt_Self_Attributed_Source__c       = String.valueOf(leadExistingDetails.get(NODE_LEAD_SELF_ATTRIBUTED_SOURCE)); 
            con.Crt_Self_Attributed_Source_Normalized__c   = String.valueOf(leadExistingDetails.get(NODE_LEAD_SELF_ATTRIBUTED_SOURCE_NORMALIZED)); 
            con.Crt_Consent_Confirmation_Email_Sent_aba__c = Boolean.valueOf(String.valueOf(leadExistingDetails.get(NODE_LEAD_SEND_CONSENT_CONFIRMATION_EMAIL))); 
            con.Crt_UTM_campaign_dynamic__c         = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_CAMPAIGN_DYNAMIC)); 
            con.Crt_UTM_content_dynamic__c          = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_CONTENT_DYNAMIC)); 
            con.Crt_UTM_medium_dynamic__c           = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_MEDIUM_DYNAMIC)); 
            con.Crt_UTM_paid_media_detail_dynamic__c= String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_PAID_MEDIA_DETAIL_DYNAMIC)); 
            con.Crt_UTM_source_dynamic__c           = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_SOURCE_DYNAMIC)); 
            con.Crt_UTM_term_dynamic__c             = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_TERM_DYNAMIC));
          //  sf1-24187start====================
            con.Crt_utm_campaign__c = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_CAMPAIGN_DYNAMIC)); 
            con.Crt_utm_content__c = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_CONTENT_DYNAMIC)); 
            con.Crt_utm_medium__c = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_MEDIUM_DYNAMIC)); 
            con.Crt_utm_Paid_Media_Detail__c= String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_PAID_MEDIA_DETAIL_DYNAMIC)); 
            con.Crt_utm_source__c = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_SOURCE_DYNAMIC)); 
            con.Crt_utm_term__c = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_TERM_DYNAMIC));
            
        //     sf1-24187  end==============
        
            If (leadExistingDetails.get(NODE_LEAD_ReEngagement_Date) != ''){
                String ReEngDate= String.valueOf(leadExistingDetails.get(NODE_LEAD_ReEngagement_Date));
                String formattedReEngDate1          = ReEngDate.replace('T',' '); 
                String formattedReEngDate2          = formattedReEngDate1.remove('.000Z');
                con.Crt_ReEngagement_date__c	    = Datetime.valueOf(formattedReEngDate2);
            }
            con.Crt_Expected_Criteo_Campaign_Start_Date__c = leadExistingDetails.get(NODE_LEAD_EXPECTED_CRITEO_CAMPAIGN_START_DATE) != '' ? Date.valueOf(String.valueOf(leadExistingDetails.get(NODE_LEAD_EXPECTED_CRITEO_CAMPAIGN_START_DATE))) : null; 
            con.Crt_Exp_Managing_Platform_Campaigns__c     = Boolean.valueOf(String.valueOf(leadExistingDetails.get(NODE_LEAD_EXPERIENCE_MANAGING_PLATFORM_CAMPAIGNS))); 
            con.Crt_Lead_Source_Detail__c           = String.valueOf(leadExistingDetails.get(NODE_LEAD_SOURCE_DETAIL));
           con.Crt_Newsletters_aba__c           = Boolean.valueOf(String.valueOf(leadExistingDetails.get(NODE_NEWSLETTERS)));
            con.Crt_Marketing_Source__c           = String.valueOf(leadExistingDetails.get(NODE_MARKETING_SOURCE));
            con.Crt_Criteo_Products_aba__c           = Boolean.valueOf(String.valueOf(leadExistingDetails.get(NODE_CRITEO_PRODUCTS)));
            con.Crt_Webinars_and_Events_aba__c           = Boolean.valueOf(String.valueOf(leadExistingDetails.get(NODE_WEBINARS_EVENTS)));
            con.Crt_Industry_Information_aba__c           = Boolean.valueOf(String.valueOf(leadExistingDetails.get(NODE_INDUSTRY_INFORMATION)));
            
          
            /***********************************************/
            con.Crt_Email_Last_Verification_Date__c = Date.today();
            con.Crt_Email_Status__c					= VALID;
            con.vlocity_cmt__Status__c				= ACTIVE;
            con.Crt_Tech_Is_Converted__c            = TRUE;
            Map<String,Object> dbResponse           = Crt_Helper_DuplicateRule.upsertDuplicateRecords(con,true);
            if(dbResponse.containsKey(SUCCESS_REC_ID)) {
                contactId                               = String.valueof(dbResponse.get(SUCCESS_REC_ID));
            } else {
                List<Database.Error> errors = dbResponse.get(ERRORS_KEY) != null ? (List<Database.Error>)dbResponse.get(ERRORS_KEY) : null;
                processErrors(errors);
            }
        }else {//  sf1-24187start===================
            
             list<contact> conUpdate            = [select id,Crt_utm_campaign_dynamic__c,Crt_UTM_content_dynamic__c,Crt_UTM_medium_dynamic__c,Crt_UTM_paid_media_detail_dynamic__c,Crt_UTM_source_dynamic__c,Crt_UTM_term_dynamic__c,Crt_utm_campaign__c,Crt_utm_content__c,Crt_utm_medium__c,Crt_utm_Paid_Media_Detail__c,Crt_utm_source__c,Crt_utm_term__c from contact where Id =:contactId WITH SECURITY_ENFORCED LIMIT 1];
        list<contact> conUpdatelist= new list<contact>();  
        if(conUpdate != null && conUpdate.size() > 0) {            
            for(contact con:conUpdate){                
            con.Crt_UTM_campaign_dynamic__c         = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_CAMPAIGN_DYNAMIC)); 
            con.Crt_UTM_content_dynamic__c          = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_CONTENT_DYNAMIC)); 
            con.Crt_UTM_medium_dynamic__c           = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_MEDIUM_DYNAMIC)); 
            con.Crt_UTM_paid_media_detail_dynamic__c= String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_PAID_MEDIA_DETAIL_DYNAMIC)); 
            con.Crt_UTM_source_dynamic__c           = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_SOURCE_DYNAMIC)); 
            con.Crt_UTM_term_dynamic__c             = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_TERM_DYNAMIC));         
            con.Crt_utm_campaign__c = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_CAMPAIGN_DYNAMIC)); 
            con.Crt_utm_content__c = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_CONTENT_DYNAMIC)); 
            con.Crt_utm_medium__c = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_MEDIUM_DYNAMIC)); 
            con.Crt_utm_Paid_Media_Detail__c= String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_PAID_MEDIA_DETAIL_DYNAMIC)); 
            con.Crt_utm_source__c = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_SOURCE_DYNAMIC)); 
            con.Crt_utm_term__c = String.valueOf(leadExistingDetails.get(NODE_LEAD_UTM_TERM_DYNAMIC));
            con.Crt_Newsletters_aba__c           = Boolean.valueOf(String.valueOf(leadExistingDetails.get(NODE_NEWSLETTERS)));
            con.Crt_Marketing_Source__c           = String.valueOf(leadExistingDetails.get(NODE_MARKETING_SOURCE));
            con.Crt_Criteo_Products_aba__c           = Boolean.valueOf(String.valueOf(leadExistingDetails.get(NODE_CRITEO_PRODUCTS)));
            con.Crt_Webinars_and_Events_aba__c           = Boolean.valueOf(String.valueOf(leadExistingDetails.get(NODE_WEBINARS_EVENTS)));
            con.Crt_Industry_Information_aba__c           = Boolean.valueOf(String.valueOf(leadExistingDetails.get(NODE_INDUSTRY_INFORMATION)));
           
                conUpdatelist.add(con);               
            }           
        }
             if(conUpdatelist != null && conUpdatelist.size() > 0) {
                 update as system conUpdate;
             }
            
        }//  sf1-24187start===================
        outMap.put(NODE_CONTACTID,contactId);
    }
    
    private static void updateACR(Map<String,Object> acrDetails,Map<String,Object> outMap,Map<String,Object> options) {
        String accountId                            = String.valueOf(outMap.get(NODE_ACCOUNTID));
        String contactId                            = String.valueOf(outMap.get(NODE_CONTACTID));
        
        if(outMap.get(NODE_LEAD_AGENCY) != null && outMap.get(NODE_LEAD_AGENCY) != '') {
            accountId                               = String.valueOf(outMap.get(NODE_LEAD_AGENCY));
        }
        
        list<AccountContactRelation> acr            = [select id from AccountContactRelation where accountId =:accountId and contactId =:contactId WITH SECURITY_ENFORCED LIMIT 1];
        
        if(acr != null && acr.size() > 0) {
            AccountContactRelation acrUpdate        = new AccountContactRelation();
            acrUpdate.Id                            = acr[0].Id;
            acrUpdate.Crt_Level_of_Influence__c     = String.valueOf(acrDetails.get(NODE_INFLUENCER_LEVEL)); 
            acrUpdate.Relationship_Strength__c      = String.valueOf(acrDetails.get(NODE_REL_STRENGTH)); 
            acrUpdate.Roles                         = String.valueOf(acrDetails.get(NODE_ROLES)); 
            update as system acrUpdate;
            outMap.put(NODE_ACR_ID,acrUpdate.Id);
        }
    }
    
    private static void createOpportunity(Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options) {
        Map<String,Object> opportunityDetails       = (Map<String,Object>)inputMap.get(NODE_OPPORTUNITY_DETAILS);
        String opportunityId                        = String.valueOf(opportunityDetails.get(NODE_EXISTING_OPPID));
        Map<String,Object> accountDetails            = (Map<String,Object>)inputMap.get(NODE_ACCOUNT_DETAILS);
        String salesUserId                          = accountDetails.get(NODE_SALES) != null?String.valueOf(accountDetails.get(NODE_SALES)): null; //Added for SF1-65
        
        if(opportunityId == null || opportunityId == '') {
            Opportunity opp                         = new Opportunity();
            opp.ownerId                             = salesUserId != null && !String.isEmpty(salesUserId) ? salesUserId : String.valueOf(opportunityDetails.get(NODE_OWNERID));// Added for SF1-65
            opp.Crt_Deal_Closed_Date__c             = opportunityDetails.get(NODE_DEAL_CLOSED_DATE) != '' ? Date.valueOf(String.valueOf(opportunityDetails.get(NODE_DEAL_CLOSED_DATE))) : null; 
            opp.ForecastCategoryName                = String.valueOf(opportunityDetails.get(NODE_FORECAST_CATEGORY));
            opp.LeadSource                          = String.valueOf(opportunityDetails.get(NODE_LEAD_SOURCE));
            opp.Crt_Managing_Agency__c              = String.valueOf(reduceNode('String',opportunityDetails.get(NODE_AGENCY_ID))); 
            opp.CurrencyIsoCode                     = String.valueOf(opportunityDetails.get(NODE_OPP_CURRENCYCODE));
            opp.Crt_Opportunity_Name_Suffix__c      = String.valueOf(opportunityDetails.get(NODE_OPP_NAME_SUFFIX));
            opp.Crt_Opportunity_Source__c           = String.valueOf(opportunityDetails.get(NODE_OPP_SOURCE));
            opp.Probability                         = (Decimal)opportunityDetails.get(NODE_PROBABILITY);
            opp.StageName                           = String.valueOf(opportunityDetails.get(NODE_STAGE));
            opp.Crt_Sub_Stage__c                    = String.valueOf(opportunityDetails.get(NODE_SUB_STAGE));
            opp.Crt_Competitors__c                  = String.valueOf(opportunityDetails.get(NODE_COMPETITORS));            
            opp.Crt_Other_Competitors__c            = String.valueOf(opportunityDetails.get(NODE_OTHERCOMPETITORS));            
            opp.accountId                           = String.valueOf(outMap.get(NODE_ACCOUNTID));
            opp.Crt_Expected_Launch_Date__c         = opportunityDetails.get(NODE_EXP_LAUNCH_DATE) != '' ? Date.valueOf(String.valueOf(opportunityDetails.get(NODE_EXP_LAUNCH_DATE))) : null; 
            opp.Amount                              = (Decimal)reduceNode('Decimal',opportunityDetails.get(NODE_ESTIMATED_AMOUNT));
            opp.Crt_Pitch_Effort__c                 = String.valueOf(opportunityDetails.get(NODE_PITCH_EFFORT));  
            opp.ContactId                           = String.valueOf(outMap.get(NODE_CONTACTID));
            try {
                Boolean leadMql = Boolean.valueOf(String.valueOf(((Map<String,Object>)inputMap.get(NODE_LEAD_EXISTING_DETAILS))?.get(NODE_LEAD_MQL)));
                String existingContactId = String.valueOf(((Map<String,Object>)inputMap.get(NODE_CONTACT_DETAILS))?.get(NODE_EXISTING_CONID));
                
                if(!String.isBlank(existingContactId)) {
                    Contact existingCon = [
                        SELECT Id, Crt_MQL__c 
                        FROM Contact 
                        WHERE Id = :existingContactId 
                        WITH SECURITY_ENFORCED 
                        LIMIT 1
                    ];
                    if(leadMql == false && existingCon != null && existingCon.Crt_MQL__c == false) {
                        opp.LeadSource = 'Outbound Lead';
                    } else {
                        opp.LeadSource = 'Inbound Lead';
                    }
                } else {
                    if(leadMql == true) {
                        opp.LeadSource = 'Inbound Lead';
                    } else {
                        opp.LeadSource = 'Outbound Lead';
                    }
                }
            } catch (Exception e) {
                Crt_Helper_LogManager.pushError(e, CLASS_NAME + ' ' + METHOD_CONVERT_LEAD, e.getStackTraceString());
            }
            insert as system opp;
            opportunityId                           = opp.Id;
        } 
        outMap.put(NODE_OPPORTUNITYID,opportunityId);
    }
    
    private Boolean updateOpportunityContactRole(Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options) {
        try{
            Map<String,Object> opportunityDetails       = (Map<String,Object>)inputMap.get(NODE_OPPORTUNITY_DETAILS);
            String contactId                            = (String)inputMap.get(NODE_CONTACTID); 
            String oppId                                = (String)inputMap.get(NODE_OPPORTUNITYID); 
            OpportunityContactRole opConRole            = [select id,role from OpportunityContactRole where contactId =: contactId AND OpportunityId =: oppId WITH SECURITY_ENFORCED LIMIT 1];
            
            if(opConRole != null) {
                opConRole.role                          = String.valueOf(opportunityDetails.get(NODE_OPP_CON_ROLE));
                update as system opConRole;
                outMap.put(NODE_OPP_CON_ROLE_ID,opConRole.Id);
                outMap.put(NODE_ERROR,null);
            } else {
                outMap.put(NODE_ERROR,ERROR_ACR);
                Crt_Helper_LogManager.pushError(ERROR_ACR, CLASS_NAME + ' ' + METHOD_UPDATE_OPP_CON_ROLE,'');
            }
        } catch(Exception ex) {
            outMap.put(NODE_ERROR,ex.getMessage());
            Crt_Helper_LogManager.pushError(ex , CLASS_NAME + ' ' + METHOD_UPDATE_OPP_CON_ROLE, ex.getStackTraceString());
        }
        return true;
    }
    
    private static Object reduceNode(String type, Object value) {
        Object returnValue;
        if(type == 'String' || type == 'Decimal') {
            returnValue = (value != '' ? value : null);
        } 
        return returnValue;
    }
    
    // Method to parse message and rethrow as custom exceptions
    private static void processErrors(List<Database.Error> errors) {
        String errorMessage = getErrorMessage(errors);
        if(String.isNotBlank(errorMessage)) {
            throw new HandledException(errorMessage);
        }
    }
    
    // Method to parse errors and get single message
    private static String getErrorMessage(List<Database.Error> errors) {
        String errorMessage = '';
        if(errors == null || errors.isEmpty()) {
            errorMessage = ERROR_MESSAGE;
        } else {
            for (Database.Error err : errors) {
                errorMessage += err.getMessage();
            }
        }
        return errorMessage;
    }
}