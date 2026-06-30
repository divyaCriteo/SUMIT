public with sharing class Crt_CountryStateService {
    @InvocableMethod(label='Get States Value by Country Value')
    public static List<StateResponse> getStatesByCountry(List<CountryRequest> requests) {
        List<StateResponse> results = new List<StateResponse>();
        if(requests.isEmpty()) return results;
        String country = requests[0].country;
        StateResponse resp = new StateResponse();
        Crt_Allowed_Country_State__mdt record = [
            SELECT 	Crt_ISO_Subdivision_Code__c 
            FROM Crt_Allowed_Country_State__mdt 
            WHERE Crt_Country__c = :country 
            LIMIT 1
        ];
        if(record != null && record.Crt_ISO_Subdivision_Code__c != null) {
            // Split CSV string into List<String>
            resp.states = record.Crt_ISO_Subdivision_Code__c.split(',');
        } else {
            resp.states = new List<String>();
        }
        results.add(resp);
        return results;
    }
    public class CountryRequest {
        @InvocableVariable(label='Country')
        public String country;
    }
    public class StateResponse {
        @InvocableVariable(label='States')
        public List<String> states;
    }
}