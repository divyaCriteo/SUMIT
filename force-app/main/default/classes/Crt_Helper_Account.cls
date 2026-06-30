/**
 * @description       : Acount Trigger Helper Class
 * @author            : Dinesh Kumar Voonna(Salesforce)
 * @group             : 
 * Test Class         : Crt_Account_TriggerTest
 * @last modified on  : 30-01-2025
 * @last modified by  : Dinesh Kumar Voonna(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   30-01-2025   Dinesh Kumar Voonna(Salesforce)   Initial Version
 * 1.1   31-07-2025   Subhashish(LTIM)                  SF1-22959  : Added BUname/BUlocalname to BuBillingAddress Node and queried the 2 fields Name,Crt_Name_Local__c in strChildQuery 
 * 1.2   21-08-2025   Subhashish(LTIM)                  SF1-24104  : Changed the Billing address fields to Shipping in prepareShipToBillingAddressNode and queried shippingaddressfields in strChildQuery.  
 * 1.3   24-09-2025   Kalyani Vairagade (LTIM)          SF1-24363  : created new method prepareCashCollectorNode and called it from preparePayloadForLegalEntityAccount 
 * 1.4   06-11-2025   Subrat Behera(LTIM)               SF1-772    : Added  Non-cooperative Country validation with No Go Country in method 'assignCountryRiskAssessment'
 * 1.5   25-11-2025   Norbert Kuczera(QTC)              SF1-25376  : New field In Subscription event & Legal Entity event for Collection SideTrade usage
 **/
