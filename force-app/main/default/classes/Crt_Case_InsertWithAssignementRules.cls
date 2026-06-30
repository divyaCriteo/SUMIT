public with sharing class Crt_Case_InsertWithAssignementRules {
    @InvocableMethod
    public static void createCaseWithAssignment(List<Case> casesToCreate) {
        // Query the active Case assignment rule
        AssignmentRule ar = [SELECT Id 
                             FROM AssignmentRule 
                             WHERE Active = true 
                             AND SobjectType = 'Case' 
                             LIMIT 1];
        
        Database.DMLOptions dmlOpts = new Database.DMLOptions();
        dmlOpts.assignmentRuleHeader.assignmentRuleId = ar.Id;

        for(Case c: casesToCreate){
            c.setOptions(dmlOpts);
        }
        Database.SaveResult[] results = Database.insert(casesToCreate);
    }
}