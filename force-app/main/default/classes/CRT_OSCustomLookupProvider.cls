/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : Crt_OSCustomLookupProvider
 * Description     : This class is used to fetch Users in CRT_PSG_LegalAndCompliance PSG
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  March 17, 2026  │ Subhashish Sahu(LTM)   │ SF1-27373
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */
global without sharing class Crt_OSCustomLookupProvider 
implements vlocity_cmt.VlocityOpenInterface, System.Callable {

    private static final String NODE_INPUT   = 'input';
    private static final String NODE_OUTPUT  = 'output';
    private static final String NODE_OPTIONS = 'options';

    public Object call(String action, Map<String, Object> args) {

        Map<String, Object> input   = (Map<String, Object>) args.get(NODE_INPUT);
        Map<String, Object> output  = (Map<String, Object>) args.get(NODE_OUTPUT);
        Map<String, Object> options = (Map<String, Object>) args.get(NODE_OPTIONS);

        return invokeMethod(action, input, output, options);
    }

    public Boolean invokeMethod(String methodName,
                                Map<String, Object> input,
                                Map<String, Object> output,
                                Map<String, Object> options) {

        if(methodName == 'LegalUserDetails'){
            return fetchLegalUsers(output, input);
        }

        return true;
    }

    private Boolean fetchLegalUsers(Map<String, Object> output, Map<String, Object> input){

    List<Map<String,String>> UIoptions = new List<Map<String,String>>();
    
    List<User> legalUsers = [
        SELECT Id, Name
        FROM User
        WHERE Id IN (
            SELECT AssigneeId
            FROM PermissionSetAssignment
            WHERE PermissionSetGroup.DeveloperName = 'CRT_PSG_LegalAndCompliance'
        )
        AND IsActive = true
        ORDER BY Name
    ];

    for(User usr : legalUsers){
        Map<String,String> temp = new Map<String,String>();
        temp.put('name', usr.Id);
        temp.put('value', usr.Name);
        UIoptions.add(temp);
    }

    output.put('options', UIoptions);
    return true;
}
}