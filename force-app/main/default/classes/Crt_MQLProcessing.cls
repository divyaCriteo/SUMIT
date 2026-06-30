/**
* @description       : Creates MQL records from qualified Leads.
* @author            : Vivek Nayak(LTIM)
* @group             : 
* Test Class         : 
* @last modified on  : 31-10-2025
* @last modified by  : 
* Modifications Log
* Ver   Date         Author        Modification
* 1.0   31-10-2025   Vivek Nayak   Initial Version
**/
public class Crt_MQLProcessing {

@InvocableMethod(label= 'MQL Creation' description='Creates Marketing Qualified Lead Information records')	 
public static void invokeMQLCreation(List<ID>leadIds){
    
    If(!leadIds.isEmpty()){  
    createMQL(leadIds);    
    }      
} 

@future
public static void createMQL(List<ID>leadIds){
    
    List<Crt_MQL__C>mqlEligibleLeads = new List<Crt_MQL__C>();    
    
    for(Lead lead : [select Id,Status,Crt_Lead_Sub_Status__c,Crt_Last_Status_Update__c,Crt_Most_Recent_Campaign__c,Crt_Unique_Visitors__c 
                        from Lead where Id in :leadIds]){
                            Crt_MQL__C mql= new Crt_MQL__C();
                            mql.Crt_Lead__c=lead.Id;
                            mql.Crt_Inital_Lead_status__c=lead.Status;
                            mql.Crt_Initial_Lead_Sub_status__c=lead.Crt_Lead_Sub_Status__c != '' ? lead.Crt_Lead_Sub_Status__c :null ;
                            mql.Crt_Initial_Lead_status_Date__c=lead.Crt_Last_Status_Update__c != null ? lead.Crt_Last_Status_Update__c :null;
                            mql.Crt_Unique_Visitors__c=lead.Crt_Unique_Visitors__c != '' ? lead.Crt_Unique_Visitors__c :null;
                            mql.Crt_Most_Recent_Campaign__c=String.isNotEmpty(lead.Crt_Most_Recent_Campaign__c) ? lead.Crt_Most_Recent_Campaign__c :null;
                            mql.Crt_Is_active__c= true; 
                            mqlEligibleLeads.add(mql);                       
                        }
    
    try {
        Database.SaveResult[] results= Database.Insert(mqlEligibleLeads,false)  ;  
        for (Database.SaveResult result : results) {
            if (result.isSuccess()) {
                //
            } else {
                Crt_Helper_LogManager.pushDataBaseError(result.getErrors(), 'CRT_MQLProcessing' + ' ' + 'createMQL', ''); 
            }
        }
    }
       
    catch (Exception ex){
        Crt_Helper_LogManager.pushError(ex , 'CRT_MQLProcessing' + ' ' + 'createMQL', ex.getStackTraceString());    
    }
}
}