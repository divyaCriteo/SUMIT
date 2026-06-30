public without sharing class Crt_Helper_PicklistUtils {
    public static final String MULTI_SELECT_PICKLIST_SEPARATOR = ';';

    public static Boolean areEqualMultiSelectPicklists(String picklist1, String picklist2){
        if(picklist1 == picklist2){
            return true;
        }
        if(String.isBlank(picklist1) && String.isNotBlank(picklist2)){
            return false;
        }
        if(String.isNotBlank(picklist1) && String.isBlank(picklist2)){
            return false;
        }
        // At this step none is null
        Set<String> picklist1Values = new Set<String>(picklist1.split(MULTI_SELECT_PICKLIST_SEPARATOR));
        Set<String> picklist2Values = new Set<String>(picklist2.split(MULTI_SELECT_PICKLIST_SEPARATOR));

        return picklist1Values.containsAll(picklist2Values) && picklist2Values.containsAll(picklist1Values);
    }


    /**returns a Set of active picklists values of a Field */
    public static Set<String> getActivePicklistValues(Schema.sObjectField field) {
        // Get all picklist values
        List<Schema.PicklistEntry> entries = field.getDescribe().getPickListValues();
        // Only return active picklist values
        Set<String> activeEntries = new Set<String>();
        for (Schema.PicklistEntry entry : entries) {
            if (entry.isActive()) {
                activeEntries.add(entry.value);
            }
        }
        return activeEntries;
    }

    /**returns true if the valueToTest is contained in the field value */
    public static Boolean picklistFieldValueContainsValue(String fieldValue , String valueToTest){
        if(String.isBlank(fieldValue)){
            return false;
        }
        List<String> splitedValues = fieldValue.split(MULTI_SELECT_PICKLIST_SEPARATOR);
        return splitedValues.contains(valueToTest);
    }


    public static String addValuesToMultiPicklistValueField(String currentValueOfField , String valuesToAdd){
        Set<String> valuesAsASet = mergePicklistValues(currentValueOfField,valuesToAdd) ;
        if(valuesAsASet == null || valuesAsASet.isEmpty()){
            return null;
        }
        return String.join(valuesAsASet, MULTI_SELECT_PICKLIST_SEPARATOR);
    }

    public static Set<String> mergePicklistValues(String currentValueOfField , String valuesToAdd){
        if(String.isBlank(currentValueOfField) && String.isBlank(valuesToAdd)){
            return null;
        }
        if(String.isBlank(valuesToAdd)){
            return new Set<String>(currentValueOfField.split(MULTI_SELECT_PICKLIST_SEPARATOR));
        }
        if(String.isBlank(currentValueOfField)){
            return new Set<String>(valuesToAdd.split(MULTI_SELECT_PICKLIST_SEPARATOR));
        }
        Set<String> newValues = new Set<String>(valuesToAdd.split(MULTI_SELECT_PICKLIST_SEPARATOR));
        Set<String> oldValues = new Set<String>(currentValueOfField.split(MULTI_SELECT_PICKLIST_SEPARATOR));

        Set<String> setOfValuesToReturn = new Set<String>();
        setOfValuesToReturn.addAll(newValues);
        setOfValuesToReturn.addAll(oldValues);
        return setOfValuesToReturn;
    }

    /**securely merge picklist values and ensure the value exist in the field given in parameter */
    public static String addValuesToMultiPicklistValueField(Schema.sObjectField targetField , String currentValueOfField , String valuesToAdd){
        Set<String> valuesAsASet = mergePicklistValues(currentValueOfField,valuesToAdd) ;
        if(valuesAsASet == null || valuesAsASet.isEmpty()){
            return null;
        }
        Set<String> targetFieldPicklistValuesAPINames = getActivePicklistValues(targetField);
        Set<String> valuesTuReturnAsASet = new Set<String>();
        for(String mergedValue : valuesAsASet){
            if(targetFieldPicklistValuesAPINames.contains(mergedValue)){
                valuesTuReturnAsASet.add(mergedValue);
            }
        }
        return String.join(valuesTuReturnAsASet, MULTI_SELECT_PICKLIST_SEPARATOR);
    }
}