/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : Crt_Helper_OrderJourney
 * Description     : This class is used for any remote actions from Order Journey OS. Delete Order when Order Product creation fails
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  March 11, 2026  │ Subhashish Sahu(LTM)   │ SF1-28216
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */

global class Crt_Helper_OrderJourney implements vlocity_cmt.VlocityOpenInterface, Callable {

    public Object call(String action, Map<String, Object> args) {
        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');
        return invokeMethod(action, input, output, options);
    }
    
    global Boolean invokeMethod(String methodName, Map<String, Object> inputMap, Map<String, Object> outputMap, Map<String, Object> options) {
        if(methodName == 'deleteOrderOnProductFailure'){
            return deleteOrderOnProductFailure(inputMap, outputMap);
        }else{
            outputMap.put('error', 'Method not found: ' + methodName);
            outputMap.put('result', 'error');
            return false;
        }
    }

    private Boolean deleteOrderOnProductFailure(Map<String, Object> inputs, Map<String, Object> outputMap) {

        try{
            String orderIdToDelete = (String) inputs.get('OrderIdToDelete');
            system.debug('orderIdToDelete-->'+orderIdToDelete);
            Order orderToDelete = new Order(Id = orderIdToDelete);
            delete orderToDelete;
            
            outputMap.put('OrderDeleteStatus', 'success');
            return true;

        } catch (Exception e) {throw new OrderReferenceException('Error deleting order: ' + e.getMessage());}
    }


    

    

    

	public class OrderReferenceException extends Exception {}
}