/**
* @File Name : CrtPicklistLabelUtil.cls
* @Description : Class to get picklist value label from api name
* @Author : Kalyani Nirate
* @Last Modified By : Kalyani Nirate
* @Last Modified On : December 5, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 5, 2025 |   | Initial Version - SF1-24704
**/

public without sharing class Crt_PicklistLabelUtil {

    // Wrapper to pass info from Flow
    public class PicklistRequest {
        @InvocableVariable(required=true)
        public String objectApiName;  
        @InvocableVariable(required=true)
        public String fieldApiName;   
        
        @InvocableVariable(required=true)
        public String selectedApiValue;  // The API name of picklist selected
    }
    
    // Method callable from Flow
    @InvocableMethod(label='Get Picklist Label')
    public static List<String> getPicklistLabels(List<PicklistRequest> requests) {
        List<String> labels = new List<String>();
        
        for(PicklistRequest req : requests){
            try {
                Schema.SObjectType objType = Schema.getGlobalDescribe().get(req.objectApiName);
                if(objType == null){
                    labels.add(null);
                    continue;
                }
                // Describe the picklist field
                Schema.SObjectField picklistField = objType.getDescribe().fields.getMap().get(req.fieldApiName);
                if(picklistField == null){
                    labels.add(null);
                    continue;
                }
                
                Schema.DescribeFieldResult fieldResult = picklistField.getDescribe();
                Map<String, String> apiToLabel = new Map<String, String>();
                for (Schema.PicklistEntry pe : fieldResult.getPicklistValues()) {
                    apiToLabel.put(pe.getValue(), pe.getLabel());
                }
                
                // Get the label of the selected value
                labels.add(apiToLabel.get(req.selectedApiValue));
                
            } catch(Exception e){
                labels.add(null);
            }
        }
        
        return labels;
    }
}