/**
 * Apex controller for the crtIntegrationRequestWidget LWC .
 * Authors: Ayushman Mishra, LTM
 * Date: 2024-06-04
 * Version: 1.0
 * Description: Retrieves integration request details for the Order related to the Contract Version.
 * Jira : SF1-29338
 */
public without sharing class CrtIntegrationRequestWidgetController {

    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getIntegrationRequestDetails(Id contractVersionId) {

        Map<String, Object> result = new Map<String, Object>{
            'integrationRequestInfo' => null,
            'technicalOperationTeam' => null,
            'orderId'                => null
        };

        if (contractVersionId == null) {
            return result;
        }

        try {
            List<vlocity_cmt__ContractVersion__c> cvList = [
                SELECT
                    vlocity_cmt__ContractId__r.vlocity_cmt__OrderId__c,
                    vlocity_cmt__ContractId__r.vlocity_cmt__OrderId__r.Crt_Integration_Request_Information__c,
                    vlocity_cmt__ContractId__r.vlocity_cmt__OrderId__r.Crt_Technical_operation_team__c
                FROM vlocity_cmt__ContractVersion__c
                WHERE Id = :contractVersionId
                LIMIT 1
            ];

            if (!cvList.isEmpty()) {
                vlocity_cmt__ContractVersion__c cv = cvList[0];

                // Guard against missing intermediate relationships
                if (cv.vlocity_cmt__ContractId__r != null
                        && cv.vlocity_cmt__ContractId__r.vlocity_cmt__OrderId__r != null) {

                    result.put('integrationRequestInfo',
                        cv.vlocity_cmt__ContractId__r.vlocity_cmt__OrderId__r.Crt_Integration_Request_Information__c);

                    result.put('technicalOperationTeam',
                        cv.vlocity_cmt__ContractId__r.vlocity_cmt__OrderId__r.Crt_Technical_operation_team__c);

                    result.put('orderId',
                        cv.vlocity_cmt__ContractId__r.vlocity_cmt__OrderId__c);
                }
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }

        return result;
    }
}