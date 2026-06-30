public with sharing class CRT_LegalTermsDecisionMatrixIPInvoker {

    public class Request {
        @InvocableVariable public String ipName;
        @InvocableVariable public String termType;
        @InvocableVariable public String contractRecordType;
        @InvocableVariable public String payorRegion;
    }

    public class Response {
        @InvocableVariable public String TermType;
        @InvocableVariable public String ContractRecordType;
        @InvocableVariable public String PayorRegion;
        @InvocableVariable public String DefaultValue;
        @InvocableVariable public String AvailableValues;
        @InvocableVariable public String Validation1Values;
        @InvocableVariable public String Validation2Values;
        @InvocableVariable public String BlockedValues;
        @InvocableVariable public String Approval1;
        @InvocableVariable public String Approval2;
        @InvocableVariable public String HelpText;
        @InvocableVariable public String WarningMessage;
        @InvocableVariable public Boolean ApprovalForced;
        @InvocableVariable public Boolean InheritedFromCP;
        @InvocableVariable public Boolean ReadOnly;
    }

    @InvocableMethod(label='Call Legal Terms Decision Matrix' description='Calls the CRT_LegalTerms Integration Procedure to get legal terms decision matrix data')
    public static List<Response> callLegalTermsMatrix(List<Request> requests) {

        List<Response> output = new List<Response>();

        for (Request req : requests) {
            //try {
                // --- Build input map ---
                Map<String, Object> inputMap = new Map<String, Object>{
                    'ContractRecordType' => req.contractRecordType,
                    'PayorRegion'        => req.payorRegion,
                    'TermType'           => req.termType
                };

                // --- Build ConnectAPI input ---
                ConnectAPI.IntegrationProcedureServiceRunInputRepresentation apexInput = 
                    new ConnectAPI.IntegrationProcedureServiceRunInputRepresentation();
                apexInput.input = new List<String>{ JSON.serialize(inputMap) };

                ConnectAPI.IntegrationProcedureServiceRunOptionsRepresentation options = 
                    new ConnectAPI.IntegrationProcedureServiceRunOptionsRepresentation();
                options.shouldSendLegacyResponse = true;
                apexInput.options = options;

                // --- Execute IP ---
                ConnectAPI.IntegrationProcedureServiceRunOutputRepresentation ipOutput = 
                    ConnectAPI.OmniDesignerConnect.integrationProcedureExecute(req.ipName, apexInput);

                List<String> responseList = ipOutput.response;
                if (responseList.isEmpty()) {
                    continue;
                }

                Object deserialized = JSON.deserializeUntyped(responseList[0]);

                Map<String, Object> responseObj;
                if (deserialized instanceof Map<String, Object>) {
                    responseObj = (Map<String, Object>) deserialized;
                } else {
                    continue;
                }

                Object ipResultObj = responseObj.get('result');
                if (!(ipResultObj instanceof List<Object>)) {
                    continue;
                }

                List<Object> ipResults = (List<Object>) ipResultObj;

                // --- Map each item in IPResult to a Response ---
                for (Object item : ipResults) {
                    if (!(item instanceof Map<String, Object>)) continue;

                    Map<String, Object> result = (Map<String, Object>) item;
                    Response r = new Response();
                    r.TermType          = (String) result.get('TermType');
                    r.ContractRecordType = (String) result.get('ContractRecordType');
                    r.PayorRegion       = (String) result.get('PayorRegion');
                    r.DefaultValue      = (String) result.get('DefaultValue');
                    r.AvailableValues   = (String) result.get('AvailableValues');
                    r.Validation1Values = (String) result.get('Validation1Values');
                    r.Validation2Values = (String) result.get('Validation2Values');
                    r.BlockedValues     = (String) result.get('BlockedValues');
                    r.Approval1         = (String) result.get('Approval1');
                    r.Approval2         = (String) result.get('Approval2');
                    r.HelpText          = (String) result.get('HelpText');
                    r.WarningMessage    = (String) result.get('WarningMessage');
                    r.ApprovalForced    = (Boolean) result.get('ApprovalForced');
                    r.InheritedFromCP   = (Boolean) result.get('InheritedFromCP');
                    r.ReadOnly          = (Boolean) result.get('ReadOnly');

                    output.add(r);
                }

            /*} catch (Exception e) {
                output.add(new Response());
                system.debug('XXXXXXX e: ' + e.getMessage());
            }*/
        }

        return output;
    }
}