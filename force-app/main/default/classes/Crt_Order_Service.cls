public with sharing class Crt_Order_Service {

    

    // FLOW ORCHESTRATOR API NAMES
    private static final String FLOW_ORCHESTRATOR_API_NAME_ORDER_EXISTING_SERVICE_ACCOUNT  = 'CRT_AUTO_Orchestrator_Order_New_Contractualization_for_Existing_Service_Account';
    private static final String FLOW_ORCHESTRATOR_API_NAME_ORDER_NEW_SERVICE_ACCOUNT  = 'CRT_AUTO_Orchestrator_Order_New_Contractualization_for_New_Service_Account';

    // CLASS NAME FOR LOGGING
    private static final String CLASS_NAME = 'Crt_Order_Service';

    // VARIABLES NAMES FOR FLOW
    private static final String RECORD_ID_VARIABLE_INPUT_NAME_IN_FLOW_ORCHESTRATOR = 'input_RecordId';
    private static final String CURRENT_USER_USERNAME_VARIABLE_INPUT_NAME_IN_FLOW_ORCHESTRATOR = 'input_CurrentUserUsername';
    
    // CURRENT USER
    private static final User CURRENT_USER = Crt_Helper_User.getCurrentUser();

    // CONSTANTS
    private static final String ORDER_SA_INTEGRATION_STATUS_NEW = 'New';
    private static final String ORDER_SA_INTEGRATION_STATUS_ACTIVE = System.Label.Crt_Integration_Status_Active;

    private static final String ORDER_SUB_INTEGRATION_STATUS_NEW = 'New';

    private static final String ORDER_STATUS_SUBMITTED = 'Submitted';


    public static void launchOrchestrationIfNecessary(List<Order> newOrders){
        
        if(CURRENT_USER.Crt_Bypass_Integration__c){
            return;
        }
        for(Order loopOrder : newOrders){
            if(start_is_New_Contractualization_For_Existing_ServiceAccount_ORCH_FLOW(loopOrder)){
                
                startOrchestration(FLOW_ORCHESTRATOR_API_NAME_ORDER_EXISTING_SERVICE_ACCOUNT , loopOrder);
            }

            if(start_is_New_Contractualization_For_New_ServiceAccount_ORCH_FLOW(loopOrder)){
                
                startOrchestration(FLOW_ORCHESTRATOR_API_NAME_ORDER_NEW_SERVICE_ACCOUNT , loopOrder);
            }
        }
        
    }

    private static void startOrchestration(String orchestratorAPIName , Order order){

        // Set input variables that the orchestration expects
        Map<String, Object> inputVars = new Map<String, Object>();
        inputVars.put(RECORD_ID_VARIABLE_INPUT_NAME_IN_FLOW_ORCHESTRATOR, order.Id);
        inputVars.put(CURRENT_USER_USERNAME_VARIABLE_INPUT_NAME_IN_FLOW_ORCHESTRATOR, CURRENT_USER.Username);
        
        // Start the orchestration
        try {
            Flow.Interview orchestratedFlow = Flow.Interview.createInterview(orchestratorAPIName, inputVars);
            orchestratedFlow.start();
        } catch (Exception e) {
            Crt_Helper_LogManager.error(e, CLASS_NAME, order.Id);
            throw e;
        }
    }

    @testVisible
    private static Boolean start_is_New_Contractualization_For_New_ServiceAccount_ORCH_FLOW(Order anOrder){
        
        Boolean shouldProcess = anOrder.Crt_SA_Integration_Status__c == ORDER_SA_INTEGRATION_STATUS_NEW;
        shouldProcess = shouldProcess && checkCommonFieldsAreOk(anOrder);
        return shouldProcess;
    }

    @testVisible
    private static Boolean start_is_New_Contractualization_For_Existing_ServiceAccount_ORCH_FLOW(Order anOrder){
        
        Boolean shouldProcess = anOrder.Crt_SA_Integration_Status__c == ORDER_SA_INTEGRATION_STATUS_ACTIVE;
        shouldProcess = shouldProcess && checkCommonFieldsAreOk(anOrder);
        return shouldProcess;
    }

    @testVisible
    private static Boolean checkCommonFieldsAreOk(Order anOrder){
        //Boolean shouldProcess = anOrder.Crt_Sub_Integration_Status__c == ORDER_SUB_INTEGRATION_STATUS_NEW && anOrder.Type == 'Initial';
        Boolean shouldProcess = anOrder.Crt_Sub_Integration_Status__c == ORDER_SUB_INTEGRATION_STATUS_NEW;
        shouldProcess = shouldProcess && anOrder.Status == ORDER_STATUS_SUBMITTED;
        // Crt_TECH_Triggered_From_Automation__c field is used to know if the transaction is triggered by an automation
        // It is resetted to false at the end so to avoid orcheestrator to be launched twice, we check this field to ensure we are not in the second run of this code
        shouldProcess = shouldProcess && anOrder.Crt_TECH_Triggered_From_Automation__c;
        shouldProcess = shouldProcess && ! anOrder.Crt_TECH_Order_Already_Processed__c;
        system.debug('Order id for:'+ anOrder.Id + ' shouldProcess: ' + shouldProcess);
        return shouldProcess;
    }
    
}