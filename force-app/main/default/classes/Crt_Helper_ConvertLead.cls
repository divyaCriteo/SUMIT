public with sharing class Crt_Helper_ConvertLead {
    
    public static Map<String,Map<String,Object>>  setContactAgency(Id accountId, Map<String,Object> contactDetails, Map<String,Object> outMap) {
        final Boolean agencyContactNotNull      = contactDetails.get(Crt_ConvertLead.NODE_AGENCY_CONTACT) != '' && contactDetails.get(Crt_ConvertLead.NODE_AGENCY_CONTACT) != null;
        final Boolean isAgencyContact           = String.valueOf(contactDetails.get(Crt_ConvertLead.NODE_AGENCY_CONTACT)) == 'Yes';
        final Boolean leadHasAgency             = contactDetails.get(Crt_ConvertLead.NODE_LEAD_AGENCY) != '' && contactDetails.get(Crt_ConvertLead.NODE_LEAD_AGENCY) != null;
        final Boolean agencyHasStatus           = contactDetails.get(Crt_ConvertLead.NODE_AGENCY_STATUS) != '' && contactDetails.get(Crt_ConvertLead.NODE_AGENCY_STATUS) != null;
        final Boolean agencyStatusNew           = String.valueOf(contactDetails.get(Crt_ConvertLead.NODE_AGENCY_STATUS)) == 'New';
        
        if(isAgencyContact && leadHasAgency) {
            accountId                           = String.valueOf(contactDetails.get(Crt_ConvertLead.NODE_LEAD_AGENCY));
            outMap.put(Crt_ConvertLead.NODE_LEAD_AGENCY,String.valueOf(contactDetails.get(Crt_ConvertLead.NODE_LEAD_AGENCY)));
        }
        if(leadHasAgency && agencyHasStatus && agencyStatusNew) {
            Account updateAgencyAcc = new Account(Id = accountId,Crt_Client_Status__c = Crt_ConvertLead.CLIENTSTATUS_PROSPECT);
            update as user updateAgencyAcc;
        }
        Map<String,Map<String,Object>> mapAccountIdToOutputMap = new Map<String,Map<String,Object>>();
        mapAccountIdToOutputMap.put(accountId, outMap);
        return mapAccountIdToOutputMap;
    }
}