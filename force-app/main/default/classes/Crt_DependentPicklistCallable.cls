global with sharing class Crt_DependentPicklistCallable implements vlocity_cmt.VlocityOpenInterface,Callable {
    
    public Object call(String action, Map<String, Object> args) {
        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');
        return invokeMethod(action, input, output, options);
    }
    global Boolean invokeMethod(String methodName, Map<String, Object> inputMap, Map<String, Object> outputMap, Map<String, Object> options) {
        if (methodName == 'getDependentOptions') {
            return getDependentOptions(options, outputMap);
        }else{
            outputMap.put('error', 'Method not found: ' + methodName);
            outputMap.put('result', 'error');
            return false;
        }
    }
    
    public static Boolean getDependentOptions(Map<String, Object> options, Map<String, Object> outputMap) {
        String objName = (String)options.get('objectApiName');
        String ctrlField = (String)options.get('controllingFieldApiName');
        String depField = (String)options.get('dependentFieldApiName');
        String controllingValue = options.get('controllingValue') != null ? String.valueOf(options.get('controllingValue')) : null;
        
        List<String> dependentValues = new List<String>();
        
        Schema.DescribeFieldResult ctrlDescribe = Schema.getGlobalDescribe().get(objName).getDescribe().fields.getMap().get(ctrlField).getDescribe();
        Schema.DescribeFieldResult depDescribe = Schema.getGlobalDescribe().get(objName).getDescribe().fields.getMap().get(depField).getDescribe();

        List<Schema.PicklistEntry> ctrlEntries = ctrlDescribe.getPicklistValues();
        List<Schema.PicklistEntry> depEntries = depDescribe.getPicklistValues();

        Integer controllingIndex = -1;
        
        for(Integer i = 0; i < ctrlEntries.size(); i++) {
            if(ctrlEntries[i].getValue() == controllingValue) {
                controllingIndex = i;
                break;
            }
        }

        if(controllingIndex == -1) {
            outputMap.put('dependentValues', dependentValues);
            outputMap.put('result', 'success');
            return true;
        }
        
        String base64Chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
        
        for(Schema.PicklistEntry depEntry : depEntries) {
            Map<String, Object> depMap = (Map<String, Object>)JSON.deserializeUntyped(JSON.serialize(depEntry));
            String validFor = (String)depMap.get('validFor');
            
            if(String.isBlank(validFor)) {
                continue;
            }
            
            Integer byteIndex = controllingIndex / 6;
            Integer bitIndex = 5 - Math.mod(controllingIndex, 6);
            
            if(byteIndex >= validFor.length()) {
                continue;
            }
            
            Integer decodedValue = base64Chars.indexOf(validFor.substring(byteIndex, byteIndex + 1));
            Boolean isValid = (((decodedValue >> bitIndex) & 1) == 1);
            
            if(isValid) {
                dependentValues.add(depEntry.getLabel());
            }
        }
        
        outputMap.put('dependentValues', dependentValues);
        outputMap.put('result', 'success');
        return true;
    }
}