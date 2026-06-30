/**
 * @description       : 
 * @author            : Niladri Chakraborty(Salesforce)
 * @group             : 
 * @last modified on  : 12-06-2024
 * @last modified by  : Niladri Chakraborty(Salesforce)
 * Modifications Log
 * Ver   Date         Author                            Modification
 * 1.0   11-22-2024   Niladri Chakraborty(Salesforce)   Initial Version
 * 2.0   12-10-2024   Divyanshi Sharma(Salesforce)      Added recalculateRevenueSchedules Method
**/
public with sharing class Crt_OpportunityLineItem_Service {
    /**
    * @method Name       : populateRevenueScheduleFields
    * @description       : Creates the revenue schedule records with fields
    * */
    public static List<OpportunityLineItemSchedule> populateRevenueScheduleFields(Integer numberOfInstallments,OpportunityLineItem opportunityLineItem,List<OpportunityLineItemSchedule> objOppLineItemSch){
        Date startDate = opportunityLineItem.serviceDate;
        for(Integer i = 0; i < numberOfInstallments; i++){
            OpportunityLineItemSchedule scheduleObj=new OpportunityLineItemSchedule();
            scheduleObj.OpportunityLineItemId = opportunityLineItem.Id;
            scheduleObj.Type = 'Revenue';
            Decimal revenueBase = (opportunityLineItem.Crt_Revenue_Unit_Price__c != null)? opportunityLineItem.Crt_Revenue_Unit_Price__c: opportunityLineItem.UnitPrice;
            scheduleObj.Revenue = revenueBase / numberOfInstallments;
            
            //schedule date for 1st record should be launch date
            if(i == 0){
                scheduleObj.ScheduleDate = opportunityLineItem.servicedate;
            }else if(i > 0){
                startDate = startDate.addMonths(3);
                scheduleObj.ScheduleDate = calculateQuarterStartDate(startDate);
            }
            objOppLineItemSch.add(scheduleObj);
        }
        return objOppLineItemSch;
    }
    /**
    * @method Name       : calculateQuarterStartDate
    * @description       : Calculates the quarter start date based on the input date
    * */
    public static Date calculateQuarterStartDate(Date startDate){
        Integer quarterOffset = (Math.mod(startDate.month() - 1, 3));
        Date firstDayOfQuarter = startDate.addMonths(-quarterOffset);
        // Set ScheduleDate to the 1st day of the quarter
        return firstDayOfQuarter.toStartOfMonth();
    }
    /**
    * @method Name       : createRevenueSchedule
    * @description       : Inserts reveue schedule records
    * */
    public static void createRevenueSchedule(List<OpportunityLineItem> newOpportunityLineItem,Set<ID> oppLineItemIds) {
        List<OpportunityLineItemSchedule> objOppLineItemSch = new List<OpportunityLineItemSchedule>();
        //Move this query to helper class- to be done
        List<OpportunityLineItem> oppLineItems = [SELECT CanUseRevenueSchedule,
                                                    (SELECT id from OpportunityLineItemSchedules),
                                                    id,Crt_Number_of_Installment__c,serviceDate, Crt_Revenue_Unit_Price__c,
                                                    UnitPrice,CRT_End_Date__c,Product2.CanUseRevenueSchedule
                                                     FROM OpportunityLineItem where id in :OppLineItemIds WITH USER_MODE];   
        List<OpportunityLineItemSchedule> existingOpportunityLineItemSchedules = new List<OpportunityLineItemSchedule>();
        for (OpportunityLineItem opportunityLineItem : oppLineItems) {
              if (opportunityLineItem.Product2.CanUseRevenueSchedule) {
                existingOpportunityLineItemSchedules.addAll(opportunityLineItem.OpportunityLineItemSchedules);
                Integer numberOfInstallments = Integer.valueOf(opportunityLineItem.Crt_Number_of_Installment__c);
                objOppLineItemSch = populateRevenueScheduleFields(numberOfInstallments,opportunityLineItem,objOppLineItemSch);
            }
        }
        
        try{
            delete as user existingOpportunityLineItemSchedules;
            insert as user objOppLineItemSch;  
        }
        catch(Exception e){
            Crt_Helper_LogManager.error(e, 'Crt_OpportunityLineItemServices','createRevenueSchedule');
        }    
    }
    /**
    * @method Name       : calculateQuarter
    * @description       : Calculates quarter string based on input date
    * */
    public static String calculateQuarter(Date selectedDate) {
        Integer year = selectedDate.year(); 
        Integer month = selectedDate.month(); 
        Integer quarter = (month + 2) / 3; 
    
        return 'FY' + String.valueOf(year) + ' - Q' + String.valueOf(quarter);
    }
    /**
    * @method Name       : recalculateRevenueSchedules
    * @description       : In trigger update context, creates the reveue schedules based on number of installments
    * */
    public static void recalculateRevenueSchedules(List<OpportunityLineItem> opportunityLineItems, Map<Id, OpportunityLineItem> oldOpportunityLineItemMap) {
        Map<Id, OpportunityLineItem> opportunityLineItemsToProcessMap = new Map<Id,OpportunityLineItem>();
        String startQuarter = '';
        String endQuarter = ';';
        Boolean serviceDateChanged = false;
        Boolean endDateChanged = false;
        Boolean unitPriceChanged=false;
        for(OpportunityLineItem opportunityLineItemRecord : opportunityLineItems) {
            startQuarter = opportunityLineItemRecord.ServiceDate != null ? calculateQuarter(opportunityLineItemRecord.ServiceDate) : null;
            endQuarter = opportunityLineItemRecord.CRT_End_Date__c != null ? calculateQuarter(opportunityLineItemRecord.CRT_End_Date__c) : null;
            serviceDateChanged = opportunityLineItemRecord.ServiceDate != oldOpportunityLineItemMap.get(opportunityLineItemRecord.Id).ServiceDate ? true : false;
            endDateChanged = opportunityLineItemRecord.CRT_End_Date__c != oldOpportunityLineItemMap.get(opportunityLineItemRecord.Id).CRT_End_Date__c ? true : false;
            unitPriceChanged= opportunityLineItemRecord.Crt_Revenue_Unit_Price__c != oldOpportunityLineItemMap.get(opportunityLineItemRecord.Id).Crt_Revenue_Unit_Price__c ? true : false;
            
            if(unitPriceChanged || (serviceDateChanged && startQuarter != null && startQuarter != oldOpportunityLineItemMap.get(opportunityLineItemRecord.Id).Crt_Start_Quarter__c) || 
                    (endDateChanged && endQuarter != null && endQuarter != oldOpportunityLineItemMap.get(opportunityLineItemRecord.Id).Crt_End_Quarter__c)) {
                opportunityLineItemsToProcessMap.put(opportunityLineItemRecord.Id, opportunityLineItemRecord);
            }
        }
        if(!opportunityLineItemsToProcessMap.isEmpty()) {
            createRevenueSchedule(opportunityLineItemsToProcessMap.values(),opportunityLineItemsToProcessMap.keySet()); 
        }
    }
}