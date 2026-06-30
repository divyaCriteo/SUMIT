global class Crt_Helper_FlowLogging {
	@InvocableMethod(
    	label='Criteo Flow Error Logging Action'
        description = 'Allows to persist logging information in a custom object'
        iconName = 'slds:standard:bug'
	)
    global static void logFlowError(List<LoggingInformation> informationToLog){
        for(LoggingInformation loopLogInformation : informationToLog){
            Crt_Helper_LogManager.pushError(loopLogInformation.errorMessage, loopLogInformation.flowName, loopLogInformation.recordIdentifier);
        }
        Crt_Helper_LogManager.flush();
    }
    
    
    
	global class LoggingInformation {
        @InvocableVariable(
            label='Error message'
            description='The error message to log. Might be the variable {!$Flow.FaultMessage} you will find in the context of the flow'
            required = true
        )
        global String errorMessage;
                
        @InvocableVariable(
            label='Current Flow Name'
            description='The API Name of the flow to easily find or identify the origin of the error logged'
            required = true
        )
        global String flowName;
        
        @InvocableVariable(
            label='Record ID'
            description='The ID of the record if the flow is a record triggered flow. Can be any other relevant ID, not necessary a Salesforce ID'
            required = false
        )
        global String recordIdentifier;
    }
}