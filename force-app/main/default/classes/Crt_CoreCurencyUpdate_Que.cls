public abstract class Crt_CoreCurencyUpdate_Que extends Crt_Common_Job_Abstract implements Database.AllowsCallouts, Queueable {

    
    public void execute(QueueableContext context) {
        try{
            startTaskRun(context.getJobId());
            List<CurrencyRate> ratesToSave = retrieveRatesToSave();
            String message = 'Retrieved ' + ratesToSave.size() + ' rates to update: ' + ratesToSave;
            Crt_Helper_LogManager.pushInfo(message, getApexScheduledClassName(), getCurrentTaskRunID());
            Boolean hasError = saveRates(ratesToSave);
            Crt_Common_Job_Status.Status finalStatus = hasError ? Crt_Common_Job_Status.Status.Error : Crt_Common_Job_Status.Status.Finished;
            endTaskRun(finalStatus);
        }
        catch(Exception e){
            Crt_Helper_LogManager.pushError(e, getApexScheduledClassName(), getCurrentTaskRunID());
            endTaskRun(Crt_Common_Job_Status.Status.Error);
        }
        finally{
            Crt_Helper_LogManager.flush();
        }
        
    }

    protected abstract List<CurrencyRate> retrieveRatesToSave();

    private Boolean saveRates(List<CurrencyRate> ratesToSave){
        Boolean hasError = false;
        for(CurrencyRate loopCurrencyRate : ratesToSave){
            try{
                CurrencyType currencyType = convertWrapperToCurrencyType(loopCurrencyRate);
                DatedConversionRate datedRate = convertWrapperToDatedConversionRate(loopCurrencyRate);
                
                Crt_Helper_SalesforceRestAPI.insertWithSalesforceRESTAPI(currencyType, 'CurrencyType');
                Crt_Helper_SalesforceRestAPI.insertWithSalesforceRESTAPI(datedRate, 'DatedConversionRate');
            }
            catch(Exception e){
                String message = 'Failed to save rate for currency ' + loopCurrencyRate;
                message += ' with error: ' + e.getMessage();
                Crt_Helper_LogManager.pushError(message, getApexScheduledClassName(), getCurrentTaskRunID());
                hasError = true;
            }
            
        }
        return hasError;
    }


    private DatedConversionRate convertWrapperToDatedConversionRate(CurrencyRate wrapper){
        DatedConversionRate datedRateToReturn = new DatedConversionRate();
        datedRateToReturn.IsoCode = wrapper.currencyTo;
        datedRateToReturn.ConversionRate = Double.valueOf(wrapper.rateAmount);
        datedRateToReturn.StartDate = System.now().date();
        return datedRateToReturn;
    }

    private CurrencyType convertWrapperToCurrencyType(CurrencyRate wrapper){
        CurrencyType currencyTypToReturn = new CurrencyType();
        currencyTypToReturn.IsoCode = wrapper.currencyTo;
        currencyTypToReturn.DecimalPlaces = 2;
        currencyTypToReturn.IsActive = true;
        currencyTypToReturn.ConversionRate = Double.valueOf(wrapper.rateAmount);
        return currencyTypToReturn;
    }


    public class CurrencyRate{
		public String currencyFrom;
		public String currencyTo;
		public String rateAmount;
    }
    
}