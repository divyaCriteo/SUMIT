public with sharing class Crt_Helper_CommonUtils {

    private static Boolean PROD;
    

    /**returns true if a Map is null or empty */
    public static Boolean isEmptyMap(Map<Object , Object> mapToEvaluate){
        return mapToEvaluate == null || mapToEvaluate.isEmpty();
    }

    /**returns true if a list is null or empty */
    public static Boolean isEmptyList(List<Object> listToEvaluate){
        return listToEvaluate == null || listToEvaluate.isEmpty();
    }

    /** returns true if a set is null or empty */
    public static Boolean isEmptySet(Set<Object> setToEvaluate){
        return setToEvaluate == null || setToEvaluate.isEmpty();
    }

    public static Boolean isPROD(){
        if(PROD == null){
            PROD = ! [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;
        }
        return PROD;
    }
     
}