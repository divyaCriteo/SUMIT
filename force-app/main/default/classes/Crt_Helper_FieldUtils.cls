public without sharing class Crt_Helper_FieldUtils {
    

    /**
     * Returns true if at least one of the fields given in parameter has value changed between old and new objects
     */
    public static Boolean fieldValueChanged(SOBject oldSOBject , SOBject newSOBject, List<String> fieldsToCheck){
        for(String loopFiedName : fieldsToCheck){
            if(oldSOBject.get(loopFiedName) != newSOBject.get(loopFiedName)){
                return true;
            }
        }
        return false;
    }

    /**
     * Returns true if at least one of the field given in parameter has value changed between old and new objects
     */
    public static Boolean fieldValueChanged(Map<Id , SOBject> oldMap , SOBject newSOBject, List<String> fieldsToCheck){
        Id idOfSObject = newSOBject.Id;
        SOBject oldSObject = oldMap.get(idOfSObject);
        return fieldValueChanged(oldSObject , newSOBject , fieldsToCheck);
    }

    /**
     * Returns true if at least one of the field given in parameter has value changed between old and new objects
     */
    public static Boolean fieldValueChanged(Map<Id , SOBject> oldMap , SOBject newSOBject, String fieldToCheck){
        Id idOfSObject = newSOBject.Id;
        SOBject oldSObject = oldMap.get(idOfSObject);
        return fieldValueChanged(oldSObject , newSOBject , new List<String>{fieldToCheck});
    }

    /**
     * returns the list a Set populated with the Ids collected in the fields in parameter
     */
    public static Set<Id> extractIdsFromListOfSOBjects(List<SOBject> listOfObjectToExtractIds, String fieldName){
       List<String> fieldAsAList = new List<String>{fieldName};
       return extractIdsFromListOfSOBjects(listOfObjectToExtractIds , fieldAsAList);
    }


    /**
     * returns the list a Set populated with the Ids collected in the fields in parameter
     */
    public static Set<Id> extractIdsFromListOfSOBjects(List<SOBject> listOfObjectToExtractIds, List<String> fieldNames){
        Set<Id> setToReturn = new Set<Id>();
        if(Crt_Helper_CommonUtils.isEmptyList(listOfObjectToExtractIds) || Crt_Helper_CommonUtils.isEmptyList(fieldNames)){
            return setToReturn;
        }
        for(SOBject loopObjectName : listOfObjectToExtractIds){
            for(String fieldName : fieldNames){
                Object idAsAnObject = loopObjectName.get(fieldName);
                if(idAsAnObject != null){
                    Id extractedId = Id.valueOf((String) idAsAnObject);
                    setToReturn.add(extractedId);
                }
            }
        }
        return setToReturn;
    }

    /**
     * Extracts string values from a list of SObjects for a specified field.
     *
     * @param listOfObjectsToExtractStrings List of SObjects to extract values from.
     * @param fieldName The API name of the field to extract the string values from.
     * @return A Set of unique string values for the specified field. 
     *         Returns an empty Set if the input list or fieldName is null/empty.
     */
    public static Set<String> extractStringsFromListOfSObjects(List<SObject> listOfObjectsToExtractStrings, String fieldName) {
        // Initialize an empty Set to store the extracted string values
        Set<String> setToReturn = new Set<String>();
        
        // Validate input: Check if the list of objects or the field name is empty
        if (Crt_Helper_CommonUtils.isEmptyList(listOfObjectsToExtractStrings) || String.isEmpty(fieldName)) {
            return setToReturn; // Return an empty Set if inputs are invalid
        }
        
        // Iterate over the list of SObjects
        for (SObject loopObjectName : listOfObjectsToExtractStrings) {
            // Retrieve the value of the specified field
            Object stringAsAnObject = loopObjectName.get(fieldName);
            
            // Add the value to the Set if it's not null
            if (stringAsAnObject != null) {
                setToReturn.add((String) stringAsAnObject);
            }
        }
        
        // Return the Set of extracted string values
        return setToReturn;
    }


    /**
     * Converts a list of SObject records into a map using the specified field name as the key.
     *
     * @param listToTransformToMap The list of SObject records to transform into a map.
     * @param fieldName The API name of the field to use as the map's key.
     * @return A map where each key is the value of the specified field on each SObject, 
     *         and each value is the corresponding SObject record.
     *         If the list is empty or the specified field is null for an SObject, it will not be added to the map.
     *
     */
    public static Map<String, SOBject> mapListOfSOBjectToExternalIdField(List<SOBject> listToTransformToMap, String fieldName){
        Map<String , SOBject> mapToReturn = new Map<String , SOBject>();
        if(Crt_Helper_CommonUtils.isEmptyList(listToTransformToMap)){
            return mapToReturn;
        }
        for(SOBject loopSObject : listToTransformToMap){
            String recordExternalId = (String) loopSObject.get(fieldName);
            mapToReturn.put(recordExternalId , loopSObject);
        }
        return mapToReturn;
    }
    
    /*
     * @Method Name : lookupFieldQuery
     * @Description : SF1-26324 - Executes a dynamic SOQL query to search records based on a given keyword.
     * @param searchKey: The text value to search for within the specified field.
     * @param objectApiName: The API name of the target object.
     * @param searchField: The field API name used as the search criteria.
     * @param fields: A list of additional field API names to include in the query results.
     * @return SObject
     * @Author : Jyotishna Choudhury [LTIM]
     * Ver | Date     | Author | Modification
     * 1.0 |18 Dec '26|Jyotishna|Initial Version
	*/
    @AuraEnabled(cacheable=true)
    public static List<SObject> lookupFieldQuery(
        String searchKey,
        String objectApiName,
        String searchField,
        List<String> fields,
        String filterField,
        String filterValue
    ){
        if(String.isBlank(searchKey) || String.isBlank(objectApiName) || String.isBlank(searchField)){
            return new List<SObject>();
        }

        Map<String, Schema.SObjectType> globalDescribe = Schema.getGlobalDescribe();
        if(!globalDescribe.containsKey(objectApiName)){
            return new List<SObject>();
        }

        Schema.DescribeSObjectResult objectDescribe = globalDescribe.get(objectApiName).getDescribe();
        Map<String, Schema.SObjectField> fieldMap = objectDescribe.fields.getMap();
        if(!fieldMap.containsKey(searchField)){
            return new List<SObject>();
        }

        Set<String> setOfField = new Set<String>{'Id', searchField};
        if(fields != null){
            for(String fieldName : fields){
                String trimmedFieldName = String.isBlank(fieldName) ? null : fieldName.trim();
                if(String.isNotBlank(trimmedFieldName) && fieldMap.containsKey(trimmedFieldName)){
                    setOfField.add(trimmedFieldName);
                }
            }
        }

        String whereExtra = '';
        Object filterValueConverted = filterValue;
        if(String.isNotBlank(filterField) && String.isNotBlank(filterValue)){
            String trimmedFilterField = filterField.trim();
            if(fieldMap.containsKey(trimmedFilterField)){
                setOfField.add(trimmedFilterField);
                Schema.DisplayType fieldType = fieldMap.get(trimmedFilterField).getDescribe().getType();
                
                if(fieldType == Schema.DisplayType.Boolean){
                    filterValueConverted = Boolean.valueOf(filterValue);
                } else if(fieldType == Schema.DisplayType.Integer || fieldType == Schema.DisplayType.Percent){
                    try { filterValueConverted = Integer.valueOf(filterValue); } catch(Exception e) { filterValueConverted = filterValue; }
                } else if(fieldType == Schema.DisplayType.Double || fieldType == Schema.DisplayType.Currency){
                    try { filterValueConverted = Decimal.valueOf(filterValue); } catch(Exception e) { filterValueConverted = filterValue; }
                } else if(fieldType == Schema.DisplayType.Date){
                    try { filterValueConverted = Date.valueOf(filterValue); } catch(Exception e) { filterValueConverted = filterValue; }
                }
                
                whereExtra = ' AND ' + trimmedFilterField + ' = :filterValueConverted';
            }
        }

        String strOfFields = String.join(new List<String>(setOfField),',');
        String likeStartsWith = searchKey + '%';

        String queryStrStartWith =
            'SELECT ' + strOfFields +
            ' FROM ' + objectApiName +
            ' WHERE ' + searchField + ' LIKE :likeStartsWith' +
            whereExtra +
            ' ORDER BY ' + searchField +
            ' LIMIT 10';

        if(Test.isRunningTest()){
            System.debug(queryStrStartWith);
        }    
        List<SObject> resultList = Database.query(queryStrStartWith);
        if(!resultList.isEmpty()){
            return resultList;
        }

        String likeContains = '%' + searchKey + '%';
        String queryStrContains =
            'SELECT ' + strOfFields +
            ' FROM ' + objectApiName +
            ' WHERE ' + searchField + ' LIKE :likeContains' +
            whereExtra +
            ' ORDER BY ' + searchField +
            ' LIMIT 10';
        return Database.query(queryStrContains);
    }
}