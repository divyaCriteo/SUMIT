public with sharing class Crt_Helper_VlocityLogging implements vlocity_cmt.VlocityOpenInterface,System.Callable{

    public static final String STACKTRACE_KEY = 'Stacktrace';
    public static final String COMPONENT_NAME_KEY = 'ComponentName';
    public static final String RECORD_ID_KEY = 'recordId';
    public static final String LOG_LEVEL_KEY = 'LEVEL';

    public static final String LOGGING_METHOD = 'LOGGING';
    
    /**
     * Input in Map: Stacktrace
     * Input in Map: componentName
     * Input in Map: recordId
     * 
     */
    
    public Object call(String action, Map<String,Object> args)
    {
        Map<String,Object> inputMap = (Map<String,Object>)args.get('input');
        Map<String,Object> outMap = (Map<String,Object>)args.get('output');
        Map<String,Object> options = (Map<String,Object>)args.get('options');
        System.debug('Input to this Class==> '+JSON.serializePretty(inputMap));
        return invokeMethod(action, inputMap, outMap, options); 
    }
    public Boolean invokeMethod(String methodName, Map<String,Object> input, Map<String,Object> output, Map<String,Object> option){
        if(methodName != LOGGING_METHOD){
            return false;
        }

        // Retrieve values
        String Stacktrace = (String) input.get(STACKTRACE_KEY);
        String componentName = (String) input.get(COMPONENT_NAME_KEY);
        String recordId = (String) input.get(RECORD_ID_KEY);
        
        // Level
        String levelAsAString = (String) input.get(LOG_LEVEL_KEY);
        Crt_Helper_LogManager.LEVEL level = Crt_Helper_LogManager.LEVEL.valueOf(levelAsAString);

        switch on level {
            when DEBUG {
                Crt_Helper_LogManager.debug(Stacktrace, componentName, recordId);
            }	
            when INFO {
                Crt_Helper_LogManager.info(Stacktrace, componentName, recordId);
            }
            when ERROR {
                Crt_Helper_LogManager.error(Stacktrace, componentName, recordId);
            }
        }
        
        return true;
    }
}