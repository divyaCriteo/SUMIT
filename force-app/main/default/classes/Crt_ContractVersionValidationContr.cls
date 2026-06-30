/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : Crt_ContractVersionValidationsController
 * Author          : Kalyani Vairagade
 * Created Date    : Jan 7, 2026
 * Last Modified By: Kalyani Vairagade
 * Last Modified On: Jan 7, 2026
 * Description     : This class implements for LWC CrtContractVersionValidationMessages
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Jan 7, 2026  │ Kalyani Vairagade  │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */

public without sharing class Crt_ContractVersionValidationContr {

    public class RoleInfoWrapper{
        @AuraEnabled public Boolean hasAgency;
        @AuraEnabled public String billOption;
        @AuraEnabled public List<String> clientRoles;
        @AuraEnabled public List<String> agencyRoles;
    }

    @AuraEnabled(cacheable=true)
    public static RoleInfoWrapper getRolesForRecord(Id contractVersionId) {

        RoleInfoWrapper roleInfo = new RoleInfoWrapper();
        roleInfo.clientRoles = new List<String>();
        roleInfo.agencyRoles = new List<String>();

        if (contractVersionId == null) return roleInfo;

        vlocity_cmt__ContractVersion__c contractVersion = [ SELECT Id,
                                                                   Crt_Send_Bill_Option__c,
                                                                   CRT_QuoteId__r.Crt_Contracted_Agency__c,
                                                                   (SELECT Id, 
                                                                           Crt_Contact_Role__c, 
                                                                           Crt_Contract_OA_Type__c
                                                                    FROM Contract_Contact_Relationships__r)
                                                            FROM vlocity_cmt__ContractVersion__c
                                                            WHERE Id = :contractVersionId
        ];

        // Set billing and agency info
        roleInfo.billOption = contractVersion.Crt_Send_Bill_Option__c;
        roleInfo.hasAgency = (contractVersion.CRT_QuoteId__r != null && 
                          contractVersion.CRT_QuoteId__r.Crt_Contracted_Agency__c != null);

        if (contractVersion.Contract_Contact_Relationships__r != null) {
            for (Crt_Contract_Contact_Relationship__c contractContactRel :
                 contractVersion.Contract_Contact_Relationships__r) {

                if (String.isNotBlank(contractContactRel.Crt_Contact_Role__c)) {
                    List<String> roles = new List<String>(contractContactRel.Crt_Contact_Role__c.split(';'));

                    if (contractContactRel.Crt_Contract_OA_Type__c == 'Client') {
                        for (String roleVal : roles)
                            roleInfo.clientRoles.add(roleVal.trim());
                    }

                    if (contractContactRel.Crt_Contract_OA_Type__c == 'Agency') {
                        for (String roleVal : roles)
                            roleInfo.agencyRoles.add(roleVal.trim());
                    }
                }
            }
        }

        return roleInfo;
    }
}