@isTest
public class Crt_CountryStateServiceTest {
    @testSetup
    static void setup() {
    }

    @isTest
    static void testGetStatesByCountry_India() {
        // Create test request for 'India'
        Crt_CountryStateService.CountryRequest request = new Crt_CountryStateService.CountryRequest();
        request.country = 'India';
        
        List<Crt_CountryStateService.CountryRequest> requests = new List<Crt_CountryStateService.CountryRequest>{ request };
        
        // Call the method
        List<Crt_CountryStateService.StateResponse> responses = Crt_CountryStateService.getStatesByCountry(requests);
        
        
        // Verify the results
        System.assertEquals(1, responses.size());
        System.assertEquals('IN-AN', responses[0].states[0]);
        System.assertEquals('IN-AP', responses[0].states[1]);
    }

    @isTest
    static void testGetStatesByCountry_EmptyRequest() {
        // Create an empty request list
        List<Crt_CountryStateService.CountryRequest> requests = new List<Crt_CountryStateService.CountryRequest>();
        
        // Call the method
        List<Crt_CountryStateService.StateResponse> responses = Crt_CountryStateService.getStatesByCountry(requests);
        
        // Verify the results
        System.assertEquals(0, responses.size());
    }
}