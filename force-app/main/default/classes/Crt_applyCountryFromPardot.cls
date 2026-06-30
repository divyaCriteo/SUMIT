/** 
* @description       : Lead Country field populated when leads are created from 
Pardot to get the assignment rules working as expected.
* @test Class        : Crt_applyCountryFromPardotTest
* @US				 : SF1-28130
**/

public class Crt_applyCountryFromPardot{
    
    public static void syncLeadCountry(List<Lead> newLeads){
        
        if(newLeads == null || newLeads.isEmpty()) {  return;
                                                   }        
        for(Lead Ld : newLeads){
            if(String.isNotBlank(Ld.CountryCode)){			
                Ld.Crt_Lead_Country__c = Ld.CountryCode;
            }
        }    
    }
}