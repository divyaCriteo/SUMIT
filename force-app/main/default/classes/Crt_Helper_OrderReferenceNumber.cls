/*
    Class Name : Crt_Helper_OrderReferenceNumber
    Description : This class is used to generate reference numbers for Contract Versions and Orders.
    Author : Bartosz Jagiello 
    Updated date : 07/11/2025
* Modifications Log
* Ver   Date         Author              Modification
* 1.1  07/11/2025   Bartosz Jagiello     SF1-24634 : Order Flow - Order reference new management
* 1.2  05/13/2026   Ranjith Kumar M      SF1-29821 : opportunityReference passed as integer for Cgrowth from TurboExtract(crtDMETGetOAIOADetails) in ClientAgencyPrepopulation(Integration Procedure)
                                         Invalid conversion from runtime type Integer to String
*/
global class Crt_Helper_OrderReferenceNumber implements vlocity_cmt.VlocityOpenInterface, Callable {
    public Object call(String action, Map<String, Object> args) {
        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');
        return invokeMethod(action, input, output, options);
    }
    
    global Boolean invokeMethod(String methodName, Map<String, Object> inputMap, Map<String, Object> outputMap, Map<String, Object> options) {
        if (methodName == 'generateAndSaveReference') {
            return generateAndSaveReference(options, outputMap);
        }else{
            outputMap.put('error', 'Method not found: ' + methodName);
            outputMap.put('result', 'error');
            return false;
        }
    }

    


    private Boolean generateAndSaveReference(Map<String, Object> inputs, Map<String, Object> outputMap) {
        try{
            String recordId = (String) inputs.get('recordId');
            String objectName = (String) inputs.get('objectName');
            String opportunityReference = inputs.get('opportunityReference') != null ? String.valueOf(inputs.get('opportunityReference')) : null;
            String crtReference = (String) inputs.get('crtReference');
            Integer contractVersionNumber = 1;
            Object contractVersionNumberObj = inputs.get('contractVersionNumber');
            System.debug('contractVersionNumberObj1 : '+contractVersionNumberObj);
            if(contractVersionNumberObj == null || contractVersionNumberObj == ''){
                contractVersionNumber = 1;
            } else{
				if (contractVersionNumberObj instanceof Integer) {
					contractVersionNumber = (Integer) contractVersionNumberObj;
				} else if (contractVersionNumberObj instanceof Decimal) {
					contractVersionNumber = ((Decimal) contractVersionNumberObj).intValue();
				} else if (contractVersionNumberObj instanceof String) {
					contractVersionNumber = Integer.valueOf((String) contractVersionNumberObj);
				}
            }
            System.debug('contractVersionNumber1 : '+contractVersionNumber);
            Integer orderIncrementalNumber = 0;
            Object orderIncrementalNumberObj = inputs.get('orderIncrementalNumber');

            if(orderIncrementalNumberObj == null || orderIncrementalNumberObj == ''){
                orderIncrementalNumber = 0;
            } else{
				if (orderIncrementalNumberObj instanceof Integer) {
					orderIncrementalNumber = (Integer) orderIncrementalNumberObj;
				} else if (orderIncrementalNumberObj instanceof Decimal) {
					orderIncrementalNumber = ((Decimal) orderIncrementalNumberObj).intValue();
				} else if (orderIncrementalNumberObj instanceof String) {
					orderIncrementalNumber = Integer.valueOf((String) orderIncrementalNumberObj);
				}
            }

            Id contractVersionId = null;
            if (inputs.get('contractVersionId') instanceof Id) {
                contractVersionId = (Id) inputs.get('contractVersionId');
            }

            String referenceNumber;
            if (objectName == 'ContractVersion') {
                referenceNumber = (crtReference != null && crtReference != '')
                    ? crtReference
                    : 'C-' + contractVersionNumber + '-' + opportunityReference;
                updateReference('ContractVersion', recordId, referenceNumber);

            } else if (objectName == 'Order') {
                referenceNumber = (crtReference != null && crtReference != '')
                    ? crtReference
                    : 'C-' + contractVersionNumber + '-' + opportunityReference + orderIncrementalNumber;
                updateReference('Order', recordId, referenceNumber);
                if(contractVersionId != null){
                    incrementOrderNumber(contractVersionId, orderIncrementalNumber,objectName);
                }

            } else if (objectName == 'Order_FastTrack') {
                referenceNumber = 'O-' + opportunityReference + orderIncrementalNumber;
                updateReference('Order', recordId, referenceNumber);
                if(recordId != null){
                    incrementOrderNumber((Id) inputs.get('recordId'), orderIncrementalNumber,objectName);
                }
            }
            outputMap.put('referenceNumber', referenceNumber);
            outputMap.put('result', 'success');
            return true;
        } catch (Exception e) {
            throw new OrderReferenceException('Error generating reference number: ' + e.getMessage());
        }
    }

    private void updateReference(String objectName, String recordId, String referenceNumber) {
        SObject sObj;
        if (objectName == 'ContractVersion') {
            sObj = (SObject) Schema.getGlobalDescribe().get('vlocity_cmt__ContractVersion__c').newSObject(recordId);
        } else {
            sObj = (SObject) Schema.getGlobalDescribe().get('Order').newSObject(recordId);
        }
        sObj.put('Crt_TECH_Reference_Number__c', referenceNumber);
        update sObj;
    }

    private void incrementOrderNumber(Id recordId, Integer orderIncrementalNumber, String objectName) {
        if (recordId == null || orderIncrementalNumber == null) return;

        Id oppId;
        if(objectName == 'Order'){
            vlocity_cmt__ContractVersion__c cv = [SELECT Id, Crt_OpportunityId__c FROM vlocity_cmt__ContractVersion__c WHERE Id = :recordId];
            oppId = cv.Crt_OpportunityId__c;
        } else if(objectName == 'Order_FastTrack'){
            Order objOrder = [SELECT Id, OpportunityId FROM Order WHERE Id =: recordId];
            oppId = objOrder.OpportunityId;
        }

        Opportunity opp = new Opportunity(
            Id = oppId,
            Crt_OrderIncrementalNumber__c = orderIncrementalNumber + 1
        );
        update opp;
    }

	public class OrderReferenceException extends Exception {}
}