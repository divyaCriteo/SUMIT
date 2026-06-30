public class Crt_CaseAssignmentHelper {
    @InvocableMethod(label ='Re-run Case Assignment Rules')
    public static void reassignCases(List<Id> caseIds) {
        try{
                
            if(caseIds == null || caseIds.isEmpty())return;
            
            List<Case> casesToUpdate = [SELECT Id FROM Case WHERE Id IN :caseIds];
    
            Database.DmlOptions dmlOpts = new Database.DmlOptions();
            dmlOpts.assignmentRuleHeader.useDefaultRule = true;
            Database.update(casesToUpdate, dmlOpts);
            System.debug('CaseToUpdate ======> '+ dmlOpts);   
        }
        catch(Exception Ex){
            System.debug('Crt_CaseAssignmentHelper -> Exception ======> '+ ex.getMessage());
        }
    }
}