public inherited sharing class Crt_Helper_Account {

    private static Map<String, Object> queryBinds;
    private static JsonGenerator generator;
    public static Boolean isTriggerRunning = false;//SF1-25510 trigger bypass from batch


    private static final String CLASS_NAME                      = 'Crt_Helper_Account';
    private static final String TYPE_STRING                     = 'String';
    private static final String TYPE_BOOLEAN                    = 'Boolean';
    private static final String TYPE_DATETIME                   = 'DateTime';

    public static String legalFieldsString                      = System.Label.CRT_PE_LegalEnityFields;
    public static String opsAccFieldsString                     = System.Label.CRT_PE_OperationsAccountFields; 
    public static String opAccFieldsByServiceAcc                = System.Label.CRT_PE_OperationsAccountFieldsUsedByServiceAccount;

    public static final String RECTYPE_ACCLEGALENTITY           = 'Crt_RT_Account_Billing_Account_Legal_Entity';
    public static final String RECTYPE_BILLINGACCADD            = 'Crt_RT_Account_Billing_Account_Address';
    public static final String RECTYPE_DIRECTOPSACC             = 'Crt_RT_Account_Direct_Operation_Account';
    public static final String RECTYPE_INDIRECTOPSACC           = 'Crt_RT_Account_Indirect_Operation_Account';

    private static final String CONST_LEGALACCIDSET             = 'CONST_LEGALACCIDSET';
    private static final String CONST_BILLINGADDRECTYPE         = 'CONST_BILLINGADDRECTYPE';
    private static final String CONST_PIKACTIVE                 = 'CONST_PIKACTIVE';
    public static final String CONST_ACTIVE                     = 'Active';
    public static final String CONST_ACCOUNT                    = 'Account';
    public static final String CONST_TERMINATED                 = 'Terminated';
    public static final String CONST_CANCELLED                  = 'Cancelled';
    public static final String CONST_UPDATE                     = 'Update';

    private static final String NODE_CLIENT                     = 'Client';
    private static final String NODE_BASE                       = 'Base';
    private static final String NODE_GUID                       = 'GUID';
    private static final String NODE_NAME                       = 'Name';
    private static final String NODE_LOCALNAME                  = 'LocalName';
    private static final String NODE_ACCVALIDATED               = 'AccountValidated';
    private static final String NODE_VATNUMBER                  = 'VATNumber';
    private static final String NODE_VATPOLICY                  = 'TAXVATPolicy';
    private static final String NODE_COMPANYID                  = 'CompanyId';
    private static final String NODE_POMANDATORY                = 'PoMandatory';
    private static final String NODE_ITALIANRECCODE             = 'ItalianRecipientCode';
    private static final String NODE_ITALIANRECCERTEMAIL        = 'ItalianPECRecipientCertifiedEmail';
    private static final String NODE_IRCNOTAPPLICABLE           = 'IRCNotApplicable';
    private static final String NODE_BILLADDRESS                = 'BillingAddress';
    private static final String NODE_BILLSTREET                 = 'BillingStreet';
    private static final String NODE_BILLPOSTCODE               = 'BillingPostcode';
    private static final String NODE_BILLCITY                   = 'BillingCity';
    private static final String NODE_BILLSTATE                  = 'BillingState';
    private static final String NODE_BILLCOUNTRY                = 'BillingCountry';
    private static final String NODE_SHIPPADDRESS               = 'ShippingAddress';
    private static final String NODE_SAMEASBILLADDRESS          = 'SameBillingAddress';
    private static final String NODE_SHIPSTREET                 = 'ShippingStreet';
    private static final String NODE_SHIPPOSTCODE               = 'ShippingPostcode';
    private static final String NODE_SHIPCITY                   = 'ShippingCity';
    private static final String NODE_SHIPSTATE                  = 'ShippingState';
    private static final String NODE_SHIPCOUNTRY                = 'ShippingCountry';
    private static final String NODE_CREDIT                     = 'Credit';
    private static final String NODE_CREDITSEGMENT              = 'CreditSegment';
    private static final String NODE_CREDITREVIEWDATE           = 'LastCreditRiskReviewDate';
    private static final String NODE_DB                         = 'DB';
    private static final String NODE_DUNSNUMBER                 = 'DUNSNumber';
    private static final String NODE_DBSTDRATING                = 'DBStandardRating';
    private static final String NODE_DBPAYDEXSCORE              = 'DBPaydexScore';
    private static final String NODE_DBFAILURESCORE             = 'DBFailureScore';
    private static final String NODE_SA                         = 'SA';
    private static final String NODE_TECH                       = 'Tech';
    private static final String NODE_LASTMODIFIEDDATE           = 'SalesforceLastModifiedDate';
    private static final String NODE_BUBILLINGADDRESS           = 'BuBillingAddress';
    private static final String NODE_ANALYTICS                  = 'Analytics';
    private static final String NODE_CLIENTSEGMENT              = 'Segment';
    private static final String NODE_SALES                      = 'Sales';
    private static final String NODE_AS                         = 'AS';
    private static final String NODE_OANAME                     = 'OAName';
    private static final String NODE_OAGUID                     = 'OAGUID';
    private static final String NODE_BUNAME                     = 'BUname';//SF1-22959
    private static final String NODE_BULOCALNAME                = 'BUlocalname';//SF1-22959
    private static final String NODE_CASHCOLLECTOR              = 'CashCollector';//SF1-24363
    private static final String NODE_EMAILADDRESS               = 'EmailAddress';//SF1-24363
    private static final String NODE_USE_CLIENT_AP_PORTAL       = 'UseClientAPPortal';
    private static final String NODE_USE_AIMIE                  = 'UseAIMIE';
    private static final String NODE_EXCLUDE_PRE_REMINDERS      = 'ExcludePrereminders';
    private static final String NODE_EXCLUDE_FROM_DUNNING       = 'Excludefromdunning';
    private static final String NODE_SE_DIGITAL_LETTER          = 'UseDigitalLetter';
    
    private static final String REVIEW_BLOCKED_UNBILLABLE       = 'Blocked - Unbillable';
    private static final String NODE_ADDRESSGUID                = 'AddressGUID';
    private static final String RISK_ASSESSMENT_NO_GO           = 'No Go';
    private static final String REVIEW_NOT_STARTED              = 'Not Started Billing readiness review';
    private static final String REVIEW_NOT_STARTED_COMP_REVIEW  = 'Not Started Compliance review';


    public static list<Account> getAccountListBasedOnId(Set<Id> updatedLegalAccountIdSet) {
        queryBinds = new Map<String,Object>{CONST_LEGALACCIDSET => updatedLegalAccountIdSet, CONST_BILLINGADDRECTYPE => RECTYPE_BILLINGACCADD};
        return (list<Account>)getSObjectList('Account','Id=:CONST_LEGALACCIDSET');
    }

    private static list<SObject> getSObjectList(String objectName, String whereClause) {
        String strChildQuery                                    = '(select id,Crt_UCAP_Portal__c,ShippingStreet,ShippingPostalcode,ShippingCity, ShippingState,ShippingCountryCode,BillingStreet, BillingPostalcode,BillingCity,BillingState,BillingCountryCode,Crt_SF1_GUID__c,Name,Crt_Name_Local__c from Child_Accounts__r where Recordtype.DeveloperName =:CONST_BILLINGADDRECTYPE),';
        String strFieldsQuery                                   = 'select Id,Crt_Last_Modified_Date_for_BRIM__c,'+ strChildQuery + legalFieldsString + ' from ' + objectName;
        String strWhereQuery                                    = whereClause != null ?  ' where '+ whereClause : '';
        String strFinalQuery                                    = strFieldsQuery + strWhereQuery;
        
        return Database.queryWithBinds(strFinalQuery,queryBinds,AccessLevel.SYSTEM_MODE);
    }

    public static void processResults(list<Database.SaveResult> results, String className, String entityId) {
        for (Database.SaveResult sr : results) {
            if(!sr.isSuccess()) {
                for(Database.Error err : sr.getErrors()) {
                    Crt_Helper_LogManager.pushError('Status Code :'+err.getStatusCode() +'; Error Fields : '+err.getFields() +'; Error Message : '+err.getMessage(), className, entityId);
                }
            } 
        }
    }

    public static Boolean platformEventCriteriaCheck(Account currentAccount, Account oldAccount,List<String> fieldList) {
        Boolean isFieldUpdated                              = false;           
        final Map<String,Schema.SObjectField> fieldMap      = Schema.getGlobalDescribe().get(CONST_ACCOUNT).getDescribe().fields.getMap();
        
        for(String fieldString : fieldList) {                        
            if(fieldMap.get(fieldString) != null && String.valueof(currentAccount.get(fieldMap.get(fieldString))) != String.valueof(oldAccount.get(fieldMap.get(fieldString)))) {
                isFieldUpdated = true;
                break;
            }
        }    
        return isFieldUpdated;
    }

    public static String preparePayloadForOperationalAccount(Account acc) {
        string payload                                      = '';
        generator                                           = Json.createGenerator(true);

        try {
            generator.writeStartObject();
            generator.writeStringField(NODE_OAGUID, (String)reduceNode(TYPE_STRING,acc.Crt_SF1_GUID__c));
            prepapreOpsSANode(acc);
            generator.writeEndObject();
            payload                                         = generator.getAsString();
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,acc.Crt_SF1_GUID__c);
        } finally {
            generator.close();
        }
        return payload;
    }

    private static void prepapreOpsSANode(Account acc) {
        generator.writeFieldName(NODE_SA);
        generator.writeStartObject();

        prepareAnalyticsNode(acc);
        prepareBRIMNode(acc);
        
        generator.writeEndObject();
    }

    private static void prepareAnalyticsNode(Account acc) {
        generator.writeFieldName(NODE_ANALYTICS);
        generator.writeStartObject();
        generator.writeStringField(NODE_OANAME,(String)reduceNode(TYPE_STRING,acc.Name));
        generator.writeStringField(NODE_CLIENTSEGMENT,(String)reduceNode(TYPE_STRING,acc.Crt_Client_Segment__c));
        generator.writeStringField(NODE_SALES,(String)reduceNode(TYPE_STRING,acc.Crt_SalesEmail__c));
        generator.writeStringField(NODE_AS,(String)reduceNode(TYPE_STRING,acc.Crt_ASEmail__c));
        generator.writeEndObject();
    }

    private static void prepareBRIMNode(Account acc) {
        generator.writeFieldName(NODE_TECH);
        generator.writeStartObject();
        generator.writeDateTimeField(NODE_LASTMODIFIEDDATE,DateTime.valueof(reduceNode(TYPE_DATETIME,acc.Crt_Last_Modified_Date_for_BRIM__c)));
        generator.writeEndObject();
    }

    public static string preparePayloadForLegalEntityAccount(Account acc) {
        string payload                                          = '';
        generator                                               = Json.createGenerator(true);

        try {
            generator.writeStartObject();

            prepareClientNode(acc); //Client Node
            prepareSANode(acc); //SA Node
            prepareShipToBillingAddressNode(acc); //ShipToBillingAddress Node
            prepareCashCollectorNode(acc);//cash collector node
            generator.writeEndObject();
            payload                                             = generator.getAsString();
        } catch(Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CLASS_NAME,acc.Crt_SF1_GUID__c);
        } finally {
            generator.close();
        }
        return payload;
    }

    private static void prepareClientNode(Account acc) {
        generator.writeFieldName(NODE_CLIENT);
        generator.writeStartObject();

        prepareClientBaseNode(acc);
        prepareClientBillingAddressNode(acc);
        prepareClientShippingAddressNode(acc);
        prepareClientCreditNode(acc);
        prepareClientDBNode(acc);

        generator.writeEndObject();
    }

    private static void prepareClientBaseNode(Account acc) {
        generator.writeFieldName(NODE_BASE);
        generator.writeStartObject();
        generator.writeStringField(NODE_GUID, (String)reduceNode(TYPE_STRING,acc.Crt_SF1_GUID__c));
        generator.writeStringField(NODE_NAME,(String)reduceNode(TYPE_STRING,acc.Name));
        generator.writeStringField(NODE_LOCALNAME,(String)reduceNode(TYPE_STRING,acc.Crt_Name_Local__c));
        generator.writeStringField(NODE_ACCVALIDATED,(String)reduceNode(TYPE_STRING,acc.Crt_Billing_Readiness_Review__c));
        generator.writeStringField(NODE_VATNUMBER,(String)reduceNode(TYPE_STRING,acc.Crt_Company_VAT_Number__c));
        generator.writeStringField(NODE_VATPOLICY,(String)reduceNode(TYPE_STRING,acc.vlocity_cmt__TaxExemptionType__c));
        generator.writeStringField(NODE_COMPANYID,(String)reduceNode(TYPE_STRING,acc.Crt_Company_ID_Number__c));
        generator.writeStringField(NODE_POMANDATORY,(String)reduceNode(TYPE_STRING,acc.Crt_Mandatory_PO__c));
        generator.writeStringField(NODE_ITALIANRECCODE,(String)reduceNode(TYPE_STRING,acc.Crt_Italian_Recipient_Code__c));
        generator.writeStringField(NODE_ITALIANRECCERTEMAIL,(String)reduceNode(TYPE_STRING,acc.Crt_Italian_PEC_RecipientCertifiedEmail__c));
        generator.writeBooleanField(NODE_IRCNOTAPPLICABLE,(Boolean)reduceNode(TYPE_BOOLEAN,acc.Crt_IRC_NA__c));
        generator.writeBooleanField(NODE_USE_CLIENT_AP_PORTAL,(Boolean)reduceNode(TYPE_BOOLEAN,acc.Crt_UCAP_Portal__c));
        generator.writeBooleanField(NODE_USE_AIMIE,(Boolean)reduceNode(TYPE_BOOLEAN,acc.Crt_Use_AIMIE__c));
        generator.writeBooleanField(NODE_EXCLUDE_PRE_REMINDERS,(Boolean)reduceNode(TYPE_BOOLEAN,acc.Crt_Exclude_Prereminders__c));
        generator.writeBooleanField(NODE_EXCLUDE_FROM_DUNNING,(Boolean)reduceNode(TYPE_BOOLEAN,acc.Crt_Exclude_from_dunning__c));
        generator.writeBooleanField(NODE_SE_DIGITAL_LETTER,(Boolean)reduceNode(TYPE_BOOLEAN,acc.Crt_Use_Digital_Letter__c));
        generator.writeEndObject();
    }

    private static void prepareClientBillingAddressNode(Account acc) {
        generator.writeFieldName(NODE_BILLADDRESS);
        generator.writeStartObject();
        
        generator.writeStringField(NODE_BILLSTREET,(String)reduceNode(TYPE_STRING,acc.BillingStreet));
        generator.writeStringField(NODE_BILLPOSTCODE,(String)reduceNode(TYPE_STRING,acc.BillingPostalcode));
        generator.writeStringField(NODE_BILLCITY,(String)reduceNode(TYPE_STRING,acc.BillingCity));
        generator.writeStringField(NODE_BILLSTATE,(String)reduceNode(TYPE_STRING,acc.BillingState));
        generator.writeStringField(NODE_BILLCOUNTRY,(String)reduceNode(TYPE_STRING,acc.BillingCountryCode));

        generator.writeEndObject();
    }

    private static void prepareClientShippingAddressNode(Account acc) {
        generator.writeFieldName(NODE_SHIPPADDRESS);
        generator.writeStartObject();
        
        generator.writeBooleanField(NODE_SAMEASBILLADDRESS,(Boolean)reduceNode(TYPE_BOOLEAN,acc.Crt_SameAsBillingAddress__c));
        generator.writeStringField(NODE_SHIPSTREET,(String)reduceNode(TYPE_STRING,acc.ShippingStreet));
        generator.writeStringField(NODE_SHIPPOSTCODE,(String)reduceNode(TYPE_STRING,acc.ShippingPostalcode));
        generator.writeStringField(NODE_SHIPCITY,(String)reduceNode(TYPE_STRING,acc.ShippingCity));
        generator.writeStringField(NODE_SHIPSTATE,(String)reduceNode(TYPE_STRING,acc.ShippingState));
        generator.writeStringField(NODE_SHIPCOUNTRY,(String)reduceNode(TYPE_STRING,acc.ShippingCountryCode));

        generator.writeEndObject();
    }

    private static void prepareClientCreditNode(Account acc) {
        generator.writeFieldName(NODE_CREDIT);
        generator.writeStartObject();
        
        generator.writeStringField(NODE_CREDITSEGMENT,(String)reduceNode(TYPE_STRING,acc.Crt_Credit_Segmentation__c));
        generator.writeStringField(NODE_CREDITREVIEWDATE,String.valueof(reduceNode(TYPE_STRING,acc.Crt_Last_Credit_Risk_Review_Date__c)));

        generator.writeEndObject();
    }

    private static void prepareClientDBNode(Account acc) {
        generator.writeFieldName(NODE_DB);
        generator.writeStartObject();
        
        generator.writeStringField(NODE_DUNSNUMBER,(String)reduceNode(TYPE_STRING,acc.Crt_DUNS_Number__c));
        generator.writeStringField(NODE_DBSTDRATING,(String)reduceNode(TYPE_STRING,acc.Crt_Standard_Rating__c));
        generator.writeStringField(NODE_DBPAYDEXSCORE,String.valueof(reduceNode(TYPE_STRING,acc.Crt_Paydex_Score__c)));
        generator.writeStringField(NODE_DBFAILURESCORE,String.valueof(reduceNode(TYPE_STRING,acc.Crt_Failure_Score__c)));

        generator.writeEndObject();
    }

    private static void prepareSANode(Account acc) {
        generator.writeFieldName(NODE_SA);
        generator.writeStartObject();

        prepareBRIMNode(acc);

        generator.writeEndObject();
    }

    private static void prepareShipToBillingAddressNode(Account acc) {
        generator.writeFieldName(NODE_BUBILLINGADDRESS);
        generator.writeStartArray();
        for(Account childAcc : acc.Child_Accounts__r) {
            generator.writeStartObject();
            generator.writeStringField(NODE_ADDRESSGUID,(String)reduceNode(TYPE_STRING,childAcc.Crt_SF1_GUID__c));
            generator.writeStringField(NODE_BILLSTREET,(String)reduceNode(TYPE_STRING,childAcc.ShippingStreet));//SF1-24104
            generator.writeStringField(NODE_BILLPOSTCODE,(String)reduceNode(TYPE_STRING,childAcc.ShippingPostalcode));
            generator.writeStringField(NODE_BILLCITY,(String)reduceNode(TYPE_STRING,childAcc.ShippingCity));
            generator.writeStringField(NODE_BILLSTATE,(String)reduceNode(TYPE_STRING,childAcc.ShippingState));
            generator.writeStringField(NODE_BILLCOUNTRY,(String)reduceNode(TYPE_STRING,childAcc.ShippingCountryCode));
            generator.writeStringField(NODE_BUNAME,(String)reduceNode(TYPE_STRING,childAcc.Name));//SF1-22959
            generator.writeStringField(NODE_BULOCALNAME,(String)reduceNode(TYPE_STRING,childAcc.Crt_Name_Local__c));//SF1-22959
            generator.writeEndObject();
        }
        generator.writeEndArray();
    }

    //create new node for LE as part of ticket SF1-24363
    private static void prepareCashCollectorNode(Account acc) {
        List<Crt_Account_Team_Membership__c> accountTeamMembershipList = [SELECT Id,
                                                                          Crt_User__r.Email
                                                                          FROM Crt_Account_Team_Membership__c 
                                                                          WHERE Crt_Team_Role__c =: Crt_Helper_AccountTeammembership.CASH_COLLECTOR_ROLE
                                                                          AND Crt_IsActive__c =true
                                                                          AND Crt_Account__c =: acc.id 
                                                                          WITH SYSTEM_MODE ORDER BY LastModifiedDate DESC];
        generator.writeFieldName(NODE_CASHCOLLECTOR);
        generator.writeStartObject(); // start cashCollector object
        if(!accountTeamMembershipList.isEmpty()){
               generator.writeStringField(NODE_EMAILADDRESS,(String)reduceNode(TYPE_STRING,accountTeamMembershipList[0].Crt_User__r.Email));//SF1-22959
        }
        generator.writeEndObject();  // end cashCollector object
    }

    private static Object reduceNode(String type, Object value) {
        Object returnValue;
        if(type == TYPE_STRING) {
            returnValue = (value != null ? value : '');
        } else if(type == TYPE_BOOLEAN) {
            returnValue = (value != null ? value : false);
        } else if(type == TYPE_DATETIME) {
            returnValue = (value != null ? value : null);
        } 
        return returnValue;
    }
	
     //SF1-496 method added to calculate Country Rsik Assessement on Before insert and update 
     public static void assignCountryRiskAssessment(Account accObj,Crt_Billing_Account_CountryRisk__mdt countryRiskMDTObj,Account oldAccObj){
        Boolean isCountryRiskNotNull                          = countryRiskMDTObj != null;
        Boolean isRiskAssNoGo                                 = isCountryRiskNotNull && RISK_ASSESSMENT_NO_GO.equals(countryRiskMDTObj.Crt_Risk_Assessment__c);
        Boolean isOldAccRiskNoGo                              = oldAccObj != null && RISK_ASSESSMENT_NO_GO.equals(oldAccObj.Crt_Country_Risk_Assessment__c);
        Crt_Non_Cooperative_Countries__mdt nonCopContry=Crt_Non_Cooperative_Countries__mdt.getInstance(accObj.Crt_Country__c);
	    Boolean isNonCopCountry = nonCopContry!=null && nonCopContry.Crt_IsActive__c;    //extra condition added for sf1-25510      
        if(!isCountryRiskNotNull){
             accObj.Crt_Compliance_Review__c                   = REVIEW_BLOCKED_UNBILLABLE;
            accObj.Crt_Billing_Readiness_Review__c            = REVIEW_BLOCKED_UNBILLABLE;
            accObj.Crt_Country_Risk_Assessment__c             = RISK_ASSESSMENT_NO_GO;
        }
         //Subrat Behera(LTIM)               SF1-772    : start for  Non-cooperative Country validation with No Go Country
         else if(isRiskAssNoGo){
            
            accObj.Crt_Compliance_Review__c                   = REVIEW_BLOCKED_UNBILLABLE;
            accObj.Crt_Billing_Readiness_Review__c            = REVIEW_BLOCKED_UNBILLABLE;
            accObj.Crt_Country_Risk_Assessment__c             = countryRiskMDTObj.Crt_Risk_Assessment__c;
            
             if( !isNonCopCountry){			 
			  accObj.Crt_Non_cooperative_country__c=false;			
		}
		else if(isNonCopCountry){			  
			  accObj.Crt_Non_cooperative_country__c=true;
			
		}

        }else if( isOldAccRiskNoGo && !isRiskAssNoGo){
            
            accObj.Crt_Country_Risk_Assessment__c             = countryRiskMDTObj.Crt_Risk_Assessment__c;
                        
             if(isNonCopCountry){
			  accObj.Crt_Compliance_Review__c                   = REVIEW_BLOCKED_UNBILLABLE;
              accObj.Crt_Billing_Readiness_Review__c            = REVIEW_BLOCKED_UNBILLABLE;
			  accObj.Crt_Non_cooperative_country__c=true;
			
		}
		else if( !isNonCopCountry){
			  accObj.Crt_Compliance_Review__c                   = REVIEW_NOT_STARTED_COMP_REVIEW;
              accObj.Crt_Billing_Readiness_Review__c            = REVIEW_NOT_STARTED;
			  accObj.Crt_Non_cooperative_country__c=false;
			
		}
            
            
        }else if(!isRiskAssNoGo ){
            accObj.Crt_Country_Risk_Assessment__c             = countryRiskMDTObj.Crt_Risk_Assessment__c;
            
             if(isNonCopCountry){
			  accObj.Crt_Compliance_Review__c                   = REVIEW_BLOCKED_UNBILLABLE;
              accObj.Crt_Billing_Readiness_Review__c            = REVIEW_BLOCKED_UNBILLABLE;
			  accObj.Crt_Non_cooperative_country__c=true;
			
		}
		else if( !isNonCopCountry){
			  accObj.Crt_Compliance_Review__c                   = REVIEW_NOT_STARTED_COMP_REVIEW;
              accObj.Crt_Billing_Readiness_Review__c            = REVIEW_NOT_STARTED;
			  accObj.Crt_Non_cooperative_country__c=false;
			
		}
            
            
        }
		//Subrat Behera(LTIM)               SF1-772    : End  Non-cooperative Country validation with No Go Country
		
		
         
    }
}