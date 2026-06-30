/*
    Class Name : Crt_Opportunity_Service
    Description : This class is used to call Service layer of Opportunity Trigger
    Author : Pelika gupta
    Updated date : 15-Oct-2024
    
    Modified by : Dinesh Kumar Voonna on 02-01-2025 - Refactored the apex class to handle recordtypeid
*/
public without sharing class Crt_Opportunity_Service {

    private static final Map<String,Crt_Opportunity_Record_Type_Data_Mapping__mdt> oppDataMap = new Map<String,Crt_Opportunity_Record_Type_Data_Mapping__mdt>();
    private static final Map<String,Crt_Opportunity_Record_Type_Data_Mapping__mdt> oppDevloperNameMap = new Map<String,Crt_Opportunity_Record_Type_Data_Mapping__mdt>();
    private static final String CGRID_OPPORTUNITY_RECORDTYPE = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('CGrid Opportunity').getRecordTypeId();
    /**
     * @description : Method is called on before Insert of Opportunity to collect the account ids and call  insertOppFieldValues function
     * @param : List of Opportunities
     * @return : void
    */
    private static List<id> createAccList(List<Opportunity> newOppList) {
         
       List<id> accIdList = new List<id>();
         
            for(Opportunity opp: newOppList) {
                accIdList.add(opp.AccountId);               
            }
         return accIdList;
    }
    
    /**
     * @description : Method is called on before Insert of Opportunity to update the fields of opportunity
     * @param : List of account Ids and List of Opportunities
     * @return : void
    */
    
    public static void insertOppFieldValues(List<Opportunity> newOppList ) {	
        getOpportunityRecordTypeDataMapping();

        List<id> accIdsList = createAccList(newOppList);        
        Map<Id,RecordType> oppRecordTypeMap = getRecordTypeName('Opportunity');
        Map<Id,Account> accMapValues = getAccountInfo(accIdsList);
        
        Map<String,PriceBook2> priceBookMapValues = getPricebookIds();

        for(Opportunity opp: newOppList) {	
            String quarter = String.valueof(Integer.valueof(Math.ceil(((opp.Crt_Deal_Closed_Date__c.month())-1)/3 )+1));
            opp.name = (accMapValues.get(opp.AccountId).name + ' - Q' + quarter + ' - ' + opp.Crt_Deal_Closed_Date__c.year()) ;
        
            if(opp.Crt_Opportunity_Name_Suffix__c != null) {
                opp.name = opp.name + ' - '+ opp.Crt_Opportunity_Name_Suffix__c;            
            }
        
            if (opp.name.length() > 120) {
                opp.name = opp.name.substring(0, 120);
            }
            String recordTypeLabelName ;
            if(opp.RecordTypeId != CGRID_OPPORTUNITY_RECORDTYPE){
                recordTypeLabelName = oppDevloperNameMap.get(accMapValues.get(opp.AccountId).Crt_Platform__c).Crt_Opportunity_Record_Type__c;                
                opp.recordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get(recordTypeLabelName).getRecordTypeId();
            }
            
            opp.Pricebook2Id = priceBookMapValues.get(oppDataMap.get(oppRecordTypeMap.get(opp.RecordTypeId).Name).Crt_Price_Book_Name__c).Id;
            opp.CloseDate = opp.Crt_Deal_Closed_Date__c + (Integer) oppDataMap.get(oppRecordTypeMap.get(opp.RecordTypeId).Name).Crt_Close_Date_Delay_in_Days__c;
        }
    }
    
    /**
     * @description : Method is called on before Update of Opportunity to update the fields of opportunity
     * @param : List of new Opportnities and  List of Old Opportunities
     * @return : void
    */
    
    public static void updateOppFieldValues(Map<Id,Opportunity> newOppMap, Map<Id,Opportunity> oldOppMap) {	
        List<id> accIdsList = createAccList(newOppMap.values());
        Map<Id,Account> accMapValues = getAccountInfo(accIdsList);
        for(Opportunity opp: newOppMap.values()) {
            if((opp.Crt_Opportunity_Name_Suffix__c != oldOppMap.get(opp.id).Crt_Opportunity_Name_Suffix__c) || (opp.Crt_Deal_Closed_Date__c != oldOppMap.get(opp.id).Crt_Deal_Closed_Date__c)) {
             
                String quarter = String.valueof(Integer.valueof(Math.ceil(((opp.Crt_Deal_Closed_Date__c.month())-1)/3 )+1));
                opp.name = (accMapValues.get(opp.AccountId).name + ' - Q' + quarter + ' - ' + opp.Crt_Deal_Closed_Date__c.year()) ;
         
                if(opp.Crt_Opportunity_Name_Suffix__c != null) {
                    opp.name = opp.name + ' - '+ opp.Crt_Opportunity_Name_Suffix__c;                
                }
            
                if (opp.name.length() > 120) {
                    opp.name = opp.name.substring(0, 120);
                }
            }
        }
    }
    
    /**
    * @description : method is used to get record type of Sobject
     * @param :  Sobject name
     * @return :  Map<Id,RecordType>
    */  
    public static Map<Id,RecordType> getRecordTypeName(String sobjectTypeName) {
        Map<Id,RecordType> recordTypeMap = new Map<Id,RecordType>();
        for(RecordType recordTypeObj:[Select Id,Name,
                                            DeveloperName 
                                        From 
                                            RecordType 
                                        Where 
                                            SobjectType =: sobjectTypeName ]){
            recordTypeMap.put(RecordTypeObj.Id,RecordTypeObj);
        }
        return RecordTypeMap;
    }
    
    /**
    * @description : method is used to get Currency from Account
     * @param :  List Of account Ids
     * @return :  Map<Id,RecordType>
    */ 
    
    private static Map<Id,Account> getAccountInfo(List<Id> accountId) {
        Map<Id,Account> accountMap = new Map<Id,Account>();
        for(Account accountObj:[Select Id,
                                       Crt_Campaign_Currency__c,
                                		Name,
                                		Crt_Platform__c
                                        From 
                                            Account 
                                        Where 
                                            Id in: accountId]) {
            accountMap.put(accountObj.Id,accountObj);
        }
        return accountMap;
    }
    
    /**
    * @description : method is used to get Pricebook details
     * @param :  none
     * @return :  Map<String,PriceBook2>
    */
    
    private static Map<String,PriceBook2> getPricebookIds() {
        Map<String,PriceBook2> priceBookMap = new Map<String,PriceBook2>();
        for(PriceBook2 pricebookObj:[Select Id,
                                       Name	
                                        From 
                                            PriceBook2 
                                        ]){
            priceBookMap.put(pricebookObj.Name,pricebookObj);
        }
        return priceBookMap;
    }
    
    /**
    * @description : method is used to get records from Crt_Opportunity_Record_Type_Data_Mapping__mdt
     * @param :  none
     * @return :  Map<String,Crt_Opportunity_Record_Type_Data_Mapping__mdt>
    */
    
    private static void getOpportunityRecordTypeDataMapping() {       
        for(Crt_Opportunity_Record_Type_Data_Mapping__mdt oppDataMapObj: [Select 
                                DeveloperName,
                                Crt_Close_Date_Delay_in_Days__c,
                                Crt_Opportunity_Record_Type__c,
                                Crt_Price_Book_Name__c
                            From 
                                Crt_Opportunity_Record_Type_Data_Mapping__mdt 
                             ]){
            oppDataMap.put(oppDataMapObj.Crt_Opportunity_Record_Type__c,oppDataMapObj); 
            oppDevloperNameMap.put(oppDataMapObj.DeveloperName,oppDataMapObj);              
        }
    }
    
}