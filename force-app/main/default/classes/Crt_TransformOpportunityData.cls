global without sharing class Crt_TransformOpportunityData implements vlocity_cmt.VlocityOpenInterface,System.Callable{
    public static final string TRANSFORM_OPPS = 'transformOpps';
    public static final String NODE_INPUT = 'input';
    public static final String NODE_OUTPUT = 'output';
    public static final String NODE_OPTIONS = 'options';
    
    public Object call(String action, Map<String,Object> args) {        
        Map<String,Object> inputMap = (Map<String,Object>)args.get(NODE_INPUT);
        Map<String,Object> outMap = (Map<String,Object>)args.get(NODE_OUTPUT);
        Map<String,Object> options = (Map<String,Object>)args.get(NODE_OPTIONS);
        
        return invokeMethod(action, inputMap, outMap, options); 
    }
    public Boolean invokeMethod(String methodName,Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options) {
        if(methodName == TRANSFORM_OPPS) {
            return transformOpps(inputMap,outMap,options);
        }
        return null;
    } 
    public Boolean transformOpps(Map<String,Object> inputMap,Map<String,Object> outMap,Map<String,Object> options) {
        Map<String,Object> OpportunityDetailsAccountCurrency   = (Map<String,Object>)inputMap.get('OpportunityDetailsAccountCurrency');
        String parentOppId   = (String)inputMap.get('parentOppId');
        System.debug('OpportunityDetailsAccountCurrency->'+OpportunityDetailsAccountCurrency);
        List<Object> products = (List<Object>)OpportunityDetailsAccountCurrency.get('Products');
        Map<String,Object> OppCPInfo = (Map<String,Object>)OpportunityDetailsAccountCurrency.get('OppCPInfo');
        

        OppCPInfo.put('OppLines', new List<Object>());
        OppCPInfo.put('CPLines', null);

    /*    {
  "Id": "00kAU00000FVsxxYAD",
  "ExpectedLaunchDate": "2026-03-31T00:00:00.000Z",
  "ProductScope": "Order Item",
  "BudgetType": "Uncapped",
  "RevenueUnitPrice": 1000,
  "ProductId": "01tWx0000043PtDIAU",
  "HasRevenueSchedule": true,
  "CanUseRevenueSchedule": true,
  "EstimatedAmount": 1000,
  "PBEId": "01uWx000000HkbeIAC",
  "ProductType": "Product",
  "ProductSubType": "Amount",
  "ExpectedEndDate": "2026-03-31T00:00:00.000Z",
  "AlwaysOn": false,
  "Retailer": "001AU00000xzG17YAE"
}
{
  "HasRevenueSchedule": true,
  "Id": "00kAU00000FVsxyYAD",
  "ExpectedLaunchDate": "2026-03-19T00:00:00.000Z",
  "ProductScope": "Order Item",
  "RevenueUnitPrice": 1000,
  "ProductId": "01tWx0000043PtHIAU",
  "CanUseRevenueSchedule": true,
  "EstimatedAmount": 1000,
  "PBEId": "01uWx000000HkdqIAC",
  "ProductType": "Service",
  "ProductSubType": "Amount",
  "ExpectedEndDate": "2026-03-26T00:00:00.000Z",
  "AlwaysOn": false
}  
*/

        List<OpportunityLineItem> productOLIList = [SELECT Id,Product2.Name, CRT_Retailer_OA__c  FROM OpportunityLineItem  WHERE OpportunityId =: parentOppId];
        List<String> parentproductList = new List<String>();
        Map<String, String> parentproductMap = new Map<String, String>();
        List<Map<String,object>> selectedProductOppLineList = new List<Map<String,object>>();
        for(OpportunityLineItem pro : productOLIList){
            if (pro.Product2 != null) {
                parentproductList.add(pro.Product2.Name);
                parentproductMap.put(pro.Product2.Name, pro.CRT_Retailer_OA__c);
            }
        }
        
        
        List<object> selectedProducts = new List<Object>();
        for(integer i=0;i<products.size();i++){
            Map<String,Object> product = (Map<String,Object>)products[i];

     
            if(parentproductList.contains((String)product.get('ProductName'))){
                  /*
                  product.put('isSelectedProduct', true);
                    product.put('numberOfRetailers', 1);
                    product.put('Retailer', parentproductMap.get((String)product.get('ProductName')));
                    selectedProducts.add(product);  */

                    Map<String,object> selectedProductOppLine = new Map<String,object>();
                    selectedProductOppLine.put('ProductId', (String)product.get('ProductId'));
                    selectedProductOppLine.put('PBEId', (String)product.get('PBEId'));
                    if((String)product.get('ProductType') == 'Product'){
                         selectedProductOppLine.put('Retailer', parentproductMap.get((String)product.get('ProductName')));
                    }
                     
                    
                   
                    selectedProductOppLine.put('ProductScope', 'Order Item');
                    selectedProductOppLine.put('ProductType', (String)product.get('ProductType'));
                    selectedProductOppLine.put('ProductSubType', (String)product.get('ProductSubType'));
                    selectedProductOppLine.put('CanUseRevenueSchedule', (boolean)product.get('CanUseRevenueSchedule'));
                    selectedProductOppLine.put('EstimatedAmount', 0);
                    selectedProductOppLine.put('RevenueUnitPrice', 0);
                   
                    selectedProductOppLineList.add(selectedProductOppLine);

                    
            }
            else{
                    product.put('isSelectedProduct', false);
                    product.put('numberOfRetailers', 0);
                    selectedProducts.add(product);
            }
        }
        
        
         OppCPInfo.put('OppLines', selectedProductOppLineList);
        /*   outMap.put('newOppIdTest', newOppId);*/
        outMap.put('parentOppIdTest', parentOppId);
        outMap.put('OppCPInfo', OppCPInfo);
      //  outMap.put('seletedProduct', selectedProducts);
        outMap.put('Products', products);

        
        
        
        return true;
    }
}