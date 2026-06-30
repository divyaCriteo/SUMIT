/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : CRT_UpdatePoNumberController
 * Author          : Ranjith Kumar M
 * Created Date    : Mar 10, 2026
 * Last Modified By: Ranjith Kumar M
 * Last Modified On: Mar 10, 2026
 * Description     : This class implements for Updating Po number on order and Created Downstream request, called from CRT_UpdatePoNumber LWC
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Mar 10, 2026  │ Ranjith Kumar M   │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */

public without sharing class CRT_UpdatePoNumberController {

    private static final String CRT_UpdatePoNumberController_NAME = 'CRT_UpdatePoNumberController';

    /**
    * @description : SF1-27489 - Method is called to update the Order PO number
    * @param : Id orderId, String poNumber 
    * @return : void
    */
     @AuraEnabled
    public static void updatePONumber(Id orderId, String poNumber) {
        try {
            Order ord = new Order(
                Id = orderId,
                Crt_PO_Number__c = poNumber
            );
            update ord;
        } catch (Exception ex) {
            Crt_Helper_LogManager.pushError(ex, CRT_UpdatePoNumberController_NAME,'updatePONumber');
            throw new AuraHandledException(ex.getMessage());
        }
    }

    /**
    * @description : SF1-27489 - Method is called to Create the Crt_Downstream_Request__c record when PO number update from LWC CRT_UpdatePoNumber
    * @param : Id contractId,Id orderId,Id subscriptionId,String platform 
    * @return : void
    */
   @AuraEnabled
    public static void createDownstreamRequest(Id contractId,Id orderId,Id subscriptionId,String platform) {
        try {
            Id rtId = Schema.SObjectType.Crt_Downstream_Request__c
                .getRecordTypeInfosByDeveloperName()
                .get('Crt_RT_Billing_System_Sync')
                .getRecordTypeId();

            Crt_Downstream_Request__c dr = new Crt_Downstream_Request__c(
                Crt_Contract__c = contractId,
                Crt_Order__c = orderId,
                Crt_Subscription__c = subscriptionId,
                Crt_Platform__c = platform,
                Crt_Is_Source_Flow_Orchestrator__c = false,
                Crt_Operation__c = 'Create',
                Crt_Status__c = 'In Progress',
                Crt_Type__c = 'Order Init',
                RecordTypeId = rtId
            );

            insert dr;

        } catch (Exception ex) {
            Crt_Helper_LogManager.pushError(ex,CRT_UpdatePoNumberController_NAME,'createDownstreamRequest');
            throw new AuraHandledException(ex.getMessage());
        }
    }
}