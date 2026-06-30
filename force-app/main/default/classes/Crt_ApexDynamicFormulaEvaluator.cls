/*
*@File Name : Crt_ApexDynamicFormulaEvaluator.cls
* @Description : Reusable utility class leveraging Salesforce Dynamic Formula evaluation
* @Author : Jyotishna [LTM]
* @Reviewer: Dhananjay [LTM]
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | March 25, 2025 |  Jyotishna [LTIM]  | SF1-28152
*/
public without sharing class Crt_ApexDynamicFormulaEvaluator {
    private static Map<String, FormulaEval.FormulaInstance> cache = new Map<String, FormulaEval.FormulaInstance>();
    
    public static Object evaluate(
        SObject record,
        String sobjectType,
        String formulaExpr,
        String returnType
    ) {
        
        if(record == null || String.isBlank(formulaExpr)) {
            return null;
        }
        
        FormulaEval.FormulaReturnType returnTypes =
            FormulaEval.FormulaReturnType.valueOf(returnType);
        
        String cacheKey = sobjectType + ':' + formulaExpr + ':' + returnType;
        
        FormulaEval.FormulaInstance instance;
        
        if(cache.containsKey(cacheKey)) {
            instance = cache.get(cacheKey);
        } else {
            instance = Formula.builder()
                .withType(Schema.getGlobalDescribe().get(sobjectType))
                .withReturnType(returnTypes)
                .withFormula(formulaExpr)
                .build();
            
            cache.put(cacheKey, instance);
        }
        
        return instance.evaluate(record);
    }
}